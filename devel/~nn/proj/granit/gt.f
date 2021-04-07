\ $Id: gt.f,v 1.1 2008/04/18 14:11:25 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2008-04-18 15:13

S" ~nn/lib/log.f" INCLUDED
S" ../telemet/log.f" INCLUDED
S" ../telemet/granit.f" INCLUDED
: PROG-NAME S" GT" ;

VARIABLE pickup
VARIABLE max-scale
VARIABLE min-scale

VARIABLE beg-date 2 CELLS ALLOT beg-date 3 CELLS ERASE
VARIABLE end-date 2 CELLS ALLOT end-date 3 CELLS ERASE
: date! { y m d a -- }
    a 2 CELLS + !
    a CELL+ !
    a !
;
: test-date { a -- }
    a @ 0= IF Year@ Mon@ Day@ a date! THEN ;
: -p get-string S>ZALLOC pickup ! ;
: -beg-date get-string SDD.MM.YYYY beg-date date! ;
: -end-date get-string SDD.MM.YYYY end-date date! ;

: MY-TITLE
    >STDERR
    S" %PROG-NAME%. V %SVERSION%" EVAL-SUBST TYPE CR
    S" Copyright (C) %YYYY% Nicholas Nemtsev. email:nemtsev@nncron.ru" EVAL-SUBST TYPE CR 
    >STDOUT
;

: INIT-GT
    MY-TITLE
    S" %PROG-NAME%.ini" EVAL-SUBST +ModuleDirName INCLUDE-PROBE DROP
    INI-LOG
    beg-date test-date
    end-date test-date
    S" start" EVAL-SUBST 1 bkTYPE 
;
: END-GT
    S" stop" EVAL-SUBST 1 bkTYPE 
    CLOSE-LOG
;

 
: main
    INIT-GT
    END-GT
;

' main TO <MAIN>
MAINX 0!
' NOOP ' SPF-INI JMP

DEBUG? [IF] BUILD! [ELSE] BUILD++ [THEN]

S" %PROG-NAME%.exe" EVAL-SUBST SAVE

BYE


