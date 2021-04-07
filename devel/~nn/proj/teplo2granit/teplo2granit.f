\ $Id: teplo2granit.f,v 1.9 2008/11/12 15:54:57 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2008-02-21 12:42

\ TRUE TO DEBUG?
S" ~nn/lib/db/dbf.f" INCLUDED
REQUIRE EVAL-SUBST ~nn/lib/subst.f
REQUIRE OPEN/CREATE-FILE ~nn/lib/win/io/file.f
S" ~nn/lib/log.f" INCLUDED
S" ~nn/lib/net/http.f" INCLUDED
S" ../telemet/log.f" INCLUDED
S" ../telemet/granit.f" INCLUDED

: PROG-NAME S" teplo2granit" ;

VARIABLE TeploURL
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

S" ../telemet/point.f" INCLUDED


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


: teplo.sta S" %PROG-NAME%.sta" EVAL-SUBST +ModuleDirName ; 
: STA-DELETE  teplo.sta DELETE-FILE DROP ;
: SAVE-STATES
    STA-DELETE
    teplo.sta R/W CREATE-FILE-SHARED THROW hSTA !
    S" version: %#BUILD%" EVAL-SUBST ( 2DUP TYPE CR) hSTA @ WRITE-LINE
    [NONAME
        NodeValue ->CLASS GRANIT-CLASS WriteState
    NONAME] GRANIT-LIST DoList
    hSTA @ CLOSE-FILE DROP
;
: teplo_URL: get-string EVAL-SUBST      S>ZALLOC TeploURL ! ;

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

CREATE SAVE-SOURCE 1024 CHARS ALLOT
: STA-LINE
    SOURCE 3 bkTYPE
    SOURCE SAVE-SOURCE ZPLACE
    SOURCE ['] EVALUATE CATCH 
    ?DUP 
    IF S" %teplo.sta% parse error %0 esPICK%: %SAVE-SOURCE ASCIIZ>%" EVAL-SUBST 0 bkTYPE 2DROP 
    THEN
    1 PARSE 2DROP 
;
: INIT-TEPLO
    [ DEBUG? ] [IF] 1 OUTPUT-ENCODING ! [THEN]
    MY-TITLE
    S" %PROG-NAME%.ini" EVAL-SUBST +ModuleDirName INCLUDE-PROBE DROP
    INI-LOG
    S" start" EVAL-SUBST 1 bkTYPE 
\    SocketsStartup S" SocketsStartup res=%0 esPICK%" EVAL-SUBST 2 bkTYPE
    ['] <PRE> BEHAVIOR >R
    ['] STA-LINE TO <PRE>
    teplo.sta INCLUDE-PROBE DROP
    R> TO <PRE>
;

: END-TEPLO
    S" stop" EVAL-SUBST 1 bkTYPE 
    CLOSE-LOG
;


: point: POINT-CLASS NEW POINT-LIST AppendNode ;

CREATE <LF> 0x0A W,
: LF <LF> 1 ;
VARIABLE FLD-LIST
POINT-CLASS POINTER point
PICKUP-CLASS POINTER pickup
: NFLD FLD-LIST NNode NodeValue ASCIIZ> ;
: DD.MM.YY_hh:mm>FT ( a u -- dt)
   S>DD.MM.YYYYS >R >R ROT 2000 + ROT ROT R> R> 1 /STRING 
   SHH:MM 0 0 YMDhmsz>TIME
;
: N,NNN>F ( a u -- F: n)
   2DUP S>NUM >R
   S" ," SEARCH IF 1 /STRING S>NUM ELSE 2DROP 0 THEN
   DS>F 1000 DS>F F/ R> DS>F F+
\   FDUP F. CR
;
: PROCESS-TEPLO-URL 
    S" Get web-data start." 2 bkTYPE
 \   SocketsStartup S" SocketsStartup res=%0 esPICK%" EVAL-SUBST 2 bkTYPE
    GetTickCount >R
    TeploURL @ ASCIIZ> HTTP-GET ?DUP
    GetTickCount R> - S" Web delay: %0 esPICK%ms" EVAL-SUBST 1 bkTYPE
    IF
        S" HTTP err # %0 esPICK%" EVAL-SUBST 0 bkTYPE
        2DROP
    ELSE
       S" Get web-data ok." 2 bkTYPE
\       2DUP 3 bkTYPE
       LF CRLF STR-SUBST
\       2DUP 3 bkTYPE
       SREAD-LINE DROP 2DROP
       SREAD-LINE DROP 2DROP
       BEGIN SREAD-LINE WHILE
            2DUP 3 bkTYPE
            S" ;" SPLIT FLD-LIST !
            1 NFLD 3 bkTYPE
            1 NFLD GET-POINT-BY-NAME
            ?DUP IF \ DUP S" point=%0 esPICK%" EVAL-SUBST 3 bkTYPE
                    TO point
\                    point vName @AZ TYPE CR
                [NONAME 
                    NodeValue TO pickup
                    pickup vName @AZ pickup vNumber @ NFLD 8 NFLD
                    S" %5 esPICKS% %3 esPICKS% %1 esPICKS%" EVAL-SUBST 2 bkTYPE
                    8 NFLD DD.MM.YY_hh:mm>FT 
                    pickup vNumber @ NFLD N,NNN>F    
                    pickup SetValue
                NONAME] point vPickupList ( DUP . CR DUP @ . CR) DoList
            THEN
       REPEAT
       2DROP
    THEN
;

: main
    INIT-TEPLO
    WRITE-PICKUPS
    PROCESS-TEPLO-URL
    WRITE-PICKUPS
    SAVE-STATES
    END-TEPLO
;


' main TO <MAIN>
MAINX 0!
' NOOP ' SPF-INI JMP

DEBUG? [IF] BUILD! [ELSE] BUILD++ [THEN]

S" %PROG-NAME%.exe" EVAL-SUBST SAVE

BYE
