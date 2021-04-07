REQUIRE SH:M:S>Sec ~nn/lib/win/sys/time.f

: NOTFOUND ( a u -- )
\    ." !!!!!" CR
    2DUP S" :" SEARCH NIP NIP 
    IF
        SH:M:S>Sec
        POSTPONE LITERAL        
    ELSE
        NOTFOUND
    THEN
;

: (T.) ( n -- au)
    <# 60 /MOD SWAP S>D # # [CHAR] : HOLD 2DROP
       60 /MOD SWAP S>D # # [CHAR] : HOLD 2DROP
                    S>D # # #> 
;
: T. (T.) TYPE SPACE ;
: MIN2SEC 60 * ;

S" timecalc.exe" SAVE
BYE
