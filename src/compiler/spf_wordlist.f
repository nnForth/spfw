( Создание словарых статей и словарей WORDLIST.
  ОС-независимые определения.
  Copyright [C] 1992-1999 A.Cherezov ac@forth.org
  Преобразование из 16-разрядного в 32-разрядный код - 1995-96гг
  Ревизия - сентябрь 1999, март 2000
)

VARIABLE VOC-LIST \ список словарей

VARIABLE LAST \ указывает на поле имени последней 
              \ скомпилированной словарной статьи
              \ в отличие от LATEST, которое дает
              \ адрес последнего слова в CURRENT

1 CONSTANT &IMMEDIATE \ константа для высечения флажка IMMEDIATE
2 CONSTANT &VOC

HERE ' VOC-LIST EXECUTE !

0 ,                   \ для VOC-LIST
HERE 0 ,              \ будет адрес последнего имени
0 ,                   \ будет адрес имени словаря
0 ,                   \ предок
0 ,                   \ класс
0 ,                   \ адрес hash-table
( создаем вручную, а не по WORDLIST, чтобы предок=0 )

VALUE FORTH-WORDLIST  ( -- wid ) \ 94 SEARCH
\ Возвратить wid - идентификатор списка слов, включающего все стандартные 
\ слова, обеспечиваемые реализацией. Этот список слов изначально список 
\ компиляции и часть начального порядка поиска.


VECT HASH-FUNCTION
USER CUR-WID

CODE NAME>H ( NFA -> 'HFA )
     SUB DWORD [EBP], # 9
     RET
END-CODE

: HASHTABLE@ 4 CELLS + @ ;
: HASHTABLE! 4 CELLS + ! ;
\ : /HASHTABLE ( wid -- n ) HASHTABLE@ DUP IF CELL- @ THEN ;
1024 VALUE HASHTABLE-SIZE

: HASH-FUNCTION1  ( a u -- table-index )
    \ you should override this function
    0 SWAP 0 ?DO           \ addr cur-index
        SWAP COUNT I LSHIFT ROT +
    LOOP NIP
    HASHTABLE-SIZE 1- AND ;     \ assumes power of 2

' HASH-FUNCTION1 (TO) HASH-FUNCTION

: HKEY>INDEX  ( a u -- table-index )
    HASH-FUNCTION 
    0 MAX HASHTABLE-SIZE 1- MIN    \ for safety during development
;

: HINSERT-LINK  ( key-addr tableAddr -- )
    \ insert at top of linked list for this index
    DUP @ ROT DUP >R NAME>H !      \ recAddr.link <= previous top
    R> SWAP ! ;             \ top <= recAddr

: HINSERT-LINK-2-END  ( key-addr tableAddr -- )
    \ insert to end of linked list for this index
    BEGIN DUP @ ?DUP WHILE NIP NAME>H REPEAT
    DUP @ ROT DUP >R NAME>H !      \ recAddr.link <= previous top
    R> SWAP ! ;             \ top <= recAddr


: CREATE-HASHTABLE ( wid -- )
    DUP HASHTABLE@ ?DUP IF GLOBAL FREE LOCAL DROP THEN
    HASHTABLE-SIZE 1+ CELLS GLOBAL ALLOCATE LOCAL THROW         \ нужно GLOBAL
    HASHTABLE-SIZE OVER !
    CELL+ SWAP HASHTABLE!
;
: ?HASHTABLE@ ( wid -- ht ) 
    DUP >R HASHTABLE@ ?DUP 0= 
    IF 
       R@ CREATE-HASHTABLE 
       R@ HASHTABLE@
    THEN RDROP ;

: HINSERT-RECORD  ( key-addr -- )
    DUP COUNT HKEY>INDEX CELLS CUR-WID @ ?HASHTABLE@ + HINSERT-LINK ;
: HINSERT-RECORD-2-END ( key-addr --)
    DUP COUNT HKEY>INDEX CELLS CUR-WID @ ?HASHTABLE@ + HINSERT-LINK-2-END ;


: >BODY ( xt -- a-addr ) \ 94
\ a-addr - адрес поля данных, соответствующий xt.
\ Исключительная ситуация возникает, если xt не от слова,
\ определенного через CREATE.
(  1+ @ было в версии 2.5 )
  5 +
;

: +WORD ( A1, A2 -> ) \ добавление заголовка статьи с именем,
         \ заданным строкой со счетчиком A1, к списку, заданному
         \ переменной A2. Формирует только поля имени и связи с
         \ отведением памяти по ALLOT. В машинном слове по
         \ адресу A2 расположен адрес поля имени статьи, с
         \ которой начинается поиск в этом списке.
         \ пример: C" SP-FORTH" CONTEXT @ +WORD
  HERE LAST !
  HERE ROT ", SWAP DUP @ , !
;
: +SWORD ( addr u wid -> ) \ добавление заголовка статьи с именем,
         \ заданным строкой addr u, к списку, заданному wid.
         \ Формирует только поля имени и связи с
         \ отведением памяти по ALLOT.
  HERE LAST !
  HERE 2SWAP S",  ( wid c-addr )  \ "
  SWAP DUP TEMP-WORDLIST? 0= IF DUP CUR-WID ! OVER HINSERT-RECORD THEN
  DUP @ , !
;

10000 VALUE WL_SIZE  \ размер памяти, выделяемой для временного словаря

LOAD-VERSION 1+ DUP VALUE VERSION  \ Версия (номер билда, точнее) SPF
SAVE-VERSION

CREATE BUILD-DATE
NOWADAYS US",

: WORDLIST ( -- wid ) \ 94 SEARCH
\ Создает новый пустой список слов, возвращая его идентификатор wid.
\ Новый список слов может быть возвращен из предварительно распределенных 
\ списков слов или может динамически распределяться в пространстве данных.
\ Система должна допускать создание как минимум 8 новых списков слов в 
\ дополнение к имеющимся в системе.

  HERE VOC-LIST @ , VOC-LIST !                                           \ -1
  HERE 0 , \ здесь будет указатель на имя последнего слова списка           0
       0 , \ здесь будет указатель на имя списка для именованых             1
       0 , \ wid словаря-предка                                             2
       0 , \ класс словаря = wid словаря, определяющего свойства данного    3
       0 , \ адрес hash-table                                               4
;
\ для временных словарей дополнительные переменные:
\       0 , \ адрес загрузки временного словаря (адрес привязки)            5
\       0 , \ версия ядра, которой скомпилирован временный словарь          6
\       0 , \ DP временного словаря (текущий размер)                        7


: INIT-TEMP-WORDLIST ( a size -- )
    2DUP ERASE DROP >R
    -1      R@ ! \ не присоединяем к VOC-LIST, заодно признак временности словаря
    R@      R@ 6 CELLS + !
    VERSION R@ 7 CELLS + !
    R> 9 CELLS + DUP CELL- !
;

: (TEMP-WORDLIST) ( size -- wid )
\ создаст временный словарь (в виртуальной памяти)
  DUP ALLOCATE THROW ( size addr -- ) DUP >R 
  SWAP INIT-TEMP-WORDLIST
  R> CELL+
;

: TEMP-WORDLIST ( -- wid )
\ создаст временный словарь (в виртуальной памяти)
  WL_SIZE (TEMP-WORDLIST)
;

: FREE-WORDLIST ( wid -- )
  CELL- FREE THROW
;

: CLASS! ( cls wid -- ) CELL+ CELL+ CELL+ ! ;
: CLASS@ ( wid -- cls ) CELL+ CELL+ CELL+ @ ;
: PAR!   ( Pwid wid -- ) CELL+ CELL+ ! ;
: PAR@   ( wid -- Pwid ) CELL+ CELL+ @ ;

\ -9 -- hash-link
\ -5 -- cfa
\ -1 -- flags
\  0 -- NFA
\  2 -- name
\  n -- LFA

CODE NAME> ( NFA -> CFA )
     MOV EBX, [EBP]
     SUB EBX, # 5
     MOV EAX, [EBX]
     MOV [EBP], EAX
     RET
END-CODE

CODE NAME>C ( NFA -> 'CFA )
     SUB DWORD [EBP], # 5
     RET
END-CODE

CODE NAME>F ( NFA -> FFA )
     DEC DWORD [EBP]
     RET
END-CODE

CODE NAME>L ( NFA -> LFA )
     MOV EBX, [EBP]
\     XOR EAX, EAX
     MOVZX EAX, WORD [EBX]
     SAL EAX
     ADD EAX, EBX
     ADD EAX, # 2   \ пропускаем длину слова
     MOV [EBP], EAX
     RET
END-CODE

CODE CDR ( NFA1 -> NFA2 )
     MOV EBX, [EBP]
     OR EBX, EBX
     JZ @@1
\     XOR EAX, EAX
     MOVZX EAX, [EBX]
     ADD EBX, EAX
     ADD EBX, EAX
     ADD EBX, # 2
     MOV EAX, [EBX]
     MOV [EBP], EAX
@@1:  RET
END-CODE

CODE HCDR ( NFA1 -- NFA2)   \ hash cdr
     MOV EBX, [EBP]
     OR EBX, EBX
     JZ @@1
     SUB EBX, # 9
     MOV EAX, [EBX]
     MOV [EBP], EAX
@@1:  RET
END-CODE

: ID. ( NFA[E] -> )
  COUNT TYPE
;

: ?IMMEDIATE ( NFA -> F )
  NAME>F B@ &IMMEDIATE AND
;

: ?VOC ( NFA -> F )
  NAME>F B@ &VOC AND
;

: IMMEDIATE ( -- ) \ 94
\ Сделать последнее определение словом немедленного исполнения.
\ Исключительная ситуация возникает, если последнее определение
\ не имеет имени.
  LAST @ NAME>F DUP B@ &IMMEDIATE OR SWAP B!
;

: VOC ( -- )
\ Пометить последнее определенное слово признаком "словарь".
  LAST @ NAME>F DUP B@ &VOC OR SWAP B!
;

\ ==============================================
\ отладка - поиск слова по адресу в его теле

USER WBW-NFA
USER WBW-OFFS

: WordByAddrWl ( addr wid -- nfa offs )
  -1 1 RSHIFT WBW-OFFS !
  WBW-NFA 0!
  @
  BEGIN
    DUP
  WHILE
    2DUP - DUP 0 > 
        IF WBW-OFFS @ OVER > 
           IF WBW-OFFS ! DUP WBW-NFA !
           ELSE DROP THEN
        ELSE DROP THEN
    CDR
  REPEAT 2DROP
  WBW-NFA @ WBW-OFFS @
;

USER WB-NFA
USER WB-OFFS

: WordByAddr ( addr -- c-addr u )
  \ найти слово, телу которого принадлежит данный адрес
  (DP) @ OVER >
  IF 
     -1 1 RSHIFT WB-OFFS !
     WB-NFA 0!
     VOC-LIST @
     BEGIN
       DUP
     WHILE
       2DUP ( addr voc addr voc )
       CELL+ WordByAddrWl
             WB-OFFS @ OVER >
             IF WB-OFFS ! WB-NFA !
             ELSE 2DROP THEN
       @
     REPEAT 2DROP
     WB-NFA @ ?DUP IF COUNT ELSE S" <not found>" THEN
  ELSE DROP S" <not in the image>" THEN
;


: HDELETE-LINK  ( key-addr tableAddr -- )
    \ remove link from list
    SWAP >R
    BEGIN
        DUP @ R@ <> OVER @ 0 <> AND
    WHILE
        @ NAME>H   \ no match, so go to next link
    REPEAT
    DUP @ 0 <> 
    IF
        R> NAME>H @ SWAP !         \ prev.link <= rec.link
    ELSE
        RDROP         \ do nothing if not found
    THEN ;

: HDELETE-RECORD  ( key-addr -- )
    DUP COUNT HKEY>INDEX CELLS CUR-WID @ HASHTABLE@ + HDELETE-LINK ;


: BUILD-HASHTABLE ( wid -- )
    DUP CUR-WID !
    DUP CREATE-HASHTABLE
    BEGIN @ ?DUP WHILE
        \ DUP COUNT TYPE CR
        DUP HINSERT-RECORD-2-END
        NAME>L
    REPEAT
;
