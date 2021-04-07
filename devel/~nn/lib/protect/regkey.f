REQUIRE ICOMPARE ~nn/lib/string.f
REQUIRE CEZ: ~nn/lib/protect/cipher.f
REQUIRE EVAL-SUBST ~nn/lib/subst.f
REQUIRE CREATION-TIME-OF-FILE ~nn/lib/win/io/file.f
REQUIRE GET-REG ~nn/lib/win/registry.f

VARIABLE RK
0 VALUE RK?
VARIABLE ProgNAME 0 ,
0 VALUE PROG?
0 VALUE LastW
0 VALUE xUR?
0 VALUE td1
0 VALUE td1'
0 VALUE td2
0 VALUE td3
0 VALUE tdd1
0 VALUE tdd1'
0 VALUE tdd2
0 VALUE tdd3
VARIABLE UNm

0 VALUE R-DATE

CEZ: MAKE-R-P ( addr u -- a)
    256 ALLOCATE THROW >R
    S" HKEY_LOCAL_MACHINE\SOFTWARE\nnSoft\" R@ ZPLACE   \ "
\    2DUP TYPE CR
    R@ +ZPLACE
    S" \@" R@ +ZPLACE
    R> 
;CEZ

: DATE-VALUE ( -- addr len)
    CUR-DATE  S>D
    <#  0 HOLD #S #> 1-
;

CEZ: ADD-R-D ( S" progname" --)
    [NONAME
    BASE @ >R DECIMAL
    MAKE-R-P >R
    PAD 0! PAD R@ ASCIIZ> ['] GET-REG CATCH PAD C@ 0= OR
    IF 2DROP DROP
        R@ ASCIIZ> DATE-VALUE REG-SZ
        CUR-DATE TO R-DATE
    ELSE
        PAD ASCIIZ> S>NUM TO R-DATE
    THEN
    R> FREE DROP
    R> BASE !
    NONAME] CATCH IF 2DROP THEN
;CEZ

CEZ: RKS ( a u -- sum )  
    PAD 256 + OVER 0 UNICODE> THROW PAD 256 + SWAP
\    2DUP DUMP CR
    0 ROT ROT OVER + SWAP ?DO I B@ + LOOP ( DUP . CR) ;CEZ

CEZ: kfil  S" %ModuleDirName%nn.key" EVAL-SUBST ;CEZ
CEZ: kfil2-1 S" %ModuleDirName%INSTALL.LOG" EVAL-SUBST ;CEZ
CEZ: kfil2-2 S" %ModuleDirName%uninstall.exe" EVAL-SUBST ;CEZ
CEZ: kfil3 S" %ModuleDirName%." EVAL-SUBST ;CEZ
\ CEZ: kfil S" %ModuleDirName%nn.key" EVAL-SUBST ;CEZ

CEZ: GRKF  1 WORD COUNT LastW PLACE LastW COUNT RKS RK +! ;CEZ
CEZ: xUSER1 S" xUSSR регистрация" EVAL-SUBST ;CEZ
CEZ: xUSER2 S" xUSSR pегистpация" EVAL-SUBST ;CEZ
CEZ: xUSER3 S" xUSSR registration" EVAL-SUBST ;CEZ
CEZ: FNCUO S" Зарегистрирован только для некоммерческого использования%crlf%Registered for non-commercial use only"
    EVAL-SUBST ;CEZ
CEZ: xUR12? ( a u -- ?)
    2DUP xUSER1 COMPARE 0= >R
    2DUP xUSER2 COMPARE 0= >R
         xUSER3 COMPARE 0= R> OR R> OR
;CEZ
CEZ: Prog:
    FALSE TO RK? RK 0!
    GRKF
    LastW COUNT     \ 2DUP TYPE CR
    ProgNAME 2@     \ 2DUP TYPE CR
     ICOMPARE 0=    \ DUP . CR
    TO PROG?
;CEZ

: EMl: GRKF ;
: UName: GRKF LastW COUNT 2DUP S>ZALLOC UNm ! xUR12? TO xUR? ;
: DR: GRKF ;
: NumCopy: GRKF ;
CEZ: ReK: NextWord 0. 2SWAP >NUMBER 2DROP D>S  RK @ - 0= TO RK? 
            RK? 0= IF UNm 0! THEN
;CEZ

CEZ: >RKNUM ( a u - u1)
    BASE @ >R
    36 BASE !
    0. 2SWAP >NUMBER 2DROP D>S
    R> BASE !
;CEZ

CEZ: PRE-RK
    STATE 0!
    PAD 0! 0
    BEGIN BL WORD DUP C@ WHILE
       COUNT >RKNUM OVER CELLS PAD + !
       1+
    REPEAT
    DROP
    CELLS PAD + 0!
    PAD BASCIIZ> \ 2DUP DUMP CR
    PAD 128 + OVER 0 >UNICODE THROW PAD 128 + SWAP \ 2DUP TYPE CR
    ['] EVALUATE CATCH IF 2DROP THEN
    PAD 100 ERASE
;CEZ

CEZ: RKL ( addr u -- ?)
    LastW 0= IF 128 ALLOCATE THROW TO LastW THEN
    ProgNAME 2!
    RK 0! FALSE TO RK? FALSE TO PROG?
    ['] PRE-RK TO <PRE>
    kfil ['] INCLUDED CATCH IF 2DROP THEN
    ['] NOOP TO <PRE>
 \   RK? . CR
    RK? PROG? AND \ DUP
;CEZ



VARIABLE Ired

: CUR-DATE-OLD Year@ 12 * Mon@ 1- + 31 * Day@ + ;

CEZ: draz ( n -- ? )
\ истина - всё хорошо
\ n - это разница между текущей датой и указанной
\ должна быть больше или равна 0 и меньше или равно 30
\    DUP .
    DUP 0< SWAP 30 > OR 0=
;CEZ

CEZ: fDTEST ( -- ?)
    CUR-DATE R-DATE       DUP TO td1 DATE- DUP TO tdd1 draz  
    CUR-DATE-OLD          DUP TO td1' R-DATE - DUP TO tdd1' draz OR       \  DUP .

    CUR-DATE 
        kfil2-1 EXIST? IF kfil2-1 ELSE kfil2-2 THEN
        CDATE-OF-FILE DUP TO td2 DATE- DUP TO tdd2 draz AND               \  DUP .
    CUR-DATE kfil3 CDATE-OF-FILE DUP TO td3 DATE- DUP TO tdd3 draz AND    \  DUP . CR
\    CR
;CEZ

CEZ: RK&DTest ( a u -- )
    2DUP 2>R ADD-R-D
    Ired OFF
    2R> RKL 0=
    IF
        fDTEST 0= Ired !
    THEN
;CEZ

CEZ: rdates
    S" %td1%:%tdd1% %td1'%:%tdd1'% %td2%:%tdd2% %td3%:%tdd3%" EVAL-SUBST
;CEZ

