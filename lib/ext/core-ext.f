\ 94 CORE EXT

: .R ( n1 n2 -- ) \ 94 CORE EXT
\ Вывести на экран n1 выравненным вправо в поле шириной n2 символов.
\ Если число символов, необходимое для изображения n1, больше чем n2,
\ изображаются все цифры числа без ведущих пробелов в поле необходимой
\ ширины.
  >R DUP >R ABS
  S>D <# #S R> SIGN #>
  R> OVER - 0 MAX SPACES TYPE
;
: 0> ( n -- flag ) \ 94 CORE EXT
\ flag "истина" тогда и только тогда, когда n больше нуля
  0 >
;

: MARKER ( "<spaces>name" -- ) \ 94 CORE EXT
\ Пропустить ведущие пробелы. Выделить name, ограниченное пробелами.
\ Создать определение с семантикой выполнения, описанной ниже.
\ name Выполнение: ( -- )
\ Восстановить распределение памяти словаря и указатели порядка поиска
\ к состоянию, которое они имели перед определением name. Убрать 
\ определение name и все последующие определения. Не требуется 
\ обязательно восстанавливать любые оставшиеся структуры, которые 
\ могут быть связаны с удаленными определениями или освобожденным 
\ пространством данных. Никакая другая контекстуальная информация, 
\ как основание системы счисления, не изменяется.
  HERE
\  [C]HERE , [E]HERE ,
  GET-CURRENT ,
  GET-ORDER DUP , 0 ?DO DUP , @ , LOOP
  CREATE ,
  DOES> @ DUP \ ONLY
\  DUP @ [C]DP ! CELL+
\  DUP @ [E]DP ! CELL+
  DUP @ SET-CURRENT CELL+
  DUP @ >R R@ CELLS 2* + 1 CELLS - R@ 0
  ?DO DUP DUP @ SWAP CELL+ @ OVER ! SWAP 2 CELLS - LOOP
  DROP R> SET-ORDER
  DP !
;

REQUIRE [IF] lib/ext/tools.f

\ VERSION 400000 <    \ NOT SPF4
0 [IF]
\ CODE PICK ( xu ... x1 x0 u -- xu ... x1 x0 xu ) \ 94 CORE EXT
\ Убрать u. Копировать xu на вершину стека. Неопределенная ситуация
\ возникает, если перед выполнением PICK на стеке меньше,
\ чем u+2 элементов.
\     MOV  ECX, [EBP]
\     PUSH EBP
\     ADD  EBP, ECX
\     ADD  EBP, ECX
\     ADD  EBP, ECX
\     ADD  EBP, ECX
\     MOV  EAX, 4 [EBP]
\     POP  EBP
\     MOV  [EBP], EAX
\     RET
\ END-CODE

HEX 
HEADER PICK
8B C, 4D C, 00 C, 55 C,  03 C, E9 C, 03 C, E9 C, 
03 C, E9 C, 03 C, E9 C,  8B C, 45 C, 04 C, 5D C, 
89 C, 45 C, 00 C, C3 C,

\ CODE ROLL ( xu xu-1 ... x0 u -- xu-1 ... x0 xu ) \ 94 CORE EXT
\ Убрать u. Повернуть u+1 элемент на вершине стека.
\ Неопределенная ситуация возникает, если перед выполнением ROLL
\ на стеке меньше чем u+2 элементов.
\     MOV ECX, [EBP]
\     ADD EBP, # 4
\     JECXZ @@1
\     PUSH EBP
\     ADD EBP, ECX
\     ADD EBP, ECX
\     ADD EBP, ECX
\     ADD EBP, ECX
\     MOV EBX, [EBP]
\ @@2: SUB EBP, # 4
\     MOV EAX, [EBP]
\     MOV 4 [EBP], EAX
\     LOOP @@2
\     POP EBP
\     MOV [EBP], EBX
\ @@1: RET
\ END-CODE

HEADER ROLL
8B C, 4D C, 00 C, 83 C,  C5 C, 04 C, E3 C, 1B C,
55 C, 03 C, E9 C, 03 C,  E9 C, 03 C, E9 C, 03 C, 
E9 C, 8B C, 5D C, 00 C,  83 C, ED C, 04 C, 8B C,
45 C, 00 C, 89 C, 45 C,  04 C, E2 C, F5 C, 5D C,
89 C, 5D C, 00 C, C3 C, 

DECIMAL

: TUCK ( x1 x2 -- x2 x1 x2 ) \ 94 CORE EXT
\ Копировать первый элемент стека (вершину) под второй элемент стека.
  SWAP OVER
;
[THEN]

VERSION 400000 <    \ NOT SPF4
[IF]
: U> ( u1 u2 -- flag ) \ 94 CORE EXT
\ flag "истина" тогда и только тогда, когда u1 больше чем u2.
  SWAP U<
;
: WITHIN ( n1|u1 n2|u2 n3|u3 -- flag ) \ 93 CORE EXT
\ Выполнить сравнение тестируемого значения n1|u1 с нижним пределом 
\ n2|u2 и верхним пределом n3|u3, возвратить "истину", если
\ (n2|u2<n3|u3 и (n2|u2<=n1|u1 и n1|u1<n3|u3))
\ или (n2|u2>n3|u3 и (n2|u2<=n1|u1 или n1|u1<n3|u3)) "истина",
\ иначе вернуть "ложь".
\ Неопределенная ситуация возникает, если n1|u1, n2|u2 и n3|u3
\ не одного и того же типа.
  OVER - >R - R> U<
;
[THEN]  \ NOT SPF4

: SAVE-INPUT ( -- xn ... x1 n )  \ 94 CORE EXT
\ x1 - xn описывают текущее состояние спецификаций входного потока для
\ последующего использования словом RESTORE-INPUT.
  SOURCE-ID 0>
  IF TIB #TIB @ 2DUP C/L 2 + ALLOCATE THROW DUP >R SWAP CMOVE
     R> TO TIB  >IN @
     SOURCE-ID FILE-POSITION THROW
     5
  ELSE BLK @ >IN @ 2 THEN
;
: RESTORE-INPUT ( xn ... x1 n -- flag ) \ 94 CORE EXT
\ Попытка восстановить спецификации входного потока к состоянию, 
\ описанному x1 - xn. flag "истина", если спецификации входного 
\ потока не могут быть восстановлены.
\ Неопределенная ситуация возникает, если входной поток, 
\ представленный аргументами не тот же, что и текущий входной поток.
  SOURCE-ID 0>
  IF DUP 5 <> IF 0 ?DO DROP LOOP -1 EXIT THEN
     DROP SOURCE-ID REPOSITION-FILE ?DUP IF >R 2DROP DROP R> EXIT THEN
     >IN ! #TIB ! TO TIB FALSE
  ELSE DUP 2 <> IF 0 ?DO DROP LOOP -1 EXIT THEN
     DROP >IN ! BLK ! FALSE
  THEN
;

: U.R ( u n -- ) \ 94 CORE EXT
\ Вывести на экран u выравненным вправо в поле шириной n символов.
\ Если число символов, необходимое для изображения u, больше чем n,
\ изображаются все цифры числа без ведущих пробелов в поле необходимой
\ ширины.
  >R  U>D <# #S #>
  R> OVER - 0 MAX SPACES TYPE
;

: UNUSED ( -- u ) \ 94 CORE EXT
\ u - объем памяти, оставшейся в области, адресуемой HERE,
\ в байтах.
  IMAGE-SIZE  PAD IMAGE-BEGIN -  -
;

\ : ANEW  >IN @ BL WORD FIND IF EXECUTE ELSE DROP THEN >IN ! MARKER ; 