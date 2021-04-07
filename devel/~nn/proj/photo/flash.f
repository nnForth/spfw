\ $Id: flash.f,v 1.1 2008/04/03 21:03:27 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2008-04-03 23:41
REQUIRE .R lib/ext/core-ext.f

VARIABLE GN

CREATE FNs 9 C, 14 C, 20 C, 28 C, 40 C, 56 C, 80 C, 110 C, 160 C, 220 C, 

: m ( FN -- m )   GN @ 10 * SWAP / ;
: mtable ( GN -- )
    GN !
    FNs COUNT 0
    DO
        COUNT DUP 10 /MOD 1 .R ?DUP IF ." ." . ELSE ."    " THEN ." - "
        m . CR
    LOOP DROP ;

