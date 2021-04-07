\ LIST Processing
REQUIRE AddNode ~nn/lib/list.f
REQUIRE ICOMPARE ~nn/lib/string.f

: cons ( n1 n2 -- a)
    2 CELLS ALLOCATE THROW >R
    R@ CELL+ !
    R@ ! R> ;

: AddPair ( n1 n2 list -- ) >R cons R> AddNode ;
: AppendPair ( n1 n2 list -- ) >R cons R> AppendNode ;

: (assoc) ( prop list xt -- pair)
    >R
    BEGIN @ ?DUP WHILE
       2DUP NodeValue @ R@ EXECUTE 
       IF NIP NodeValue RDROP EXIT THEN
    REPEAT
    R> 2DROP 0
;
: assoc ['] = (assoc) ;

: (SetProp) ( value prop list xt -- )
    >R 2DUP R> (assoc) ?DUP
    IF NIP NIP CELL+ !
    ELSE
        >R SWAP R> AppendPair
    THEN
;

: (GetProp) ( prop list xt -- value ) 
    (assoc) ?DUP
    IF CELL+ @ ELSE 0 THEN
;

: SetProp ['] = (SetProp) ;
: GetProp ['] = (GetProp) ;

: FreePairList ( list -- )
    >R
    [NONAME 
        NodeValue FREE DROP
    NONAME] R@ DoList
    R> FreeList
;

: PropZCond  ASCIIZ> ROT ASCIIZ> COMPARE 0= ;
: SetPropZ ( azvalue azprop list -- ) ['] PropZCond (SetProp) ;
: GetPropZ ( azprop azlist -- value ) ['] PropZCond (GetProp) ;

: SetPropS ( a1 u1 a2 u2 l -- ) 
    >R  S>ZALLOC >R S>ZALLOC R>  R> SetPropZ ;
: GetPropS ( a1 u1 l -- a2 u2) 
    >R S>ZALLOC DUP R> GetPropZ ?DUP IF ASCIIZ> ELSE S" " THEN ROT FREE DROP ;

REQUIRE \EOF ~nn/lib/eof.f
\EOF
VARIABLE l
REQUIRE [NONAME ~nn/lib/tools.f

: PROPERTY: CREATE LATEST , DOES> @ ;
PROPERTY: p1
PROPERTY: p2
PROPERTY: p3
PROPERTY: p4
PROPERTY: p5
PROPERTY: p6

: .l
    [NONAME
        NodeValue DUP @ COUNT TYPE ." ="
        CELL+ @ . CR
    NONAME] l DoList
;
: test
    70 p1 l SetProp
    176 p2 l SetProp
    .l
    p1 l GetProp . CR CR
    65 p1 l SetProp
    p1 l GetProp . CR CR
   .l
    p3 l GetProp . CR CR
;

test

