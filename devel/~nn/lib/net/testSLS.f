\ $Id: testSLS.f,v 1.2 2013/02/23 16:25:44 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-02-11 17:53

S" socketline.f" INCLUDED
REQUIRE EVAL-SUBST ~nn/lib/subst.f
SocketLine USER-POINTER servSL
SocketLine USER-POINTER connSL

: REMOTE-IP   connSL PeerIP 0= IF IP>S 2DUP TYPE ELSE S" " THEN ;
: REMOTE-NAME connSL PeerName DROP ;
: CRON-LOG ( a u -- ) EVAL-SUBST TYPE CR ;

USER NUM-SESSION
:NONAME ( v -- )
    DUP @ NUM-SESSION !
    CELL+ @
    1 OUTPUT-ENCODING !
    ." REMOTE-SESSION-TASK" CR
    SocketLine NEW TO connSL 
    connSL vSock !
    CP_UTF8 connSL vCP !
    1 2 3 4 5 6 7 8 9 10
    S" Remote connection from '%REMOTE-NAME%' (%REMOTE-IP%)"  CRON-LOG
    S" %COMPUTERNAME%" EVAL-SUBST 2DUP TYPE CR connSL WriteLine . CR
    BEGIN connSL ReadLine 0= WHILE
        2DROP
        ." [" NUM-SESSION @ 1 .R ." ]"
        \ TYPE CR
    REPEAT
    ." error =" connSL vIOR @ . CR
    connSL Delete
; TASK: REMOTE-SESSION-TASK

VARIABLE NUM-SES
:NONAME
1 OUTPUT-ENCODING !
    [NONAME
        SocketLine NEW TO servSL
        servSL Create ." Create=" . CR
        2013 servSL vPort !
        servSL Bind ." Bind=" . CR
        servSL Listen ." Listen=" . CR
        BEGIN
            servSL Accept DUP ." Accept=" . CR 
            0= IF ." Socket=" DUP . CR 
                    2 CELLS ALLOCATE THROW >R
                    NUM-SES @ R@ !
                    R@ CELL+ !
                    R> REMOTE-SESSION-TASK START CLOSE-FILE DROP 
                    NUM-SES 1+!
                ELSE
                    ." Accept error" CR DROP
                THEN
            ." Depth=" DEPTH . CR
        AGAIN
    NONAME] CATCH
    DBG( ." REMOTE stop=" DUP . CR )
    DROP
; TASK: REMOTE-TASK

: testServer
    REMOTE-TASK START
;
1 OUTPUT-ENCODING !
testServer
