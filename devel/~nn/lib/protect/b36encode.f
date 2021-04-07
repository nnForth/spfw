\ $Id: b36encode.f,v 1.3 2013/02/21 03:15:30 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2012-12-14 09:29

REQUIRE SPLIT>LIST ~nn/lib/string.f
REQUIRE FWRITE ~nn/lib/win/io/file.f

CREATE b36buf 256 ALLOT
CREATE b36buf-out 512 ALLOT

: U>B36S ( u - a u) BASE @ >R 36 BASE ! 0 <# #S #> R> BASE ! ;

: b36buf-sum ( -- b )
    0 b36buf DUP B@ SWAP 1+ SWAP OVER + SWAP   DO I B@ + LOOP DUP . 0xFF AND 
    DUP . CR    
;

: b36encode ( a u -- a1 u1 )
    >ANSITEMP 254 MIN DUP b36buf B!
    b36buf 1+ SWAP BMOVE
    b36buf-out 0!

    b36buf-sum b36buf DUP B@ + 1+ B!

    b36buf DUP B@ 1+ OVER + SWAP
    DO
        I @ U>B36S
        b36buf-out +ZPLACE S" -" b36buf-out +ZPLACE
    4 +LOOP
    b36buf-out ASCIIZ> 1- 2DUP CHARS + 0 SWAP C! 
;
: B36S>U ( a u -- u )
    BASE @ >R 36 BASE !
    S>DOUBLE DROP
    R> BASE !
;

VARIABLE b36count
: b36decode ( a u -- a1 u1 ?) 
    { \ list -- }
    b36count 0!
    S" -" SPLIT>LIST TO list
    [NONAME
        NodeValue ASCIIZ> B36S>U
        b36buf b36count @ CELLS + !
        b36count 1+!
    NONAME] AT list DoList
    
    \ подсчёт контрольной суммы
    b36buf-sum
    b36buf DUP B@ 1+ + B@ = \ контрольные суммы равны?
    b36buf DUP B@ SWAP 1+ SWAP ANSI>TEMP ROT
;

S" this is a goog company" b36encode 2DUP TYPE CR b36decode . TYPE CR
S" Это компания с длинным именем" b36encode 2DUP TYPE CR b36decode . TYPE CR
S" penta-club.ru"  b36encode >ANSITEMP S" regkey.txt" FWRITE
\ S" For uncommercial use only"  b36encode >ANSITEMP S" regkey.txt" FWRITE
\ BYE

