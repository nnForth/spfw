\ $Id: files.f,v 1.4 2013/10/07 16:53:29 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-03-07 21:41

REQUIRE ITERATOR-CLASS ~nn/lib/list2.f
REQUIRE FIND-FILE-MODULE ~nn/lib/win/io/find.f

REQUIRE [T ~nn/lib/tracer.f

MODULE: FIND-FILE-MODULE 

CLASS: FILE-ITERATOR <SUPER ITERATOR-CLASS
    var vFF-BUF-SAVE
    var vStack

    CONSTR: init ( a u -- iterator )
        FF-BUF vFF-BUF-SAVE !
        /FF-BUF ALLOCATE THROW TO FF-BUF
        FF-FLAGS @ FF-BUF ffFlags ! FF-FLAGS 0!
        0 FF-BUF ffLevel !
        1024 vStack STACK-INIT
        FF-FRACT
    ;
    
    DESTR: free 
        BEGIN vStack STACK-DEPTH WHILE 
            vStack POP DROP
            vStack POP FF-DATA ! 
            FF-END
        REPEAT
        FF-BUF FREE THROW
        vStack STACK-FREE
        vFF-BUF-SAVE @ TO FF-BUF
    ;
    
    VM: Next ( -- az-full-path/0 )
        BEGIN
            FF-DATA @ 0=
            IF *.* FF-BEG 
            ELSE
                IS-DIR? FLAG-RECURSIVE FF? AND 
                IF
                    FF-DATA @ vStack PUSH
                    FF-BUF ffCurLen @ vStack PUSH
                    FOUND-FULLPATH FF-BUF ffCurLen ! DROP
                    *.* FF-BEG
                ELSE
                    FF-NEXT
                THEN
            THEN

            ?DUP 0= 
            IF
                BEGIN 
                    FF-END
                    vStack STACK-DEPTH
                    IF
                        vStack POP FF-BUF ffCurLen !
                        vStack POP FF-DATA !
                        FF-NEXT DUP IF TRUE THEN
                    ELSE
                        FALSE TRUE
                    THEN
                UNTIL
                ( ? )
            THEN
            ( ? )
            \ если есть следующий файл, но это каталог и FILESONLY, то нужно повторить
            DUP ( ? ? )
            IF ( ? )
                IS-DIR?
                IF ( ? )
                    FLAG-FILESONLY FF?
                    IF DROP FALSE 
                    ELSE TRUE THEN
                ELSE ( ? )
                    FOUND-FILENAME ffFitMask?
                    IF TRUE ELSE DROP FALSE THEN
                THEN
            ELSE TRUE THEN
        UNTIL
        IF FF-BUF ffPath ELSE 0 THEN
    ;

;CLASS

EXPORT

: FILES ( a u -- iterator )  FILE-ITERATOR NEW ;

;MODULE

\EOF

: test { \ cnt -- }
    0 TO cnt
    ( FILESONLY) RECURSIVE S" c:\home\src\spfw\devel\~nn\lib\*" FILES 
    FOR-EACH
        IS-DIR? IF ." D " ELSE ." F " THEN ASCIIZ> TYPE CR
\		FOUND-FILENAME TYPE CR
        AT cnt 1+!
\        cnt 10 > IF DELETE EXIT THEN
    REPEAT
;

test

: test2 ( a u -- )
    FILES 
    FOR-EACH
        ASCIIZ>
        IS-DIR? IF ." ." F" {s}\*.txt" RECURSE ELSE TYPE CR THEN
    REPEAT
;
\ S" c:\home\src\*.txt" test2

