( Чтение строки исходного текста из входного потока: консоли или файла.
  Copyright [C] 1992-1999 A.Cherezov ac@forth.org
  Ревизия: Сентябрь 1999
)

USER-VALUE SOURCE-ID ( -- 0|-1 ) \ 94 CORE EXT
\ Идентифицирует входной поток:
\ -1 - строка (через EVALUATE)
\  0 - пользовательское входное устройство

USER-VALUE SOURCE-ID-XT

USER-VECT <PRE>
\ VECT <PRE>
USER CURSTR \ номер строки

VECT REFILL ( -- flag )

: TAKEN-TIB ( u flag -- flag )
  IF CURSTR 1+!  TIB SWAP SOURCE!  <PRE> -1  ELSE DROP 0  THEN
;
: REFILL-STDIN ( -- flag ) \  from user input
  SOURCE-ID -1 = IF FALSE EXIT THEN ( evaluate string )
  TIB C/L ['] ACCEPT CATCH
  \ -1002=конец файла или pipe
  \ остальные ошибки - ошибки чтения
  DUP -1002 = IF DROP 2DROP 0 0 ELSE THROW -1 THEN
  TAKEN-TIB
;
' REFILL-STDIN (TO) REFILL ( -- flag ) \ 94 CORE EXT
\ Попытаться заполнить входной буфер из входного потока, вернуть
\ флаг "истина", если успешно.
\ Когда входным потоком является пользовательское входное устройство,
\ попытаться принять ввод в терминальный входной буфер. Если успешно,
\ сделать результат входным буфером, установить >IN в ноль и возвратить
\ "истину". Прием строки, не содержащей символов, считается успешным.
\ Если ввод с текущего входного устройства недоступен - возвратить "ложь".
\ Когда входным потоком является строка от EVALUATE, возвратить "ложь"
\ и не выполнять других действий.

( Исправления на тот случай, когда консоль не файл, и читать её
  следует через ACCEPT [который может быть не файловым]
  24.04.2000 А.Ч.
)

\ ------------------------

: FREFILL ( h -- flag )
  TIB C/L ROT READ-LINE THROW TAKEN-TIB
;
: REFILL-FILE ( -- flag ) \ 94 FILE EXT
  SOURCE-ID DUP 0 > IF ( included text )
  FREFILL  EXIT     THEN
  DROP REFILL-STDIN
;
' REFILL-FILE (TO) REFILL ( -- flag ) \ 94 FILE EXT
\ Расширить семантику выполнения CORE EXT REFILL следующим:
\ Когда входной поток - текстовый файл, попытаться прочесть следующую
\ строку из текстового входного файла. Если успешно, сделать результат
\ входным буфером, установить >IN в ноль и вернуть "истину".
\ Иначе вернуть "ложь".


: REFILL-SOURCE ( -- flag )
  SOURCE-ID-XT  IF
  SOURCE-ID 0 > IF
   TIB C/L SOURCE-ID SOURCE-ID-XT EXECUTE THROW
   TAKEN-TIB  EXIT
  THEN THEN
  REFILL-FILE
;
' REFILL-SOURCE (TO) REFILL ( -- flag ) \ SPF EXT
\ Расширить семантику выполнения FILE EXT REFILL следующим:
\ Если  SOURCE-ID-XT возвращает не ноль, то, считая это 
\ значение xt-ом для слова, подобного READ-LINE,
\ попытаться прочитать им строку из SOURCE-ID.
\  Если успешно, сделать результат входным буфером,
\  установить >IN в ноль и вернуть "истину".
\  Иначе вернуть "ложь".
: REFILL1 ( -- flag ) \ 94 FILE EXT
\ Расширить семантику выполнения CORE EXT REFILL следующим:
\ Когда входной поток - текстовый файл, попытаться прочесть следующую
\ строку из текстового входного файла. Если успешно, сделать результат
\ входным буфером, установить >IN в ноль и вернуть "истину".
\ Иначе вернуть "ложь".
\ : REFILL ( -- flag ) \ 94 CORE EXT
\ Попытаться заполнить входной буфер из входного потока, вернуть
\ флаг "истина", если успешно.
\ Когда входным потоком является пользовательское входное устройство,
\ попытаться принять ввод в терминальный входной буфер. Если успешно,
\ сделать результат входным буфером, установить >IN в ноль и возвратить
\ "истину". Прием строки, не содержащей символов, считается успешным.
\ Если ввод с текущего входного устройства недоступен - возвратить "ложь".
\ Когда входным потоком является строка от EVALUATE, возвратить "ложь"
\ и не выполнять других действий.

\   CURSTR 1+!
\   TIB C/L
\   SOURCE-ID 0 > IF SOURCE-ID ( included text )
\                 ELSE SOURCE-ID
\                      IF 2DROP FALSE EXIT THEN ( evaluate string )
\                      H-STDIN ( user input )
\                 THEN
\   READ-LINE THROW ( ошибка чтения )
\   IF #TIB ! >IN 0! <PRE> -1
\   ELSE DROP 0 THEN
\ ;

( Исправления на тот случай, когда консоль не файл, и читать её
  следует через ACCEPT [который может быть не файловым]
  24.04.2000 А.Ч.
)
  CURSTR 1+!
  TIB C/L
  SOURCE-ID 0 > IF SOURCE-ID ( included text )
                   READ-LINE THROW ( ошибка чтения )
                   IF #TIB !
                   ELSE DROP FALSE EXIT THEN
                ELSE SOURCE-ID
                     IF 2DROP FALSE EXIT THEN ( evaluate string )
                     ACCEPT #TIB ! ( user input )
                THEN
  >IN 0! <PRE> -1
;
\ ' REFILL1 (TO) REFILL
\ USER ML-TIB  \ MultiLine-TIB - для ввода многострочных строковых литералов
\ 
\ : ML-PARSE ( char "ccc<char>" -- c-addr u )
\   >R
\   ML-TIB VS-FREE
\   BEGIN
\     R@ PARSE 2DUP EOS C@ R@ <> DUP
\     IF DROP 2DUP ML-TIB VS+! REFILL THEN 
\   WHILE
\     2DROP
\   UNTIL
\   ML-TIB @ IF 2DROP ML-TIB VS@ THEN
\   RDROP
\ ;
\ 
