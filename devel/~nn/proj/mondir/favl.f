REQUIRE avlTree ~nn/lib/avltree.f
REQUIRE ?FREE ~nn/lib/tools.f
REQUIRE ICOMPARE ~nn/lib/string.f

: RSTACK.
    RP@
    20 0 DO STACK-ADDR. CELL+ LOOP DROP 
;
CLASS: FileClass
    dvar dTimeC
    dvar dTimeW
    var vDir
    var vLen
    var vName
    M: Set 
\        RSTACK.
        vDir ! DUP vLen ! S>ZALLOC vName ! dTimeW 2! dTimeC 2! 
        ;

        
    CONSTR: init Set ;
    
    DESTR: free vName @ ?FREE ;
    M: FileName vName @ vLen @ ;
    M: CompareTime ( x -- ?)
        DUP -> dTimeC 2@ dTimeC 2@ D<>
        SWAP -> dTimeW 2@ dTimeW 2@ D<> OR
        ;
;CLASS

CLASS: fNode <SUPER avlNode
    var vFile
CONSTR: init vFile ! init ;
DESTR: free vFile @ ?DUP IF DELETE THEN ;

VM: toString vFile @ ->CLASS FileClass FileName ;
VM: Compare ( n1 -- n2 ) ->CLASS FileClass FileName toString ICOMPARE ;
;CLASS

CLASS: fAVL <SUPER avlTree
    CONSTR: init fNode init ;
    M: Insert ( dtC dtW a u ? -- ) FileClass NEW Insert ;
;CLASS

\EOF
REQUIRE FOR-FILES ~nn/lib/win/io/find.f
fAVL OBJECT: t2

~nn/lib/avlprint.f

: test2
    RECURSIVE
    S" ..\..\lib\*.f" FOR-FILES
        FOUND-CREATION-TIME FOUND-WRITE-TIME FOUND-RELPATH t2 Insert
    ;FOR-FILES
    t2 print1
;
test2
