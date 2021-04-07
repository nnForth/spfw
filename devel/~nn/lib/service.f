\ $Id: service.f,v 1.10 2013/02/27 19:08:28 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2011-02-18 17:56

REQUIRE CLASS: ~nn/lib/class.f
REQUIRE AppendNode ~nn/lib/list.f
REQUIRE LLOG ~nn/lib/llog.f
REQUIRE QUEUE ~nn/lib/queue.f
REQUIRE SetEvent ~nn/lib/win/sync/event.f

?WINAPI: WaitForMultipleObjects KERNEL32.DLL
?WINAPI: GetCurrentThreadId KERNEL32.DLL

128 VALUE QSERVICE-QUE-SIZE

USER CURRENT-SERVICE

CLASS: MSG-CLASS
    var vAction     \ service method
    var vParameter  \ parameter of method
    var vEvent      \ event to signal to sender \
    var vCallBack   \ call back of sender       /
    var vRepeat     \ true, if repeatable event
    CONSTR: init ( callback event parameter zaction -- )
        vAction ! vParameter ! vEvent ! vCallBack !
    ;
;CLASS

: NEW-MSG ( value code -- msg-obj) MSG-CLASS GLOBAL-NEW ;
: DEL-MSG ( msg-obj -- ) GLOBAL-DELETE ;

CLASS: QSERVICE-CLASS 
    var vQSize      \ Размер очереди
    var vThreadId   \ ид потока как признак активности сервиса
    var vMutex      \ для запрета одновременного обращения к объекту
    var vSignalBUF  \ для ожидания системных событий с помощью WaitForMultipleObjects
    var vSignalCNT  \ Количество объектов в SignalBUF
    var vSignalNum  \ Номер события для SvcProcessSignal
    var vAbandonNum \ для SvcProcessAbandon
    var vTimeOut    \ задержка для Wait (либо сигнал, либо эта задержкак)
    var vExit       
    var vCmd
    MSG-CLASS PTR pMsg
    QUEUE PTR pQue

    M: ServiceName PARENT @ CLASS-NAME ;
    M: svcLOG ( a u n -- ) 
        DUP LogLevel > IF DROP 2DROP EXIT THEN
        >R 
        ServiceName F" Service '{s}': {s}" R> LLOG
    ;
    VM: SvcPrepareWait   ;  \ Подготовка к уходу в ожидание, заполнение массива vSignalBUF
    VM: SvcProcessTimeOut ; \ Обработка завершения ожидания по тайм-ауту, для TIME-SERVICE - это рабочее состояние
    VM: SvcProcessSignal  ; \ Обработка завершения по событию больше 0 (0 - это очередь)
    VM: SvcProcessAbandon ; \ Обработка завершения прерванного ожидания
    VM: SvcProcessCommand ;     \ Обработка сервис специфик команд ( 1-99) команда в vCmd
    VM: SvcProcessMsg       \ сообщение в pMsg
            pMsg vAction @AZ F" SvcProcessMsg: {s}" LL-VERBOSE svcLOG
            pMsg vAction @AZ
            PARENT @ SEARCH-IN-CLASS
            IF EXECUTE 
            ELSE 
                pMsg vAction @AZ F" Action not found: {s}" LL-ERROR svcLOG
            THEN
        ;
    VM: SvcStart ;          \ При старте сервиса
    VM: SvcStop ;

    M: QPut ( x -- )
        vMutex GET
        DUP F" QPut: {d}" LL-VERBOSE svcLOG  
        pQue Put
        vMutex RELEASE ;
    M: QGet ( -- x )
        vMutex GET
        pQue Get2
        DUP F" QGet: {d}" LL-VERBOSE svcLOG  
        vMutex RELEASE ;

    M: ProcessQueue 
        QGet ?DUP 0= 
        IF vExit ON 
            S" request to stop." LL-VERBOSE svcLOG
        ELSE
        DUP 100 <
        IF
            DUP vCmd !
            \ это какая-то service-specific команда
            F" process command {d}" LL-VERBOSE svcLOG
            SvcProcessCommand
        ELSE
            this -> pMsg !
            SvcProcessMsg
        THEN THEN
    ;
    
    : INRANGE ( x start -- x x/x+1)
        >R DUP R> DUP vSignalCNT @ + 1+ WITHIN
        IF DUP ELSE DUP 1+ THEN  ;

    M: ProcessSignal { wait-ior  -- }
        wait-ior 
        CASE
            WAIT_TIMEOUT 
                OF SvcProcessTimeOut ENDOF
            WAIT_OBJECT_0
                OF ProcessQueue ENDOF
            WAIT_OBJECT_0 1+ INRANGE
                OF  wait-ior WAIT_OBJECT_0 - vSignalNum ! SvcProcessSignal ENDOF
            WAIT_ABANDONED_0 INRANGE
                OF  wait-ior WAIT_ABANDONED_0 - vAbandonNum ! SvcProcessAbandon ENDOF
            WAIT_FAILED 
                OF GetLastError F" ERROR # {d}" LL-ERROR svcLOG ENDOF
        ENDCASE
    ;
    

    M: Wait ( -- ior ) vTimeOut @ 0 vSignalBUF @ vSignalCNT @ WaitForMultipleObjects  ;

    M: WaitTest  vTimeOut @ >R vTimeOut 0!   Wait    R> vTimeOut !   ;

    M: PrepareWait
        pQue vFull @ vSignalBUF @ !
        SvcPrepareWait 
    ;
    M: ServiceHandler
        GetCurrentThreadId vThreadId !
        this CURRENT-SERVICE !
        S" Start" LL-VERBOSE svcLOG
        SvcStart
        BEGIN
            PrepareWait
            Wait
            ProcessSignal
            vExit @ 
        UNTIL
        SvcStop
        S" Stop" LL-VERBOSE svcLOG
        vThreadId 0!
    ;
    :NONAME { obj -- }
        S0 @ SP!
        obj -> ServiceHandler 
    ; TASK: SERVICE-HANDLER

    CONSTR: init 
        QSERVICE-QUE-SIZE vQSize ! 
        1 vSignalCNT !  \ ожидание очереди
        128 CELLS ALLOCATE THROW vSignalBUF !
        INFINITE vTimeOut !
    ;

    DESTR: free 
        vSignalBUF @ FREE DROP
        ;
    M: Start
        vMutex GET
        pQue SELF 0= 
        IF vThreadId 0! 
            vQSize @ QUEUE GLOBAL-NEW this -> pQue !
            this SERVICE-HANDLER START CLOSE-FILE DROP
        THEN
        vMutex RELEASE
        BEGIN vThreadId @ 0= WHILE 10 PAUSE  REPEAT
    ;
    M: Stop 
        0 QPut 
        BEGIN vThreadId @ 0<> WHILE 10 PAUSE REPEAT
    ;

;CLASS

CLASS: EVENT-CLASS
    var vMsg    \ MSG obj
    var vEvent
    var vParam
;CLASS

CLASS: EVENT-SERVICE <SUPER QSERVICE-CLASS
    var vEventList
    EVENT-CLASS PTR pEvent

    VM: InitEvent ( -- ? )    ;
    VM: ContinueEvent ( -- ?) TRUE ;
    M: AddEvent  
        \ добавить обработку события в сервис, вызывается через сообщение
        InitEvent 
        IF
            pEvent vEvent @ F" AddEvent: {d}" LL-DEBUG svcLOG
            pEvent SELF vEventList AppendNode  
        ELSE
            GetLastError F" AddEvent: InitEvent ERROR: {d}" LL-ERROR svcLOG
        THEN
    ;


    VM: SvcPrepareWait
\        ." SvcPrepareWait" CR
        \ из списка в vSignalBUF 
        1 vSignalCNT !
        [NONAME 
            NodeValue ->CLASS EVENT-CLASS vEvent @ \ ." Prepare:" DUP . CR
            vSignalBUF @ vSignalCNT @ CELLS + !
            vSignalCNT 1+!
        NONAME] vEventList DoList
    ;
    VM: TestEvent ( -- ?) TRUE ;    \ должно быть реализовано. Проверяет условия срабатывания события
                                    \ в pEvent - проверяемый объект EVENT-CLASS

    VM: DeleteCurrentEvent ( -- )
        pEvent vEvent @ CLOSE-FILE DROP
        pEvent SELF vEventList DelNode
\        vEventList @ . CR
        pEvent Delete
    ;
    VM: SendBack 
        pMsg vEvent @ ?DUP 
        IF 
            DUP F" Set event {d}" LL-DEBUG svcLOG
            SetEvent DROP 
        ELSE
            pMsg vCallBack @ ?DUP 
            IF 
                DUP >NAME COUNT F" Execute callback '{s}'" LL-DEBUG svcLOG
                EXECUTE 
            THEN
        THEN
    ;
    VM: DeleteMessage pMsg SELF DEL-MSG ;
    VM: SvcProcessSignal 
        vSignalNum @ ?DUP 
        IF
            vEventList NNode NodeValue ?DUP 
            IF TO pEvent 
                pEvent vMsg @ TO pMsg
                TestEvent
                IF
                    SendBack
                    pMsg vRepeat @
                    IF  
                        ContinueEvent 0= IF DeleteCurrentEvent DeleteMessage THEN
                    ELSE
                        DeleteCurrentEvent
                        DeleteMessage
                    THEN
                ELSE
                    ContinueEvent 0= IF DeleteCurrentEvent DeleteMessage THEN
                THEN
            THEN
        THEN
    ;
    M: DelEvent
        \ удалить событие из службы, хэндл евента находится в Msg, вызывается через сообщение
        \ событие удаляется, но не закрывается
        pMsg vEvent @ F" DelEvent: Try delete event {d}" LL-DEBUG svcLOG
        vEventList @ 
        BEGIN ?DUP WHILE
            DUP NodeValue TO pEvent
            pEvent vMsg @ ->CLASS MSG-CLASS vEvent @ 
            pMsg vEvent @ 
            =
            IF
                pEvent vEvent @ pMsg vEvent @ F" DelEvent: Event {d} found. Delete event {d}." LL-VVVV svcLOG
                DeleteMessage
                pEvent vMsg @ TO pMsg \ для удаления в конце слова
                DeleteCurrentEvent
                DROP 0
            ELSE
                @
            THEN
        REPEAT
        DeleteMessage
    ;
;CLASS

\EOF

REQUIRE RANDOM ~nn/lib/ran4.f

?WINAPI: CreateWaitableTimerW KERNEL32.DLL
?WINAPI: SetWaitableTimer     KERNEL32.DLL

CLASS: TEST-SERVICE1 <SUPER EVENT-SERVICE
    var vTimer
    dvar dPeriod
    VM: InitEvent ( -- )
        ." MessageToEvent" 
        0 0 0 CreateWaitableTimerW DUP ERR THROW vTimer !
\        ." MessageToEvent:" vTimer @ . CR
        0. pMsg vParameter @ SECOND+ DNEGATE SWAP dPeriod 2!
        0 0 0 0 
        dPeriod
        vTimer @ SetWaitableTimer ERR THROW
\        ." After SetWTimer" CR
        EVENT-CLASS NEW this -> pEvent !
        vTimer @ pEvent vEvent !
        pMsg SELF pEvent vMsg !
\        pEvent SELF
        TRUE
    ;
;CLASS

LL-DEBUG TO LogLevel

TEST-SERVICE1 POINTER s1
VARIABLE myEVENT
:NONAME
    TEST-SERVICE1 GLOBAL-NEW TO s1
    s1 Start
    S" " EVENT THROW myEVENT ! \ myEVENT @ ResetEvent DROP
    3 0 DO
        0 myEVENT @
        5 RANDOM 1+ ( .TIME SPACE DUP . CR) 5 RANDOM IF Z" AddEvent" ELSE Z" NoMethod" THEN NEW-MSG
        s1 QPut
        -1 myEVENT @ WAIT DROP \ .TIME . 
        IF ( ." It happen" CR) THEN
        myEVENT @ ResetEvent DROP
    LOOP
; TASK: TEST-SERV-TASK
: test 0 TEST-SERV-TASK START CLOSE-FILE DROP ;
test

QSERVICE-CLASS POINTER s
: test2
    QSERVICE-CLASS GLOBAL-NEW TO s
    s Start
    20 1 DO I s QPut 1000 PAUSE LOOP
;


