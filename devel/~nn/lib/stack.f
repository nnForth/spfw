REQUIRE CLASS: ~nn/lib/class.f

CLASS: Stack
        var pos
        var size
        var data \ Начальный адрес стека

M: Clear pos 0! ;

CONSTR: init
    1024 size !
    size @ ALLOCATE THROW data !
    Clear
;

        
M: Reinit  ( u -- )
    DUP size !
    data @ SWAP RESIZE THROW data !
;
M: Full? ( -- ?) pos @ size @ < 0= ;
M: Empty? ( --?) pos @ 0 > 0= ;
M: ?Full  Full?  IF -3 THROW THEN ;
M: ?Empty Empty? IF -4 THROW THEN ;
M: Push ( u -- )
    ?Full
   data @ pos @ + !
   CELL pos +!
;

M: Pop ( -- u )
    ?Empty
   CELL NEGATE pos +!
   data @ pos @ + @
;

M: Top ( -- u ) 
    ?Empty
    data @ pos @ + CELL- @ ;

M: Search ( u -- addr -1 | 0 )
    Empty? IF DROP data @ 0 THEN
     >R 0
     BEGIN
       DUP pos @ <
     WHILE
       DUP data @ + @ R@ = IF RDROP data @ + -1 EXIT THEN
       CELL+
     REPEAT
     DROP 0 RDROP
;

M: Count ( -- u )   pos @ CELL / ;
M: Depth Count ;

DESTR: free data @ FREE THROW ;

M: Drop Pop DROP ;

M: 2Drop Pop Pop 2DROP ;

M: Base ( -- addr)   data @ ;
;CLASS
