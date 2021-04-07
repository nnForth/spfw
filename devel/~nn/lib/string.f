[IFDEF] STRING-MODULE
    \EOF
[THEN]
REQUIRE { lib/ext/locals.f
REQUIRE S>NUM ~nn/lib/number.f
REQUIRE CASE lib/ext/case.f
REQUIRE AppendNode ~nn/lib/list.f

MODULE: STRING-MODULE
: SUBST-ESCAPES-TO-BUF ( a u a1 \ pos len -- a2 u2)
    DUP >R >R
    BEGIN ?DUP WHILE
      OVER C@ DUP [CHAR] \ =
      IF DROP 1 /STRING OVER C@
        CASE
          [CHAR] n OF 0x0A ENDOF
          [CHAR] r OF 0x0D ENDOF
          [CHAR] t OF 0x09 ENDOF
          [CHAR] q OF [CHAR] " ENDOF
          [CHAR] ' OF [CHAR] " ENDOF
          DUP [CHAR] 0 [CHAR] 9 1+ WITHIN
          IF DROP
             BASE @ >R
             2DUP 2 MIN S" 0x" COMPARE 0= IF 2 /STRING HEX THEN
             0 0 2SWAP 2DUP TYPE CR >NUMBER 2SWAP D>S
             R> BASE !
          THEN DUP
        ENDCASE
      THEN
      R@ C! R> CHAR+ >R
      1 /STRING
    REPEAT
    DROP 0 R> C!
    R> ASCIIZ>
;

EXPORT
: _ZLITERAL-CODE R> COUNT OVER SWAP EOS CHAR+ >R ;
: SUBST-ESCAPES DUP 1+ CHARS TEMP-ALLOC SUBST-ESCAPES-TO-BUF ;

: ZLITERAL ( a u -- )
\  SUBST-ESCAPES
  STATE @ IF
             POSTPONE _ZLITERAL-CODE
             S", 0 C,
          ELSE
             OVER SWAP EOS0!
          THEN
; IMMEDIATE

: Z" [CHAR] " PARSE POSTPONE ZLITERAL ; IMMEDIATE   \ "

: ZPLACE ( a u buf -- )   SWAP 2DUP EOS0! CMOVE ;    
: STORE ( a u buf -- buf+uchars ) 2DUP >R >R SWAP CMOVE R> CHARS R> + ;
: BSTORE ( a u buf -- buf+u )     2DUP 2>R SWAP BMOVE 2R> + ;
: ZSTORE ( a u buf -- buf+uchars ) STORE 0 OVER C! ;
: ZCOMPARE ( z1 z2 -- n) SWAP ASCIIZ> ROT ASCIIZ> COMPARE ;
: +ZPLACE ( a u buf -- )  ASCIIZ> EOS ZPLACE ;    
: ZAPPEND ( az1 az2 --) SWAP ASCIIZ> ROT +ZPLACE ;
: ZTYPE ASCIIZ> TYPE ;
: S>ZALLOC ( a u -- a1)
     DUP 1+ CHARS ALLOCATE THROW >R
     R@ ZPLACE 
     R>
;
: S>CALLOC ( a u -- a1) DUP 2+ CHARS ALLOCATE THROW >R R@ PLACE0 R> ;

\ You should free memory after this operation
: S>SZ ( a u -- a1 u) DUP >R S>ZALLOC R> ;

: S+ ( a1 u1 a2 u2 -- a3 u3)
    2OVER NIP OVER + 1+ CHARS ALLOCATE THROW >R
    2SWAP R@ ZPLACE
    R@ +ZPLACE R> ASCIIZ>
;

: S"" S" " ;

: @AZ @ ?DUP IF ASCIIZ> ELSE S"" THEN ;

: SZ", ( a u -- ) ( SUBST-ESCAPES) HERE SWAP DUP CHARS ALLOT CMOVE 0 C, ;
: Z", ( a --) ASCIIZ> SZ", ;
: S>ALLOTZ ( a u -- az) HERE >R SZ", R> ; 

: _ALITERAL-CODE R> COUNT 2DUP + 1+ >R ;
: CMOVEB ( a1 a2 u -- ) ROT TUCK SWAP EOS SWAP ?DO I C@ OVER B! 1+ 1 CHARS +LOOP DROP ;
: SA", ( a u ) DUP W, HERE OVER ALLOT SWAP CMOVEB ;
: ALITERAL ( a u -- )
   SUBST-ESCAPES
   STATE @ IF
              POSTPONE _ALITERAL-CODE
              SA", 0 B,
           ELSE
              DUP 1+ TEMP-ALLOC SWAP 2DUP 2>R CMOVEB 2R>
           THEN
 ; IMMEDIATE
 
: SA" [CHAR] " PARSE POSTPONE ALITERAL ; IMMEDIATE      \ "

: S>ZTEMP ( a u - a1)
    DUP 1+ CHARS TEMP-ALLOC ( a u a1)
    DUP >R ZPLACE R>
;
: S>TEMP ( a u - a1 u)
    DUP >R S>ZTEMP R>
;

: UNICODE>-LEN ( a u cp -- len )  >R PAD 0 R> UNICODE> DROP 1+ ;
: >UNICODE-LEN ( a u cp -- len ) >R PAD 0 R> >UNICODE DROP 1+ CHARS ;

: UNICODE>TEMP { a u cp \ buf len -- a1 u }
    a u cp UNICODE>-LEN DUP TO len TEMP-ALLOC TO buf 
    a u buf len cp UNICODE> THROW 
    buf SWAP 2DUP + 0 SWAP B! 
;

: >UNICODETEMP { a u cp \ buf -- a1 u }
    a u cp >UNICODE-LEN TEMP-ALLOC TO buf
    a u buf u cp >UNICODE THROW buf SWAP 2DUP EOS0! ;

: UNICODE>ALLOC { a u cp \ buf len -- a1 u }
    a u cp UNICODE>-LEN DUP TO len ALLOCATE THROW TO buf 
    a u buf len cp UNICODE> THROW 
    buf SWAP 2DUP + 0 SWAP B! ;

: >UNICODEALLOC { a u cp \ buf -- a1 u }
    a u cp >UNICODE-LEN ALLOCATE TO buf
    a u buf u cp >UNICODE THROW buf SWAP 2DUP EOS0! ;

: >ANSITEMP 0 UNICODE>TEMP ;
: ANSI>TEMP 0 >UNICODETEMP ;
: >OEMTEMP 1 UNICODE>TEMP ;
: OEM>TEMP 1 >UNICODETEMP ;

: S>SA 0 UNICODE>TEMP ;
: WZ>AZ ASCIIZ> >ANSITEMP DROP ;
: WZ>OEMZ ASCIIZ> ( 2DUP CHARS DUMP CR) >OEMTEMP DROP ;

: STRING+ ( a1 u1 a2 u2 -- a3 u3)
    2OVER NIP OVER + 1+ CHARS TEMP-ALLOC >R
    2SWAP R@ ZPLACE
    R@ +ZPLACE R> ASCIIZ>
;

: CHAR-STRING ( c n -- a u) SWAP >R DUP 1+ CHARS TEMP-ALLOC SWAP 2DUP R> FILL ;
: BLANK-STRING ( n -- )  BL SWAP CHAR-STRING ;
: ALIGN-LEFT ( a u size -- a1 u1)
    2DUP < 0= IF NIP 
    ELSE OVER - BLANK-STRING STRING+ THEN ;
: ALIGN-RIGHT
    2DUP < 0= IF NIP 
    ELSE OVER - BLANK-STRING 2SWAP STRING+ THEN ;

: get-string ( -- a u)
  BL SKIP 
  GetChar
  IF 
     DUP [CHAR] " =         \ "
     OVER [CHAR] ' = OR
     IF >IN 1+! 
     ELSE DROP BL THEN
  ELSE
     DROP 0
  THEN
  PARSE
\  DUP IF 2DUP + 0 SWAP C! THEN
;

: get-double get-string S>DOUBLE ;
: get-number get-double D>S ;

: number, get-number POSTPONE LITERAL ;

: get-string0 get-string S>TEMP ;
: get-stringz get-string S>ZALLOC ;

DECIMAL

: GET-CHAR ( a1 u1 -- a2 u2 c)
    DUP IF 1- >R COUNT R> SWAP
        ELSE 0 THEN
;
: GET-CHAR2 ( a1 u1 a2 u2 -- a3 u3 a2 u2 c)
    2SWAP GET-CHAR >R 2SWAP R> ;


: ?WC-EXIT0 ( a1 u1 a2 u2 ? --)  IF 2DROP 2DROP RDROP FALSE THEN ;
: ?WC-EXIT1 ( a1 u1 a2 u2 ? --)  IF 2DROP 2DROP RDROP TRUE  THEN ;

: WC-COMPARE ( a1 u1 a2-pat u2-pat -- ?)
    BEGIN  GET-CHAR ?DUP WHILE
       DUP [CHAR] ? = IF DROP GET-CHAR2 DROP ELSE
       DUP [CHAR] * = IF DROP 
                         DUP 0= ?WC-EXIT1
                         BEGIN 
                            2OVER 2OVER RECURSE 0=
                         WHILE 
                            GET-CHAR2 0= ?WC-EXIT0
                         REPEAT 
                         TRUE ?WC-EXIT1
       ELSE
          >R GET-CHAR2 R> CHAR= 0= ?WC-EXIT0
       THEN THEN
    REPEAT
    2DROP NIP 0=
;

: -TEXT ( a1 u1 a2 --n)
    SWAP CHARS OVER + SWAP 
    ?DO COUNT I C@ CHAR-DIFF
        ?DUP IF NIP UNLOOP EXIT THEN
    1 CHARS +LOOP
    DROP 0
;

: ICOMPARE ( a1 u1 a2 u2 --n)
    ROT 2DUP SWAP - >R MIN SWAP -TEXT
    R> OVER 0= IF SWAP THEN DROP
;

: PATH-COMPARE ( a1 u1 a2 u2 -- n)
    ROT 2DUP SWAP - >R MIN 
    0 ?DO ( a1 a2) DUP I CHARS + C@ ROT DUP I CHARS + C@ 
        >R SWAP >R SWAP R> R> 
        DUP [CHAR] / = IF DROP [CHAR] \ THEN
        SWAP DUP [CHAR] / = IF DROP [CHAR] \ THEN
        CHAR-DIFF ?DUP IF NIP NIP UNLOOP RDROP EXIT THEN
      LOOP
    2DROP R>
;
\ ' ICOMPARE ' COMPARE JMP

: ISEARCH ( a1 u1 a2 u2 - a3 u3 ?)
    ?DUP 0=          IF DROP  TRUE  EXIT THEN
    2OVER 2SWAP
    BEGIN 2OVER NIP OVER < 0= WHILE
      2OVER 2OVER ROT DROP SWAP -TEXT 0=
      IF 2DROP 2SWAP 2DROP TRUE EXIT THEN
      GET-CHAR2 DROP
    REPEAT
    2DROP 2DROP FALSE
;

: WC-MATCH ( a1 u1 a2 u2 --?)
    253 MIN DUP CELL+ ALLOCATE THROW >R
    [CHAR] * R@ C! 
    SWAP OVER R@ 1+ SWAP CMOVE
    [CHAR] * OVER R@ + 1+ C!
    R@ SWAP 2+    \ 2DUP TYPE 
    WC-COMPARE              \ SPACE DUP . CR
    R> FREE DROP
;

\ : <TIB ( a u --) R> >IN @ >R #TIB @ >R TIB >R >R SOURCE! ( >IN 0!) ;
\ : TIB> ( --)  R> R> R> SOURCE! R> >IN ! >R ;
: <TIB ( a u -- ) R> SAVE-SOURCE N>R >R SOURCE! ;
: TIB> R> NR> RESTORE-SOURCE >R ;

DECIMAL
{{ vocLocalsSupport
    WARNING @ WARNING OFF
    : <TIB    POSTPONE <TIB  [  7 CELLS ] LITERAL  uAddDepth +! ;; IMMEDIATE
    : TIB>    POSTPONE TIB>  [ -7 CELLS ] LITERAL  uAddDepth +! ;; IMMEDIATE
    WARNING !
}}

: SOURCE-REST SOURCE >IN @ /STRING ;

: ADD2BUF { a u buf len \ cur-len new-len -- buf new-len }
    buf ASCIIZ> TO cur-len DROP
    cur-len u + 1+ DUP len >
    IF
        2* len 2* MAX TO new-len
        buf new-len CHARS RESIZE THROW TO buf
    ELSE
        DROP len TO new-len
    THEN
    a u buf cur-len EOS ZPLACE
    buf new-len
;

\ : STR-SUBST-OLD { a1 u1 a2 u2 a3 u3 \ pos rest buf len -- a4 u4 }
\ a1 - исходная строка, а2 - строка поиска, а3 - строка замены
\     u1 0= IF a1 u1 EXIT THEN
\     u1 TO len
\     a1 TO pos
\     u1 TO rest
\     len CHARS ALLOCATE THROW TO buf  0 buf C!
\     BEGIN
\         pos rest a2 u2 SEARCH
\     WHILE
\        2DUP TYPE CR
\         ( abegin urest -- )
\         rest OVER - pos SWAP buf len ADD2BUF TO len TO buf
\                     a3 u3    buf len ADD2BUF TO len TO buf
\         u2 /STRING ( new-pos new-rest )
\         TO rest TO pos
\     REPEAT
\     buf len ADD2BUF DROP ASCIIZ>
\     SWAP OVER 1+ CHARS RESIZE THROW SWAP
\ ;

: STR-SUBST { a1 u1 a2 u2 a3 u3 \ vs -- a4 u4 }
    u1 0= IF a1 u1 EXIT THEN
    AT vs u1 2* VS-ALLOC vs 0!
    BEGIN 
        a1 u1 a2 u2 SEARCH 
    WHILE
        u1 OVER - a1 SWAP AT vs VS+!
                    a3 u3 AT vs VS+!
        u2 /STRING TO u1 TO a1
    REPEAT
    AT vs VS+!
    AT vs VS@ S>TEMP
    AT vs VS-FREE
;


: STR-CHARS-SUBST { a u a-chars u-chars char -- a u }
    a u CHARS OVER + SWAP
    ?DO
        I C@ SP@ 1 a-chars u-chars 2SWAP SEARCH NIP NIP NIP
        IF char I C! THEN
    1 CHARS 
    +LOOP
    a u
;

: CHAR-SUBST ( a u c1 c2 -- )
    SWAP 2SWAP
    CHARS OVER + SWAP 
    DO
        I C@ OVER = IF DUP I C! THEN
    LOOP
;

: BASCIIZ> ( a -- a u ) DUP 0 >R BEGIN DUP B@ WHILE 1+ R> 1+ >R REPEAT DROP R> ;

: BYTES>S ( a u -- a1 u1)
    BASE @ >R HEX
    1- OVER + 
    <# ?DO I B@ S>D BL HOLD # # 2DROP -1 +LOOP 0 0 #> 
    R> BASE !
;

: ?S" ( ? -- a u)
\ ru: компиляция конструкции IF S" string-to-quote" ELSE S" " THEN 
    STATE @
    IF
        POSTPONE IF
        POSTPONE S"
        POSTPONE ELSE
        POSTPONE S""
        POSTPONE THEN
    ELSE
        IF
            POSTPONE S"
        ELSE [CHAR] " PARSE 2DROP S"" THEN  \ "
    THEN
; IMMEDIATE

: -LEADING  ( a u -- a1 u1)
\ ru: удалить ведущие пробелы (дополнение к -TRAILING)
    BEGIN DUP WHILE
        OVER C@ BL <> IF EXIT THEN
        1 /STRING
    REPEAT
;

: NS-REVERSE ( a1 u1 ... an un n -- an un ... a1 u1 n)
    { n \ sp -- n }
    SP@ TO sp
    n 2/ 0 
    ?DO
        sp I [ 2 CELLS ] LITERAL * + DUP 2@ ROT
        sp n 1- I - [ 2 CELLS ] LITERAL * + SWAP OVER 2@ ROT 2! 2! 
    LOOP
    n
;

: SPLIT>NS { a u a-delim u-delim \ delim-found cnt -- a1 u1 ... an un cnt }
\ ru: разбить строку на подстроки и положить строки в формате a u в стек; строка разбивается по указанной строке разделителю
    BEGIN
        u 
    WHILE
        a u a-delim u-delim SEARCH DUP TO delim-found 0=
        IF 2DROP a u CHARS + 0 THEN
        a OVER u SWAP - AT cnt 1+! 2SWAP
        u-delim /STRING TO u TO a
        u 0= delim-found AND
            IF ( случай, когда в конце стоит разделитель) S" " AT cnt 1+! THEN
    REPEAT
    cnt
    NS-REVERSE
;

: SPLIT>LIST { a u a-delim u-delim \ list delim-found -- list@ }
\ ru: разбить строку на подстроки и создать список из подстрок; строка разбивается по указанной строке разделителю
    0 TO list
    BEGIN
        u 
    WHILE
        a u a-delim u-delim SEARCH DUP TO delim-found 0=
        IF 2DROP a u CHARS + 0 THEN
        a OVER u SWAP - S>ZALLOC AT list AppendNode
        u-delim /STRING TO u TO a
        u 0= delim-found AND
            IF ( случай, когда в конце стоит разделитель) S" " S>ZALLOC AT list AppendNode ( ") THEN
    REPEAT
    list
;

: LIST-JOIN ( a u list@ -- a1 u1)
\ ru: соединить элементы списка строк в одну строку и вставить между элементами указанную в _a u_ строку.
\ не через DoList для того, чтобы не использовать глобальные переменные
    { a-delim u-delim list \ len buf cur-buf -- }
\ cur-buf - это адрес текущего добавления строки, для улучшения произв. в случае длинных строк
    AT list NumNodes ( DUP . CR) \ TO cnt
    DUP 0= IF DROP S" " THEN
    DUP IF 1- THEN u-delim * TO len
    list BEGIN ?DUP WHILE DUP NodeValue ASCIIZ> NIP AT len +! @  REPEAT
    len 1+ CHARS TEMP-ALLOC TO buf
    buf TO cur-buf
    list 
    BEGIN ?DUP WHILE 
        DUP NodeValue ASCIIZ>  \  2DUP ." [" TYPE ." ] "
            cur-buf ZSTORE TO cur-buf
        DUP @ IF a-delim u-delim cur-buf ZSTORE TO cur-buf THEN
        @  
    REPEAT
    buf len \ CR ." <" 2DUP TYPE ." >"
;

: NS-JOIN ( an un ... a1 u1 n a-delim u-delim -- a u )
    { n a-delim u-delim \ buf len -- a u }
    n 0= IF S" " EXIT THEN
    n 1 = IF EXIT THEN
    n 1- u-delim *
    n 0 DO SP@ CELL+ I 2 CELLS * + @ + LOOP
    DUP TO len 1+ CHARS TEMP-ALLOC TO buf 
    buf n 1- 0 ?DO ZSTORE a-delim u-delim ROT ZSTORE LOOP ZSTORE DROP
    buf len
;

: SLIST, ( list@ -- list-in-dict@ ) \ address of first node
\ ru: скомпилировать список строк в словарь; list - адрес первого элемента (Node), а не адрес переменной списка
    0 >R
    \ переворачиваем список, значения в стеке
    0 SWAP BEGIN ?DUP WHILE DUP @ REPEAT
    BEGIN DUP WHILE 
        HERE SWAP NodeValue ASCIIZ> S", 0 C,
        CHAR+ ( пропускаем счётчик)
        HERE ( адрес нового элемента списка)
        R> , SWAP , >R
    REPEAT
    R> 
;

: S>BOOL ( a u -- ? )
\ ru: получить логическое значение по строковому представлению; ? - истина, если строка равна (без учёта регистра) "ON", "YES", "TRUE" или "1", иначе - ложь.
    2DUP S" ON"   ICOMPARE 0= >R
    2DUP S" YES"  ICOMPARE 0= R> OR >R
    2DUP S" TRUE" ICOMPARE 0= R> OR >R
         S" 1"    ICOMPARE 0= R> OR 
;
: get-boolean get-string S>BOOL ;


: SREAD-LINE ( a u -- a1 u1 a2 u2 ? )
\ ru: получить фрагмент текста, ограниченный символами конца строки (CRLF); ? - истина, если текст был не пустым, иначе - ложь, _a2 u2_ - полученный фрагмент, _a u_ - исходный текст, _a1 u1_ - оставшаяся часть текста.
    DUP
    IF
        2DUP CRLF SEARCH 0=
        IF 2DROP 2DUP CHARS + 0 2SWAP
        ELSE 
            2DUP 2>R NIP - 2R> 2 /STRING 2SWAP
        THEN
        TRUE
    ELSE 2DUP FALSE THEN
;
: SGET-CHAR ( a u -- a1 u1 c ?)
    DUP
    IF
        OVER C@ >R 1 /STRING R> TRUE
    ELSE 0 FALSE THEN
;
: SBACK-CHAR ( a u -- a1 u1) 
\ rus: вернуться на символ назад, имеет смысл, если a - не начало строки, иначе будет исключительная ситуация
\ eng: 
-1 /STRING ;
: SPICK-CHAR ( a u -- a u c ?)
    DUP
    IF
        OVER C@ TRUE
    ELSE 0 FALSE THEN
;

: SSKIP-TO-CHAR ( a u c -- a1 u1)
    >R
    BEGIN
        SPICK-CHAR SWAP R@ <> AND 
    WHILE
        1 /STRING
    REPEAT
    RDROP
;

: SSKIP ( a1 u1 c -- a2 u2) 
    >R
    BEGIN
        SPICK-CHAR SWAP R@ = AND
    WHILE
        1 /STRING
    REPEAT
    RDROP
;

: SSKIP-CHARS ( a1 u1 a2 u2 -- a3 u3 )
\ ru: пропустить символы в строке (a1 u1), указанные в строке (a2 u2)
    2>R
    BEGIN
        SPICK-CHAR SWAP SP@ 1 2R@ 2SWAP SEARCH >R 2DROP DROP R>
        AND
    WHILE
        1 /STRING
    REPEAT
    RDROP RDROP
;

HERE 6 C, BL C, 9 C, 10 C, 11 C, 12 C, 13 C,
: SSKIP-WS ( a1 u1 -- a2 u2 )
\ ru: пропустить в строке пробелы, переводы строк и т.д. (skip whitespaces)
    LITERAL COUNT SSKIP-CHARS
;

: SPARSE ( a1 u1 c -- a2 u2 a1 u1-u2 ) 
    >R 2DUP R> SSKIP-TO-CHAR ( a1 u1 a2 u2 )
    2SWAP 2OVER ( a2 u2 a1 u1 a2 u2 )
    NIP - 2>R DUP IF 1 /STRING THEN 2R>
;

: sget-string ( a u -- a1 u1 a2 u2 )
  BL SSKIP 
  SPICK-CHAR
  IF 
     DUP [CHAR] " =         \ "
     OVER [CHAR] ' = OR
     IF >R 1 /STRING R>
     ELSE DROP BL THEN
  ELSE
     DROP 0
  THEN
  SPARSE
;

: CSPLIT>NS ( a u С  -- a1 u1 ... an un n )
\ ru: С работает как завершитель, а не разделитель, т.е. если С попадётся в конце строки, то пустая строка не будет добавлена
\ ru: это отличает работу слова CSPLIT>NS от SPLIT>NS, где строка разделитель работает именно как разделитель
\ ru: связано с особенностью работы SPARSE, исправлять пока не буду
    0 >R >R
    BEGIN 
        ?DUP
    WHILE
        R@ SPARSE 
        2SWAP
        CELL RP+ 1+!
    REPEAT
    DROP RDROP R>
    NS-REVERSE
;


\ : STR-FORMAT-OLD ( ... a u -- a u)
\ обаботка строки вида "xxx {s} yyyy {s} zzzz {n} {x}"
\ вместо {s} подставляется строка из стека, вместо {d} - число со знаком, вместо {x} - 16-е число без знака
\ может, потом добавлю форматирование (выравнивание по границам поля и т.д.)
\ если в в фигурных скобках что-то отличное, от выше перечисленного, то просто пропускается
\     <TIB
\         0 >R 
\         SOURCE NIP 2* RP@ SWAP VS-ALLOC
\         BEGIN EndOfChunk 0= WHILE
\             [CHAR] { PARSE \ 2DUP TYPE CR
\             ?DUP IF RP@ VS+! ELSE DROP THEN
\             EndOfChunk 0= 
\                 IF PeekChar [CHAR] s =
\                     IF DEPTH 1 > IF RP@ VS+! THEN ELSE
\                    PeekChar [CHAR] d =
\                     IF DEPTH 0 > IF BASE @ SWAP DECIMAL N>S RP@ VS+! BASE ! THEN ELSE
\                    PeekChar [CHAR] x =
\                     IF DEPTH 0 > IF BASE @ SWAP HEX 0 DOUBLE>S RP@ VS+! BASE ! THEN ELSE
\                    PeekChar [CHAR] q =
\                     IF [CHAR] " SP@ 1 RP@ VS+! DROP
\                     THEN THEN THEN THEN
\                     [CHAR] } PARSE 2DROP
\                 THEN
\         REPEAT
\         RP@ VS@ S>TEMP
\         RP@ VS-FREE RDROP
\     TIB>
\ ;

: STR-FORMAT ( ... a u -- a u)
\ ru: обаботка строки вида "xxx {s} yyyy {s} zzzz {n} {x}"
\ ru: вместо {s} подставляется строка из стека, вместо {d} - число со знаком, вместо {x} - 16-е число без знака
\ ru: может, потом добавлю форматирование (выравнивание по границам поля и т.д.)
\ ru: если в в фигурных скобках что-то отличное, от выше перечисленного, то просто пропускается
    0 >R 
    RP@ OVER 2* VS-ALLOC
    BEGIN ?DUP WHILE
        [CHAR] { SPARSE \ 2DUP TYPE CR
        ?DUP IF RP@ VS+! ELSE DROP THEN
        DUP
        IF >R DUP C@ SWAP >R
           DUP [CHAR] s =
           IF DROP DEPTH 1 > IF 2 CELLS RP+ VS+! THEN ELSE
           DUP [CHAR] d =
           IF DROP DEPTH 0 > IF BASE @ SWAP DECIMAL N>S 2 CELLS RP+ VS+! BASE ! THEN ELSE
           DUP [CHAR] x =
           IF DROP DEPTH 0 > IF BASE @ SWAP HEX 0 DOUBLE>S 2 CELLS RP+ VS+! BASE ! THEN ELSE
           DUP [CHAR] q =
           IF DROP [CHAR] " SP@ 1 2 CELLS RP+ VS+! DROP ELSE
           DUP [CHAR] b =
           IF DROP [CHAR] { SP@ 1 2 CELLS RP+ VS+! DROP ELSE
               [CHAR] k =
           IF      [CHAR] } SP@ 1 2 CELLS RP+ VS+! DROP ELSE
            THEN THEN THEN THEN THEN THEN 
            R> R>
            [CHAR] } SPARSE 2DROP
        THEN
    REPEAT
    DROP
    RP@ VS@ S>TEMP
    RP@ VS-FREE 
    RDROP
;

: STR-STARTS? ( a u a1 u1 -- ? )
\ ru: Проверить, начинается ли строка (a u) со строки (a1 u1)
    ROT 2DUP > IF 2DROP 2DROP FALSE EXIT THEN
    DROP TUCK COMPARE 0=
;


: F"
    STATE @
    IF POSTPONE S" POSTPONE STR-FORMAT 
    ELSE [CHAR] " PARSE STR-FORMAT THEN ; IMMEDIATE

: #low ( ud1 -- ud2 ) \ 94
\ Делением ud1 на значение BASE выделить одну цифру с конца и
\ добавить ее в буфер форматного преобразования чисел,
\ оставив частное ud2.
\ Исключительная ситуация возникает, если использовать #
\ вне <# и #>, ограничивающивающих преобразование чисел.
  0 BASE @ UM/MOD >R BASE @ UM/MOD R>
  ROT DUP 10 < IF 48 + ELSE 87 + THEN
  HOLD
;


: (FILE) ( addr u cp -- addr1 u1 )
    >R
    R/O OPEN-FILE-SHARED IF DROP S" " RDROP EXIT THEN >R
    R@ FILE-SIZE IF 2DROP S" " R> CLOSE-FILE DROP RDROP EXIT THEN
    D>S DUP TEMP-ALLOC  ( # a -- )
    DUP ROT ( a a # )
    R@ READ-FILE ( a u ior)
    R> CLOSE-FILE DROP
    IF 2DROP S" " RDROP EXIT THEN
    R> >UNICODETEMP 
;

: FILE ( a u -- a1 u1 ) INPUT-ENCODING @ (FILE) ;
: UTF8-FILE ( a u -- a1 u1) CP_UTF8 (FILE) ;

: FILE: BL SKIP 1 PARSE ['] FILE CATCH IF 2DROP S" " THEN ;

: TEXT
    HERE 1024 + 
    DUP
    BEGIN
        REFILL 
        IF SOURCE S" ENDTEXT" COMPARE 0= ELSE TRUE THEN
        0= IF SOURCE ROT ZSTORE CRLF ROT ZSTORE FALSE ELSE TRUE THEN 
    UNTIL
    1 PARSE 2DROP
    ( beg cur )
    OVER - CHAR/ ( a u )
    [COMPILE] SLITERAL
; IMMEDIATE


\ : MACRO(
\ \ usage: MACRO( par1 ... parN ) " {par1} ... "
\ ;

\ PRIVATE
\ расширяющийся буфер
\ для управления буфером выделяются две дополнительных ячейки
\ 0
\ -4 -- extString     \ сама строка
\ -4 -- extCurPos     \ позиция для добавления
\ 0  -- extCurSize    \ текущий размер буфера
\ NEGATE CONSTANT /extBUF
\ 1024 CHARS CONSTANT extBLOCK-SIZE
\ 
\ EXPORT
\ 
\ : extINIT ( v -- ) 
\     extBLOCK-SIZE /extBUF + ALLOCATE THROW /extBUF + DUP >R SWAP ! 
\     0 R@ extCurPos !
\     extBLOCK-SIZE R@ extCurSize !
\     0 R> C!
\     ;
\ : extS+ { a u v -- }
    \ добавление строки в расширяющийся буфер
\     v @ extCurSize @ v @ extCurPos - u 1+ CHARS <
\     IF \ оставшийся размер меньше, чем надо, выделяем сколько надо
\         u CHARS v @ extCurPos @ + extBLOCK-SIZE / 1+ 
\         extBLOCK-SIZE * DUP /extBUF + ALLOCATE THROW /extBUF + >R
\         v @ extCurPos @ R@ extCurPos !
\                         R@ extCurSize !
\         v @             R@ v @ extCurPos @ MOVE
\         v @ /extBUF - FREE DROP
\         R> v !
\     THEN    
    \ всё ок, просто добавляем строку
\     a u v @ v @ extCurPos @ + ZPLACE
\     u CHARS v @ extCurPos @ + v @ extCurPos !
\ ;
;MODULE


\ REQUIRE \EOF ~nn/lib/tools.f
\EOF

: np. ( ... n -- )." nlist=[" 0 ?DO ." <" TYPE ." >" LOOP ." ]" CR ;
: t1 { a u c } a u TYPE ."  CSPLIT>NS by '" c EMIT ." ' :" a u c CSPLIT>NS  np. ; 
S" .:path1:path2:path3" CHAR : t1
S" ::xxxx:yyyy:::zzzz::" CHAR : t1 
S" 1111:2222:3333:4444:5555:" CHAR : t1 
S" 1111:2222:3333:4444" CHAR : t1 
S" 1111:" CHAR : t1 
S" :::" CHAR : t1
S" " CHAR : t1
: t2 { a u a1 u1 } a u TYPE ."  SPLIT>NS by '" a1 u1 TYPE ." ' :" a u a1 u1 SPLIT>NS  np. ; 
S" .:path1:path2:path3" S" :" t2
S" ::xxxx:yyyy:::zzzz::" S" :" t2 
S" 1111:2222:3333:4444:5555:" S" :" t2
S" 1111:2222:3333:4444" S" :" t2
S" 1111:" S" :" t2
S" :::" S" :" t2
S" " S" :" t2

: t3 { a u a1 u1 } a u TYPE ."  SPLIT>NS by '" a1 u1 TYPE ." ' : JOIN with ; =[" a u a1 u1 SPLIT>NS S" ;" NS-JOIN TYPE ." ]" CR  ; 
S" .:path1:path2:path3" S" :" t3
S" ::xxxx:yyyy:::zzzz::" S" :" t3 
S" 1111:2222:3333:4444:5555:" S" :" t3
S" 1111:2222:3333:4444" S" :" t3
S" 1111:" S" :" t3
S" :::" S" :" t3
S" " S" :" t3

\ S" ::xxxx:yyyy:::zzzz::" CHAR : SPLIT>LIST p-list ! p. S" , " p-list @ LIST>JOIN TYPE CR
\ S" xxxx:yyyy:zzzz" S" :" SPLIT>LIST p-list ! p. S" , " p-list @ LIST>JOIN TYPE CR

\EOF

\ : tfo 2DUP TYPE ."  -> " STR-FORMAT-OLD TYPE CR ;
: tf 2DUP TYPE ."  -> " STR-FORMAT TYPE CR ;
S" STR1" S" STR2" S" STR3" 0x7FF -20 S" number={d} hex={x} str3={s} str2={s} str1={s} xz={z}" tf
S" STR3" 0x7FF -20 S" number={d} hex={x} str3={s} str2={s} str1={s} xz={z}" tf
\ S" STR1" S" STR2" S" STR3" 0x7FF -20 S" number={d} hex={x} str3={s} str2={s} str1={s} xz={z}" tfo
\ S" STR3" 0x7FF -20 S" number={d} hex={x} str3={s} str2={s} str1={s} xz={z}" tfo

\EOF

VARIABLE hList
: test
    ." test:" CR
    S" word1,word2,word3,word4" S" ," SPLIT>LIST SLIST, hList !
    [NONAME NodeValue ASCIIZ> TYPE CR NONAME] hList DoList
;
test

\EOF

VARIABLE p-list
: p. [NONAME NodeValue ASCIIZ> ." <" TYPE ." >" NONAME] p-list DoList ;
: t1 2OVER TYPE ." '" 2DUP TYPE ." ' SPLIT:" SPLIT>LIST p-list ! p. CR ; 
S" .:path1:path2:path3" S" :" t1
S" ::xxxx:yyyy:::zzzz::" S" :" t1 
S" ::xxxx:yyyy:::zzzz::" S" :" SPLIT>LIST p-list ! p. S" , " p-list @ LIST>JOIN TYPE CR
S" xxxx:yyyy:zzzz" S" :" SPLIT>LIST p-list ! p. S" , " p-list @ LIST>JOIN TYPE CR
S" " S" :" SPLIT>LIST p-list ! p. S" , " p-list @ LIST>JOIN TYPE CR
\EOF
: t 2>R 2>R 2DUP TYPE SPACE 2R> 2DUP TYPE ." ->" 2R> 2DUP TYPE CR STR-SUBST TYPE CR ;
: test
\    S" xxxxx'zzzzz'eeeeee'" S" '" S" *" t
    S" xxxxxYYzzzzYYYzzzzz" S" YY" S" |------------|" t
;
test


