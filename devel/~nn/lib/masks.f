\ REQUIRE WC-COMPARE ~nn/lib/wcmatch.f
REQUIRE REGEXP-MODULE ~nn/lib/regexp.f
REQUIRE AddNode ~nn/lib/list.f

\ VARIABLE MASK-LIST

: ADD-MASK ( a u list -- ) >R S>ZALLOC R> AddNode ;

: PARSE-MASKS { a u list -- }
    a u
    <TIB
        BEGIN \ BL SKIP
              [CHAR] , PARSE ?DUP
        WHILE
            list ADD-MASK
        REPEAT
        DROP
    TIB>
;

: FIND-MASK ( a u list -- ?)
    BEGIN @ ?DUP WHILE >R
      2DUP R@ NodeValue ASCIIZ> WC-COMPARE
      IF 2DROP RDROP TRUE EXIT THEN
      R>
    REPEAT
    2DROP
    FALSE
;

: FIT-MASK? { a u masks xmasks -- ? }
\    a u TYPE 
    TRUE  masks  ?DUP IF @ IF DROP a u masks  FIND-MASK THEN THEN 
    FALSE xmasks ?DUP IF @ IF DROP a u xmasks FIND-MASK THEN THEN
    0= AND 
\    DUP . CR
;

: FIND-NAME-OR-PATH-MASK { aname uname apath upath list -- ? }
    list
    BEGIN @ ?DUP WHILE 
      DUP NodeValue ASCIIZ>
      OVER C@ [CHAR] / =
      IF 
          apath upath 2SWAP RE-MATCH
      ELSE
          2DUP 
\          2DUP TYPE
          S" \" SEARCH NIP NIP  \ " 
\          DUP .
          IF apath upath ELSE aname uname THEN
          2SWAP 
          ( 2OVER TYPE ."  ?? " 2DUP TYPE ." =")
          WC-COMPARE 
\          DUP . CR
      THEN
      IF DROP TRUE EXIT THEN
    REPEAT
    FALSE
;

: FIT-NAME-OR-PATH-MASK? { aname uname apath upath masks xmasks -- ? }
\    aname uname TYPE SPACE masks . xmasks . 
    TRUE  masks  ?DUP 
        IF @ 
            IF DROP aname uname apath upath masks  FIND-NAME-OR-PATH-MASK THEN 
        THEN 
\    DUP SPACE .
    FALSE xmasks ?DUP 
        IF @ 
            IF DROP aname uname apath upath xmasks FIND-NAME-OR-PATH-MASK THEN 
        THEN
\    DUP SPACE . 
    0= AND 
\    DUP SPACE . CR
\    KEY DROP
;


\EOF

VARIABLE xmasks
VARIABLE masks
: test
    S" *.*" masks PARSE-MASKS
    S" *.tmp,*.wrk,*.ttt" xmasks PARSE-MASKS
    S" xxxxxx" masks xmasks FIT-MASK? . CR
    S" xxxxxx.txt" masks xmasks FIT-MASK? . CR
    S" xxxxxx.tmp" masks xmasks FIT-MASK? . CR
;
test
