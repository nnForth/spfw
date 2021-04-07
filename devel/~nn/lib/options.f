\ $Id: options.f,v 1.16 2013/02/23 16:25:44 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2005-02-16 10:06

REQUIRE S>ZALLOC ~nn/lib/string.f
REQUIRE AppendNode ~nn/lib/list.f
REQUIRE FILE ~nn/lib/subst.f
REQUIRE S>NUM ~nn/lib/number.f

VOCABULARY CL-OPTIONS

MODULE: OPTIONS-MODULE

VARIABLE last-par-xt
\ 
\ BODY          cur-value
\ BODY+CELL     TOXT
\ BODY+CELL+CFL def-value
\ BODY+CELL+CFL+CELL DEF-TO-STRING-XT
\ BODY+CELL+CFL+CELL+CFL CUR-VALUE-TO-STRING-XT
\ [xxxxx][vvvv][xxxxx][vvvv][xxxxx][xxxxx]
\ [CFA  ][VAL ][TOXT ][DEF ][DEF2S][VAL2S]
: CREATE-PAR  ( xt-def2string to-xt -- ) 
    CREATE LATEST NAME> last-par-xt ! 0 , COMPILE, 
    0 , ( default value) 
    COMPILE, ( xt-def2string)
    COMPILE, ( xt-val2string)
;
: SPAR \ строковый параметр, возвращает строку в виде ( -- a u)
    [NONAME R> [ CFL 3 * 2 CELLS + ] LITERAL - @AZ NONAME]  \ val-to-string
    [NONAME R> [ CFL CELL+ ] LITERAL - @AZ NONAME]  \ def-to-string
    [NONAME S>ZALLOC R> [ CFL CELL+ ] LITERAL - ! NONAME] CREATE-PAR
    DOES> @AZ ;

: @LSPAR>S ( a-par -- a u ) @ ?DUP IF S" ," ROT LIST-JOIN ELSE S" " THEN ;
: LSPAR \ список строковых параметров, возвращает адрес списка
    [NONAME R> [ CFL 3 * 2 CELLS + ] LITERAL - @LSPAR>S NONAME]  \ val-to-string
    [NONAME R> [ CFL CELL+ ] LITERAL - @LSPAR>S NONAME]
    [NONAME ( a u )
            R> [ CFL CELL+ ] LITERAL - ( a u list) >R
            2DUP R@ StrInList? 0= IF S>ZALLOC R@ AppendNode ELSE 2DROP THEN
            RDROP
        NONAME] CREATE-PAR
;

: @NPAR>S ( a -- a u) BASE @ >R @ N>S R> BASE ! ;
: NPAR \ числовой параметр, возвращает число
    [NONAME R> [ CFL 3 * 2 CELLS + ] LITERAL - @NPAR>S NONAME]  \ val-to-string
    [NONAME R> [ CFL CELL+ ] LITERAL - @NPAR>S NONAME]
    [NONAME R> [ CFL CELL+ ] LITERAL - ! NONAME] CREATE-PAR
    DOES> @  ;
: @BPAR>S ( a -- a u ) @ IF S" true" ELSE S" false" THEN ;
: BPAR \ логический параметр
    [NONAME R> [ CFL 3 * 2 CELLS + ] LITERAL - @BPAR>S NONAME]  \ val-to-string
    [NONAME R> [ CFL CELL+ ] LITERAL - @BPAR>S NONAME]
    [NONAME 0<> R> [ CFL CELL+ ] LITERAL - ! NONAME] CREATE-PAR
    DOES> @  ;

VECT get-par ' get-string0 TO get-par

VARIABLE parXT

: >XTTO >BODY CELL+ ;

: -SOPTION ( a u --)
    GET-CURRENT >R ALSO CL-OPTIONS DEFINITIONS 
    SCREATE last-par-xt @ DUP IF >XTTO THEN , 
    0 , \ флаг. если ИСТИНА, то значит данная опция (ключ) вызывался, т.е. не знач. по умолчанию.
    PREVIOUS R> SET-CURRENT 
;
: -OPTION ( -- ) PARSE-NAME -SOPTION ;
: >OPT-INVOKED >BODY CELL+ ;
: OPT-INVOKED ( a -- ) DUP @ parXT ! CELL+ 1+! ;
: -SPAR ( -- )
    -OPTION \ преобразуем в TO-XT
    DOES> OPT-INVOKED
        get-par
        ?DUP 
        IF
            OVER C@ [CHAR] @ =
            IF 1 /STRING FILE THEN
            parXT @ EXECUTE
        ELSE DROP THEN
;

: -NPAR ( -- )
    -OPTION
    DOES> OPT-INVOKED
        get-par
        ?DUP 
        IF
            OVER C@ [CHAR] @ =
            IF 1 /STRING FILE THEN
            S>NUM
            parXT @ EXECUTE
        ELSE DROP THEN
;

: -SBPAR ( a u -- )
    -SOPTION
    DOES> 
        OPT-INVOKED  
        TRUE parXT @ EXECUTE
;

: -SBPAR- ( a u -- )
    -SOPTION
    DOES> OPT-INVOKED FALSE parXT @ EXECUTE
;

: -SBPAR= ( a u -- )
    -SOPTION
    DOES> 
        OPT-INVOKED 
        get-string S>BOOL parXT @ EXECUTE
;


EXPORT
: OPT-INVOKED? ( xt-adr -- ?) >OPT-INVOKED @ 0<> ;
PRIVATE

: -LSPAR ( -- )
    -OPTION
    DOES> 
        OPT-INVOKED
        parXT @ DUP CFL + @ SWAP CELL - @ = \ default?
        IF parXT @ CELL - 0! THEN
        get-par
        ?DUP 
        IF
            OVER C@ [CHAR] @ =
            IF 1 /STRING \ 2DUP TYPE CR
                ['] <PRE> USER-BEHAVIOR >R
                [NONAME
                    1 PARSE \ 2DUP TYPE CR
                    parXT @ EXECUTE
                NONAME] TO <PRE>
                ['] INCLUDED CATCH IF 2DROP THEN
                R> TO <PRE>
            ELSE parXT @ EXECUTE THEN
        ELSE DROP THEN
;
: last-par! DUP last-par-xt @ >BODY DUP >R ! 
    R> CELL + CFL + ( пропускаем TOXT) ! ;
: ?default-string get-string ?DUP IF HERE CHAR+ last-par! S", 0 C, ELSE DROP THEN ;
: EVALUATE=NUM DEPTH 2- >R EVALUATE DEPTH R> - 1 <> ABORT" invalid default numerical value of NPAR:" ;
: ?default-number get-string ?DUP IF EVALUATE=NUM last-par! ELSE DROP THEN ;
: ?default-bool   get-string ?DUP IF S>BOOL last-par! ELSE DROP THEN ;
: ?default-list   get-string ?DUP IF S" ," SPLIT>LIST SLIST, last-par! ELSE DROP THEN ;
EXPORT
: SPAR: \ parname optionname 
    SPAR -SPAR ?default-string ;
: LSPAR: \ parname optionname 
    LSPAR -LSPAR ?default-list ;
: NPAR: \ parname optname
    NPAR  -NPAR ?default-number ;
: BPAR: \ parname optname optname-
    BPAR PARSE-NAME 
    2DUP          -SBPAR
    2DUP F" {s}-" -SBPAR- 
         F" {s}=" -SBPAR=
    ?default-bool ;

: -OPTION: ( -- ) 
    last-par-xt 0!
    -OPTION
    ]
    HIDE
    DOES> 
        DUP OPT-INVOKED
        2 CELLS + >R
;
: CL-CLEAR-INVOKED
    ALSO CL-OPTIONS CONTEXT @ 
    BEGIN @ ?DUP WHILE
        DUP NAME> >OPT-INVOKED OFF
        NAME>L
    REPEAT
    PREVIOUS
;
WARNING @ WARNING 0!
: SAVE
    \ очистить флаг вызова опций
    CL-CLEAR-INVOKED
    SAVE
;
WARNING !

;MODULE

REQUIRE \EOF ~nn/lib/eof.f

\EOF

.( depth1=) DEPTH . CR
SPAR: OutPath -o "defaul value of string"
OutPath TYPE CR
LSPAR: InPath -i
NPAR: VerDepth -n
BPAR: Quiet -q 
SPAR: NoInvok -noinv
.( depth2=) DEPTH . CR
: test
    1 PARSE EVALUATE
    ." out: " OutPath TYPE CR
    [NONAME ." in: " NodeValue ASCIIZ> TYPE CR NONAME] InPath DoList
    ." Depth" VerDepth . CR
;
: i. [NONAME ." in: " NodeValue ASCIIZ> TYPE CR NONAME] InPath DoList ;
\ test -i "in1\path" -i in2\path -i "@e:\tmp\in.txt" -o out\path 
DEPTH . CR
ALSO CL-OPTIONS
-o "testpath1"
OutPath TYPE CR
-o "testPATH2"
OutPath TYPE CR
DEPTH . CR
-i "in1\path" -i in2\path -i "@E:\tmp\in.txt"
i.
-n 1000 VerDepth .
-n 2000 VerDepth .
-n 3000 VerDepth . CR
4000 TO VerDepth VerDepth . CR
S" out\path\thru\to" TO OutPath OutPath TYPE CR
-q Quiet . -q- Quiet . CR
AT Quiet DUP . @ .
' Quiet . CR
' -i OPT-INVOKED? . CR
' -noinv OPT-INVOKED? . CR
\ BYE
