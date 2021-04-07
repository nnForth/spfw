\ $Id: del-lf.f,v 1.1 2010/08/02 14:15:25 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2010-06-17 17:03

REQUIRE FWRITE ~nn/lib/win/io/file.f

VARIABLE p
VARIABLE buf
VARIABLE is-cr
VARIABLE file-name

: p! p @ C! p @ 1 CHARS + p ! ;
: del-lf ( a u -- a1 u1)
    DUP 1+ CHARS ALLOCATE THROW buf !
    buf @ p !
    CHARS OVER + SWAP
    DO \ DEPTH .
       I C@ \ DUP EMIT 
       DUP 13 = IF is-cr ON p!
       ELSE DUP 10 = IF is-cr @ IF is-cr OFF p! ELSE DROP THEN
       ELSE is-cr OFF p! THEN THEN
       1 CHARS
    +LOOP
    0 p!
    buf @ ASCIIZ>
;

: main
    file-name @AZ 2DUP TYPE CR FILE 
    del-lf
    file-name @AZ DELETE-FILE DROP 
    >ANSITEMP file-name @AZ FWRITE
;
: -f get-string 2DUP TYPE CR CR S>ZALLOC file-name ! 
;
' main TO <MAIN>
0 MAINX !

CR .( End of building.) CR

S" del-lf.exe" SAVE

BYE

