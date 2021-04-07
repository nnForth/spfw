\ $Id: develop.f,v 1.5 2013/05/19 15:14:02 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2009-11-16 11:27

REQUIRE BEEP ~nn/lib/win/tools.f
REQUIRE CASE lib/ext/case.f
REQUIRE LOG2 ~nn/lib/log.f
\ REQUIRE HTTP-GET ~nn/lib/net/http.f
\ S" ~nn/lib/options.f"           INCLUDED
S" ~nn/lib/options-cfg.f"       INCLUDED

SPAR: Logfile -log "%HOME%\develop_log.txt"
CFG-PAR: logfile -log

60 CONSTANT 1t-PER-MIN
30 CONSTANT 2t-PER-MIN

1t-PER-MIN VALUE agitation-type
10 VALUE develop-minutes

: agitation-time ( -- seconds )
    agitation-type
    CASE
        1t-PER-MIN OF 10 ENDOF
        2t-PER-MIN OF 5  ENDOF
        10 SWAP
    ENDCASE
;
: agitation 
\ слабый звук, в течении которого надо крутить 
    \ agitation-time 0 ?DO 100 5000 BEEP 900 PAUSE LOOP 
    agitation-time 1000 * PAUSE
;
: start-beep ( a u -- )
    .TIME ." start " TYPE CR
    1000 2000 BEEP
\    1 0 DO 5 0 DO 100 5000 I 300 * + BEEP LOOP 
\           5 0 DO 100 6500 I 300 * - BEEP LOOP
\        LOOP
;

: stop-beep ( a u -- ) 
    CR .TIME ." stop " TYPE  CR
    3 0 DO
    1000 300 BEEP 
    1000 500 BEEP
    LOOP
;
200 VALUE end-minute-beep-time
: half-develop-beep 5 0 DO 50 1000 BEEP 20 PAUSE LOOP ;
: end-minute-beep end-minute-beep-time 500 BEEP ;
: half-minute-beep end-minute-beep-time 3000 BEEP ;
: develop-pause ( sec --- )
    agitation-time - 1000 * end-minute-beep-time - PAUSE
;

: dev-log ( a u -- ) 
    EVAL-SUBST
    S" %YYYY%-%MM%-%DD% %WW% %hh%:%mm%:%ss% %1 esPICKS%" EVAL-SUBST
    Logfile EVAL-SUBST LOG2
;
: ?before-end-beep ( n -- )
    develop-minutes SWAP - DUP 3 < 
    IF 1+ 0 ?DO 200 5000 BEEP 100 PAUSE LOOP 
    ELSE DROP THEN ;

: develop-beeper ( minutes agit-type -- )
    TO agitation-type
    TO develop-minutes
    S" developing" start-beep
    develop-minutes 1+ 1 DO
    develop-minutes I - 1+ .
        I ?before-end-beep
        agitation
        agitation-type 2t-PER-MIN =
        IF
            30 develop-pause 
            ." . "
            half-minute-beep
            agitation
            30 develop-pause 
        ELSE
            60 develop-pause 
        THEN
        end-minute-beep
\        I develop-minutes 2/ = IF half-develop-beep THEN
    LOOP
    S" developing" stop-beep
    S" 1st wash" start-beep
    \ 1-я промывка
    6 0 DO 6 I - . 1000 500 BEEP 10000 PAUSE LOOP
    S" 1st wash" stop-beep
    S" fixing" start-beep
    4 1 DO 4 I - . I 0 DO 1000 3000 BEEP LOOP 60 I - 1000 * PAUSE LOOP
    S" fixing" stop-beep
    S" 2nd wash" start-beep
    15 0 DO 100 5000 BEEP 60000 PAUSE LOOP
    S" 2nd wash" stop-beep
;

VARIABLE temp
VARIABLE delution
VARIABLE developer
VARIABLE iso
VARIABLE film

: calc-develop-minutes ;

: develop ( afilm ufilm real-iso adevel udevel adelution udelution temp )
    temp !
    S>ZALLOC delution !
    S>ZALLOC developer !
    iso !
    S>ZALLOC film !
    calc-develop-minutes
    S" developing %film @AZ% as %iso @% in %developer @AZ% %delution @AZ% %temp @%C"
    dev-log
;

\ EOF

\ examples
S" Neopan 1600" 3200 S" Xtol" S" 1+2" 20 develop


\ в опциях возможность выбора нескольких проявителей, с тем, чтобы надо было не весь список
\ выводить. Также с плёнками. Список выбранных хранить в ини-файле.

