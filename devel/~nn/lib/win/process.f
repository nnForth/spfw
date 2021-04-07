REQUIRE S>ZALLOC ~nn/lib/string.f
REQUIRE PATH@ ~nn/lib/win/env.f
REQUIRE GET ~nn/lib/win/sync/mutex.f
REQUIRE AllAllowedSD ~nn/lib/win/sec/sd.f
REQUIRE WinNT? ~nn/lib/win/sys/ver.f
REQUIRE ThreadDesktop ~nn/lib/win/windows/desktop.f
REQUIRE CLASS: ~nn/lib/class.f
REQUIRE NPAR: ~nn/lib/options.f


NPAR: DefaultOpenMode -defopenmode SW_SHOWNORMAL
NPAR: DefaultPriority -defpriority NORMAL_PRIORITY_CLASS 
NPAR: DefaultAppFlags -defappflags "CREATE_UNICODE_ENVIRONMENT CREATE_NEW_CONSOLE OR"


MODULE: PROCESS-MODULE
WINAPI: CreateProcessW KERNEL32.DLL
WINAPI: CreateProcessAsUserW ADVAPI32.DLL
WINAPI: TerminateProcess KERNEL32.DLL
WINAPI: GetExitCodeProcess kernel32.dll
\ WINAPI: WaitForSingleObject KERNEL32.DLL

0
4 -- cbSILength
4 -- lpReserved
4 -- lpDesktop
4 -- lpTitle
4 -- dwX
4 -- dwY
4 -- dwXSize
4 -- dwYSize
4 -- dwXCountChars
4 -- dwYCountChars
4 -- dwFillAttribute
4 -- dwFlags
2 -- wShowWindow
2 -- cbReserved2
4 -- lpReserved2
4 -- hStdInput
4 -- hStdOutput
4 -- hStdError
CONSTANT /STARTUPINFO

0
4 -- .hProcess
4 -- .hThread
4 -- .dwProcessId
4 -- .dwThreadId
CONSTANT /PROCINFO

\ HEX 00000100 CONSTANT STARTF_USESTDHANDLES DECIMAL
\ 0 CONSTANT SW_HIDE
\ 1 CONSTANT STARTF_USESHOWWINDOW
\ 7 CONSTANT SW_SHOWMINNOACTIVE

USER APP-WAIT?
USER APP-SU?
USER APP-Dir
USER APP-ENV-BLOCK
USER APP-Flags
USER APP-Wait
USER APP-Title
USER APP-Desktop
USER-CREATE APP-pi 4 CELLS USER-ALLOT
USER-VALUE  APP-si 
USER-VALUE ExitCodeProc
\ USER APP-err

: PROC-ID APP-pi .dwProcessId @ ;

VARIABLE APP-Sem

\ VARIABLE <Desktop>
\ : Desktop <Desktop> @ 0= IF GLOBAL S" WinSta0\Default" S>ZALLOC LOCAL <Desktop> ! THEN <Desktop> @ ;

: (StartApp00) ( 'startup-info S" app" -- ? )
  -1 TO ExitCodeProc
  APP-pi 4 CELLS ERASE
  OVER SWAP EOS0!  OVER >R ( si, чтобы на выходе проверить 0=)
  
\ PATH@, PATH+
  APP-Dir @ IF PATH@ DROP ELSE 0 THEN >R 
  APP-Dir @ ?DUP IF ASCIIZ> PATH+  ( az path --) THEN 
\  DUP ASCIIZ> S>ZALLOC DUP ASCIIZ> ONLYDIR ?DUP IF PATH+ ELSE DROP THEN FREE DROP

  >R
  ?DUP 0= IF /STARTUPINFO ALLOCATE THROW
            DUP /STARTUPINFO ERASE
            THEN
  TO APP-si 
\  APP-si /STARTUPINFO ERASE
  /STARTUPINFO APP-si cbSILength !

\  APP-si lpDesktop @ 0= APP-SU? @ 0<> AND IF S" " DROP APP-si lpDesktop ! THEN
\  STARTF_USESHOWWINDOW APP-si dwFlags !
\  SW_SHOWNORMAL APP-si wShowWindow !

\  Desktop APP-si lpDesktop !
   APP-Desktop @ APP-si lpDesktop !
\   WinNT? IF ThreadDesktop DROP APP-si lpDesktop ! THEN
  
  APP-Title @   APP-si lpTitle !  APP-Title 0!
  APP-pi
  APP-si
  APP-Dir @ 
[ DEBUG? ] [IF] ." APP-Dir='" DUP ?DUP IF ASCIIZ> TYPE ELSE ." 0" THEN ." '" CR [THEN]
  APP-ENV-BLOCK @ DUP IF APP-Flags @ CREATE_UNICODE_ENVIRONMENT OR APP-Flags ! THEN
  APP-Flags @ ( ." Flags: " DUP . CR) \ APP-Flags 0! \ creation flags
  FALSE \ inherit handles
  0 0       \ process & thread security
\  WinNT? IF AllAllowedSA DUP 
\         ELSE  0 0  THEN 
  R>    \ command line
  0     \ application
  APP-SU? @ ?DUP
\  APP-err 0!
  IF 
[ DEBUG? ] [IF] ." CreateProcessAsUserA[" DUP 1 .R ." ] ... " [THEN]
    CreateProcessAsUserW
[ DEBUG? ] [IF] DUP . GetLastError . CR [THEN]
  ELSE 
[ DEBUG? ] [IF] ." CreateProcess... " [THEN]
    CreateProcessW 
[ DEBUG? ] [IF] DUP . GetLastError . ."  ok" CR [THEN]  
  THEN
\  DUP ERR APP-err !
\ PATH!
  R> ?DUP 
  IF DUP ASCIIZ> 
[ DEBUG? ] [IF] ." PATH! '" 2DUP TYPE ." '" CR [THEN]  
      ['] PATH! CATCH ?DUP 
      IF 
        [ DEBUG? ] [IF] ." PATH! Error # " DUP . GetLastError . ."  ok" CR [THEN] 
        DROP
        2DROP
      THEN
    [ DEBUG? ] [IF] ." PATH! ok" CR [THEN] 
    \ FREE DROP \ это не нужно, т.к. PATH@ выделяет память в TEMP
    DROP
[ DEBUG? ] [IF] ." FREE1 ok" CR [THEN]
  THEN


  APP-si lpDesktop @ ?DUP IF FREE DROP THEN

[ DEBUG? ] [IF] ." FREE2 ok" CR [THEN]

  R> 0= IF APP-si FREE DROP THEN
[ DEBUG? ] [IF] ." (StartApp00) ok" CR [THEN]  
\  APP-Dir @ ?DUP IF FREE DROP THEN APP-Dir 0!
;

: (epilog) ( ? -- )
\ [ DEBUG? ] [IF] 1000 PAUSE ." New thread ("  APP-pi .dwThreadId @ DUP . ." ) desk: " desk-name TYPE CR [THEN]
[ DEBUG? ] [IF] DUP ." (epilog)=" . CR [THEN]
  APP-WAIT? @
  IF
    IF APP-Wait @ ?DUP 0= IF -1 THEN APP-Wait 0!
[ DEBUG? ] [IF] DUP ." APP-Wait=" . CR [THEN]
       APP-pi .hProcess @ WaitForSingleObject 
       WAIT_TIMEOUT =
       IF
           -1 APP-pi .hProcess @ TerminateProcess DROP
           -1
       ELSE
            0 SP@ APP-pi .hProcess @ GetExitCodeProcess DROP
       THEN
       TO ExitCodeProc
    ELSE
       GetLastError TO ExitCodeProc
    THEN
  ELSE
    DROP
  THEN
  APP-pi .hProcess @ ?DUP IF CLOSE-FILE DROP THEN
  APP-pi .hThread  @ ?DUP IF CLOSE-FILE DROP THEN
\  APP-err @ SetLastError
;

: (StartApp0) 
    1000 APP-Sem TGET >R 
    ['] (StartApp00) CATCH 
    R> IF APP-Sem RELEASE THEN 
    THROW ;

: (StartApp) ( 'startup-info S" app" -- ? )
    (StartApp0) DUP (epilog)
;

EXPORT 

: StartApp ( 'startup-info S" application.exe" -- flag )
    APP-SU? 0!
    APP-WAIT? 0!
    (StartApp) ;

: StartAppNC ( 'si S" app" -- ?) \ no close handles
    APP-SU? 0!
    APP-WAIT? 0!
    (StartApp0) ;


: StartAppWait ( 'startup-info S" application.exe" -- flag )
    APP-SU? 0!
    TRUE APP-WAIT? !
    (StartApp) ;

: StartAppAsUser ( 'startup-info S" application.exe" user-token -- flag )
    APP-SU? !
    APP-WAIT? 0!
    (StartApp) ;

: StartAppAsUserNC ( 'startup-info S" application.exe" user-token -- flag )
    APP-SU? !
    APP-WAIT? 0!
    (StartApp0) ;

: StartAppAsUserWait ( 'startup-info S" application.exe" user-token -- flag )
    APP-SU? !
    TRUE APP-WAIT? !
    (StartApp) ;

: START-IN ( s u -- )
    APP-Dir @ ?DUP IF FREE DROP THEN
    S>ZALLOC APP-Dir !
;

CLASS: PROCESS-CLASS
    /STARTUPINFO FIELD vStartupInfo
    /PROCINFO FIELD vProcInfo
    var vCreationFlags
    var vCommandLine
    var vInheritHandles
    var vEnvironment
    var vCurrentDirectory

    M: SetSIShow    vStartupInfo wShowWindow W! ;
    M: SetStr   ( a u a2 -- )
        DUP @ ?DUP IF ?FREE2 THEN
        >R S>ZALLOC R> ! ;
    M: AddSIFlag vStartupInfo dwFlags DUP @ ROT OR SWAP ! ;

    M: SetTitle vStartupInfo lpTitle SetStr ;
    M: SetDesktop vStartupInfo lpDesktop SetStr ;
    M: SetXYPos ( x y -- ) vStartupInfo dwY ! vStartupInfo dwX ! 
            STARTF_USEPOSITION AddSIFlag ;
    M: SetXYSize ( x y --) vStartupInfo dwYSize ! vStartupInfo dwXSize !
            STARTF_USESIZE AddSIFlag ;
    M: SetXYChars ( x y --) vStartupInfo dwYCountChars ! vStartupInfo dwXCountChars !
            STARTF_USECOUNTCHARS AddSIFlag ;
    M: SetStdHandles ( stdin stdout stderr -- )
            vStartupInfo hStdInput ! vStartupInfo hStdOutput ! 
            vStartupInfo hStdError !
            STARTF_USESTDHANDLES AddSIFlag 1 vInheritHandles ! ;
    M: SetAppFlags  DefaultAppFlags OR vCreationFlags ! ;

    M: SetCurrentDir vCurrentDirectory SetStr ;
    M: SetCommandLine vCommandLine SetStr ;
    
    CONSTR: init 
            /STARTUPINFO vStartupInfo !
            STARTF_USESHOWWINDOW AddSIFlag 
            DefaultOpenMode SetSIShow 
            DefaultPriority SetAppFlags
        ;
    DESTR: free
        vCommandLine @ ?FREE2     
    ;
    
    M: ShowNormal       SW_SHOWNORMAL SetSIShow ;
    M: ShowMinimized    SW_SHOWMINNOACTIVE SetSIShow ;
    M: ShowMaximized    SW_SHOWMAXIMIZED SetSIShow ;
    M: ShowNoActive     SW_SHOWNOACTIVATE SetSIShow ;
    M: Hide             SW_HIDE SetSIShow ;

    M: HighPriority         HIGH_PRIORITY_CLASS          SetAppFlags ; 
    M: IdlePriority         IDLE_PRIORITY_CLASS          SetAppFlags ;
    M: NormalPriority       NORMAL_PRIORITY_CLASS        SetAppFlags ;
    M: RealtimePriority     REALTIME_PRIORITY_CLASS      SetAppFlags ;
    M: AboveNormalPriority  ABOVE_NORMAL_PRIORITY_CLASS  SetAppFlags ;
    M: BelowNormalPriority  BELOW_NORMAL_PRIORITY_CLASS  SetAppFlags ;

    M: Create ;
    M: Wait ;
    M: Close ;
;CLASS

;MODULE


\EOF
: test  0 S" notepad.exe" StartApp ERR . CR ;
test

