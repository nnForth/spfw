\ REQUIRE { lib/ext/locals.f

REQUIRE S>TEMP ~nn/lib/string.f

\ : IS-/OR\? ( c -- ?) DUP [CHAR] \ = SWAP [CHAR] / = OR ;

: -X:\  ( a u -- a1 u1)  OVER CHAR+ C@ [CHAR] : = 
    IF DUP 3 MIN /STRING ELSE 
        OVER C@ [CHAR] \ = IF DUP 1 MIN /STRING THEN
    THEN ;

: PATH-NORMALIZE ( a u -- a u )
    
;

: PATH-SPLIT { a u \ asep -- path u1 name u2 }
\ разбить полное имя файла на путь и имя файла
\ разбиение просходит на месте исходной строки, т.е. новых строк не создаётся
    a u EOS u IF CHAR- THEN
    BEGIN  DUP a <> OVER C@ PATH-SEPARATOR? 0= AND  WHILE CHAR- REPEAT
    TO asep
    asep a = a C@ PATH-SEPARATOR? 0= AND
    IF S" "  a u     \ "
    ELSE
        a asep a - CHAR/ u OVER - 1- asep CHAR+ SWAP
        2SWAP DUP 0= IF 1+ THEN 2SWAP
    THEN
    2>R
    ?DUP 0= IF DROP S" ." THEN
    2R>
;

: LAST-N-DIRS { a u n \ cnt pos -- a1 u1 }
    n 0<> u 0<> AND
    IF
       0 TO cnt
       a a u EOS CHAR- DUP C@ PATH-SEPARATOR? IF CHAR- THEN
       2DUP > IF NIP 0 EXIT THEN
       2DUP = IF 2DROP a u EXIT THEN
       DO
         I C@ PATH-SEPARATOR?
         IF AT cnt 1+!
            I CHAR+ TO pos
            cnt n = IF LEAVE THEN
         THEN
       -1 CHARS +LOOP
       cnt n <>
       IF a u
       ELSE
           pos u pos a - CHAR/ -
       THEN
    ELSE a u EOS 0 THEN
;

: LAST-N-DIRS- { a u n \ cnt pos -- a1 u1 }
\ убрать из пути последние n каталогов
    n 0<> u 0<> AND
    IF
        0 TO cnt -1 TO pos
        a a u EOS CHAR- DUP C@ PATH-SEPARATOR? IF CHAR- THEN
        2DUP < 0= IF 2DROP a u EXIT THEN
        DO
            I C@ PATH-SEPARATOR?
            IF AT cnt 1+!
                I TO pos
                cnt n = IF LEAVE THEN
            THEN
        -1 CHARS +LOOP
        pos -1 <> IF a pos a - CHAR/ 1+ ELSE a 0 THEN
    ELSE
        a u
    THEN
;

: PATH-DIRNAME  ( a u -- a-path u)  PATH-SPLIT 2DROP S>TEMP ;
: PATH-FILENAME ( a u -- a-path u)  PATH-SPLIT 2SWAP 2DROP S>TEMP ;

\ : PATH-DIRNAME ( addr u addr1 -- addr1 u2)
\   OVER 0= IF NIP NIP 0 OVER C! 0 EXIT THEN
\   SWAP >R SWAP OVER R@ CMOVE R>
\   OVER >R CHARS +
\   BEGIN
\     CHAR- DUP C@ PATH-SEPARATOR? OVER R@ = OR
\     IF  DUP R@ <>
\         IF DUP CHAR- C@ [CHAR] : = 
\         ELSE DUP C@ PATH-SEPARATOR? THEN
\         IF \ либо первый символ '\', либо X:\
\             CHAR+
\         THEN
\         0 SWAP C! 
\         TRUE 
\     ELSE FALSE THEN
\   UNTIL
\   R> ASCIIZ>
\ ;

\ : ONLYNAME ( addr-az u -- addr1 u2)
\     OVER SWAP EOS DUP >R
\     BEGIN 2DUP < WHILE
\       CHAR- DUP C@ PATH-SEPARATOR?
\       IF NIP CHAR+ DUP THEN
\     REPEAT
\     NIP R> OVER - CHAR/
\ ;

: ONLYNAME PATH-FILENAME ;
\ : ONLYDIR ( a u -- a1 u1) DUP 1+ CHARS TEMP-ALLOC PATH-DIRNAME ;
: ONLYDIR PATH-DIRNAME ;



: FILENAME-SPLIT { a u \ dotpos -- a-name u1 a-ext u2 } 
    u 0= IF a u a u EXIT THEN
    -1 TO dotpos
    a a u CHARS + 1 CHARS -
    ?DO
        I C@ [CHAR] . = 
            IF I TO dotpos LEAVE THEN
        I C@ PATH-SEPARATOR?
            IF LEAVE THEN
    -1 CHARS +LOOP
    dotpos -1 = 
    IF a u S" "
    ELSE
       a dotpos a - 1 CHARS /
       dotpos CHAR+ OVER u SWAP - 1- 
    THEN
;

: NS-PATH-JOIN ( ... n -- a u) NS-REVERSE S" \" ( ") NS-JOIN ;

: PATH-JOIN ( a u a u -- a u)
    2 NS-PATH-JOIN 
\     2OVER NIP OVER + 2+ CHARS TEMP-ALLOC >R
\     2SWAP 2DUP R@ ZPLACE
\     ?DUP IF 1- CHARS + C@ PATH-SEPARATOR?
\             0= IF S" \" ( ") R@ +ZPLACE THEN 
\         ELSE DROP THEN
\     R@ +ZPLACE
\     R> ASCIIZ>
;

: +CURFILE-DIR ( a u -- )
    CURFILE @ ?DUP IF  ASCIIZ> ONLYDIR 2SWAP PATH-JOIN THEN ;

: FIND-FULLNAME2 ( a u -- a u)
    ['] FIND-FULLNAME1 CATCH
    IF 2DUP +CURFILE-DIR \ 2DUP TYPE CR
       2DUP FILE-EXIST? IF 2SWAP 2DROP \ 2DUP TYPE CR 
                            EXIT THEN 2DROP
       2 THROW
    THEN
;
' FIND-FULLNAME2 TO FIND-FULLNAME


REQUIRE \EOF ~nn/lib/tools.f
\EOF

: tp1 S" c:\xxx\yyy\zzz\aaa\bbb\ccc\ddd\" ;     \ "

: t ( a u n ) DUP . LAST-N-DIRS 2DUP SWAP . . ." <" TYPE ." >" CR ;
: t2 ( a u ) ." PATH-SPLIT: " 2DUP TYPE ." : " PATH-SPLIT ." <" TYPE ." ><" TYPE ." >" CR ;
: t3 ( a u ) ." ONLYNAME: " 2DUP TYPE ." :" ONLYNAME ." <" TYPE ." >" CR ;
: t4 ( a u ) ." ONLYDIR: " 2DUP TYPE ." :" ONLYDIR   ." <" TYPE ." >" CR ; 
: t5 ( a u a u ) ." +FILENAME: <" 2OVER TYPE ." >+<" 2DUP TYPE ." > = " PATH-COMBINE ." <" TYPE ." >" CR ;
: test
    tp1 0 t
    tp1 1 t
    tp1 2 t
    tp1 3 t
    tp1 4 t
    tp1 5 t
    tp1 6 t
    tp1 7 t
    tp1 8 t
    tp1 9 t
    S" \" 9 t
    S" x\" 9 t  \ "
    S" ." 2 t  
    S" path\filename" t2
    S" \filename" t2
    S" filename" t2
    S" path/" t2
    S" " t2

    S" path\filename" t3
    S" \filename" t3
    S" filename" t3
    S" path/" t3
    S" " t3
    
    S" path\filename" t4
    S" dir1\dir2\path/filename" t4
    S" path\dir2\dir3/dir4/filename" t4
    S" path\filename" t4
    S" \filename" t4
    S" filename" t4
    S" path/" t4
    S" " t4
    S" C:\path\" t4
    S" C:\path" t4
    S" C:\" t4

    S" " S" " t5
    S" ." S" " t5
    S" ." S" name" t5
    S" path" S" name" t5
    S" path\path\" S" name" t5 \ "

;
test
