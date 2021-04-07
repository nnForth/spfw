( Оставшиеся слова "форт-процессора" в виде высокоуровневых определений.
  Copyright [C] 1992-1999 A.Cherezov ac@forth.org
  Преобразование из 16-разрядного в 32-разрядный код - 1995-96гг
  Ревизия - сентябрь 1999
)

0 CONSTANT FALSE ( -- false ) \ 94 CORE EXT
\ Вернуть флаг "ложь".

-1 CONSTANT TRUE ( -- true ) \ 94 CORE EXT
\ Вернуть флаг "истина", ячейку со всеми установленными битами.

4 CONSTANT CELL
2 CONSTANT /CHAR

: */ ( n1 n2 n3 -- n4 ) \ 94
\ Умножить n1 на n2, получить промежуточный двойной результат d.
\ Разделить d на n3, получить частное n4.
  */MOD NIP
;
: 2* ( x1 -- x2 ) \ 94
\ x2 - результат сдвига x1 на один бит влево, с заполнением
\ наименее значимого бита нулем.
  DUP +
;
: /MOD ( n1 n2 -- n3 n4 ) \ 94
\ Делить n1 на n2, дать остаток n3 и частное n4.
\ Неоднозначная ситуация возникает, если n2 нуль.
  2DUP / >R MOD R>
;
: CELL+ ( a-addr1 -- a-addr2 ) \ 94
\ Прибавить размер ячейки к a-addr1 и получить a-addr2.
  4 +
;
: CELL- ( a-addr1 -- a-addr2 )
\ Вычесть размер ячейки к a-addr1 и получить a-addr2.
  4 -
;
: CELLS ( n1 -- n2 ) \ 94
\ n2 - размер n1 ячеек.
  4 *
;
: CELL/ 4 / ;

: CHAR+ ( c-addr1 -- c-addr2 ) \ 94
\ Прибавить размер символа к c-addr1 и получить c-addr2.
  2+
;
: CHAR- ( c-addr1 -- c-addr2 )  2- ;
: CHARS ( n1 -- n2 ) \ 94
\ n2 - размер n1 символов.
    2*
; 
: CHAR/ 2/ ;

: BYTE+ 1+ ;
: BYTES ; IMMEDIATE

: MOVE ( addr1 addr2 u -- ) \ 94
\ Если u больше нуля, копировать содержимое u байт из addr1 в addr2.
\ После MOVE в u байтах по адресу addr2 содержится в точности то же,
\ что было в u байтах по адресу addr1 до копирования.
  >R 2DUP SWAP R@ + U< \ назначение попадает в диапазон источника или левее
  IF 2DUP U<           \ И НЕ левее
     IF R> BMOVE> ELSE R> BMOVE THEN
  ELSE R> BMOVE THEN
;

: ERASE ( addr u -- ) \ 94 CORE EXT
\ Если u больше нуля, очистить все биты каждого из u байт памяти,
\ начиная с адреса addr.
  0 BFILL
;
: DABS ( d -- ud ) \ 94 DOUBLE
\ ud абсолютная величина d.
  DUP 0< IF DNEGATE THEN
;

: EOS ( a u -- a1) 2* + ;

: EOS0! ( a u -- ) EOS 0 SWAP C! ;

: /STRING ( c-addr1 u n -- c-addr2 u2 ) \ 94 STRING
\ Укоротить строку символов по адресу c-addr1 на n символов. Результирующая
\ строка символов, заданная c-addr2 u2, начинается с c-addr1 плюс n символов и
\ длиной u1 минус n символов.
  OVER MIN
  >R R@ - SWAP R> CHARS + SWAP
;

32 VALUE BL ( -- char ) \ 94
\ char - значение символа "пробел".

: BLANK ( c-addr u -- ) \ 94 STRING
\ Если u больше нуля, записать пробелы в u символьных позиций, начинающихся
\ с адреса c-addr.
  BL FILL
;

DECIMAL 

65535 CONSTANT MAXCOUNTED

: CLIP-COUNTED ( n1 -- n2 )   \ clip a string to between 0 and MAXCOUNTED
     MAXCOUNTED MIN 0 MAX ;

: PLACE         ( addr len dest -- )
    SWAP CLIP-COUNTED SWAP
    2DUP 2>R
    CHAR+ SWAP CMOVE
    2R> C! ;
: C+! ( N A -- ) DUP C@ ROT + SWAP C! ;
: +PLACE ( addr len dest -- ) \ append string addr,len to counted
                              \ string dest
    >R CLIP-COUNTED MAXCOUNTED R@ C@ - MIN R>
                            \ clip total to MAXCOUNTED string
    2DUP 2>R
    COUNT EOS SWAP CMOVE
    2R> C+! ;

: PLACE0    ( a u dest ) DUP >R PLACE R> COUNT EOS0! ;

: D- DNEGATE D+ ;
