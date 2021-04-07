\ $Id: spf_varstr.f,v 1.4 2013/02/17 18:06:32 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation  2005-02-28 22:15

: VS-MAKEWEIGHT 2+ CHARS ;   \ счётчик и ноль в конце
: VS-MAX-SIZE ( var -- n ) @ DUP IF CELL- @ CELL- THEN CHAR/ ;
: VS-ALLOC ( var n -- ) VS-MAKEWEIGHT VMEM-ALLOCATE THROW ;
: VS-FREE ( var -- ) VMEM-FREE THROW ;
: VS@  ( var -- a u ) @ COUNT ;
: VS-RESIZE ( var n -- ) VS-MAKEWEIGHT VMEM-RESIZE THROW ;
: ?VS-RESIZE ( var n -- ) VS-MAKEWEIGHT ?VMEM-RESIZE THROW ;
: VS!  ( a u var -- ) OVER 2DUP ?VS-RESIZE DROP @ PLACE0 ;
: VS+!  ( a u var -- )
    DUP VS-MAX-SIZE 2OVER NIP + 2DUP ?VS-RESIZE DROP
    @ DUP >R +PLACE R> COUNT EOS0! ;
: VSC+!  ( c var -- )  >R SP@ 1 R> VS+! DROP ;



