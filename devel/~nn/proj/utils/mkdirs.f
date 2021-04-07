REQUIRE @AZ ~nn/lib/string.f
REQUIRE OPEN/CREATE-FILE ~nn/lib/win/io/file.f
REQUIRE RANDOM ~nn/lib/ran4.f

VARIABLE from-filename
VARIABLE dir
VARIABLE TotComFormat

: SET-CL
  GetCommandLineW ASCIIZ> S>TEMP SOURCE!
  get-string 2DROP
; 

: HELP ." Usage: mkdirs.exe file_with_pathes dir" CR BYE ;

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
  -get-string ?DUP 0= IF HELP THEN S>ZALLOC from-filename !
  -get-string ?DUP 0= IF S" ." THEN S>ZALLOC dir !
;

0
1 CELLS -- fldPOS
1 CELLS -- fldLEN
CONSTANT /TOT-FLD
CREATE TOT-FLDS /TOT-FLD 10 * ALLOT
VARIABLE TotFldCnt
: TOT-FLD ( n -- a) /TOT-FLD * TOT-FLDS + ;
: -tc TotComFormat ON ;
VARIABLE RandomDirecotories
VARIABLE MaxDirLevel 3 MaxDirLevel !
VARIABLE MaxNameLen MAX_PATH MaxNameLen !
VARIABLE NumFiles 
CREATE DefChars S" ABCDEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKLMNOPQRSTUVWXYZ" S",
VARIABLE FileNameChars DefChars FileNameChars !
: -ran RandomDirecotories ON ;
: -dl get-number 1 MAX MaxDirLevel ! ;
: -nl get-number 1 MAX MaxNameLen ! ;

: TOTCOM-PARSE-FORMAT ( a u )
    { \ pos beg-pos len fld blcnt -- }
    0 TO pos 1 TO blcnt 
    BEGIN ?DUP WHILE
        OVER C@ BL =
        IF 
           blcnt 0=
           IF
               TotFldCnt @ TOT-FLD TO fld
               beg-pos DUP . fld fldPOS !
               len DUP . CR fld fldLEN !
               0 TO len
               TotFldCnt 1+!
            THEN
            AT blcnt 1+!
        ELSE
            blcnt 0<> 
            IF 
                pos TO beg-pos 
                0 TO len
            THEN
            0 TO blcnt
            AT len 1+!
        THEN
        AT pos 1+!
        1 /STRING
    REPEAT
;
: TOT-GET-FLD { buf n \ fld -- a u }
    n TOT-FLD TO fld
    buf fld fldPOS @ CHARS +
    fld fldLEN @ -LEADING -TRAILING
    
;
2VARIABLE FileSize
2VARIABLE TotalSize

1024 CONSTANT RAN-BUF-SIZE 
CREATE RAN-BUF RAN-BUF-SIZE 1 CELLS + ALLOT

: FILL-RAN-BUF
   GetTickCount RANDOM DUP 0x7FFFFFFF RANDOM DUP START-SEQUENCE
   RAN-BUF RAN-BUF-SIZE OVER + SWAP
   DO
    0x7FFFFFFF RANDOM I !
    [ 1 CELLS ] LITERAL
   +LOOP
;
: WRITE-RANDOM-DATA ( size fh -- )
    >R
    BEGIN
        ?DUP
    WHILE
        FILL-RAN-BUF
        RAN-BUF OVER RAN-BUF-SIZE MIN R@ WRITE-FILE DROP
        DUP RAN-BUF-SIZE MIN -
    REPEAT
    RDROP
;

: main { \ f l1 buf buf2 buf3 fh -- }
    0 INPUT-ENCODING !
    1 OUTPUT-ENCODING !
    10240 CHARS ALLOCATE THROW TO buf
    10240 CHARS ALLOCATE THROW TO buf2    
    10240 CHARS ALLOCATE THROW TO buf3 
    get-files
    from-filename @AZ R/O OPEN-FILE-SHARED THROW TO f
    dir @AZ buf ZPLACE S" \" buf +ZPLACE buf ASCIIZ> NIP TO l1  \ "
    TotComFormat @ 
    IF
       buf2 1024 f READ-LINE  THROW 2DROP \ skip
       buf2 1024 f READ-LINE  THROW DROP \ format
       buf2 SWAP TOTCOM-PARSE-FORMAT 
    THEN
    [NONAME
    0 0 TotalSize 2!
    BEGIN buf2 1024 f READ-LINE THROW WHILE
       1. FileSize 2!
       TotComFormat @ 
       IF
        DROP
        buf2 0 TOT-GET-FLD buf3 ZPLACE
        buf2 1 TOT-GET-FLD 
        ?DUP IF buf3 ASCIIZ> EOS DUP S" ." ROT ZPLACE
                CHAR+ ZPLACE ELSE DROP THEN
        buf3 ASCIIZ>
        buf2 2 TOT-GET-FLD S" ," S"" STR-SUBST S>DOUBLE FileSize 2! \ "
       ELSE
           buf2 SWAP
       THEN
       OVER CHAR+ C@ [CHAR] : = IF 3 /STRING THEN
       buf l1 EOS ZPLACE
       buf ASCIIZ> 
       2DUP TYPE SPACE FileSize 2@ 2DUP D. TotalSize 2@ D+ 2DUP TotalSize 2! D. CR
       2DUP S" ." SEARCH NIP NIP 
       IF
           2DUP R/W OPEN/CREATE-FILE DUP IF ." ERROR # " DUP . 2OVER TYPE CR THEN THROW
           TO fh
           FileSize 2@ DROP fh WRITE-RANDOM-DATA 
\           S" 1" fh WRITE-FILE DROP
           fh CLOSE-FILE DROP
       THEN
       2DROP
    REPEAT
    DROP
    NONAME] CATCH ?DUP IF ." Error # " . CR THEN
    TotalSize 2@ D. CR
    BYE
;

: 1BYE 1 HALT ;
' main TO <MAIN>
0 MAINX !

BASE @ HEX
: JMP  >R  0E9 R@ C! R@ 1+ CELL+ - R> 1+ ! ;
BASE !
' 1BYE ' QUIT JMP
' NOOP ' OPTIONS JMP
FALSE TO SPF-INIT?
S" mkdirs.exe" SAVE
BYE

