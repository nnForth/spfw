\ HERE 1+ C" %WW% %DD%.%MMM%.%YYYY% %hh%:%mm%" ", 0 C, LogTime !

VARIABLE LogPath
VARIABLE LogFile
VARIABLE LogTime 
VARIABLE LogLevel
1 LogLevel !

: log_path: get-string EVAL-SUBST       S>ZALLOC LogPath ! ;

: -ll get-number LogLevel ! ;
: log_level: -ll ;
: log_time: get-string S>ZALLOC LogTime ! ;

: xthh:mm:ss ( xt -- a u)
    ['] EXPLOTABLE-TIME USER-BEHAVIOR >R
    TO EXPLOTABLE-TIME 0 0
    <# ss HOLDS [CHAR] : HOLD mm HOLDS [CHAR] : HOLD hh HOLDS #> 
    R> TO EXPLOTABLE-TIME  ;
: FT>hh:mm:ss ( ft -- ) 
    ftBUF 2!
    ['] ftBUF@ xthh:mm:ss ;

HERE 0 C, LogTime !

: LOG-TIME LogTime @ ASCIIZ> EVAL-SUBST ; 

: LL-LABEL ( ll -- a u )
    CASE
    0 OF S" ERR" ENDOF
    1 OF S" INF" ENDOF
    2 OF S" DBG" ENDOF
       S" DDB" ROT
    ENDCASE
;

: bkTYPE ( a u ll -- ) 
    DUP LogLevel @ > IF DROP 2DROP EXIT THEN
    >R
    LOG-TIME DUP >R TYPE R> IF SPACE THEN R> LL-LABEL TYPE SPACE TYPE CR ;

: INI-LOG
    LogPath @ ?DUP
    IF
        ASCIIZ> R/W OPEN/CREATE-FILE THROW DUP LogFile !
        DUP TO H-STDOUT TO H-STDERR
        H-STDOUT >EOF
    THEN
;

: CLOSE-LOG
    LogFile @ ?DUP IF CLOSE-FILE DROP THEN
;

