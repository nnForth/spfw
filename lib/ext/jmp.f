BASE @ HEX
: JMP ( addr-to addr-from -- )
  >R
  0E9 R@ B!
  R@ 1+ CELL+ - R> 1+ !
;
BASE !