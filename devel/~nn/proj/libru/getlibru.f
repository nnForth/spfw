REQUIRE EVAL-SUBST ~nn/lib/subst.f
REQUIRE OPEN/CREATE-FILE ~nn/lib/win/io/file.f
S" ~nn/lib/log.f" INCLUDED
S" ~nn/lib/net/http.f" INCLUDED

: PROG-NAME S" getlibru" ;
200000 CONSTANT buf-size
VARIABLE <URL>
: URL <URL> @ ASCIIZ> ;
VARIABLE IOR
VARIABLE INDEX_TXT
VARIABLE <BOOKNAME>
: BOOKNAME <BOOKNAME> @ ASCIIZ> ;
: getlibru.html S" tmp/getlibru.html" ;
: links.txt S" tmp/links.txt" ;

VARIABLE <DIRNAME>
: DIRNAME <DIRNAME> @AZ ;
VARIABLE BOOKNAME-LIST
: BOOKFILE S" %BOOKNAME%.txt" EVAL-SUBST ;

: -url get-string S>ZALLOC <URL> ! ;
: main { \ buf -- }
    <URL> @ 0= IF ." Usage: getlibru.exe -url http://www.lib.ru/DIR" CR 1 HALT THEN
    URL HTTP-GET ?DUP 
    IF IOR !
        S" %YYYY%-%MM%-%DD% %hh%:%mm% %URL% error %IOR @%" EVAL-SUBST TYPE
        2 HALT
    THEN

    TYPE CR BYE
    S>ZALLOC INDEX_TXT !
    INDEX_TXT @ ASCIIZ> S" /\.txt_Contents.*HREF=(\S+?).txt/" 
    BOOKNAME-LIST 0!
    RE-ALL
        $1 S>ZALLOC BOOKNAME-LIST AppendNode
    ;RE-ALL
    [NONAME     \ ]
        NodeValue <BOOKNAME> !
        BOOKFILE TYPE CR
        BOOKFILE EXIST? 0=
        IF
           S" %YYYY%-%MM%-%DD% %hh%:%mm% %URL%%BOOKNAME%.txt_Ascii.txt" EVAL-SUBST TYPE CR
          S" %URL%%BOOKNAME%.txt_Ascii.txt" EVAL-SUBST HTTP-GET ?DUP
          IF IOR !
              S" %YYYY%-%MM%-%DD% %hh%:%mm% %URL%%BOOKNAME%.txt_Ascii.txt error %IOR @%" EVAL-SUBST TYPE
          THEN
          >ANSITEMP BOOKFILE FWRITE
        THEN
     NONAME] BOOKNAME-LIST DoList
     ." press any key..."
    KEY DROP
;

' main TO <MAIN>
MAINX 0!
' NOOP ' SPF-INI JMP

DEBUG? [IF] BUILD! [ELSE] BUILD++ [THEN]

S" %PROG-NAME%.exe" EVAL-SUBST SAVE

BYE
