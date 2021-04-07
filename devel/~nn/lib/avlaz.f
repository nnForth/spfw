REQUIRE avlTree ~nn/lib/avltree.f
REQUIRE ?FREE ~nn/lib/tools.f
REQUIRE ICOMPARE ~nn/lib/string.f

CLASS: azNode <SUPER avlNode
    var vLen
    var vString
CONSTR: init ASCIIZ> vLen ! vString ! init ;
DESTR: free vString @ ?FREE ;

VM: toString vString @ vLen @ ;
VM: Compare ( n1 -- n2 )  ASCIIZ> toString COMPARE ;
;CLASS

CLASS: azAVL <SUPER avlTree
    CONSTR: init azNode init ;
    M: Insert ( a u -- ) S>ZALLOC Insert ;
;CLASS

\EOF
REQUIRE FOR-FILES ~nn/lib/for-files3.f
azAVL OBJECT: t2

avlprint.f

: test2
    S" ..\*.f" FOR-FILES
        FOUND-RELPATH t2 Insert
    ;FOR-FILES
    t2 print1
;
test2
