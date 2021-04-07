\ $Id: fraction.f,v 1.1 2005/06/01 13:13:38 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2005-06-01 10:05

: FR-FIT ( ud1 ud2 -- u1 u2)
;
: FR* ( a1/b1 a2/b2 -- a3/b3)
    ROT UM* 
    2SWAP DUP 0< DUP >R IF NEGATE THEN
     SWAP DUP 0< DUP >R IF NEGATE THEN
    UM* 2SWAP FR-FIT
    R> R> XOR IF SWAP NEGATE SWAP THEN
;
