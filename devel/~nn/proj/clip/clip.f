\ $Id: clip.f,v 1.1 2008/12/24 20:14:57 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2008-12-24 19:18

~nn/lib/win/clipboard.f
VARIABLE text-to-paste
: -set get-string CLIPBOARD! 0 HALT ;
: -get CLIPBOARD@ TYPE 0 HALT ;

: SET-CL
  GetCommandLineW ASCIIZ> S>TEMP SOURCE!
  get-string 2DROP
; 

: HELP ." Usage: clip.exe [options] [text-to-insert]" CR BYE ;

: -help HELP ;
: /? HELP ;
: -? HELP ;
: -h HELP ;
: /h HELP ;
: --help HELP ;

: -get-string ( -- a u)
    BEGIN
        get-string DUP
    WHILE
        OVER C@ [CHAR] - =
        IF
            SFIND IF EXECUTE ELSE TYPE ."  invalid option" CR  HELP THEN
        ELSE EXIT THEN
    REPEAT
;
VARIABLE buf
VARIABLE buf1
VARIABLE buf2
: (get-std)
\    CONSOLE-HANDLES 
\    0 TO SOURCE-ID
\    0 TO SOURCE-ID-XT    
    H-STDIN . CR
    PAD 512 H-STDIN READ-FILE THROW
    PAD SWAP DUMP CR
    BEGIN REFILL-STDIN WHILE
        buf1 0! buf2 0!
        1 PARSE DUP 1 = IF OVER C@ [CHAR] . = IF 2DROP EXIT THEN THEN 
        buf @ ?DUP IF DUP buf1 ! ASCIIZ> CRLF S+ OVER buf2 ! ELSE S" " THEN
        2SWAP S+ DROP buf !
        buf1 @ ?DUP IF FREE THEN
        buf2 @ ?DUP IF FREE THEN
    REPEAT
;
: get-std
    buf 0!
    ['] (get-std) CATCH DROP
    buf @ ?DUP IF ASCIIZ> ELSE S" " THEN
;
: main
    SET-CL
    -get-string ?DUP 0= IF DROP get-std THEN CLIPBOARD! 
;

: 1BYE 1 HALT ;
' main TO <MAIN>
0 MAINX !

' 1BYE ' QUIT JMP
' NOOP ' OPTIONS JMP
FALSE TO SPF-INIT?
S" clip.exe" SAVE
BYE


