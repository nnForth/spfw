\ $Id: templ.f,v 1.5 2013/02/19 10:29:06 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2011-04-11 19:51

REQUIRE EXIST? ~nn/lib/win/io/find.f
REQUIRE EVAL-SUBST ~nn/lib/subst.f
REQUIRE YYYY ~nn/lib/win/sys/time.f
REQUIRE COPY-FILE ~nn/lib/win/io/file.f
REQUIRE WC-COMPARE ~nn/lib/string.f
REQUIRE PARSE-MASKS ~nn/lib/masks.f

VARIABLE inpPATH
VARIABLE outPATH
VARIABLE ver-path
VARIABLE build-path

: -v get-string S>ZALLOC ver-path ! ;
: -b get-string S>ZALLOC build-path ! ;
: -i get-string S>ZALLOC inpPATH ! ;
: -o get-string S>ZALLOC outPATH ! ;

: TWRITE ( a u a-name u-name -- ) 2SWAP OUTPUT-ENCODING @ UNICODE>TEMP 2SWAP FWRITE ;
: VERSION
    ver-path @ 0= 
    IF S" 1.0"
    ELSE 
        ver-path @AZ EXIST? 0=
        IF S" 1.0" ver-path @AZ TWRITE THEN
        ver-path @AZ FILE 
        SREAD-LINE IF 2SWAP 2DROP ELSE 2DROP 2DROP S" 100" THEN
    THEN
;

: VER-MAJOR VERSION 2DUP S" ." SEARCH IF NIP - ELSE 2DROP DROP 1 THEN ;
: VER-MINOR VERSION S" ." SEARCH IF 1 /STRING ELSE DROP 1 CHARS + 2  THEN ; 
: VER-TYPE VERSION S" b" SEARCH IF 2DROP S" beta" ELSE 2DROP S" RC" THEN ;
: VER-TYPE# VERSION S" b" SEARCH IF 1 /STRING ELSE
        S" r" SEARCH IF 1 /STRING ELSE 2DROP S" " THEN THEN ;
: VER-TYPE#|0 VER-TYPE# ?DUP 0= IF DROP S" 0" THEN ;
VARIABLE _build
: BUILD++
    build-path @AZ FILE 
    S>NUM 1+ N>S build-path @AZ TWRITE
    BYE
;

: BUILD
    _build @ ?DUP 
    IF 
        ASCIIZ> 
    ELSE
        build-path @ 0= 
        IF S" 1"
        ELSE 
            build-path @AZ EXIST? 0=
            IF S" 1" build-path @AZ TWRITE THEN
            build-path @AZ FILE 
            SREAD-LINE IF 2SWAP 2DROP ELSE 2DROP 2DROP S" 1" THEN
        THEN
        2DUP S>ZALLOC _build !
    THEN
;

65001 INPUT-ENCODING !
65001 OUTPUT-ENCODING !

: .HELP
    ." Usage: templ.exe -v ver.txt -b build.txt -i input-template.txt -o out.txt" CR
;
: main 
    inpPATH @ 0= IF ." input path?" CR .HELP EXIT THEN
    outPATH @ 0= IF ." output path?" CR .HELP EXIT THEN
    outPATH @AZ DELETE-FILE DROP
    inpPATH @AZ FILE EVAL-SUBST outPATH @AZ TWRITE
;

\ EOF

' main TO <MAIN>
0 MAINX !
\ FALSE TO SPF-INIT?

S" templ.exe" SAVE BYE
