\ 
\ USEDLL.F
\ 
\ Written by Nicholas Nemtsev, 2000
\ 
\ Этот модуль упрощает работу с апишными функциями.
\ С его помощью можно избавиться от длинных списков импортируемых функций.
\ Чтобы стали видимы все функции из какой либо библиотеки, 
\ достаточно объявить ее при помощи  UseDLL <имя-библиотеки>
\ Для экономии памяти ее можно компилировать в верхнюю часть форт-пространства, 
\ например при помощи LH-INCLUDED из моей lh.f (http://www.forth.org.ru/~nemnick)
\ при сохранении (SAVE) ненужное просто отвалится.
\ 
\ Как это сделано.
\ Слово UseDLL добавляет библиотеку в список используемых библиотек.
\ При обнаружении слова, отсутствующего в словаре (NOTFOUND), 
\ производится поиск в известных библиотеках. Если функция найдена,
\ то в список неразрешенных ссылок добавляется соотв. элемент,
\ а в словаре резервируется 5 байт для ссылки вперед.
\ При выполнении слова ; ссылки разрешаются.
\ 

REQUIRE DBG( ~nn/lib/tools.f

MODULE: USEDLL-MODULE

VARIABLE DLL-LIST
    \ List item: next dll-handle dll-name 0
0 
CELL -- DLL-NEXT
CELL -- DLL-HANDLE
0    -- DLL-NAME
CONSTANT /DLL-ITEM

VARIABLE NRES-API
    \ List item: next ref-list dll-item api-name 0
0 
CELL -- API-NEXT
CELL -- API-REFS
CELL -- API-DLL-ITEM
0    -- API-NAME
CONSTANT /API-ITEM

: IC-COMPARE ( addr1 u1 addr2 u2 -- flag )
  SWAP >R >R
  R@ <> IF DROP 2R> 2DROP TRUE EXIT THEN
  R> R> SWAP 0
  ?DO 2DUP I EOS C@ SWAP I EOS C@ - ABS DUP 0= SWAP 32 = OR
      0= IF 2DROP UNLOOP TRUE EXIT THEN
  LOOP 2DROP FALSE
;

: DLL-EXIST ( a u -- dll-handle | 0)
    2>R
    DLL-LIST 
    BEGIN @ ?DUP WHILE
        DUP DLL-NAME ASCIIZ> 2R@ IC-COMPARE 0=
        IF  DLL-HANDLE @ 2R> 2DROP EXIT THEN
    REPEAT
    2R> 2DROP
    FALSE
;

: ADD-API-REF ( api-item --)
    2 CELLS ALLOCATE THROW >R
    API-REFS DUP @ R@ ! R@ SWAP !
    HERE R> CELL+ !
    5 ALLOT
;
: >ANSI ( a u -- a1) PAD SWAP >R R@ CMOVE PAD R> WIDE>BYTES OVER + 0 SWAP C! ;
: ADD-NRES-API ( a u -- ?)
    2DUP EOS0!
DBG( ." ADD-NRES-API : " 2DUP TYPE )
    2>R
\    ." find existing apis" CR
    NRES-API
    BEGIN @ ?DUP WHILE
        DUP API-NAME ASCIIZ> 2R@ COMPARE 0=
        IF  \ Add to refs
            2R> 2DROP 
            ADD-API-REF TRUE EXIT
        THEN
    REPEAT
    \ yet not exist
\    ." finding at dlls..." CR
    DLL-LIST 
    BEGIN @ ?DUP WHILE
\      DUP DLL-NAME ASCIIZ> TYPE CR
      DUP DLL-HANDLE @ 2R@ >ANSI SWAP GetProcAddress
      IF
\        ." ok. found." CR
        2R> DUP 1+ CHARS /API-ITEM + ALLOCATE THROW >R
        R@ API-NAME SWAP CMOVE
        NRES-API @ R@ ! R@ NRES-API !
        R@ ADD-API-REF
        R> API-DLL-ITEM ! \ dll-item
        TRUE EXIT
      THEN
    REPEAT
    2R> 2DROP
    FALSE
;

: RESOLVE-API
    NRES-API
    BEGIN @ ?DUP WHILE
        S" WINAPI: " PAD PLACE
        DUP API-NAME ASCIIZ> PAD +PLACE S"  " PAD +PLACE
        DUP API-DLL-ITEM @ DLL-NAME ASCIIZ> PAD +PLACE
        PAD COUNT ( 2DUP TYPE CR) EVALUATE
        HERE >R
        DUP API-REFS
        BEGIN @ ?DUP WHILE
          DUP CELL+ @ HERE - ALLOT
          LATEST NAME> COMPILE, 
        REPEAT
        R> HERE - ALLOT
    REPEAT
    NRES-API 0!
;

EXPORT

: UseDLL 
    NextWord  2DUP  EOS0!
    2DUP DLL-EXIST 0=
    IF
      2DUP DROP LoadLibraryW ?DUP
      IF
\          ." Ok. Library " OVER COUNT TYPE ." found." CR
            
          >R
          DUP 1+ CHARS /DLL-ITEM + ALLOCATE THROW >R
          R@ DLL-NAME SWAP CMOVE
          DLL-LIST @ R@ !
          R@ DLL-LIST !
          R> R> SWAP DLL-HANDLE !
      ELSE
        TYPE ."  - library not found." CR
      THEN
    ELSE
        2DROP
    THEN
;

WARNING @ WARNING 0!

: NOTFOUND ( a u -- )
    STATE @ 
    IF 2>R
        2R@ ADD-NRES-API
        2R> ROT 0= 
        IF
            NOTFOUND 
        ELSE
            [ CONTEXT @ ] LITERAL CONTEXT @ -
            IF ALSO USEDLL-MODULE THEN
            2DROP
        THEN
    ELSE NOTFOUND THEN
;

WARNING @ WARNING 0!    

: SAVE NRES-API 0! SAVE ;

WARNING !

PRIVATE

: ; 
    PREVIOUS
    S" ;" EVALUATE
    RESOLVE-API 
; IMMEDIATE

WARNING !

;MODULE

\EOF
UseDLL KERNEL32.DLL
UseDLL USER32.DLL
UseDLL ADVAPI32.DLL

