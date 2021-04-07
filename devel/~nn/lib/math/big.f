\ $Id: big.f,v 1.2 2005/06/01 13:58:04 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2005-06-01 13:36


: bigDIV { u m v n q r \ k un vn qhat rhat p -- ? }
    m n < n 0> 0= OR v n 1- CELLS + @ 0= OR IF 0 EXIT THEN
    n 1 =
    IF
        0 TO k
        0 m 1- DO
            
        -1 +LOOP
    THEN
;
