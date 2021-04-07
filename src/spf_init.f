( Инициализация USER-переменных.
  Copyright [C] 1992-1999 A.Cherezov ac@forth.org
  Сентябрь 1999
)

VARIABLE MAINX
TC-USER-HERE ' USER-OFFS EXECUTE !

VECT <FLOAT-INIT>
' NOOP (TO) <FLOAT-INIT>

: AT-THREAD-STARTING ( -- ) ...  ;
: AT-PROCESS-STARTING ( -- ) ...  ;
: AT-THREAD-FINISHING ( -- ) ... ;
: AT-PROCESS-FINISHING ( -- ) ... ;


\ ..: AT-PROCESS-FINISHING ( -- )
\     TlsIndexStore TlsFree DROP
\ ;..

: ... 0 BRANCH, >MARK DUP , 1 >RESOLVE ; IMMEDIATE 
: ..: '  >BODY DUP @  1 >RESOLVE ] ;
: ;..  DUP CELL+ BRANCH, >MARK SWAP ! [COMPILE] [ ; IMMEDIATE \ ]

: ERR-EXIT ( xt -- )
  CATCH
  ?DUP IF ['] ERROR CATCH IF 4 ELSE 3 THEN HALT THEN
  \ выходим с кодом ошибки 3, если обычная ошибка при инициализации 
  \ 4 - если вложенная
;

: POOL-INIT ( n -- )
  SP@  ( + CELL+) S0 !
  RP@ R0 !
  DECIMAL
  ATIB TO TIB
  0 TO SOURCE-ID
  0 TO SOURCE-ID-XT
  S-O TO CONTEXT FORTH DEFINITIONS
  POSTPONE [
  HANDLER 0!
  CURSTR 0!
  CURFILE 0!
  INCLUDE-DEPTH 0!
  TRUE WARNING !
  12 C-SMUDGE !
  1 ALIGN-BYTES !
  TEMP-INIT
\   1024 STACK1 STACK-INIT
  <FLOAT-INIT>
;

VARIABLE BAD-ADDR1
: TEMP-ALLOC-ERR-SHOW1  ( n1 )
    BAD-ADDR @ BAD-ADDR1 !
    SP@ 1 BTYPE CR1 DROP 
    TEMP-BUFS @ HERE 100 + #TEMP 8 + CELLS BMOVE
    HERE 100 + #TEMP CELLS DUMP CR1
    RP@ 5 0 DO CELL+ DUP @ WordByAddr TYPE SPACE LOOP DROP CR1
\    STACK1 @ 100 DUMP CR
    HEX BAD-ADDR1 @ . TEMP-BUFS @ . RP@  . SP@ . S0 @ . DECIMAL CR1
;

: TEMP-ALLOC0-ERR-SHOW1  ." ****" CR1
    RP@ 5 0 DO CELL+ DUP @ WordByAddr TYPE SPACE LOOP DROP CR1 ;
CODE !1 ( x a-addr -- ) \ 94
\ Записать x по адресу a-addr.
     MOV EBX, [EBP]
     MOV EAX, 4 [EBP]
     MOV [EBX], EAX
     ADD EBP, # 8
     RET
END-CODE

BASE @ HEX
: JMP1 ( addr-to addr-from -- )
  >R
  0E9 R@ B!
  R@ 1+ CELL+ - R> 1+ !1
;
BASE !

VARIABLE F-DBG
: ?OPEN-F-DBG F-DBG @ 0= IF S" debug.out" R/W CREATE-FILE-SHARED THROW F-DBG ! THEN ;
VARIABLE !DBG-VAL

: !DBG ( v a )
    OVER !DBG-VAL @ = 
    IF
        SP@ 4 F-DBG @ WRITE-FILE DROP
    THEN
    !1
;

: SET-!DBG ['] !DBG ['] ! JMP1 ;

: USER-INIT ( n )
\ n - размер параметров, к-е Windows передает callback процедуре (в байтах)
  CREATE-HEAP

  ['] NOOP       TO <PRE>
  ['] ACCEPT1    TO ACCEPT
  ['] TYPE1      TO TYPE
  ['] CR1        TO CR
  ['] KEY1       TO KEY
  ['] KEY?1      TO KEY?
  ['] EMIT1      TO EMIT
  ['] TEMP-ALLOC-ERR-SHOW1 ['] TEMP-ALLOC-ERR-SHOW JMP1
\  ['] TEMP-ALLOC0-ERR-SHOW1 ['] TEMP-ALLOC0-ERR-SHOW JMP1
  <SET-EXC-HANDLER>
  POOL-INIT

  TlsIndexStore TlsGetValue 0= IF SaveTlsIndex THEN

  AT-THREAD-STARTING  
;
 
: PROCESS-INIT ( n )
  ERASE-IMPORTS
  ['] FIND1      TO FIND
  ['] SFIND1     TO SFIND  
  ['] ?LITERAL2  TO ?LITERAL
  ['] ?SLITERAL2 TO ?SLITERAL
  ['] OK1        TO OK
  ['] ERROR2     TO ERROR
  ['] (ABORT1")  TO (ABORT")
\  ['] LIB-PROC1  TO PROC-ERROR
\  ['] LIB-ERROR1 TO LIB-ERROR
\  ['] REFILL1 TO REFILL
  CREATE-HEAP
  <SET-EXC-HANDLER>
  POOL-INIT

   TlsAlloc DUP -1 = IF GetLastError THROW THEN
    TO TlsIndexStore

  ['] AT-PROCESS-STARTING ERR-EXIT  
\  ['] AT-THREAD-STARTING  ERR-EXIT
;
 
: USER-EXIT
  AT-THREAD-FINISHING
  DESTROY-HEAP
\  TlsIndex@ FREE DROP
;

' USER-INIT (TO) FORTH-INSTANCE>
' USER-EXIT (TO) <FORTH-INSTANCE
' QUIT      (TO) <MAIN>

VARIABLE IN-EXCEPTION
\ : WordByAddr DROP S" x" ;
: STACK-ADDR. ( addr -- addr )
      DUP U. ." :  "
      DUP ['] @ CATCH 
      IF DROP 
      ELSE DUP U. WordByAddr TYPE CR THEN
;
: EXC-DUMP1 ( exc-info -- )
  IN-EXCEPTION @ IF DROP EXIT THEN
  TRUE IN-EXCEPTION !
  BASE @ SWAP
  HEX
  >STDERR
  ." EXCEPTION! " 
  DUP @ ."  CODE:" U. 
  DUP 3 CELLS + @ ."  ADDRESS:" DUP U. ."  WORD:" WordByAddr TYPE SPACE
  ."  REGISTERS:"
  DUP 4 CELLS + @ CELLS + \ может быть указано смещение структуры на 2 CELLS
  176 + DUP 12 CELLS DUMP CR
  ." USER DATA: " TlsIndex@ U.
  ." HANDLER: " HANDLER @ U.
  ." RETURN STACK:" CR
  6 CELLS + DUP @ \ DUP 65000 > IF NIP ELSE DROP CELL+ CELL+ @ THEN
  DUP HANDLER @ U< IF NIP ELSE DROP 4 CELLS + @ THEN
  DUP HANDLER @ U<
  IF
    25 >R
    BEGIN
      DUP HANDLER @ CELL+ U< R@ 0 > AND
    WHILE
      STACK-ADDR.
      CELL+ R> 1- >R
    REPEAT DROP RDROP
  ELSE
    DROP
    50 0 DO 
      R0 @ I 1+ CELLS - STACK-ADDR. DROP
    LOOP
  THEN
  >STDOUT
  BASE !
  FALSE IN-EXCEPTION !
;
' EXC-DUMP1 (TO) <EXC-DUMP>

: TITLE
  CGI? @ 0=
  IF
    >STDERR
    VERSION S>D
    <# S" ) ANS FORTH 94 for NT/2k/XP/2k3" HOLDS BUILD-DATE COUNT HOLDS S"  (" HOLDS
           # # # [CHAR] . HOLD # # [CHAR] . HOLD # S" SP-Forth Unicode " HOLDS #> TYPE CR
    ." Copyright (C) 2005  Nicholas Nemtsev  http://www.nncron.ru/" CR
    ." Based on SP-Forth 3.75 Copyright (C) A.Cherezov  http://www.forth.org.ru/" CR CR
    >STDOUT
  THEN
;
' TITLE ' MAINX EXECUTE !

: SPF-INI
  S" SPF.INI" INCLUDE-PROBE
  IF  S" SPF.INI" +ModuleDirName INCLUDE-PROBE DROP  THEN
;

TRUE VALUE SPF-INIT?

\ Startup
\ Точка входа при запуске:

: (INIT)
\  1 2 3 4 5 6 7 8 9 1 2 3 4 5 6
  USER-INIT
  CONSOLE-HANDLES
  ['] CGI-OPTIONS ERR-EXIT
  MAINX @ ?DUP IF ERR-EXIT THEN
  SPF-INIT?
  IF
    ['] SPF-INI ERR-EXIT
    ['] OPTIONS ERR-EXIT
  THEN
  CGI? @ 0= POST? @ OR IF ['] <MAIN> ERR-EXIT THEN
  BYE
;

\ [I] HEX .S DECIMAL [T]

' PROCESS-INIT TO TC-FORTH-INSTANCE>
' (INIT) WNDPROC: INIT
' INIT OVER - OVER 1+ +!
' FORTH-INSTANCE> TO TC-FORTH-INSTANCE>
