REQUIRE ZPLACE ~nn/lib/string.f
REQUIRE .S lib/ext/tools.f
REQUIRE { lib/ext/locals.f

\ WINAPI: GetEnvironmentVariableW KERNEL32.DLL
WINAPI: SetEnvironmentVariableW KERNEL32.DLL

: GETENV ( a u -- a1 u1 ior)
    S>ZTEMP >R
    0 0 R@ GetEnvironmentVariableW ?DUP
    IF
        DUP CHARS TEMP-ALLOC TUCK 
        R@ GetEnvironmentVariableW DUP ERR
    ELSE
        S"" GetLastError    \ "
    THEN
    RDROP
;

: ENV ( a u -- a1 u1) GETENV THROW ;

: SETENV ( aval u1 aname u2 -- ior )
    S>ZTEMP >R S>ZTEMP R> SetEnvironmentVariableW ERR ;

: PATH@  S" PATH" ENV ;
: PATH!  S" PATH" SETENV THROW ;
: PATH+ ( a u -- )
    PATH@ S" ;" STRING+ ( ." 1:" 2DUP TYPE CR) 2SWAP STRING+ ( ." 2:" 2DUP TYPE CR) PATH!
;

: GET-PATH S" PATH" SFIND IF EXECUTE ELSE GETENV IF 2DROP S" ." THEN THEN ;

REQUIRE \EOF ~nn/lib/tools.f
\EOF
: t1
    PATH@ 2DUP TYPE CR
    .S CR
    S" c:\hello" PATH+
    .S CR
    ." 3:"
    PATH@ ." 4:" .S CR TYPE CR
    PATH! 
    ." 4:"
    PATH@ TYPE CR
;
t1
: t2 S" PATH" ENV TYPE CR ;
