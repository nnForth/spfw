\ $Id: evtxml.f,v 1.4 2013/03/07 13:26:02 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-02-04 19:21

REQUIRE JenXPARSE ~nn/lib/xml/jenx.f
REQUIRE SetPropS  ~nn/lib/lisp.f
USER EVT-DATA
0
CELL -- .evtProvider
CELL -- .evtDataEventID
CELL -- .evtDataTask
CELL -- .evtDataOpcode
2 CELLS -- .evtDataTimeCreated
CELL -- .evtDataProcessID
CELL -- .evtDataThreadID
CELL -- .evtDataEventData
CELL -- .evtDataEventDataName
CONSTANT /evtData

: <Event  ( -- )
\    ." <Event" CR
    EVT-DATA @ 0= IF /evtData ALLOCATE THROW EVT-DATA ! THEN
    EVT-DATA @ /evtData ERASE
    <?xml 
;

XMLPARSER: EvtParser
: NUM! ( xt -- ) >R cBuff@ S>NUM EVT-DATA @ R> EXECUTE ! ;
: Provider S" Name" tAtt S>ZTEMP EVT-DATA @ .evtProvider ! ;
: EventID -cBuff ;    
: /EventID ['] .evtDataEventID NUM! ;
: Task -cBuff ;
: /Task ['] .evtDataTask NUM! ;
: Opcode -cBuff ;
: /Opcode ['] .evtDataOpcode NUM! ;
: TimeCreated S" SystemTime" tAtt ['] S>TIME 
    CATCH IF 2DROP ELSE UTC>LOCAL EVT-DATA @ .evtDataTimeCreated 2! THEN ;
: Execution   S" ProcessID" tAtt S>NUM   EVT-DATA @ .evtDataProcessID !
              S" ThreadID"  tAtt S>NUM   EVT-DATA @ .evtDataThreadID ! ;
: EventData EVT-DATA @ .evtDataEventData 0! ;
: Data S" Name" tAtt S>ZTEMP EVT-DATA @ .evtDataEventDataName ! -cBuff ;
: /Data cBuff@ EVT-DATA @ .evtDataEventDataName @AZ 
            EVT-DATA @ .evtDataEventData SetPropS   ;
: /Event
    ." Provider=" EVT-DATA @ .evtProvider @AZ TYPE SPACE 
    ." EventId=" EVT-DATA @ .evtDataEventID @ .
    ." Task=" EVT-DATA @ .evtDataTask @ .
    ." Opcode=" EVT-DATA @ .evtDataOpcode @ .
    ." Time=" EVT-DATA @ .evtDataTimeCreated 2@ FT.
    ." ProcId=" EVT-DATA @ .evtDataProcessID @ .
    ." ThreadID=" EVT-DATA @ .evtDataThreadID @ . CR
    [NONAME NodeValue DUP @AZ TYPE ." =" CELL+ @AZ TYPE CR NONAME] EVT-DATA @ .evtDataEventData DoList

    CR
;
;XMLPARSER


: EvtXPARSE ( a u -- )
    JenXINIT
    ALSO EvtParser
    EVALUATE
    PREVIOUS
    JenXFREE
;

\EOF
REQUIRE FILE ~nn/lib/subst.f

S" C:\tmp\event.xml" FILE EvtXPARSE
\ EVT-DATA .evtDataEventData

\EOF 

<Event xmlns="http://schemas.microsoft.com/win/2004/08/events/event">
<System>
    <Provider Name="Microsoft-Windows-TaskScheduler" Guid="{DE7B24EA-73C8-4A09-985D-5BDADCFA9017}"/>
    <EventID>110</EventID>
    <Version>0</Version>
    <Level>4</Level>
    <Task>110</Task>
    <Opcode>0</Opcode>
    <Keywords>0x8000000000000000</Keywords>
    <TimeCreated SystemTime="2013-02-04T15:16:49.174296100Z"/>
    <EventRecordID>273435</EventRecordID>
    <Correlation ActivityID="{2A4168CE-337B-4954-97C5-840D1C5CE986}"/>
    <Execution ProcessID="936" ThreadID="1328"/>
    <Channel>Microsoft-Windows-TaskScheduler/Operational</Channel>
    <Computer>n3</Computer>
    <Security UserID="S-1-5-18"/>
</System>
<EventData Name="TaskRunEvent">
    <Data Name="TaskName">\nnCron\Jobs\JOB_1991</Data>
    <Data Name="InstanceId">{2A4168CE-337B-4954-97C5-840D1C5CE986}</Data>
    <Data Name="UserContext">nemtsev</Data>
</EventData>
</Event>

