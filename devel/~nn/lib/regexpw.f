\ $Id: regexpw.f,v 1.6 2013/02/26 10:37:38 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-02-24 15:01

MODULE: REGEXP-MODULE

WINAPI: re_new regexpw.dll
WINAPI: re_free regexpw.dll
WINAPI: re_set regexpw.dll
WINAPI: re_start regexpw.dll
WINAPI: re_next regexpw.dll
WINAPI: re_stop regexpw.dll
WINAPI: re_error regexpw.dll
WINAPI: re_set_pos_moves regexpw.dll

USER RE-DATA

0
CELL -- .pMatches
CELL -- .pwText     \ входной текст
CELL -- .pwRe       \ входной регексп
CELL -- .pRE        \ объект CRegExp регулярного выражения
CELL -- .pDString   \ соотв. .pText динамическая строка (нас не интересует, для внутреннего в dll употребления)
CELL -- .pos        \ позиция после совпадения с образцом, где остановился разбор
CONSTANT /RE-DATA

0 
0x10 CELLS -- .s
0x10 CELLS -- .e
      CELL -- .cMatch
CONSTANT /MATCHES

: RD RE-DATA @ ?DUP 0= IF RE-DATA re_new DROP RE-DATA @ THEN ;

: (Matches) ( rd -- a ) @ ;
: Matches ( -- a ) RD ( .pMatches) @ ;
: (NMatch) ( n rd -- s e) @ >R 0xF AND CELLS R@ .s OVER + @ R> .e ROT + @ ;
: NMatch ( n -- s e ) RD (NMatch) ;
: (MatchCount) ( rd -- n) @ .cMatch @ ;
: MatchCount ( -- n ) RD (MatchCount) ;

: ($RE) ( n rd -- a u)
    >R DUP R@ (MatchCount) <
    IF
        R@ (NMatch) OVER CHARS R@ .pwText @ + SWAP ROT - 
    ELSE DROP S" " THEN
    RDROP
;
: $RE ( n -- a u ) RD ($RE) ;

: $RE: CREATE B, DOES> B@ $RE ;

ALSO FORTH DEFINITIONS

MODULE: RE
DECIMAL
0 $RE: $0          1 $RE: $1            2 $RE: $2          3 $RE: $3
4 $RE: $4          5 $RE: $5            6 $RE: $6          7 $RE: $7
8 $RE: $8          9 $RE: $9            10 $RE: $10        11 $RE: $11
12 $RE: $12        13 $RE: $13          14 $RE: $14        15 $RE: $15
;MODULE

PREVIOUS DEFINITIONS

: (RE-ERR) ( ? rd -- ior ) >R 0= IF R@ re_error 3000 + NEGATE ELSE 0 THEN RDROP ;

: RE-ERR RD (RE-ERR) ;

: (RE-START) ( text u re u1 -- rd ? )
    0 >R RP@ re_new DROP
    R@ re_set R@ (RE-ERR) ?DUP IF 2DROP R> FALSE EXIT THEN
    R@ re_start 0<> 
    R> SWAP
;

: RE-START ( text u1 re u2 -- ?)
    RE-DATA @ IF RD re_free DROP RE-DATA 0! THEN
    RD re_set RE-ERR ?DUP IF 2DROP FALSE EXIT THEN
    RD re_start 0<> 
;

: (RE-NEXT) ( rd -- ? ) re_next 0<> ;
: RE-NEXT ( -- ?) RD re_next 0<> ;
: (RE-STOP) ( rd -- ? ) re_stop 0<> ;
: RE-STOP ( -- ?) RD re_stop 0<> ;

: (RE-ALL) ( a-text u-text a-re u-re xt -- )
    RE-DATA @ >R >R ( xt)
    RE-DATA 0!
    RE-START 
    IF
        BEGIN
            R@ CATCH 
            IF
                TRUE
            ELSE
                RE-NEXT 0=
            THEN
        UNTIL
    THEN
    RE-STOP DROP
    RDROP
    RE-DATA @ ?DUP IF re_free DROP THEN
    R> RE-DATA !
;

EXPORT

: RE-MATCH ( a-text u-text a-re u-re -- ?)
\    [ DEBUG? ] [IF] ." RE: '" 2OVER TYPE ." '~'" 2DUP TYPE ." '=" [THEN]
    RE-START RE-STOP DROP
\    [ DEBUG? ] [IF] DUP . CR [THEN]
;

: RE-MATCH$ ( # a-text u-text a-re u-re -- a u ?)
   RE-START IF $RE TRUE ELSE S" " FALSE THEN
   RE-STOP DROP
;


: RE-ALL 
    POSTPONE [NONAME 
    ALSO RE
    ; IMMEDIATE
: ;RE-ALL POSTPONE NONAME] POSTPONE (RE-ALL) 
    PREVIOUS
; IMMEDIATE

: RE-COMPARE ( a u re u-re -- ? )
    0 >R RP@ re_new DROP
    FALSE R@ re_set_pos_moves DROP
    R@ re_set R@ (RE-ERR) THROW
    R> OVER >R >R
    R@ re_start 0<> 
    0 R@ (NMatch)
    SWAP - ( ? len)
    R> R> ( ? len rd u ) ROT = 
    SWAP re_free DROP
    AND
;

: RE-REPLACE { a u a-new u-new a-re u-re \ rd start-pos vs is-vars -- a1 u1 }
    RE-DATA @ TO rd RE-DATA 0!
    a-new u-new S" {" SEARCH NIP NIP TO is-vars
    a u a-re u-re RE-START
    IF
        AT vs u VS-ALLOC
        0 TO start-pos
        BEGIN
            0 NMatch ( s e ) 
            a start-pos CHARS + ( s e a ) ROT start-pos - AT vs VS+!
            TO start-pos
            a-new u-new is-vars IF ALSO RE STR-EVAL PREVIOUS THEN
            AT vs VS+!
            RE-NEXT 0=
        UNTIL
        a start-pos CHARS + u start-pos - AT vs VS+!
        AT vs VS@ S>TEMP
        AT vs VS-FREE
    ELSE
        a u
    THEN
    RE-DATA @ re_free DROP
    rd RE-DATA !
;

: WC|RE-COMPARE ( a1 u1 amask umask -- ?)
    ?DUP
    IF
        OVER C@ [CHAR] / =
        IF RE-COMPARE ELSE WC-COMPARE THEN
    ELSE
        DROP 2DROP FALSE
    THEN
;

;MODULE

\EOF

: TEST4
    S" xxxxhttp://xx.yy.com/zz/yy/aa.zipcbcbcbcftp://xx.yy.com/zz/yy/aa.rareieruiywuywi" 
    ." text=" 2DUP TYPE CR
    S" '{$2}'<->'{$1}'"
    ." subst=" 2DUP TYPE CR
    S" /(http|ftp):\/\/[^ ]+?\.(zip|rar|gz|bz2|tar)/"
    ." re=" 2DUP TYPE CR
    ." res="
    RE-REPLACE TYPE CR
;

TEST4

\ EOF

: TEST1
    S" xxxxhttp://xx.yy.com/zz/yy/aa.zipcbcbcbcftp://xx.yy.com/zz/yy/aa.rareieruiywuywi" 
    ." text=" 2DUP TYPE CR
    S" /(http|ftp):\/\/[^ ]+?\.(zip|rar|gz|bz2|tar)/"
    ." re=" 2DUP TYPE CR
\    S" this is expression"
\    S" /\S+/"
    RE-ALL
        ." match=<" $0 TYPE ." >" CR
    ;RE-ALL
;

TEST1

: TEST2
    S" xxxxhttp://xx.yy.com/zz/yy/aa.zipcbcbcbcftp://xx.yy.com/zz/yy/aa.rareieruiywuywi" 
    S" /(http|ftp):\/\/[^ ]+?\.(zip|rar|gz|bz2|tar)/"
    RE-MATCH
    IF 
        RE.$0 TYPE CR 
        RE.$1 TYPE CR 
        RE.$2 TYPE CR 
    THEN
;

TEST2

: TEST3 DUP 100 / >R
    BEGIN 1- ?DUP WHILE
        S" xxxxhttp://xx.yy.com/zz/yy/aa.zipcbcbcbcftp://xx.yy.com/zz/yy/aa.rareieruiywuywi" 
        S" /(http|ftp):\/\/[^ ]+?\.(zip|rar|gz|bz2|tar)/"
        RE-ALL
            $0 2DROP
        ;RE-ALL
        DUP R@ MOD 0= IF ." ." THEN
    REPEAT
    RDROP
    CR
;

\ 1000 TEST3

: t ( a1 u1 a2 u2 -- ) 2OVER ." <" TYPE ." >~=<" 2DUP TYPE ." > = " RE-COMPARE . CR ;

S" this is several words" S" /(\S+\s*){4}/" t
