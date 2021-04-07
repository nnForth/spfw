\ $Id: list2.f,v 1.4 2013/03/12 03:17:04 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-03-09 12:04


MODULE: HIDDEN

USER LPOOL
USER LPOOL-POS      \ указатель (смещение) следующей ячейки
USER SPARE-LCELLS   \ список свободных списочных ячеек (spare - запасной) 
1024 CELLS  CONSTANT LPOOL-SIZE
2 CELLS     CONSTANT LCELL-SIZE

\ POOL structure
\ 1 CELLS -- link   -8
\ 1 CELLS -- pos    -4
\ LPOOL-SIZE -- buf  0


: NEW-LPOOL
    LPOOL-SIZE 2 CELLS + ALLOCATE THROW >R
    LPOOL @ DUP IF 2 CELLS - THEN R@ !  \ связываем пулы в список
    R@ CELL+ 0! \ pos
    R> 2 CELLS + LPOOL !
;

: ?INIT-LPOOL LPOOL @ 0= IF NEW-LPOOL THEN ;

: LPOOL-ALLOT ( n -- a )
    ?INIT-LPOOL
    DUP LPOOL @ CELL- @ + LPOOL-SIZE >
    IF NEW-LPOOL THEN
    LPOOL @ DUP CELL- @ + ( n a )
    SWAP LPOOL @ CELL- +!
;

: GET-LCELL ( -- a )
    SPARE-LCELLS @ ?DUP
    IF DUP @ SPARE-LCELLS !
    ELSE LCELL-SIZE LPOOL-ALLOT THEN 
    DUP LCELL-SIZE ERASE
; 
: FREE-LCELL ( a -- ) SPARE-LCELLS @ OVER ! SPARE-LCELLS ! ;

EXPORT

: FREE-LPOOL
    LPOOL @
    BEGIN ?DUP WHILE
        DUP @ SWAP 2 CELLS - FREE DROP
    REPEAT
    LPOOL 0!
    SPARE-LCELLS 0!
;

: LAST-NODE ( a/0 -- a1/0 )
    DUP 0= IF EXIT THEN
    BEGIN DUP @ ?DUP WHILE NIP REPEAT
;

: FREE-LIST ( list -- )
    DUP @ ?DUP
    IF  
        DUP LAST-NODE ( a last )
        SPARE-LCELLS @ SWAP ! SPARE-LCELLS !
    THEN
    0!
;

MACRO ForEach " BEGIN ?DUP WHILE DUP @ SWAP NodeValue "

: FREE-LIST-OF-STRINGS ( list -- )
  DUP @ ForEach FREE THROW REPEAT
  FREE-LIST
;

: ADD-NODE ( value list -- )
  GET-LCELL >R
  SWAP R@ CELL+ !
  DUP @ R@ !
  R@ SWAP !
  R> AddedNode !
;

: APPEND-NODE ( node list -- )
    BEGIN DUP @ ?DUP WHILE NIP REPEAT 
    ADD-NODE ;

\ Delete all entries of value from a list
: DEL-NODES ( value list --)
    SWAP >R
    BEGIN DUP @ ?DUP WHILE
      DUP NodeValue R@ =
      IF ( list node --)
        DUP @ SWAP FREE-LCELL
        OVER !
      ELSE
        NIP
      THEN
    REPEAT
    DROP RDROP
;

;MODULE

CLASS: ITERATOR-CLASS 
    VM: Next ( -- obj/0 ) 0 ;
;CLASS

CLASS: LIST-ITERATOR <SUPER ITERATOR-CLASS
    var vCurPos
    CONSTR: init ( list@ -- ) vCurPos ! ;
    VM: Next vCurPos @ DUP IF DUP NodeValue SWAP @ vCurPos ! THEN ;
;CLASS

: LIST>ITERATOR ( list -- iterator ) @ LIST-ITERATOR NEW ; 

MACRO FOR-EACH " BEGIN DUP ->CLASS ITERATOR-CLASS Next DUP 0= IF SWAP DELETE THEN ?DUP WHILE "
\ FOR-EACH ( iterator -- iterator object )
\EOF

VARIABLE list1
: l+ S>ZALLOC list1 APPEND-NODE ;
S" one" l+ S" two" l+ S" three" l+ S" four" l+ S" five" l+
: test
    .S
    list1 LIST>ITERATOR 
    FOR-EACH
        ZTYPE CR
    REPEAT
    .S
;

test
