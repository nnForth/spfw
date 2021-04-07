[IFNDEF] GetCurrentThreadId WINAPI: GetCurrentThreadId KERNEL32.DLL [THEN]
[IFNDEF] GetCurrentProcessId WINAPI: GetCurrentProcessId KERNEL32.DLL [THEN]
REQUIRE F" ~nn/lib/string.f

: TMP-DIR 
	S" TEMP" GETENV 
	IF 2DROP S" TMP" GETENV 
	IF 2DROP S" ." THEN THEN ;

USER TEMP-FILE-NUM

: TEMP-FILE-NAME ( -- a u) 
    BEGIN
        TEMP-FILE-NUM DUP @ SWAP 1+!
	GetCurrentThreadId GetCurrentProcessId TMP-DIR F" {s}\{d}-{d}-{d}" 
        2DUP FILE-EXIST?
    WHILE    
	2DROP
    REPEAT
;
