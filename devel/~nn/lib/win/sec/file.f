REQUIRE WinNT? ~nn/lib/win/sys/ver.f
REQUIRE { ~nn/lib/locals.f

WINAPI: GetFileSecurityW ADVAPI32.DLL
WINAPI: SetFileSecurityW ADVAPI32.DLL

\ BOOL GetFileSecurity(
\   LPCTSTR lpFileName,       // address of string for file name
\   SECURITY_INFORMATION RequestedInformation, // requested information
\   PSECURITY_DESCRIPTOR pSecurityDescriptor, // address of security descriptor
\   DWORD nLength,            // size of security descriptor buffer
\   LPDWORD lpnLengthNeeded   // address of required size of buffer
\ );

: SEC-INFO
    DACL_SECURITY_INFORMATION
\    [ DACL_SECURITY_INFORMATION OWNER_SECURITY_INFORMATION OR
\      GROUP_SECURITY_INFORMATION OR ] LITERAL 
;
 
: GetFileSD { a u \ sd lneed -- sd len }
    WinNT? 0= IF 0 0 EXIT THEN
    0 SP@
    AT lneed 4 ROT
    SEC-INFO  a GetFileSecurityW 2DROP
    lneed ?DUP
    IF
        ALLOCATE THROW TO sd
        AT lneed lneed sd 
        SEC-INFO  a GetFileSecurityW
        IF sd lneed ELSE 0 ERR  sd FREE THROW THROW THEN
    ELSE
        0 0
    THEN
;

CREATE fsa 3 CELLS , 0 , 0 , 

: (GetFileSA) { a u buf -- sa }
    WinNT? 0= IF 0 EXIT THEN
    3 CELLS buf !
    buf CELL+ 0!
    buf CELL+ CELL+ 0!
    a u GetFileSD DROP ?DUP
    IF buf CELL+ !  buf  ELSE  0  THEN
;
: GetFileSA ( a u - sa )
    fsa CELL+ @ ?DUP IF FREE DROP THEN
    fsa (GetFileSA) 
;

: SetFileSA { a u sa -- ior }
\    ." SetFileSA=" 
    WinNT? 0= IF 0 EXIT THEN
    sa IF
         sa CELL+ @ SEC-INFO a SetFileSecurityW ERR 
       ELSE 0 THEN
\       DUP . CR
;

