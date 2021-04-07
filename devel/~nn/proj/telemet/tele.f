\ $Id: tele.f,v 1.18 2008/11/10 15:55:02 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2008-02-21 12:42

\ TRUE TO DEBUG?
S" ~nn/lib/db/dbf.f" INCLUDED
REQUIRE EVAL-SUBST ~nn/lib/subst.f
REQUIRE OPEN/CREATE-FILE ~nn/lib/win/io/file.f
S" ~nn/lib/log.f" INCLUDED
S" log.f" INCLUDED
S" granit.f" INCLUDED

: PROG-NAME S" tele2granit" ;
VARIABLE TelePath
DBF-TABLE-CLASS POINTER dbf

2VARIABLE <DBEG-TIME>
: DBEG-TIME <DBEG-TIME> 2@ 2DUP OR 0=
    IF 2DROP 1899 12 30 0 0 0 0 YMDhmsz>TIME 2DUP <DBEG-TIME> 2! 
\        2DUP TIME>YMDWhmsz . . . . . . . . CR
        THEN ;
: DateTime2TIME
\    FDUP FLOOR F>DS .
    FDUP FDUP FLOOR F- 100000000 DS>F F* FLOOR F>DS 86400000 100000000 */
    1000 / >R 
    FLOOR F>DS DBEG-TIME ROT 86400 M* 10000000 DS* D+ R> 10000000 M* D+ ;

S" point.f" INCLUDED

: tele.sta S" %PROG-NAME%.sta" EVAL-SUBST +ModuleDirName ; 
: STA-DELETE  tele.sta DELETE-FILE DROP ;
: SAVE-STATES
    STA-DELETE
    tele.sta R/W CREATE-FILE-SHARED THROW hSTA !
    S" version: %#BUILD%" EVAL-SUBST ( 2DUP TYPE CR) hSTA @ WRITE-LINE
    [NONAME
        NodeValue ->CLASS POINT-CLASS WriteState
    NONAME] POINT-LIST DoList
    hSTA @ CLOSE-FILE DROP
;
: point: POINT-CLASS NEW POINT-LIST AppendNode ;
: tele_path: get-string EVAL-SUBST      S>ZALLOC TelePath ! ;
\ : pickup_timeout: get-number PickupTimeout ! ;
VARIABLE last-rec
: point-state: 
    get-string get-string S>NUM last-rec ! 
    POINT-LIST 
    BEGIN @ ?DUP WHILE
        DUP >R NodeValue ->CLASS POINT-CLASS vName @AZ 2OVER COMPARE 0=
        IF       
            last-rec @ 
            S" point state %2 esPICKS% LastRec=%0 esPICK%" EVAL-SUBST 2 bkTYPE
            last-rec @ R> NodeValue ->CLASS POINT-CLASS vLastRec ! EXIT 
        ELSE R> THEN
    REPEAT
    2DROP DROP
;

: version:
    get-string S>NUM #BUILD <> 
    IF
       \EOF 
    THEN
;


: MY-TITLE
    >STDERR
    S" %PROG-NAME%. V %SVERSION%" EVAL-SUBST TYPE CR
    S" Copyright (C) %YYYY% Nicholas Nemtsev. email:nemtsev@nncron.ru" EVAL-SUBST TYPE CR 
    >STDOUT
;

: INIT-TELE
    MY-TITLE
    S" %PROG-NAME%.ini" EVAL-SUBST +ModuleDirName INCLUDE-PROBE DROP
    INI-LOG
    S" start" EVAL-SUBST 1 bkTYPE 
    tele.sta INCLUDE-PROBE DROP
    DBF-TABLE-CLASS NEW TO dbf
    HIGH-FINIT
    FDOUBLE
;

: PROCESS-POINTS 
    S" Process points start." 2 bkTYPE
    [NONAME
        NodeValue ->CLASS POINT-CLASS Process
    NONAME] POINT-LIST DoList
    S" Process points stop."  2 bkTYPE
;

: END-TELE
    S" stop" EVAL-SUBST 1 bkTYPE 
    CLOSE-LOG
;
: main
    INIT-TELE
    PROCESS-POINTS
    WRITE-PICKUPS
    SAVE-STATES
    END-TELE
;
: test
    DBF-TABLE-CLASS NEW TO dbf
    S" E:\home\nn\haltura\VDK\Telemetria2\2008\01\kns_02.dat" dbf Open
    20 dbf Seek
    40 0 DO 
                1 dbf GetField W@ . 
        FDOUBLE \ 4 dbf GetField F@ >FNUM TYPE SPACE 
                4 dbf GetField F@ DateTime2TIME FT. \ TIME>YMDWhmsz . . . . . . . .   \ F>DS . CR
                5 dbf GetField F@ >FNUM TYPE CR
        dbf NextRecord
    LOOP
;

' main TO <MAIN>
MAINX 0!
' NOOP ' SPF-INI JMP

DEBUG? [IF] BUILD! [ELSE] BUILD++ [THEN]

S" %PROG-NAME%.exe" EVAL-SUBST SAVE

BYE
