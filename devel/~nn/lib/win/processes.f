\ $Id: processes.f,v 1.1 2013/03/13 03:16:42 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-03-12 18:57

REQUIRE ITERATOR-CLASS ~nn/lib/list2.f
REQUIRE WC|RE-COMPARE ~nn/lib/regexpw.f
REQUIRE GetDebugPriv ~nn/lib/win/sec/priv.f

MODULE: HIDDEN

WINAPI: EnumProcesses PSAPI.DLL
WINAPI: EnumProcessModules PSAPI.DLL
WINAPI: GetModuleFileNameExW PSAPI.DLL
WINAPI: GetModuleBaseNameW PSAPI.DLL
WINAPI: OpenProcess KERNEL32.DLL

\ BOOL WINAPI EnumProcesses(
\   _Out_  DWORD *pProcessIds,
\   _In_   DWORD cb,
\   _Out_  DWORD *pBytesReturned
\ );

: (PROC-NAME) { pid xt \ name-buf hmodule hprocess -- a u }
    MAX_PATH 1+ CHARS TEMP-ALLOC TO name-buf
    pid FALSE PROCESS_QUERY_INFORMATION PROCESS_VM_READ + OpenProcess ?DUP
    IF
        TO hprocess 
        0 SP@ 1 CELLS AT hmodule hprocess EnumProcessModules NIP DUP
        IF DROP
            MAX_PATH name-buf hmodule hprocess xt EXECUTE 
            hmodule CloseHandle DROP
        THEN
        ( ? )
        hprocess CloseHandle DROP
        DUP ERR THROW
        ( len )
        name-buf SWAP
    ELSE
        S" "
    THEN
;

EXPORT

: PROC-FULLNAME ( pid -- a u )     ['] GetModuleFileNameExW (PROC-NAME) ;
: PROC-NAME ( pid -- a u ) ['] GetModuleBaseNameW (PROC-NAME) ;

PRIVATE
CLASS: PROC-ITERATOR <SUPER ITERATOR-CLASS
    var vPIDs
    var vNumPIDs
    var vMask \ маска имени процесса
    var vPID \ для того случая, если в маске уазано число (pid)
    var vCurPos
    var vIsFullNameMask

    CONSTR: init ( a u -- ) 
        2DUP S>ZALLOC vMask ! 2DUP S>NUM vPID ! 
        S" \" ( ") SEARCH NIP NIP vIsFullNameMask !
        ;
    DESTR: free vMask @ ?FREE vPIDs @ ?FREE ;
    
    M: GetPIDs { \ len lenRet -- }
        GetDebugPriv
        256 CELLS TO len
        BEGIN
            len ALLOCATE THROW vPIDs !
            AT lenRet len vPIDs @ EnumProcesses ERR THROW
            len lenRet =
        WHILE
            vPIDs @ FREE DROP
            len 2* TO len
        REPEAT
        lenRet CELL/ vNumPIDs !
\        vPIDs @ lenRet DUMP
    ;
    VM: Next ( -- pid/0 )
        vPIDs @ 0=
        IF GetPIDs vCurPos 0! THEN
        BEGIN
            vCurPos @ vNumPIDs @ <
        WHILE
            vPIDs @ vCurPos @ CELLS + @
            vCurPos 1+!
            ( pid )
            DUP vPID @ = vPID @ 0<> AND IF EXIT THEN
            DUP vIsFullNameMask @ IF PROC-FULLNAME ELSE PROC-NAME THEN ( pid a u )
            ?DUP
            IF
                vMask @AZ 
                WC|RE-COMPARE 
                IF EXIT THEN
            ELSE DROP THEN
            DROP
        REPEAT
        0
    ;
    
;CLASS

EXPORT
: PROCESSES ( a u -- iterator ) PROC-ITERATOR NEW ;

: PROC-EXIST? ( a u -- pid/0 ) PROCESSES DUP ->CLASS PROC-ITERATOR Next SWAP DELETE ;

;MODULE

\EOF

: test
1196 PROC-NAME TYPE CR
1196 PROC-FULLNAME TYPE CR
;

: test2 { \ cnt -- }
    0 TO cnt
    S" *" PROCESSES 
    FOR-EACH
        DUP . PROC-NAME TYPE CR
        AT cnt 1+!
    REPEAT
    CR cnt . CR
;

S" nnCron2.exe" PROC-EXIST? . CR

