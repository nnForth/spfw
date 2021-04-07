\ S" WIN32.F" INCLUDED
\ S" ~NEMNICK\LIB\WINCON.F" INCLUDED
REQUIRE DEBUG? ~nn/lib/tools.f
REQUIRE NAME2SID ~nn/lib/win/sec/sid.f
REQUIRE ONLYNAME ~nn/lib/win/io/filename.f

[IFNDEF] GetCurrentProcess WINAPI: GetCurrentProcess       KERNEL32.DLL [THEN]
[IFNDEF] GetCurrentThread  WINAPI: GetCurrentThread        KERNEL32.DLL [THEN] 
WINAPI: OpenProcessToken        ADVAPI32.DLL
WINAPI: AdjustTokenPrivileges   ADVAPI32.DLL
WINAPI: LookupPrivilegeValueW   ADVAPI32.DLL
WINAPI: OpenThreadToken         ADVAPI32.DLL
WINAPI: DuplicateToken          ADVAPI32.DLL
WINAPI: SetThreadToken          ADVAPI32.DLL
WINAPI: LsaNtStatusToWinError   ADVAPI32.DLL
WINAPI: LsaOpenPolicy           ADVAPI32.DLL
WINAPI: LsaClose                ADVAPI32.DLL
WINAPI: LsaAddAccountRights     ADVAPI32.DLL
WINAPI: LsaFreeMemory           ADVAPI32.DLL

\ WINAPI: OpenProcess KERNEL32.DLL 
0
1 CELLS -- TP.Count
2 CELLS -- TP.LUid
1 CELLS -- TP.Attributes
CONSTANT /TOKEN_PRIVILEGES

: open-tt ( -- h ior)
    0 SP@ TRUE
    TOKEN_ADJUST_PRIVILEGES TOKEN_QUERY OR
    GetCurrentThread
    OpenThreadToken ERR
;

: THREAD-TOKEN { \ p_token1 p_token2 -- token ior }
    open-tt 
    DUP 
    IF DUP 1008 = 
       IF 
         2DROP
         AT p_token1
         TOKEN_DUPLICATE
         GetCurrentProcess
         OpenProcessToken ERR ?DUP IF 0 SWAP EXIT THEN

         AT p_token2
         2
         p_token1
         DuplicateToken ERR
         p_token1 CLOSE-FILE DROP
         ?DUP IF 0 SWAP EXIT THEN

         p_token2 0 SetThreadToken ERR 
         p_token2 CLOSE-FILE DROP
         ?DUP IF 0 SWAP EXIT THEN

         open-tt
       THEN
    THEN
;

: PrivOn ( S" SeShutdownPrivilege" -- ior )
    { a u \ hToken TokenPriv -- ior }
    0 TO hToken 0 TO TokenPriv
    [NONAME
        /TOKEN_PRIVILEGES GLOBAL-ALLOCATE THROW TO TokenPriv
        a TokenPriv TP.LUid SWAP 0 LookupPrivilegeValueW ERR THROW
        THREAD-TOKEN THROW TO hToken
        1 TokenPriv TP.Count !
        SE_PRIVILEGE_ENABLED TokenPriv TP.Attributes !
        0 0 0 TokenPriv 0 hToken AdjustTokenPrivileges ERR THROW
    NONAME] CATCH
    hToken ?DUP IF CloseHandle DROP THEN
    TokenPriv ?DUP IF GLOBAL-FREE DROP THEN
;

\ STANDARD_RIGHTS_REQUIRED
\ POLICY_VIEW_LOCAL_INFORMATION    OR
\ POLICY_VIEW_AUDIT_INFORMATION    OR
\ POLICY_GET_PRIVATE_INFORMATION   OR
\ POLICY_TRUST_ADMIN               OR
\ POLICY_CREATE_ACCOUNT            OR
\ POLICY_CREATE_SECRET             OR
\ POLICY_CREATE_PRIVILEGE          OR
\ POLICY_SET_DEFAULT_QUOTA_LIMITS  OR
\ POLICY_SET_AUDIT_REQUIREMENTS    OR
\ POLICY_AUDIT_LOG_ADMIN           OR
\ POLICY_SERVER_ADMIN              OR
\ POLICY_LOOKUP_NAMES              OR
0xF0FFF    CONSTANT POLICY_ALL_ACCESS
#define SPECIFIC_RIGHTS_ALL           0x0000FFFF 
#define STANDARD_RIGHTS_REQUIRED      0x000F0000 
#define STANDARD_RIGHTS_ALL           0x001F0000

: LSA_UNICODE_STRING ( a u -- a1)
    2 CELLS ALLOCATE THROW >R
    DUP CHARS   R@ W!
    1+ CHARS    R@ 2+ W!
                R@ 1 CELLS + !
    R>
;
: LSA-ERR ( n -- ior) DUP IF LsaNtStatusToWinError THEN ;
: ?LSA-CLOSE ?DUP IF LsaClose DROP THEN ;
: ?LSA-FREE ?DUP IF LsaFreeMemory DROP THEN ;

: GetPolicyHandle { \ h ObjectAttributes -- h ior }
    0 TO h
    6 CELLS ALLOCATE THROW TO ObjectAttributes 
    ObjectAttributes 6 CELLS ERASE
    AT h POLICY_ALL_ACCESS ObjectAttributes 0 LsaOpenPolicy LSA-ERR 
    h SWAP
    ObjectAttributes FREE DROP
;

: GrantPrivilege ( S" SeServiceLogonRight" S" username" -- ior )
    { a1 u1 a2 u2 \ lucPriv sid hp -- ior }
    0 TO lucPriv 0 TO sid 0 TO hp
    [NONAME
        GetPolicyHandle  THROW TO hp
        a2 u2 ONLYNAME  NAME2SID  THROW TO sid
        a1 u1 LSA_UNICODE_STRING TO lucPriv
        1 lucPriv sid hp LsaAddAccountRights LSA-ERR THROW
    NONAME] CATCH 
    lucPriv ?FREE
    sid ?FREE
    hp ?LSA-CLOSE
;

\ S" SeServiceLogonRight" S" nemtsev" PrivAdd .

: RevokePrivilege ( S" SeServiceLogonRight" S" username" -- ior )
;
WINAPI: LsaEnumerateAccountRights ADVAPI32.DLL
: HasPrivelege? ( S" SeServiceLogonRight" S" username" -- ? ior )
    { a1 u1 a2 u2 \ sid hp ur cnt res -- ? ior }
    0 TO sid 0 TO hp 0 TO res 0 TO ur
    [NONAME
        GetPolicyHandle THROW TO hp
        a2 u2  ONLYNAME NAME2SID THROW TO sid
        AT cnt AT ur sid hp LsaEnumerateAccountRights LSA-ERR THROW
        cnt 0 
        ?DO ur I 2 CELLS * + DUP CELL+ @ SWAP W@ 1 CHARS /
            a1 u1 COMPARE 0= IF TRUE TO res LEAVE THEN
        LOOP
    NONAME] CATCH
    sid ?FREE
    hp ?LSA-CLOSE
    ur ?LSA-FREE
    res SWAP
;

: GetDebugPriv S" SeDebugPrivilege" PrivOn DROP ;

\ S" SeServiceLogonRight" S" nemtsev" HasPrivelege? . . 
\EOF

