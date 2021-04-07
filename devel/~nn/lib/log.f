REQUIRE >EOF ~nn/lib/tools.f
REQUIRE TIME@ ~nn/lib/win/sys/time.f
REQUIRE GET ~nn/lib/win/sync/mutex.f
REQUIRE OPEN/CREATE-FILE ~nn/lib/win/io/file.f
REQUIRE QUEUE ~nn/lib/queue.f

WINAPI: GetCurrentThreadId KERNEL32.DLL 
\ C" GetCurrentProcessId" FIND NIP 0= [IF] WINAPI: GetCurrentProcessId KERNEL32.DLL [THEN]
\ -1 CONSTANT INFINITE

\ VARIABLE LOG-MUTEX

640 VALUE LOG-QUEUE-SIZE
QUEUE POINTER QLOG
VARIABLE LOG-RES
VARIABLE QLOG-TASK-ID

:NONAME
    DECIMAL
    CP_UTF8 OUTPUT-ENCODING !
    GLOBAL
    GetCurrentThreadId QLOG-TASK-ID !    
    BEGIN
        QLOG Get DUP >R ASCIIZ>
        QLOG Get DUP >R ASCIIZ>
        [NONAME
            2SWAP R/W OPEN/CREATE-FILE THROW >R
            R@ >EOF
            R@ WRITE-LINE DROP
            R> CLOSE-FILE DROP
        NONAME] CATCH IF 2DROP 2DROP THEN
        R> FREE DROP
        R> FREE DROP
    AGAIN
; TASK: QLOG-TASK

VECT LOG-TIME
:NONAME  ( -- addr u)
    <#
\        BL HOLD
        Sec@  S>D # #       2DROP [CHAR] : HOLD
        Min@  S>D # #       2DROP [CHAR] : HOLD
        Hour@ S>D # #       2DROP BL       HOLD
        Day@  S>D # #             [CHAR] - HOLD        
        Mon@  S>D # #       2DROP [CHAR] - HOLD
        Year@ S>D # # # #   2DROP BL       HOLD
        WWW HOLDS
    #>
;
TO LOG-TIME

: ?QLOG-START 
    LOG-RES GET
    QLOG NULL? 
    IF QLOG-TASK-ID 0! 
        GLOBAL LOG-QUEUE-SIZE QUEUE NEW TO QLOG LOCAL
        0 QLOG-TASK START CLOSE-FILE DROP
    THEN
    BEGIN QLOG-TASK-ID @ 0= WHILE
         10 PAUSE
    REPEAT
    LOG-RES RELEASE
;

: (LOG) ( a # a-file #-file --)
    ?QLOG-START
    LOG-RES GET
    GLOBAL
\ ." 1:" 2DUP TYPE CR 
    S>ZALLOC QLOG Put
    ( a u )
    LOCAL
    LOG-TIME ?DUP
    GLOBAL
    IF
        2 PICK OVER + 2+ CHARS ALLOCATE THROW >R
        R@ ZPLACE
        S"  " R@ +ZPLACE
        R@ +ZPLACE
        R>
    ELSE
        DROP
\ ." 2:" 2DUP TYPE CR
        S>ZALLOC
    THEN
    QLOG Put
    LOCAL
    LOG-RES RELEASE
;

: (LOG2) ( a # a-file #-file --)
    ?QLOG-START
    LOG-RES GET
    GLOBAL
    S>ZALLOC QLOG Put
    ( a u )
    S>ZALLOC QLOG Put
    LOCAL
    LOG-RES RELEASE
\ *          SAVE-HOLD
\ *          LOG-MUTEX GET
\ *             OPEN/CREATE TO LOG-FILE
\ *             LOG-FILE >EOF
\ *             REST-HOLD
\ *             LOG-WR LOG-CR
\ *             LOG-FILE CLOSE-FILE THROW
\ *          LOG-MUTEX RELEASE
;

: LOGGING ( A1 #1 A2 #2 xt -- )
\    DEBUG? IF >R 2OVER ." LOG: " TYPE CR R> THEN
    CATCH ?DUP
    IF >R 2DROP 2DROP
       ." Log error # " R> . CR
    THEN ;

: LOG  ( A1 #1 A2 #2 -- ) ['] (LOG) LOGGING ;
: LOG2  ['] (LOG2) LOGGING ;

: WAIT-LOG-COMPLETE
    QLOG NULL? 0=
    IF
        100 PAUSE
        10 0 DO QLOG CanGet? IF 100 PAUSE ELSE LEAVE THEN LOOP
    THEN
;

WARNING @ WARNING 0!
: HALT WAIT-LOG-COMPLETE HALT ;
: BYE WAIT-LOG-COMPLETE BYE ;
WARNING !

REQUIRE \EOF ~nn/lib/tools.f
\EOF
REQUIRE RANDOM ~nn/lib/ran4.f

: file.log S" e:/tmp/file.log" ;
:NONAME
    DUP DUP 2DUP START-SEQUENCE 
    BEGIN
        ." ."    
        DUP S>D <# #S #> file.log LOG
        1000 RANDOM PAUSE
    AGAIN
; TASK: task-put


: test
    1000 0 DO  I task-put START CLOSE-FILE DROP LOOP
;

test
