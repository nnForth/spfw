\ TODO 1. избавиться от DoList. Сделать что-то типа for-each, чтобы и прервать можно было без трюков и был доступ к локальным переменным\
\ TODO 2. выделять не по одной списочной ячейке, а большими блоками (+36 байт на каждую ячейку - это перебор)
\ TODO 3. сделать сборку мусора (список освобождённых ячеек)
\ TODO

MODULE: HIDDEN

USER DoListEXIT?
USER AddedNode
USER ListInDict

\ : DoList ( xt list -- )
\   SWAP >R 
\   BEGIN
\     @ ?DUP
\   WHILE
\     DUP R@ EXECUTE
\     DoListEXIT? @ IF R> 2DROP DoListEXIT? 0! EXIT THEN
\   REPEAT RDROP
\ ;

EXPORT

: DoListEXIT DoListEXIT? ON ;

: DoList ( xt list -- )
\ адаптация для возможного удаления узлов списка
\ при проходе по списку
  SWAP >R 
  @
  BEGIN
    ?DUP
  WHILE
    DUP @ SWAP R@ EXECUTE
    DoListEXIT? @ IF R> 2DROP DoListEXIT? 0! EXIT THEN
  REPEAT RDROP
;


: NodeValue CELL+ @ ;

: FreeList ( list -- )
  DUP @
  BEGIN
    ?DUP
  WHILE
    DUP @ SWAP 
    ListInDict @ IF DROP ELSE FREE THROW THEN
  REPEAT
  0!
;

: FreeListOfStrings
  DUP @
  BEGIN
    ?DUP
  WHILE
    DUP @ SWAP ( next node)
    ListInDict @ IF DROP ELSE DUP NodeValue FREE THROW FREE THROW THEN
  REPEAT
  0!
;

: AddNode ( value list -- )
  2 CELLS ListInDict @ IF HERE SWAP ALLOT ELSE ALLOCATE THROW THEN >R
  SWAP R@ CELL+ !
  DUP @ R@ !
  R@ SWAP !
  R> AddedNode !
;

: AppendNode ( node list -- )
    BEGIN DUP @ ?DUP WHILE NIP REPEAT 
    AddNode ;

\ Delete all entries of value from a list
: DelNode ( value list --)
    SWAP >R
    BEGIN DUP @ ?DUP WHILE
      DUP NodeValue R@ =
      IF ( list node --)
        DUP @ SWAP ListInDict @ IF DROP ELSE FREE THROW THEN
        OVER !
      ELSE
        NIP
      THEN
    REPEAT
    DROP RDROP
;

: InList? ( value list -- node/0)
    SWAP >R @
    BEGIN ?DUP WHILE
      DUP NodeValue R@ =
      IF RDROP EXIT THEN
      @
    REPEAT
    RDROP FALSE
;

: StrInList? { a u list -- ? }
    list @
    BEGIN ?DUP WHILE
      DUP NodeValue ASCIIZ> a u COMPARE 0= IF DROP TRUE EXIT THEN
      @
    REPEAT
    FALSE
;


: CStrInList? { a u list -- ? }
    list @
    BEGIN ?DUP WHILE
      DUP NodeValue COUNT a u COMPARE 0= IF DROP TRUE EXIT THEN
      @
    REPEAT
    FALSE
;

: NNode ( n list -- node )
    SWAP 
    0 ?DO DUP IF @ ELSE LEAVE THEN LOOP
;

: NumNodes ( list -- n)
    0 SWAP @
    BEGIN ?DUP WHILE
      SWAP 1+ SWAP
      @
    REPEAT
;

;MODULE

\EOF
VARIABLE l
1 l AddNode
2 l AddNode
3 l AddNode
l NumNodes .
