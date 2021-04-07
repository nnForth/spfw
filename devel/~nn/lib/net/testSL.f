\ $Id: testSL.f,v 1.2 2013/02/15 15:46:10 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-02-11 17:32

S" socketline.f" INCLUDED
S" ../ran4.f" INCLUDED
REQUIRE FOR-FILES ~nn/lib/win/io/find.f
REQUIRE FILE ~nn/lib/subst.f

SocketLine USER-POINTER connSL

29200 CONSTANT PORT
\ 2013 CONSTANT PORT

: CONNECT
    SocketLine NEW TO connSL
    PORT connSL vPort !
    S" localhost" connSL Addr!
    CP_UTF8 connSL vCP !
    connSL Create ." Create=" . CR
    BEGIN
        connSL Connect ?DUP 0<>
    WHILE
        ." Connect error=" . CR 1000 PAUSE
    REPEAT
    ." Ok. Connected" CR
;

: DISCONNECT
    connSL Delete ." Close=" . CR 
;

: RECONNECT  
    ." Before Disconnect:" .S
    DISCONNECT 
    ." After Disconect:" .S
    CONNECT 
    ." After Connect:" .S
    ;

:NONAME
    1 2 3 4 5 6 7 8 9 10
    1 OUTPUT-ENCODING !
    CP_UTF8 INPUT-ENCODING !
    CONNECT
    BEGIN
        RECURSIVE
        S" c:/home/src/spfw/*.f" 
        FOR-FILES
            FOUND-FULLPATH 2DUP TYPE CR FILE S>SZ
            ." FILE: " .S
            BEGIN SREAD-LINE WHILE
                \ 2DUP TYPE CR
                ." ."
                connSL WriteLine ?DUP
                IF ." Error=" . CR RECONNECT 
                ELSE  100 RANDOM 10 = IF ." Break connection." CR RECONNECT THEN THEN
                \ 10 RANDOM PAUSE
            REPEAT 2DROP 2DROP
            ." After file:" .S
            ." DEPTH=" DEPTH . CR 
        ;FOR-FILES
    AGAIN
; TASK: TEST-TASK
0 TEST-TASK START . CR

1 OUTPUT-ENCODING !


\ : MY-TITLE ." SocketLine test" CR ;
\ ' main TO <MAIN>
\ ' MY-TITLE MAINX !
\ S" testSL.exe" SAVE
\ BYE
