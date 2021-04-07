\ InteGriTy check
\ —оздаетс€ цепочка блоков, с контрольными суммами.
\ блок определ€етс€ следующим образом:
\ IGT-BEG .... IGT-END слово
\ “аких блоков может быть произвольное количество
\ ¬ блок нельз€ включать переменные.
\ ѕроверка осуществл€етс€ при помощи слова IGT, которое имеет смысл выполн€ть
\ при начале работы программы хот€ и в прочее врем€ тоже можно.
\ ѕосле IGT-END указываетс€ слово, которое будет выполнено после проверки 
\ блока на контрольную сумму. јдрес этого слова вычитаетс€ из суммы блока и
\ таким образом при проверке блока, в качестае суммы должен получатьс€
\ адрес этого слова. ≈сли блок изменЄн, то адрес будет непредсказуем и,
\ скорее всего, программа просто упадЄт.

\ REQUIRE \EOF ~nn/lib/eof.f
VARIABLE IGT-LIST

\ structure of crc block
0
1 CELLS -- igt_next
1 CELLS -- igt_beg
1 CELLS -- igt_end
1 CELLS -- igt_sum
DROP

: IGT-BEG  HERE IGT-LIST @ ,  HERE 4 CELLS + , 0 , 0 , 0 , IGT-LIST ! ;

: IGT-SUM ( igt -- sum)
    DUP igt_end @ SWAP igt_beg @  ( end beg )
    SWAP OVER - CELL / CELL * OVER + SWAP
    0 ROT ROT
    DO
        I +
        I @ +
    CELL
    +LOOP
;

: IGT-END '
    HERE IGT-LIST @ igt_end !
    IGT-LIST @ IGT-SUM -
    IGT-LIST @ igt_sum !
;

: IGT
    IGT-LIST
    BEGIN @ ?DUP WHILE
      DUP IGT-SUM OVER igt_sum @ + ( CR DUP . CR) EXECUTE
    REPEAT
;

( 
\EOF

REQUIRE CHG ~nn/lib/protect/chg.f
IGT-BEG

CHG CHG1
: test-igt
    DUP CHG: CHG1 NOOP
    + .
;

IGT-END CHG1

1 2 test-igt

IGT
1 2 test-igt

)