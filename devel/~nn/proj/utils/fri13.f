\ $Id: fri13.f,v 1.1 2009/03/13 15:54:14 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2009-03-13 10:11

CREATE FRI-CNT 12 CELLS ALLOT
: FRI-13-OF-YEAR ( y -- )
    13 1 DO
        DUP I 13 0 0 0 0 
        YMDhmsz>TIME DAY-OF-WEEK 5 =
        IF I . 
            FRI-CNT I 1- CELLS + 1+!
        THEN
    LOOP
    DROP
    CR
;

: FRI-13 ( y1 y2 -- )
    FRI-CNT 12 CELLS ERASE
    1+ SWAP
    ?DO
        I . I FRI-13-OF-YEAR 
    LOOP
    CR
    12 0 DO FRI-CNT I CELLS + @ . LOOP CR 
;
