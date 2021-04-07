\ Cipher
\ Набор слов для сокрытии оригинального кода программы
\ CEZ: word-name  - начинает определение слова, код которого будет закодировано
\ ;CEZ            - завершает определение закодированного слова
\ CIF: block-name - определение блока который будет закодирован целиком
\                   со всеми словами, причём, слова будут удалены из словарного
\                   списка
\ ;CIF            - завершение определения блока
\ >HID ( block --)     - закодировать блок
\ >CIF ( xt block -- ) - выполнить xt, предварительно раскодировав block

HERE

~nn/lib/protect/igt.f
~nn/lib/protect/chg.f
~nn/lib/protect/ran.f

REQUIRE >NAME lib/ext/to-name.f

C" XCOUNT" FIND NIP 0= [IF] : XCOUNT DUP @ SWAP CELL+ SWAP ; [THEN]
C" EXCLUDE" FIND NIP 0=
[IF]
: (EXCLUDE) ( from to -- )   \ исключить слова из списка со слова from по слов to
    SWAP >NAME >R >NAME >R
    CONTEXT @ 
    BEGIN DUP @ R@ > WHILE
      @ NAME>L
    REPEAT
    RDROP
    BEGIN DUP @ R@ < 0= WHILE
      DUP @ NAME>L @ OVER !
    REPEAT
    DROP RDROP
;
: EXCLUDE  ' ' (EXCLUDE) ;
[THEN]

0
1 CELLS -- cif_beg
1 CELLS -- cif_end
1 CELLS -- cif_sum
DROP
VARIABLE last-cif

IGT-BEG
: sran ( a u -- ) S>D ROT S>D 2SWAP SRAN ;
: enx ( a u -- )
    2DUP sran
    1 CELLS / CELLS OVER + SWAP
    DO I @ RAN DROP - I - I ! CELL +LOOP
;
: dex ( a u -- )
    2DUP sran
\    2DUP
    1 CELLS / CELLS OVER + SWAP
    DO I @ RAN DROP + I + I ! CELL +LOOP
\    DUMP CR
;
: (CEZ)
    R@ XCOUNT dex
    R@ CELL+ EXECUTE
    R> XCOUNT enx
;

: CEZ:
    :
    POSTPONE (CEZ) HERE 0 , 
; 
: ;CEZ
    POSTPONE ;
    HERE OVER - 1 CELLS - OVER !
    XCOUNT enx
; IMMEDIATE

: CIF:
    CREATE
    HERE last-cif !
    HERE 3 CELLS + , 0 , 0 , 
;
: ;CIF
    HERE last-cif @ cif_end !
;
: CIF>BE DUP cif_beg @ SWAP cif_end @ ;
CEZ: >HID ( a -- )
    CIF>BE 2DUP (EXCLUDE)
    OVER - enx
;CEZ

CEZ: >CIF ( xt a -- )
    CIF>BE OVER - 2DUP 2>R dex EXECUTE
    2R> enx
;CEZ

IGT-END NOOP

HERE SWAP - .( Size of protect is ) . CR

REQUIRE \EOF ~nn/lib/tools.f

\EOF

CIF: x1
: x2 ." x2 " ;
: x3 ." x3 " ;
: x4 ." x4 " ;
: x5 ." x5 " ;
;CIF
: x6 x2 x3 x5 ;
x1 >HID
' x6 x1 >CIF


CEZ: test
    ." Hello my dear friends" CR
;CEZ
CEZ: kfile NOOP NOOP S" nn.key" NOOP NOOP ;CEZ
: test2 kfile TYPE CR ;
IGT
test
test2
