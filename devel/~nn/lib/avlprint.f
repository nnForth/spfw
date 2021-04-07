\ print staff
avlTree REOPEN
  WITH avlNode
    : (print1) 
        ?DUP 0= IF EXIT THEN
        ." ("
        DUP => vLeft @ RECURSE
        DUP => toString TYPE
        => vRight @ RECURSE
        ." )"        
         ;

    : (print2) 
        ?DUP 0= IF EXIT THEN
        ." ("
        DUP => toString TYPE
        DUP => vLeft @ RECURSE
        => vRight @ RECURSE
        ." )"        
         ;

    M: print1 vRoot @ (print1) CR ;
    M: print2 vRoot @ (print2) CR ;
  ENDWITH
;CLASS
