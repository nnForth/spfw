\ $Id: pifagor.f,v 1.1 2016/02/03 14:38:26 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2016-01-17 11:02

: PIFAGOR ( n -- )
    ."    " DUP 1+ 1 DO I 4 .R LOOP CR
    ." ---" DUP 1+ 1 DO ." ----" LOOP CR
    1+ DUP 1 DO
        I 2 .R ." |"
        DUP 1 DO
            I J * 4 .R
        LOOP CR
    LOOP DROP CR
;

9 PIFAGOR
