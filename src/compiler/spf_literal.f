( Преобразование числовых литералов при интерпретации.
  ОС-независимые определения.
  Copyright [C] 1992-1999 A.Cherezov ac@forth.org
  Преобразование из 16-разрядного в 32-разрядный код - 1995-96гг
  Ревизия - сентябрь 1999
)
DECIMAL
: (?DLITERAL) ( d a u ? -- ..)
  >R
  >NUMBER  
  DUP 1 > IF -2001 THROW THEN \ ABORT" -?"
  IF C@ [CHAR] . <> IF -2002 THROW THEN \ ABORT" -??"
       R> IF DNEGATE THEN
       [COMPILE] 2LITERAL
  ELSE DROP D>S
       R> IF NEGATE THEN
       [COMPILE] LITERAL
  THEN
;

: (LITERAL1) ( 0 0 a u -- )
  OVER C@ [CHAR] - = IF 1 /STRING TRUE ELSE FALSE THEN
  (?DLITERAL)
;

: ?LITERAL1 ( T -> ... )
  \ преобразовать строку в число
  0 0 ROT COUNT
  (LITERAL1)
;
: ?SLITERAL1 ( c-addr u -> ... )
  \ преобразовать строку в число
  0 0 2SWAP
  (LITERAL1)
;
: (HEX-LITERAL) 2 /STRING 0 (?DLITERAL) ;

: HEX-LITERAL ( T -> ... )
  BASE @ >R HEX
  0 0 ROT COUNT (HEX-LITERAL)
  R> BASE !
;
: HEX-SLITERAL ( T -> ... )
  BASE @ >R HEX
  0 0 2SWAP (HEX-LITERAL)
  R> BASE !
;

: (LITERAL2)
   OVER C@ [CHAR] " = IF 2 - SWAP CHAR+ SWAP THEN ( убрал кавычки, если есть)
   2DUP EOS0!
   ['] INCLUDED CATCH
   DUP 2 = OVER 3 = OR ( файл не найден или путь не найден )
   IF -2003 THROW \ ABORT"  -???"
   ELSE THROW THEN
;
: ?LITERAL2 ( c-addr -- ... )
  ( расширенный вариант ?LITERAL1:
    если строка - не число, то пытаемся трактовать её
    как имя файла для авто-INCLUDED)
  DUP COUNT 2 MIN S" 0x" COMPARE 0= 
  IF HEX-LITERAL EXIT THEN
  DUP >R ['] ?LITERAL1 CATCH
  IF   DROP R> COUNT
    (LITERAL2)
  ELSE R> DROP
  THEN
;
: ?SLITERAL2 ( c-addr u -- ... )
  ( расширенный вариант ?SLITERAL1:
    если строка - не число, то пытаемся трактовать её
    как имя файла для авто-INCLUDED)
  2DUP 2 MIN S" 0x" COMPARE 0=
  IF HEX-SLITERAL EXIT THEN
  2DUP 2>R ['] ?SLITERAL1 CATCH
  IF   2DROP 2R>
      (LITERAL2) 
  ELSE 2R> 2DROP
  THEN
;
