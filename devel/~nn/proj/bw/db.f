\ $Id: db.f,v 1.1 2009/11/17 14:01:21 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2009-11-17 08:52

REQUIRE SPAR: ~nn/lib/options.f
REQUIRE INI-PAR: ~nn/lib/options-ini.f

VARIABLE <dev-db>

SPAR: DevDB -db "devchart.txt"
INI-PAR: develop.db -db

: dev-db
    <dev-db> @ 0=
    IF
       DevDB FILE S>ZALLOC <dev-db> !
    THEN
    <dev-db> @AZ
;

: dev-db-search ( a1 u1 a2 u2 a3 u3 n -- a u )
    S" %6 esPICKS%|%4 esPICKS%|%2 esPICKS%|%0 esPICK%" EVAL-SUBST 
    dev-db 2SWAP SEARCH 
    IF
        SREAD-LINE DROP 2SWAP 2DROP
    ELSE 2DROP S" " THEN
;

: dev-db-search2 ( a1 u1 a2 u2 n -- )
    \ поиск по плёнке, провявителю и исо
;

: dev-time-and-temp ( a u -- time temp )
    { \ fields -- }
   S" |" SPLIT TO fields
   5 AT fields NNode NodeValue ASCIIZ> S>NUM
   8 AT fields NNode NodeValue ASCIIZ> S>NUM
   [NONAME NodeValue FREE DROP NONAME] AT fields DoList
   AT fields FreeList
;

S" Neopan 1600" S" Xtol" S" 1+2" 3200 dev-db-search 2DUP TYPE CR
dev-time-and-temp SWAP . . CR

