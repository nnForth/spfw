REQUIRE S>TEMP ~nn/lib/string.f
\ Security descriptor
WINAPI: InitializeSecurityDescriptor ADVAPI32.DLL
WINAPI: SetSecurityDescriptorDacl ADVAPI32.DLL
WINAPI: ConvertSecurityDescriptorToStringSecurityDescriptorW ADVAPI32.DLL

1 CONSTANT SDDL_REVISION_1

VARIABLE AASD
VARIABLE AASA

:NONAME { pSD -- }
    SECURITY_DESCRIPTOR_REVISION pSD InitializeSecurityDescriptor ERR THROW
    0 0 1 pSD SetSecurityDescriptorDacl ERR THROW
;

: AllAllowedSD ( -- sd )
 
\ // Initialize a security descriptor.  
\ pSD = (PSECURITY_DESCRIPTOR) LocalAlloc(LPTR, 
\     SECURITY_DESCRIPTOR_MIN_LENGTH);   // defined in WINNT.H  
    AASD @ 0= IF SECURITY_DESCRIPTOR_MIN_LENGTH GLOBAL ALLOCATE LOCAL THROW AASD ! THEN
    AASD @ LITERAL CATCH IF DROP 0 ELSE AASD @ THEN
;

: AllAllowedSA
    AASA @ 0= IF 3 CELLS GLOBAL ALLOCATE LOCAL THROW AASA ! THEN
    3 CELLS AASA @ !
    AllAllowedSD AASA @ CELL+ !
    AASA @ 2 CELLS + 0!
    AASA @ 
;

: SD>S { sd \ str len -- a u }
    AT len AT str 0x1F SDDL_REVISION_1 sd 
    ConvertSecurityDescriptorToStringSecurityDescriptorW 
    IF str len S>TEMP 
        str FREE DROP
    ELSE 0 0 THEN
;

REQUIRE \EOF ~nn/lib/tools.f

\EOF

WINAPI: SetFileSecurityA ADVAPI32.DLL
: test
    AllAllowedSD DACL_SECURITY_INFORMATION S" sd.f" DROP SetFileSecurityA ERR THROW
;
test
