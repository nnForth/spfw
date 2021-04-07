REQUIRE D0<> lib/ext/double.f

DECIMAL
: DOUBLE>S ( d - a u) DUP >R DABS <# #S R> SIGN #> ;
: N>S ( u -- addr u)  S>D DOUBLE>S ;
: NB>S ( n base -- a u )
     BASE @ >R BASE !
     N>S ( или DUP ABS S>D <# #S ROT SIGN #>)
     R> BASE ! ;
: N>H 16 NB>S ;

: S>DOUBLE ( a u -- d )
    BASE @ >R
    DUP
    IF OVER C@ [CHAR] - = DUP >R
       IF 1 /STRING THEN R> ELSE FALSE THEN >R
    2DUP 2 MIN S" 0x" COMPARE 0= IF 2 /STRING HEX THEN
    0 0 2SWAP >NUMBER 2DROP
    R> IF DNEGATE THEN 
    R> BASE !
;

: S>NUM ( a u -- n) S>DOUBLE D>S ;

: ?# 2DUP D0<> IF # THEN ;

CHAR ' VALUE MILI-SEPARATOR
: D>0,000 ( d -- a u)
    DUP 0< >R DABS
    <#  2DUP D0= IF # 
        ELSE
            BEGIN
                3 0 DO ?# LOOP
                2DUP D0<> DUP IF MILI-SEPARATOR ?DUP IF HOLD THEN THEN
                0=
            UNTIL
        THEN
        R> SIGN
    #>
;
: DM. D>0,000 TYPE SPACE ;
: M. S>D DM. ;
