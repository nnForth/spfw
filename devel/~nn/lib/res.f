\ String resources
\ Класс для работы со строковыми ресурсами
\ Методы:
\ Load - загружает файл ресурсов
\ LoadDef - загружает файл ресурсов "по умолчанию" в тело программы
\ Get - получить строку по номеру

REQUIRE CLASS: ~nn/lib/class.f
REQUIRE S>ZALLOC ~nn/lib/string.f
REQUIRE AddNode ~nn/lib/list.f
REQUIRE S>NUM ~nn/lib/number.f
REQUIRE EVAL-SUBST ~nn/lib/subst.f
REQUIRE FOR-FILES ~nn/lib/win/io/find.f

CLASS: StrRes
    var def-list    \ list of strings
    var list
    var filename
    var def-filename
    var vBuf
    10240 CONSTANT max-size
VECT RES-ZALLOC
VECT RES-NEW

: RES-ALLOC ( a u -- az) GLOBAL S>ZALLOC LOCAL ;
: RES-FREE GLOBAL ?FREE2 LOCAL ;
{{ HIDDEN
: RES-TO-HERE ['] S>ALLOTZ  TO RES-ZALLOC ['] NEWHERE TO RES-NEW ListInDict ON ;
: RES-TO-MEM  ['] RES-ALLOC TO RES-ZALLOC ['] NEW     TO RES-NEW ListInDict OFF ;

RES-TO-MEM

    CLASS: StrItem
        var number
        var string
        CONSTR: init ( a u n --)
            number !
            RES-ZALLOC string ! ;
        DESTR: free string @ RES-FREE  ;
    ;CLASS

    CONSTR: init ( -- )
        filename 0!
        list 0!
    ;

    : del_item ( node -- )  NodeValue DELETE   ;

    M: Unload
        ['] del_item list DoList
        list @ InDict? 0=
        IF GLOBAL list FreeList LOCAL THEN
        list 0!
    ;
	}}

    M: SetFilename    RES-ZALLOC filename ! ;
    M: SetDefFilename S>ALLOTZ def-filename ! ;

    DESTR: free
        filename @ RES-FREE 
        Unload
        filename 0!
        list 0!
    ;

    M: Add ( a u -- )
        0 0 2SWAP >NUMBER 2SWAP D>S >R
        BEGIN
          DUP IF OVER C@ BL = ELSE FALSE THEN
        WHILE
          1 /STRING
        REPEAT
        R>
\        [ DEBUG? ] [IF] DUP . ." = " >R 2DUP TYPE CR R> [THEN]
        StrItem RES-NEW list GLOBAL AddNode LOCAL
    ;

    : num? ( a u -- ?) S>NUM 0<> ;
    M: ?Add ( a -- ) DUP C@ IF ASCIIZ> Add ELSE DROP THEN ;
    M: Load1File ( a u -- )
        { \ f buf line -- }
        R/O OPEN-FILE-SHARED 0=
        IF TO f
          max-size ALLOCATE THROW TO buf
          max-size ALLOCATE THROW TO line
          buf 0!
          BEGIN line max-size CELL- f READ-LINE THROW WHILE
              line SWAP -TRAILING
              ?DUP
              IF
                 OVER C@ [CHAR] \ <>
                 IF
                   2DUP num?
                   IF buf ?Add  buf 0!
                   ELSE
                     buf C@ IF CRLF buf +ZPLACE THEN
                   THEN
                   buf +ZPLACE
                 ELSE 2DROP THEN
              ELSE
                 DROP
              THEN
          REPEAT DROP
          buf ?Add
          f CLOSE-FILE DROP
          buf FREE DROP
          line FREE DROP
        ELSE
          DROP
        THEN
    ;
    M: Load ( a u -- )
\         2DUP TYPE CR
        free
        SetFilename
        filename @AZ    Load1File
    ;

    M: LoadDef ( a u -- )
        SetDefFilename
        list @ >R list 0!
        RES-TO-HERE
        def-filename @AZ Load1File
        RES-TO-MEM
        list @ def-list !
        R> list !
    ;
    : GetByList ( n list -- a u)
        SWAP >R
        BEGIN @ ?DUP WHILE
          DUP NodeValue ( cur_item)
          ( cur_item) DUP ->CLASS StrItem number @ R@ =
          IF RDROP NIP
             ( cur_item) ->CLASS StrItem string @ ASCIIZ>
             EXIT
          ELSE
            DROP
          THEN
        REPEAT
        RDROP S""
    ;
    M: Get ( n -- a u )
        DUP list     GetByList ?DUP IF ROT DROP EXIT THEN DROP
        DUP def-list GetByList ?DUP IF ROT DROP EXIT THEN DROP
        \ S" not found"
        S" resource string not found %0 esPICK%" EVAL-SUBST
    ;
;CLASS

StrRes OBJECT: string-res

: RES! ( a u -- ) string-res Load ;
: DEF-RES! ( a u -- ) string-res LoadDef ;
: RES ( # -- a u )
\    res filename @ 0= IF DefRES RES! THEN
    string-res Get
;
: RES-EVAL ( # -- a u) RES EVAL-SUBST ;

0 VALUE RES-INIT

: set-lang ( a u --)
    S" %ModuleDirName%res\%1 esPICKS%.txt" EVAL-SUBST
    RES!
    TRUE TO RES-INIT
;

VARIABLE lang-list
: make-lang-list { list -- }
    lang-list !
    S" res\*.txt" +ModuleDirName 
    FOR-FILES
        FOUND-FILENAME 2DUP LOWER OVER 1 UPPER
        4 - S>ZALLOC lang-list @ AddNode
    ;FOR-FILES
;

