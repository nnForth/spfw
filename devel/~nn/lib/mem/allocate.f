\ $Id: allocate.f,v 1.2 2013/03/01 03:15:53 nncron38 Exp $

20 CONSTANT /RSTACK-TRACE
: RSTACK-TRACE ( -- a )
\ return stack trace block
    R0 @ RP@ - /RSTACK-TRACE CELLS MIN ( size )
    DUP CELL+ ALLOCATE THROW  ( size a -- )
    2DUP ! RP@ OVER CELL+ 2OVER DROP MOVE NIP
;
: origALLOCATE ALLOCATE ;
: ALLOCATE ( u -- a-addr ior ) \ 94 MEMORY
  CELL+ 8 ( HEAP_ZERO_MEMORY) CUR-HEAP @ HeapAlloc
  DUP IF RSTACK-TRACE OVER ! CELL+ 0 ELSE -300 THEN
;

: origFREE FREE ;
: FREE ( a-addr -- ior ) \ 94 MEMORY
  CELL- DUP @ FREE DROP
  0 CUR-HEAP @ HeapFree ERR
;
: WordByAddr2 ( addr -- c-addr u )
  \ найти слово, телу которого принадлежит данный адрес
  (DP) @ OVER >
  IF 
     -1 1 RSHIFT WB-OFFS !
     WB-NFA 0!
     VOC-LIST @
     BEGIN
       DUP
     WHILE
       2DUP ( addr voc addr voc )
       CELL+ WordByAddrWl
             WB-OFFS @ OVER >
             IF WB-OFFS ! WB-NFA !
             ELSE 2DROP THEN
       @
     REPEAT 2DROP
     WB-NFA @ ?DUP IF COUNT ELSE S" <nf>" THEN
  ELSE DROP S" <ni>" THEN
;

: .RW ( addr -- )
      ['] @ CATCH 
      IF DROP ." <e> " 
      ELSE WordByAddr2 TYPE SPACE THEN
;

: .RSTACK-TRACE ( a -- )
    DUP CELL+ @ DUP ['] ALLOCATE > SWAP ['] origFREE < AND
    IF
        DUP CELL+ SWAP @ OVER + SWAP
        ?DO
         I .RW
         1 CELLS
        +LOOP
    ELSE
        SP@ .RW DROP
    THEN
;

: .RSTACK  RSTACK-TRACE DUP .RSTACK-TRACE origFREE DROP ;
