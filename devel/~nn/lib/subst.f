REQUIRE ZPLACE ~nn/lib/string.f
REQUIRE DEBUG? ~nn/lib/tools.f
REQUIRE GETENV ~nn/lib/win/env.f
REQUIRE { lib/ext/locals.f 

MODULE: SUBST-MODULE

128  VALUE SUBST-NUM-BUFS
256 CONSTANT INIT-SUBST-LEN
CHAR % VALUE SUBST-CHAR

\ USER-CREATE SUBST-BUFS  SUBST-NUM-BUFS CELLS USER-ALLOT
USER SUBST-BUFS

USER SUBST-LEN
USER SUBST-BUF-LEN
USER SUBST-IGNORE-ERRORS
USER SUBST-DECREASE \ на сколько надо понизить стек при выходе
USER SUBST-SP       \ сохранёный указатель стека при входе (ниже строки)

USER-VALUE #SUBST
USER-VALUE SUBST-BUF
USER-CREATE SUBST-SRC 2 CELLS USER-ALLOT

EXPORT
USER SUBST-ERR
VECT EVAL-SUBST-ERROR

PRIVATE

:NONAME ( a u -- )
\ [ DEBUG? ] [IF] ORDER CR [THEN]
    ." Error macro variable substitution [" SUBST-ERR @ 1 .R ." ]:" TYPE  CR ; 
TO EVAL-SUBST-ERROR

: <SUBST ( a u -- )
    SUBST-BUFS @ 0= IF SUBST-NUM-BUFS CELLS ALLOCATE THROW SUBST-BUFS ! THEN
     R>
    SUBST-SRC 2@ 2>R    SUBST-BUF >R
    SUBST-BUF-LEN @ >R  SUBST-LEN @ >R
    SUBST-SP @ >R
    SUBST-DECREASE @ >R
    >R
    SUBST-SRC 2!
    SP@ SUBST-SP !
    SUBST-DECREASE 0!
    #SUBST ABS SUBST-NUM-BUFS MOD TO #SUBST
    #SUBST CELLS SUBST-BUFS @ + TO SUBST-BUF
    SUBST-BUF @ ?DUP IF FREE DROP THEN
    INIT-SUBST-LEN SUBST-BUF-LEN !
    INIT-SUBST-LEN CHARS ALLOCATE THROW SUBST-BUF !
    SUBST-BUF @ 0!
    SUBST-LEN 0!
\    STATE 0!
    #SUBST 1+ TO #SUBST
;
: SUBST> ( -- a u)
    SUBST-DECREASE @ 0 ?DO DROP LOOP
    SUBST-BUF @ ( ASCIIZ>) SUBST-LEN @
    R>
    R> SUBST-DECREASE !
    R> SUBST-SP !
    R> SUBST-LEN !   R>  SUBST-BUF-LEN !
    R> TO SUBST-BUF  2R> SUBST-SRC 2!
    >R
;

: SUBST+  { a u \ newbuf -- }
\    [ DEBUG? ] [IF] ." SUBST+: " a u TYPE CR [THEN]
    u SUBST-BUF-LEN @ SUBST-LEN @ - 1+ >
    IF  SUBST-BUF-LEN @ u + 256 + DUP SUBST-BUF-LEN !
        CHARS ALLOCATE THROW TO newbuf
        SUBST-BUF @ SUBST-LEN @ newbuf ZPLACE
        SUBST-BUF @ FREE THROW
        newbuf SUBST-BUF !
    THEN
    a u SUBST-BUF @ SUBST-LEN @ EOS ZPLACE
    u SUBST-LEN +!
;


: ?EVAL-SUBST-ERROR
    SUBST-IGNORE-ERRORS @ 0=
    IF EVAL-SUBST-ERROR
    ELSE S" %" SUBST+ SUBST+
        EndOfChunk 0= IF S" %" SUBST+ THEN
    THEN
;

USER SUBST-SKIP? \  true - надо пропустить до %[else]% или до %[endif]%

EXPORT
: [if] SP@ >R 1 PARSE ['] EVALUATE CATCH 0=
    IF R@ SP@ - 2 CELLS = \ на стеке 2 числа - предыдущая вершина и флаг
        IF 0= SUBST-SKIP? ! THEN
    ELSE 2DROP THEN
    R> SP!
    S" " ( вставка пустой строки)
\     SUBST-SKIP? @ . CR
;
: [end] S" " ;
: [else] SUBST-SKIP? ON S" " ;

DEFINITIONS

: SEARCH-IN-REST ( a u -- pos ) 
\ если не найдено, то позиция указывает на конец
\ если найдено, то позиция указывает за найденной строкой
    SOURCE-REST 2OVER SEARCH 
    IF
       DROP + NIP SOURCE DROP - 
\        DUP . CR
    ELSE 2DROP 2DROP SOURCE NIP THEN
;

: ?SUBST-COND
    SUBST-SKIP? @ 
    IF
        \ ищем %[else]% и %[endif]% - что раньше встретится, туда и переходим
        S" %[end]%" SEARCH-IN-REST 
        S" %[else]%"  SEARCH-IN-REST 
        MIN >IN ! 
    THEN
    SUBST-SKIP? 0!
;

EXPORT

\ : 5RWORDS  RP@ 5 0 DO CELL+ DUP @ WordByAddr 2* BTYPE CR1 LOOP DROP ; 
: EVAL-SUBST ( a u -- a1 u1)
    STATE @ >R STATE 0!
\     5RWORDS
\    2DUP 2* BTYPE CR1
    SUBST-ERR OFF
\  [ DEBUG? ] [IF] ." EVAL-SUBST START. DEPTH = " DEPTH . CR [THEN]
\  2DUP
  DUP >R S>ZALLOC R> OVER >R
\  DEBUG?  IF ." DEPTH=" DEPTH . ." Subst inp: " 2DUP ." <" TYPE ." >" CR THEN
\    2DUP 2* BTYPE CR1
  <SUBST
  SUBST-SRC 2@ <TIB
  BEGIN
      ?SUBST-COND
      BEGIN                \  ." 1:" TIB >IN @ + #TIB @ >IN @ - TYPE CR
       SUBST-CHAR PARSE      \ ." 2:" 2DUP TYPE CR
       SUBST+
       GetChar
       IF
         SUBST-CHAR =
         IF
            S" %" SUBST+  >IN 1+!
            FALSE
         ELSE TRUE THEN
       ELSE DROP TRUE THEN
      UNTIL
      SUBST-CHAR PARSE DUP \  ." 3:" .S CR
  WHILE
     >IN @ >R SP@ >R
\        ." <" 2DUP TYPE ." >" CR
     2DUP ['] EVALUATE CATCH ?DUP
\ [ DEBUG? ] [IF] DUP IF ." EVAL-SUBST ERROR # " DUP . ."  DEPTH = " DEPTH . CR THEN [THEN]
     IF
        SUBST-ERR !
        \ ERROR
        2DROP RDROP R>
        TIB> SUBST-SRC 2@ <TIB >IN !
        2DUP GETENV 0=
        IF SUBST+ 
        ELSE 2DROP
[ DEBUG? ] [IF]  S" 1" BTYPE CR1 [THEN]
          2DUP ?EVAL-SUBST-ERROR
        THEN
     ELSE
         SP@ R@ ( sp) SWAP - DUP 2 CELLS =
         IF \ вставляем строку
            DROP RDROP SUBST+
         ELSE
         1 CELLS =
         IF \ вставляем число
             RDROP DUP >R ABS S>D <# #S R> SIGN #>
             SUBST+
         ELSE \ ошибка либо больше либо меньше в стеке данных
             R> SP!
[ DEBUG? ] [IF]  S" 2" BTYPE CR1 [THEN]
             SUBST-SRC 2@ ?EVAL-SUBST-ERROR
         THEN THEN
         RDROP
     THEN
     2DROP
  REPEAT
  2DROP
  TIB>
  SUBST>
\  DEBUG? IF ." DEPTH=" DEPTH . ." Subst out: " 2DUP ." <" TYPE ." >" CR THEN

  R> FREE DROP
\ [ DEBUG? ] [IF] ." EVAL-SUBST STOP. DEPTH = " DEPTH . CR [THEN]
\ ." --<" 2SWAP TYPE ." >--" CR
    R> STATE !
;

: EVAL-SUBST/ie ( a u -- a1 u1)
    SUBST-IGNORE-ERRORS @ >R
    SUBST-IGNORE-ERRORS ON
    EVAL-SUBST
    R> SUBST-IGNORE-ERRORS !
;

\ : S! ( a u a1 -- ) >R S>ZALLOC R> ! ;

CREATE <CRLFCRLF> 13 C, 10 C, 13 C, 10 C,
\ CREATE <CRLF> 13 C, 10 C,

\ : CRLF <CRLF> 2 ;
: 2CRLF <CRLFCRLF> 4 ;
: crlf CRLF ;

CREATE QUOT 1 C, CHAR " C, 0 C, \ "
: QUOTE QUOT COUNT ;
: PERCENT S" %" ;

: esPICK ( n1 -- n2 )
    DUP 1+ DUP SUBST-DECREASE @ > IF SUBST-DECREASE ! ELSE DROP THEN
    CELLS SUBST-SP @ + @
;

: esPICKS ( n -- a u ) DUP esPICK SWAP 1- esPICK ;

;MODULE

