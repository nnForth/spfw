( Целевой компилятор для компиляции SP-Forth v3.7x
  Copyright [C] 1992-2000 A.Cherezov ac@forth.org
)

WINAPI: LoadLibraryW KERNEL32.DLL
WINAPI: GetCommandLineW KERNEL32.DLL

HEX IMAGE-BASE 1034 + CONSTANT AddrOfLoadLibrary      \ адреса процедур в spf-stub.exe
    IMAGE-BASE 1038 + CONSTANT AddrOfGetProcAddress
\ 049513F 100 - 200 DUMP
DECIMAL

CREATE TC-COMMAND-LINE 
CHAR S W, CHAR P W, CHAR F W, CHAR 3 W, CHAR 1 W, CHAR 6 W, CHAR . W, CHAR E W, CHAR X W, CHAR E W, BL W,
CHAR D W, CHAR O W, CHAR N W, CHAR E W, 0 W,

: LOAD-VERSION ( -- n )
  S" VERSION.SPF" ['] INCLUDED CATCH IF 2DROP 375000 THEN
;
: SAVE-VERSION ( n -- )
  H-STDOUT >R
  S" VERSION.SPF" R/W CREATE-FILE THROW TO H-STDOUT
  . CR
  H-STDOUT CLOSE-FILE THROW
  R> TO H-STDOUT
;
: dump0 
    S" dump0.bin" DELETE-FILE DROP
    S" dump0.bin" R/W CREATE-FILE THROW >R
    [ HEX ] 490000 [ DECIMAL ]  100000 R@ WRITE-FILE DROP
    R> CLOSE-FILE DROP
;
: dump1
   S" dump1.bin" DELETE-FILE DROP
   S" dump1.bin" R/W CREATE-FILE THROW >R
   [ HEX ] 4B0000 [ DECIMAL ] 70000 R@ WRITE-FILE DROP
   R> CLOSE-FILE DROP
;
:NONAME
    SOURCE-ID 0 > >R
    ERROR2 
    R> 
    IF
        dump0
        dump1
        BYE 
    THEN
; TO ERROR

VOCABULARY TC-WL
VARIABLE SAVED-CURRENT

: [T] GET-CURRENT SAVED-CURRENT ! ALSO TC-WL DEFINITIONS ;
: [I] PREVIOUS    SAVED-CURRENT @ SET-CURRENT ;

0 VALUE CREATE-CODE
0 VALUE CONSTANT-CODE
0 VALUE TOVALUE-CODE
0 VALUE VECT-CODE
0 VALUE NOOP-CODE
0 VALUE ---CODE
0 VALUE SLITERAL-CODE
0 VALUE CLITERAL-CODE
0 VALUE USER-CODE
0 VALUE (.")-CODE
0 VALUE USER-VALUE-CODE
0 VALUE TOUSER-VALUE-CODE
0 VALUE USER-VECT-CODE

0 VALUE WINAPI-CODE
0 VALUE WNDPROC-CODE
0 VALUE TC-FORTH-INSTANCE>
0 VALUE TC-<FORTH-INSTANCE
0 VALUE TC-RDROP

VARIABLE TC-WINAP
VARIABLE TC-WINAPLINK
VARIABLE TC-USER-OFFS 16 TC-USER-OFFS ! \ 16 байт зарезервировано
VARIABLE TC-WL-WID
ALSO TC-WL CONTEXT @ TC-WL-WID ! PREVIOUS

: UTYPE 2* OVER + SWAP ?DO I W@ EMIT 2 +LOOP ;
: UCOMPARE ( a1 u1 a2 u2 -- n)
\    2OVER TYPE ." ==" 2DUP UTYPE SPACE
    ROT OVER <> IF 2DROP DROP 1 ( ." 0" CR) EXIT THEN
    2* OVER + SWAP 
    ?DO
        DUP C@ I W@ <> IF UNLOOP DROP 1 ( ." 0" CR) EXIT THEN
        1+
    2 +LOOP
    DROP 0
\    ." 1" CR 
;
: UCOUNT DUP W@ SWAP 2+ SWAP ;
: UNAME>L UCOUNT 2* + ;
: SEARCH-WORDLIST2 ( c-addr u wid -- 0 | xt 1 | xt -1 )
    DUP TC-WL-WID @ =
    IF
        BEGIN @ ?DUP WHILE
            ( a u nfa --)
            >R
            2DUP R@ UCOUNT UCOMPARE 0=
            IF
                 2DROP R@ NAME> R> ?IMMEDIATE IF 1 ELSE -1 THEN EXIT
            THEN
            R> UNAME>L
        REPEAT
        2DROP
        0
    ELSE
        BEGIN @ ?DUP WHILE
            ( a u nfa --)
            >R
            2DUP R@ COUNT COMPARE 0=
            IF
                 2DROP R@ NAME> R> ?IMMEDIATE IF 1 ELSE -1 THEN EXIT
            THEN
            R> NAME>L
        REPEAT
        2DROP
        0
    THEN
;

: TC-FIND1 ( c-addr -- c-addr 0 | xt 1 | xt -1 ) \ 94 SEARCH
  0
  S-O 1- CONTEXT
  DO
   OVER COUNT I @ SEARCH-WORDLIST2
   ?DUP IF 2SWAP 2DROP LEAVE THEN
   I S-O = IF LEAVE THEN
   1 CELLS NEGATE
  +LOOP
;
' TC-FIND1 TO FIND

: TC-USER-ALLOT ( n -- )
  TC-USER-OFFS +!
;
: TC-USER-HERE ( -- n )
  TC-USER-OFFS @
;
HEX
: TC-CALL, ( addr -- )
  \ так компилируется вызов слова в СП-Форте 3.x
  0E8 C,              \ машинная команда CALL
  HERE CELL+ - ,
;
DECIMAL

VOCABULARY TC     \ слова, работающие в режиме интерпретации при ЦК
VOCABULARY TC-IMM \ immediate-слова для режима компиляции при ЦК,
                  \ вынесены в отдельный словарь, т.к. их нельзя
                  \ переопределять словами из TC-WL

: .S ." DEPTH=" DEPTH . CR DEPTH 0 ?DO DEPTH I - CELLS SP@ + @ . LOOP CR ;
: US, ?DUP IF OVER + SWAP DO I C@ W, LOOP ELSE DROP THEN ;
: US", ( addr u -- ) \ компиляция строки, заданной addr u, в виде строки со счетчиком
  DUP W, US, ;

: USZ, ( a u -- )  US, 0 W, ; 

: U+SWORD ( addr u wid -> ) \ добавление заголовка статьи с именем,
         \ заданным строкой addr u, к списку, заданному wid.
         \ Формирует только поля имени и связи с
         \ отведением памяти по ALLOT.
  HERE LAST !
  HERE 2SWAP 
\  ." 1: " .S
  US", SWAP DUP @ , !
;
CREATE WORD2-BUF 256 ALLOT
: WORD2 WORD DUP C@ 1+ WORD2-BUF SWAP MOVE WORD2-BUF ;
: UHEADER ( "name" -- )
\  HERE >R
\  BASE @ HEX HERE U. BASE !
  0 , ( hash-link)
  HERE 0 , ( cfa )
  0 C,     ( flags )
  BL WORD2 ( DUP COUNT TYPE CR) 
  WARNING @
  IF DUP FIND
     IF DROP DUP COUNT TYPE ."  isn't unique" CR
     ELSE DROP THEN
  THEN
  COUNT CURRENT @ U+SWORD
  ALIGN
  HERE SWAP ! ( заполнили cfa )
\  R> 20 DUMP CR
;

: TC-:
  UHEADER
  ]
  HIDE
;

: UCREATE
  UHEADER
  HERE DOES>A ! ( для DOES )
  ['] _CREATE-CODE COMPILE,
;

BASE @ HEX
: FORTH-JMP ( addr-to addr-from -- )
  >R
  0E9 R@ C!
  R@ 1+ CELL+ - R> 1+ !
;
BASE !

: USMUDGE ( -- )
\    C-SMUDGE C@ .
      LAST \ DUP . CR
      IF C-SMUDGE C@
         LAST 2+ C@ C-SMUDGE C!
         LAST 2+ C!
      THEN 
;
\ ' USMUDGE ' SMUDGE FORTH-JMP

: UHIDE
  12 C-SMUDGE C! USMUDGE
;
\ ' UHIDE ' HIDE FORTH-JMP
' USMUDGE ' REVEAL FORTH-JMP

ALSO ASSEMBLER
: U_CODE ( START A NATIVE CODE DEFINITION )
        UCREATE CFL NEGATE ALLOT UHIDE !CSP INIT-ASM ;
PREVIOUS
ALSO TC DEFINITIONS PREVIOUS

: CODE [T] U_CODE CONTEXT @ [I] CONTEXT ! ;

: CREATE ( "<spaces>name" -- ) \ 94
  [T] UHEADER [I]
  CREATE-CODE COMPILE,
;
: VARIABLE ( "<spaces>name" -- ) \ 94
  [T] UHEADER [I]
  CREATE-CODE COMPILE,
  0 ,
;
: ->VARIABLE ( x "<spaces>name" -- ) \ 94
  [T] UHEADER [I]
  CREATE-CODE COMPILE,
  ,
;
: USER ( "<spaces>name" -- ) \ локальные переменные потока
  [T] UHEADER [I]
  USER-CODE COMPILE,
  TC-USER-HERE ,
  4 TC-USER-ALLOT
;
: USER-CREATE ( "<spaces>name" -- )
  [T] UHEADER [I]
  USER-CODE COMPILE,
  TC-USER-HERE ,
;
: CONSTANT ( x "<spaces>name" -- ) \ 94
  [T] UHEADER [I]
  CONSTANT-CODE COMPILE, ,
;
: VALUE ( x "<spaces>name" -- ) \ 94 CORE EXT
  [T] UHEADER [I]
  CONSTANT-CODE COMPILE, ,
  TOVALUE-CODE COMPILE,
;
: USER-VALUE ( "<spaces>name" -- ) \ 94 CORE EXT
  [T] UHEADER [I]
  USER-VALUE-CODE COMPILE,
  TC-USER-HERE ,
  4 TC-USER-ALLOT
  TOUSER-VALUE-CODE COMPILE,
;
: USER-VECT ( "<spaces>name" -- ) \ 94 CORE EXT
  [T] UHEADER [I]
  USER-VECT-CODE COMPILE,
  TC-USER-HERE ,
  4 TC-USER-ALLOT
  TOUSER-VALUE-CODE COMPILE,
;

: VECT ( -> )
  [T] UHEADER [I]
  VECT-CODE COMPILE, NOOP-CODE ,
  TOVALUE-CODE COMPILE,
;
: ->VECT ( x -> )
  [T] UHEADER [I]
  VECT-CODE COMPILE, ,
  TOVALUE-CODE COMPILE,
;

: --
  [T] UHEADER [I]
  ---CODE COMPILE,
  OVER , +
;

: WINAPI: ( "ИмяПроцедуры" "ИмяБиблиотеки" -- )
  >IN @
  [T] UHEADER [I]
  >IN !
  WINAPI-CODE COMPILE,
  HERE TC-WINAP !
  0 , \ address of winproc
  0 , \ address of library name
  0 , \ address of function name
\  0 , \ # of parameters
  HERE TC-WINAPLINK @ , TC-WINAPLINK ! ( связь )
  HERE TC-WINAP @ CELL+ CELL+ !
  HERE >R
  BL WORD2 COUNT HERE SWAP DUP ALLOT MOVE 0 C, \ имя функции
  HERE TC-WINAP @ CELL+ !
  HERE >R
  BL WORD2 COUNT HERE SWAP DUP ALLOT MOVE 0 C, \ имя библиотеки
  R> ( DUP 20 DUMP CR) LoadLibraryA DUP 0= ABORT" Library not found"
  R> SWAP GetProcAddress 0= ABORT" Procedure not found"
;
: WNDPROC: ( xt "name" -- )
  HERE
  TC-FORTH-INSTANCE> COMPILE,
  SWAP COMPILE,
  TC-<FORTH-INSTANCE COMPILE,
  RET,
  [T] UHEADER [I]
  WNDPROC-CODE COMPILE,
  ,
;


: ' ALSO TC-WL ' PREVIOUS ;
: (TO) ALSO TC-WL POSTPONE TO PREVIOUS ;

: TC-LATEST->
  ALSO TC-WL CONTEXT @ @ ' EXECUTE ! PREVIOUS
;

: IMMEDIATE [T] IMMEDIATE [I] ;

: :  [T] 
  UHEADER
  ]
  UHIDE
ALSO TC-IMM ;

: :NONAME [T] HERE ] UHIDE ALSO TC-IMM ;

(  RET, [COMPILE] [ SMUDGE
 Во время компиляции "двоеточечного" определения в ЦК порядок поиска
 представляет собой такой пирог:

  TC-IMM    \ imm-слова управления, которые опасно переопределять
  TC-WL     \ создаваемый целевой список слов, он же в CURRENT
  TC        \ словарь определяющих слов ЦК - ":", CREATE, CONSTANT, etc
  FORTH     \ основной словарь инструментальной форт-системы
)

ALSO TC-IMM DEFINITIONS PREVIOUS

: ."
  CLITERAL-CODE COMPILE,
  [CHAR] " PARSE US", 0 W,
\  HERE SWAP DUP ALLOT MOVE 0 C,
  (.")-CODE COMPILE,
; IMMEDIATE

: SLITERAL  \ 94 STRING
  STATE @ IF
             SLITERAL-CODE COMPILE,
             US", 0 W,
\             HERE SWAP DUP ALLOT MOVE 0 C,
          ELSE
             2DUP + 0 SWAP C!
          THEN
; IMMEDIATE

: S"   \ 94+FILE
  [CHAR] " PARSE [ ALSO TC-IMM ] [COMPILE] SLITERAL [ PREVIOUS ]
; IMMEDIATE

: C"   \ 94 CORE EXT
  [CHAR] " WORD2 
\  DUP COUNT NIP 1+
\  DUP ALLOCATE THROW DUP >R SWAP CMOVE R>   \ WORD кладёт строку в HERE :(
  STATE @
  IF DUP [COMPILE] CLITERAL ( FREE THROW) THEN \ тут явная фигня, но C" всё-равно не используется нигде.
; IMMEDIATE

: ;  PREVIOUS [I] 
 \ POSTPONE ; 
  RET, [COMPILE] [ USMUDGE 
 ; IMMEDIATE

: ['] ALSO TC-WL POSTPONE ['] PREVIOUS ; IMMEDIATE

: TO ALSO TC-WL POSTPONE TO PREVIOUS ; IMMEDIATE
: POSTPONE ALSO TC-WL POSTPONE POSTPONE PREVIOUS ; IMMEDIATE

: [COMPILE]  \ 94 CORE EXT
  ALSO TC-WL ' PREVIOUS
  COMPILE,
; IMMEDIATE

\ ниже просто копии слов из FORTH

: \ POSTPONE \ ; IMMEDIATE
: ( POSTPONE ( ; IMMEDIATE
: [ POSTPONE [ ; IMMEDIATE
: EXIT RET, ; IMMEDIATE
: [CHAR] POSTPONE [CHAR] ; IMMEDIATE

: IF POSTPONE IF ; IMMEDIATE
: ELSE POSTPONE ELSE ; IMMEDIATE
: THEN POSTPONE THEN ; IMMEDIATE
: BEGIN POSTPONE BEGIN ; IMMEDIATE
: WHILE POSTPONE WHILE ; IMMEDIATE
: REPEAT POSTPONE REPEAT ; IMMEDIATE
: AGAIN POSTPONE AGAIN ; IMMEDIATE
: UNTIL POSTPONE UNTIL ; IMMEDIATE
: RECURSE POSTPONE RECURSE ; IMMEDIATE

: DO POSTPONE DO ; IMMEDIATE
: ?DO POSTPONE ?DO ; IMMEDIATE
: LOOP POSTPONE LOOP ; IMMEDIATE
: +LOOP POSTPONE +LOOP ; IMMEDIATE
: I POSTPONE I ; IMMEDIATE
: J POSTPONE J ; IMMEDIATE
: UNLOOP  \ 94
  3 0 DO TC-RDROP COMPILE, LOOP
; IMMEDIATE

: LEAVE POSTPONE LEAVE ; IMMEDIATE

: ... 0 BRANCH, >MARK DUP , 1 >RESOLVE ; IMMEDIATE 
: ..: '  >BODY DUP @  1 >RESOLVE ] ;
: ;..  DUP CELL+ BRANCH, >MARK SWAP ! [COMPILE] [ ; IMMEDIATE \ ]


HEX
\ HERE . CR 
HERE 10000 + 10000 / 10000 * 2000 + DP !    \ выравнивание
DECIMAL

\ *** поехали! ***
ONLY FORTH DEFINITIONS ALSO TC
