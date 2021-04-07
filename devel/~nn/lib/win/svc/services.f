\ Сервисы для WinNT

REQUIRE GrantPrivilege ~nn/lib/win/sec/priv.f
REQUIRE SPAR: ~nn/lib/options.f
REQUIRE LLOG ~nn/lib/llog.f

SPAR: ServiceUserName -svc-user
SPAR: ServicePassword -svc-pswd
SPAR: ServiceName -svc-name
SPAR: ServiceCommandline -svc-cmd

MODULE: SVC-MODULE
VARIABLE CtrlHandler

WINAPI: StartServiceCtrlDispatcherW ADVAPI32.DLL
WINAPI: CreateServiceW              ADVAPI32.DLL
WINAPI: OpenSCManagerW              ADVAPI32.DLL
WINAPI: RegisterServiceCtrlHandlerW ADVAPI32.DLL
WINAPI: SetServiceStatus            ADVAPI32.DLL
WINAPI: OpenServiceW                ADVAPI32.DLL
WINAPI: DeleteService               ADVAPI32.DLL
WINAPI: CloseServiceHandle          ADVAPI32.DLL
WINAPI: ControlService              ADVAPI32.DLL
WINAPI: ChangeServiceConfig2W       ADVAPI32.DLL

0    \ структура состояния сервиса
4 -- dwServiceType
4 -- dwCurrentState
4 -- dwControlsAccepted
4 -- dwWin32ExitCode
4 -- dwServiceSpecificExitCode
4 -- dwCheckPoint
4 -- dwWaitHint
CONSTANT /SERVICE_STATUS

( HEX
    1FF CONSTANT SERVICE_ALL_ACCESS
     3F CONSTANT SC_MANAGER_ALL_ACCESS
     10 CONSTANT SERVICE_WIN32_OWN_PROCESS

     30 CONSTANT SERVICE_WIN32
    100 CONSTANT SERVICE_INTERACTIVE_PROCESS

      1 CONSTANT SERVICE_ACCEPT_STOP
      2 CONSTANT SERVICE_ACCEPT_PAUSE_CONTINUE
      4 CONSTANT SERVICE_ACCEPT_SHUTDOWN

      1 CONSTANT SERVICE_CONTROL_STOP
      1 CONSTANT SERVICE_STOPPED

      1 CONSTANT SERVICE_ERROR_NORMAL

      2 CONSTANT SERVICE_AUTO_START 
      3 CONSTANT SERVICE_DEMAND_START
      4 CONSTANT SERVICE_RUNNING
DECIMAL
)


CREATE SERVICE_STATUS /SERVICE_STATUS ALLOT
SERVICE_STATUS /SERVICE_STATUS ERASE

\ Нужно выполнить несколько вызовов функций API в правильной
\ последовательности. А последовательность такая:

\ 1. OpenSCManager
\ 2. OpenService
\ 3. StartService для запуска или ControlService для остановки
\ 4. CloseServiceHandle(hService)
\ 5. CloseServiceHandle(hSCM)


HEX
00010000 CONSTANT DELETE_SVC
DECIMAL

: SeServiceLogonRight S" SeServiceLogonRight" ;

EXPORT

: DELETE-SVC ( addr u -- ior )
  DROP DELETE_SVC SWAP
  SC_MANAGER_ALL_ACCESS 0 0 OpenSCManagerW DUP >R
  OpenServiceW DUP >R DeleteService ERR
  R> CloseServiceHandle DROP
  R> CloseServiceHandle DROP
;
: CREATE-SVC ( addr u -- ior )
  2DUP DELETE-SVC DROP
    ServiceUserName NIP 
    IF
        SeServiceLogonRight ServiceUserName HasPrivelege? DROP 0=
        IF 
            SeServiceLogonRight ServiceUserName GrantPrivilege DROP 
        THEN
    THEN
  2>R
  ServicePassword 0= IF DROP 0 THEN  
  ServiceUserName 0= IF DROP 0 THEN
  0 0 0
  ServiceCommandline 0= IF DROP ModuleName DROP THEN 
  SERVICE_ERROR_NORMAL SERVICE_AUTO_START   \ SERVICE_DEMAND_START 
  SERVICE_WIN32_OWN_PROCESS 
  ServiceUserName NIP 0= IF SERVICE_INTERACTIVE_PROCESS OR THEN
  SERVICE_ALL_ACCESS
  2R@ DROP
  2R> DROP
  SC_MANAGER_ALL_ACCESS 0 0 OpenSCManagerW
  CreateServiceW DUP ERR 
  SWAP ?DUP IF CloseServiceHandle DROP THEN
;

: SVC-DESCRIPTION! ( S" description" S" name" -- ior )
    Win2k?
    IF
        SC_MANAGER_ALL_ACCESS 0 0 OpenSCManagerW >R
        DROP SERVICE_CHANGE_CONFIG SWAP R@ OpenServiceW >R
        DROP SP@ SERVICE_CONFIG_DESCRIPTION R@ ChangeServiceConfig2W ERR NIP
        R> CloseServiceHandle DROP
        R> CloseServiceHandle DROP
    ELSE 2DROP 2DROP 0 THEN
;

\ ***********************

:NONAME ( fdwControl -- )
  \ управляющая процедура сервиса
  \ поступают аргументы =1 или =4
  DUP SERVICE_CONTROL_STOP = SWAP SERVICE_CONTROL_SHUTDOWN = OR
  IF
    SERVICE_WIN32 SERVICE_INTERACTIVE_PROCESS OR
                        SERVICE_STATUS dwServiceType !
    SERVICE_STOPPED     SERVICE_STATUS dwCurrentState !
    SERVICE_ACCEPT_STOP SERVICE_ACCEPT_SHUTDOWN OR
        SERVICE_STATUS dwControlsAccepted !
    SERVICE_STATUS CtrlHandler @ SetServiceStatus DROP
  THEN 0
; WNDPROC: ServiceControlHandler

0 VALUE SERVICE_TABLE

VECT SVC-PROC  ' NOOP TO SVC-PROC

:NONAME  ( dwArgc *lpszArgv -- )
  2DROP

  R>
  RP@ 100 - RP!
  >R
  SP@ 100 - SP!

  SERVICE_WIN32 SERVICE_INTERACTIVE_PROCESS OR
                      SERVICE_STATUS dwServiceType !
  SERVICE_RUNNING     SERVICE_STATUS dwCurrentState !
  SERVICE_ACCEPT_STOP SERVICE_ACCEPT_SHUTDOWN OR
    SERVICE_STATUS dwControlsAccepted !

  ['] ServiceControlHandler SERVICE_TABLE @ \ на этом участке ошибки
  RegisterServiceCtrlHandlerW DUP CtrlHandler !  \ означают скорее всего Win95
  SERVICE_STATUS SWAP SetServiceStatus DROP      \ поэтому игнорируем

  SVC-PROC
  -1 Sleep DROP
; WNDPROC: ServiceMain

0 VALUE IS-SVC?
: START-SVC ( addr u -- ior )
\  HERE DUP >R SWAP DUP ALLOT MOVE 0 C,
\  HERE TO SERVICE_TABLE R> , ['] ServiceMain , 0 , 0 ,
    TRUE TO IS-SVC? \ если сервис, то уже не вернётся управление и флаг будет стоять правильно
    S>ZALLOC 4 CELLS ALLOCATE THROW TO SERVICE_TABLE 
    SERVICE_TABLE ! ['] ServiceMain SERVICE_TABLE CELL+ ! 
    SERVICE_TABLE StartServiceCtrlDispatcherW ERR 
    DUP F" StartServiceCtrlDispatcherW ior={d}" LOG-DEBUG
    100 PAUSE
    FALSE TO IS-SVC?
;

: START-SVC-OR-PROC ( a u xt -- )
    TO SVC-PROC
    START-SVC DUP
    ERROR_FAILED_SERVICE_CONTROLLER_CONNECT =
    IF  DROP
        SVC-PROC
    ELSE
        THROW
    THEN
;

: STOP-SVC ( a u -- )
    S>ZTEMP
    SERVICE_STOP SWAP
    SC_MANAGER_ALL_ACCESS 0 0 OpenSCManagerW ( DUP .) DUP >R \ TO hsc
    OpenServiceW ( DUP .) >R \ TO hs 
    PAD SERVICE_CONTROL_STOP R@ ControlService ( DUP .) DROP
\  GetLastError . CR
    R> CloseServiceHandle DROP
    R> CloseServiceHandle DROP
;

;MODULE

REQUIRE \EOF ~nn/lib/tools.f

\EOF
REQUIRE Z" ~nn/lib/string.f
REQUIRE EVAL-SUBST ~nn/lib/subst.f
: spw-svc S" spwsvc" ;
: test
     Z" .\nemtsev" ServiceUserName !
     Z" u" ServicePassword !
     S" %ModuleName% WORDS BYE" EVAL-SUBST DROP ServiceCommandline !
     spw-svc doCreateService . CR
     S" this is a long description%CRLF%this is new line" EVAL-SUBST
     spw-svc SetServiceDescription . CR
;
test
: del-svc spw-svc doDeleteService . CR ; 
