\ $Id: crash_log.f,v 1.1 2007/11/08 15:28:57 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2007-11-08 08:48

REQUIRE LOG2 ~nn/lib/log.f
REQUIRE RANDOM ~nn/lib/ran4.f

102300 CONSTANT MAX-LINE
: file.log S" e:\tmp\file.log" ;

CREATE BUF MAX-LINE 100 + CHARS ALLOT
: RANDOM-STRING ( n -- a u)
    26 RANDOM [CHAR] a + >R
    RANDOM 11 MAX
    BUF SWAP 2DUP R> FILL
;
: main
   MAX-LINE 1 DO
       I RANDOM-STRING file.log LOG
       ." ."
    LOOP
;

main
