\ $Id: wtasks.f,v 1.4 2013/03/29 15:43:17 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-02-26 17:32

REQUIRE [T ~nn/lib/tracer.f

REQUIRE TaskService ~nn/lib/win/ts/ts.f

MODULE: WTASKS-MODULE
TaskService USER-POINTER taskService
TaskFolder USER-POINTER rootFolder

EXPORT

: ?WTASKS-OPEN ( -- )
    taskService NULL? 
    IF 
        S" " S" " S" " S" " TaskService NEW TO taskService
        taskService Connect
        S" \" ( ") taskService GetFolder TO rootFolder
    THEN
;

: WTASKS-FOLDER { a u ?create -- obj/0 } 
    ?WTASKS-OPEN 
    a u taskService GetFolder
    DUP 0= ?create AND 
    IF
        DROP
        a u rootFolder CreateFolder
    THEN 
;

: WTASKS-DEL-TIME-TRIGGERS { a u \ * RegisteredTask pReg * TaskDefinition pDef * TriggerCollection pTrigs * Trigger pTrig -- }
[T
    ?WTASKS-OPEN
    a u rootFolder GetTask ?DUP 0= IF EXIT THEN TO pReg
    pReg GetDefinition ?DUP 0= IF pReg Delete EXIT THEN TO pDef
    pDef GetTriggers ?DUP 0= IF pReg Delete pDef Delete EXIT THEN TO pTrigs

    pTrigs Count ?DUP 
    IF 1+ 1 ?DO
            I 
            pTrigs GetItem 
            TO pTrig
            pTrig GetType TASK-ENUMS.TASK_TRIGGER_TIME =
            IF I pTrigs Remove THEN
            pTrig Delete
        LOOP
        a u rootFolder DeleteTask
        pReg Delete
        a u pDef SELF rootFolder RegisterTask TO pReg
    THEN
    pTrigs Delete
    pReg Delete
    pDef Delete
T]
;

;MODULE

: test 
    S" nnCron\Jobs\JOB_11697" WTASKS-DEL-TIME-TRIGGERS 
    S" nnCron\Jobs\JOB_14771" WTASKS-DEL-TIME-TRIGGERS
;

test
