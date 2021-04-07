\ $Id: 2number.f,v 1.2 2007/12/07 20:32:11 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2007-12-05 21:07

REQUIRE TIME-MODULE ~nn/lib/win/sys/time.f
MODULE: TIME-MODULE

USER-VALUE BEG-RANGE
USER-VALUE END-RANGE
USER-VALUE NAME2NUM

: def-name2num -1 ;

: SET-RANGE ( lo hi --)
    TO END-RANGE TO BEG-RANGE
    ['] def-name2num TO NAME2NUM
 ;
3 VALUE WDAY-NAME-LEN
3 VALUE MON-NAME-LEN

: (W/M2NUM) { a u names names-len len \ num -- a1 u1 num } 
\ если num=-1, это ошибка
    -1 TO num
    u len 1- >
    IF
        names names-len  a len ISEARCH
        IF
            DROP names - 9 CHARS / 1+ TO num
            a u len /STRING TO u TO a
        ELSE 2DROP  THEN
    THEN
    a u num
;
: WDAY2NUM ( a u -- a1 u1 num/-1 ) WDAY-NAMES COUNT WDAY-NAME-LEN (W/M2NUM) ;
: MONTH2NUM ( a u -- a1 u1 num/-1 ) MONTH-NAMES COUNT MON-NAME-LEN (W/M2NUM) ;

EXPORT

: 0-59 0 59 SET-RANGE ;
: 0-23 0 23 SET-RANGE ;
: 1-7  0 7  SET-RANGE ['] WDAY2NUM TO NAME2NUM ;
: 1-31 1 31 SET-RANGE ;
: 1-12 1 12 SET-RANGE ['] MONTH2NUM TO NAME2NUM ;
: 1900-3000 1900 3000 SET-RANGE ;

: TIME>NUMBER ( a u -- a1 u1 num/-1)
    BASE @ >R DECIMAL
    DUP
    IF
        OVER C@ 10 DIGIT
        IF  DROP
            0 0 2SWAP >NUMBER 2SWAP DROP
            DUP BEG-RANGE END-RANGE 1+ WITHIN 0= IF DROP -1 THEN
        ELSE
            NAME2NUM EXECUTE
        THEN
    ELSE
        -1 
    THEN
    R> BASE !
;

;MODULE
