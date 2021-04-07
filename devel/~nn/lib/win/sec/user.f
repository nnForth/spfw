MODULE: HIDDEN
WINAPI: GetUserNameW ADVAPI32.DLL
WINAPI: GetUserNameExW SECUR32.DLL
\ BOOLEAN WINAPI GetUserNameEx(_In_     EXTENDED_NAME_FORMAT NameFormat,  _Out_    LPTSTR lpNameBuffer,
\  _Inout_  PULONG lpnSize);

EXPORT

: USERNAME  ( -- a u)
    256 DUP CHARS TEMP-ALLOC >R R@ 0!
    SP@ R@ GetUserNameW 2DROP R> ASCIIZ>
;

: USERNAME-EX { n \ buf -- a u }
    0 SP@ PAD n GetUserNameExW DROP
    DUP 0= IF DROP S" " EXIT THEN
    SP@ OVER CHARS TEMP-ALLOC DUP TO buf n GetUserNameExW ERR 
    DUP ERROR_NONE_MAPPED = IF 2DROP S" " EXIT ELSE THROW THEN
    buf SWAP 
;

;MODULE

\EOF

: test
   13 0 DO
    I . 
    I USERNAME-EX TYPE CR
   LOOP
;

test
