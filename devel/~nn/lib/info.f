
: COMPANY-NAME S" nnSoft" ;
: SUPPORT-EMAIL S" knemtsev@gmail.com" ;
: SUPPORT-SITE S" http://www.nncron.ru" ;

: MY-TITLE
    S" PROGNAME" SFIND IF EXECUTE ELSE 2DROP TITLE EXIT THEN
    E" {s} {SVERSION}" TYPE CR
    E" Copyright (C) 2001-{YYYY} Nicholas Nemtsev {SUPPORT-EMAIL} {SUPPORT-SITE}" TYPE CR
    ." Based on SP-Forth 3.75 Copyright (C) A.Cherezov  http://www.forth.org.ru/" CR
;

' MY-TITLE MAINX !
