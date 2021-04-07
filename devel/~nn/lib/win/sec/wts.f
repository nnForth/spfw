REQUIRE PrivOn  ~nn/lib/win/sec/priv.f
REQUIRE TOKEN2SID ~nn/lib/win/sec/sid.f
\ REQUIRE GetTrayToken ~nn/lib/win/sec/traytoken.f
REQUIRE WC|RE-COMPARE ~nn/lib/regexp.f
REQUIRE N>S ~nn/lib/number.f
REQUIRE CASE lib/ext/case.f

MODULE: WTS-MODULE
0 CONSTANT WTS_CURRENT_SERVER
0 CONSTANT WTS_CURRENT_SERVER_HANDLE
0x1 CONSTANT WTS_CONSOLE_CONNECT
0x2 CONSTANT WTS_CONSOLE_DISCONNECT
0x3 CONSTANT WTS_REMOTE_CONNECT
0x4 CONSTANT WTS_REMOTE_DISCONNECT
0x5 CONSTANT WTS_SESSION_LOGON
0x6 CONSTANT WTS_SESSION_LOGOFF
0x7 CONSTANT WTS_SESSION_LOCK
0x8 CONSTANT WTS_SESSION_UNLOCK
0x9 CONSTANT WTS_SESSION_REMOTE_CONTROL

8 CONSTANT WTS_EVENT_CONNECT
\ 1 CONSTANT WTS_EVENT_CREATE
\ 2 CONSTANT WTS_EVENT_DELETE
16 CONSTANT WTS_EVENT_DISCONNECT
0x80000000 CONSTANT WTS_EVENT_FLUSH
\ 256 CONSTANT WTS_EVENT_LICENSE
64 CONSTANT WTS_EVENT_LOGOFF
32 CONSTANT WTS_EVENT_LOGON
\ 0 CONSTANT WTS_EVENT_NONE
\ 4 CONSTANT WTS_EVENT_RENAME
\ 128 CONSTANT WTS_EVENT_STATECHANGE

0x02B1 CONSTANT WM_WTSSESSION_CHANGE
1 CONSTANT NOTIFY_FOR_ALL_SESSIONS
0 CONSTANT NOTIFY_FOR_THIS_SESSION

WINAPI: WTSRegisterSessionNotification WTSAPI32.DLL 
WINAPI: WTSGetActiveConsoleSessionId KERNEL32.DLL
WINAPI: WTSEnumerateProcessesA       WTSAPI32.DLL
WINAPI: WTSQueryUserToken            WTSAPI32.DLL
WINAPI: ProcessIdToSessionId         KERNEL32.DLL 
WINAPI: WTSFreeMemory                WTSAPI32.DLL
WINAPI: WTSWaitSystemEvent           WTSAPI32.DLL
WINAPI: WTSEnumerateSessionsA        WTSAPI32.DLL

0
1 CELLS -- sesiSessionId
1 CELLS -- sesipWinStationName
1 CELLS -- sesiState
CONSTANT /WTS_SESSION_INFO
: .WTSState ( state -- )
CASE
0 OF ." WTSActive" ENDOF
1 OF ." WTSConnected " ENDOF
2 OF ." WTSConnectQuery " ENDOF
3 OF ." WTSShadow " ENDOF
4 OF ." WTSDisconnected " ENDOF
5 OF ." WTSIdle " ENDOF
6 OF ." WTSListen " ENDOF
7 OF ." WTSReset " ENDOF
8 OF ." WTSDown " ENDOF
9 OF ." WTSInit " ENDOF
ENDCASE
;

\ BOOL ProcessIdToSessionId(DWORD dwProcessId,DWORD* pSessionId)
EXPORT

: WTS-PROCID2SESSIONID ( procid -- sesid )
    >R 0 SP@ R> ProcessIdToSessionId ERR THROW ;

: WTS-ACTIVE-SESSIONID WTSGetActiveConsoleSessionId ;

0
1 CELLS -- wtspiSessionId
1 CELLS -- wtspiProcessId
1 CELLS -- wtspiProcessName
1 CELLS -- wtspiUserSid
CONSTANT /WTS_PROCESS_INFO
USER WTS-CUR-PROC-INFO
USER WTS-FP-CUT?
: WTS-FP-CUT WTS-FP-CUT? ON ;

: WTS-FOUND-SESSIONID  WTS-CUR-PROC-INFO @ wtspiSessionId @ ;
: WTS-FOUND-PROCESSID  WTS-CUR-PROC-INFO @ wtspiProcessId @ ;
: WTS-FOUND-PROCESSNAME  WTS-CUR-PROC-INFO @ wtspiProcessName @ ASCIIZ> ;
: WTS-FOUND-USERSID      WTS-CUR-PROC-INFO @ wtspiUserSid @ ;

: (WTS-FOR-PROCS) { a u sessionid xt \ procinfo cnt savepi savecut -- }
    WTS-CUR-PROC-INFO @ TO savepi
    WTS-FP-CUT? @ TO savecut 
    WTS-FP-CUT? OFF
    AT cnt AT procinfo 1 0 WTS_CURRENT_SERVER_HANDLE    
    WTSEnumerateProcessesA ERR THROW
    cnt 0 ?DO 
      procinfo I /WTS_PROCESS_INFO * + WTS-CUR-PROC-INFO !
      sessionid -1 > IF WTS-FOUND-SESSIONID sessionid = ELSE TRUE THEN
      IF
          WTS-FOUND-PROCESSNAME a u WC|RE-COMPARE
          WTS-FOUND-PROCESSID N>S a u WC|RE-COMPARE OR
          IF 
            xt EXECUTE 
            WTS-FP-CUT? @ IF WTS-FP-CUT? OFF LEAVE THEN
          THEN
      THEN
    LOOP
    procinfo WTSFreeMemory DROP
    savepi WTS-CUR-PROC-INFO !
    savecut WTS-FP-CUT? !
;
: WTS-FOR-PROCS
    POSTPONE [NONAME
; IMMEDIATE

: ;WTS-FOR-PROCS
    POSTPONE NONAME]
    POSTPONE (WTS-FOR-PROCS)
; IMMEDIATE

: WTS-GET-USERTOKEN ( sessionid -- tok )
    S" SeTcbPrivilege" PrivOn ERR THROW    
    WinXP?
    IF
        >R 0 SP@ R> WTSQueryUserToken ERR 
        [ DEBUG? ] [IF] ." WTSQueryUserToken ERR # " DUP . CR [THEN]
        THROW 
    ELSE
        \ Win2k
        >R 0 \ токен 
        S" *" R> WTS-FOR-PROCS
           WTS-FOUND-USERSID ?DUP
           IF
              ['] SID2NAME CATCH ?DUP 
              IF
        [ DEBUG? ] [IF] ." SID2NAME ERR # " DUP . CR [THEN]
                DROP
              ELSE
\        [ DEBUG? ] [IF] ." sid " WTS-FOUND-USERSID . ." -> " 2DUP TYPE CR [THEN]
                2DUP S" SYSTEM" COMPARE 0= >R
                2DUP S" LOCAL SERVICE" COMPARE 0= R> OR >R
                     S" NETWORK SERVICE" COMPARE 0= R> OR
                0= 
                IF
                    DROP \ удал€ем 0
                    WTS-FOUND-PROCESSID GET-PROC-TOKEN THROW
                    \ выходим с токеном на стеке
                    WTS-FP-CUT
                THEN
              THEN
           THEN
        ;WTS-FOR-PROCS

    THEN
;

: WTS-GET-USERNAME ( sessionid  -- a u ) WTS-GET-USERTOKEN TOKEN2SID SID2NAME ;

: GetUserTokenBySession { id -- tok ior }
   id ['] WTS-GET-USERTOKEN CATCH
;

: GetCurrentUserToken ( -- tok ior )
    WinXP?
    IF 
        WTS-ACTIVE-SESSIONID 
        [ DEBUG? ] [IF] ." WTS-ACTIVE-SESSIONID=" DUP . CR [THEN]
        DUP
        0xFFFFFFFF <> 
        IF GetUserTokenBySession DUP 1008 = ( эмул€ци€ консоли)
           IF 2DROP GetTrayToken THEN
        ELSE DROP 0 ( 1312) ERROR_NO_SUCH_LOGON_SESSION THEN
    ELSE
        GetTrayToken
    THEN
;

: GetUserTokenBySessionWait { id -- tok ior }
    BEGIN
        id ['] WTS-GET-USERTOKEN CATCH DUP IF NIP 0 SWAP THEN
        DUP 1245 =
    WHILE
        2DROP
        1000 PAUSE
    REPEAT
;


: GetCurrentUserTokenWait ( -- tok ior )
    WinXP?
    IF 
        WTS-ACTIVE-SESSIONID 
        [ DEBUG? ] [IF] ." WTS-ACTIVE-SESSIONID=" DUP . CR [THEN]
        DUP
        0xFFFFFFFF <> 
        IF GetUserTokenBySessionWait DUP 1008 = ( эмул€ци€ консоли)
           IF 2DROP GetTrayToken THEN
        ELSE DROP 0 ( 1312) ERROR_NO_SUCH_LOGON_SESSION THEN
    ELSE
        GetTrayToken
    THEN
;


: .WTS-PROCESSES
    S" *" -1 WTS-FOR-PROCS
        WTS-FOUND-SESSIONID . WTS-FOUND-PROCESSID . WTS-FOUND-PROCESSNAME ." '" TYPE ." '" SPACE
        WTS-FOUND-USERSID ?DUP IF DUP . SID2NAME TYPE SPACE THEN 
        WTS-FOUND-SESSIONID ['] WTS-GET-USERNAME CATCH ?DUP
        IF . DROP ELSE TYPE SPACE THEN
        CR
    ;WTS-FOR-PROCS
;

REQUIRE \EOF ~nn/lib/eof.f
\EOF
: test
    S" *" -1 WTS-FOR-PROCS
        WTS-FOUND-SESSIONID . WTS-FOUND-PROCESSID . WTS-FOUND-PROCESSNAME ." '" TYPE ." '" SPACE
        WTS-FOUND-USERSID ?DUP IF DUP . SID>USERNAME TYPE SPACE THEN 
        WTS-FOUND-SESSIONID ['] WTS-GET-USERNAME CATCH ?DUP
        IF . DROP ELSE TYPE SPACE THEN
        CR
    ;WTS-FOR-PROCS
    BYE
;
test

