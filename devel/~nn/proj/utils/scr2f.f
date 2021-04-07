\ $Id: scr2f.f,v 1.1 2007/11/13 15:27:44 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2007-11-13 14:30

REQUIRE @AZ ~nn/lib/string.f
REQUIRE OPEN/CREATE-FILE ~nn/lib/win/io/file.f

VARIABLE filename-from
VARIABLE filename-to

: SET-CL
  GetCommandLineW ASCIIZ> S>TEMP SOURCE!
  get-string 2DROP
; 

: HELP ." Usage: scr2f.exe file_from file_to" CR BYE ;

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
: get-files ( ) \ интерпретировать командную строку
  SET-CL
  -get-string ?DUP 0= IF HELP THEN S>ZALLOC filename-from !
  -get-string ?DUP 0= IF S" stdout" THEN S>ZALLOC filename-to !
;

: main  { \ fh1 fh2 buf buf2 blnk-cnt len line-cnt scr-cnt -- }
    [NONAME
    1 INPUT-ENCODING !
    0 OUTPUT-ENCODING !
    get-files
    filename-from @AZ R/O OPEN-FILE-SHARED THROW TO fh1
    filename-to @AZ R/W OPEN/CREATE-FILE THROW TO fh2
    fh1 FILE-SIZE 2DROP TO len
    len CHARS CELL+ ALLOCATE THROW TO buf
    len CHARS CELL+ ALLOCATE THROW TO buf2
    buf len fh1 READ-FILE THROW
    fh1 CLOSE-FILE THROW
    buf len buf2 len 1 >UNICODE ( a u)
    0 TO line-cnt
    0 TO scr-cnt
    buf2 len
    BEGIN ?DUP WHILE
       line-cnt 0= 
       IF scr-cnt S>D <# #S S" \ SCR # " HOLDS #> fh2 WRITE-LINE DROP 
            AT scr-cnt 1+!
       THEN
       OVER 64 -TRAILING
\       2DUP TYPE CR
       ?DUP IF 
            0 TO blnk-cnt 
            fh2 WRITE-LINE DROP
       ELSE
            DROP
            blnk-cnt 0=
            IF S" " fh2 WRITE-LINE DROP THEN 
            AT blnk-cnt 1+! 
       THEN
       64 /STRING
       AT line-cnt 1+!
       line-cnt 16 = IF 0 TO line-cnt THEN
    REPEAT
    NONAME] CATCH DUP ." Result=" . CR 
    fh2 ?DUP IF CLOSE-FILE DROP THEN
    HALT
;


: 1BYE 1 HALT ;
' main TO <MAIN>
0 MAINX !

' 1BYE ' QUIT JMP
' NOOP ' OPTIONS JMP
FALSE TO SPF-INIT?
S" scr2f.exe" SAVE
BYE
