\ $Id: calc.f,v 1.3 2010/08/05 14:55:30 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2009-11-17 14:59

\ Коэффициент перевода для разниц температур от -20 до +20
-20 CONSTANT min-temp-diff
 80 CONSTANT max-temp-diff
CREATE temp-coef
505 , 466 , 430 , 396 , 365 , 337 , 311 , 287 , 264 , 244 ,
225 , 207 , 191 , 176 , 163 , 150 , 138 , 128 , 118 , 108 ,
100 , 092 , 085 , 078 , 072 , 067 , 062 , 057 , 052 , 048 ,
044 , 041 , 038 , 035 , 032 , 030 , 027 , 025 , 023 , 021 ,
020 , 018 , 017 , 016 , 014 , 013 , 012 , 011 , 010 , 010 ,
009 , 008 , 007 , 007 , 006 , 006 , 005 , 005 , 005 , 004 ,
004 , 004 , 003 , 003 , 003 , 003 , 002 , 002 , 002 , 002 ,
002 , 002 , 001 , 001 , 001 , 001 , 001 , 001 , 001 , 001 ,
001 ,

: calc-dev-time ( old-time-sec old-temp new-temp -- new-time-sec)
   SWAP - min-temp-diff MAX max-temp-diff MIN min-temp-diff NEGATE +
   CELLS temp-coef + @ ( temp-coef)
   100 */
;

: mm:ss 60 /MOD SWAP <# S>D # # [CHAR] : HOLD 2DROP S>D #S #> TYPE ;

: time-by-delution ( old-time-sec delution1 delution2 -- new-time-sec )
\ для разведений типа stock, 1+1, 1+2, 1+3
\ stock - 0
    SWAP - 30 * 100 + 100 */
;

VARIABLE devchart
VARIABLE my-devchart

: get-dev-time ( a-film u a-developer u a-delution u a-iso u -- time-in-sec )
    
;

\EOF

: test ( mm t1 t2 -- )
    >R >R 60 * DUP mm:ss SPACE R> R>
    OVER . DUP . 
    calc-dev-time ."  => " mm:ss CR
;

10 20 25 test
10 20 15 test
10 20 10 test

