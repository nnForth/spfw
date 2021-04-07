\ $Id: getdata.f,v 1.2 2009/11/16 14:36:05 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2009-11-16 14:52

REQUIRE HTTP-GET ~nn/lib/net/http.f


: digitaltruth.com S" http://www.digitaltruth.com/devchart.php" ;
0 VALUE str-films
0 VALUE str-develops
VARIABLE film-list
VARIABLE develop-list
VARIABLE cur-list
VARIABLE film
VARIABLE developer
VARIABLE cur-pair
VARIABLE bytes

WARNING @ WARNING 0!
: HTTP-GET
    HTTP-GET DUP 0= IF OVER bytes +! THEN
;
WARNING !

: .bytes bytes @ . ." bytes" ;

: get-items ( a u list -- )
     cur-list !
     S" /<option value=%QUOTE%(.*?)%QUOTE%>(.*?)</" EVAL-SUBST
     RE-ALL
        $1 NIP 0<> 
        IF
            S" %$1%" EVAL-SUBST S>ZALLOC cur-list @ AppendNode
        THEN
     ;RE-ALL
;


: prepare-str-par ( a u -- az)
    S"  " S" +" STR-SUBST 2DUP S>ZALLOC >R DROP FREE DROP R>
;
: get-film-data ( afilm ufilm -- )
    prepare-str-par film !
    S" %digitaltruth.com%?Film=%film @AZ%&Developer=&mdc=Search" EVAL-SUBST
\    2DUP TYPE CR
    HTTP-GET 0=
\    S" devchart2.php" FILE
    IF
        S" /<tr><td class='left'>(.*?)<\/td><td class='left'>(.*?)<\/td><td class='center'>(.*?)<\/td><td class='center'>(.*?)<\/td><td class='center'>(.*?)<\/td><td class='center'>(.*?)<\/td><td class='center'>(.*?)</td><td class='center'>(.*?)<\/td><td class='center'>(.*?)<\/td><\/tr>/"
        RE-ALL
            S" %$1%|%$2%|%$3%|%$4%|%$5%|%$6%|%$7%|%$8%%CRLF%" EVAL-SUBST >ANSITEMP
            S" devchart.txt" FAPPEND
        ;RE-ALL
\        2DUP TYPE CR
\        >ANSITEMP
\       S" devchart2.php"  FWRITE
    THEN
    developer @ FREE DROP
    film @ FREE DROP
;

: get-data
    S" %digitaltruth.com%" EVAL-SUBST HTTP-GET 0= IF
\    S" devchart.php" FILE
    S" /<select name=%QUOTE%(.*?)%QUOTE%.*?>(.*?)<\/select>/s" EVAL-SUBST
     RE-ALL
        $1 S" Film" COMPARE 0=
        IF $2 S>ZALLOC TO str-films 
        ELSE $2 S>ZALLOC TO str-develops THEN
     ;RE-ALL
     str-films ASCIIZ>    film-list get-items
     str-develops ASCIIZ> develop-list get-items
     [NONAME NodeValue ASCIIZ> 2DUP TYPE SPACE .bytes CR
        get-film-data NONAME] film-list DoList
    THEN
;

get-data
BYE
