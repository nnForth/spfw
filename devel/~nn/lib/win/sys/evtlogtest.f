\ $Id: evtlogtest.f,v 1.4 2013/02/19 03:44:09 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-02-07 09:04


REQUIRE EVT-MODULE evtlogs.f
REQUIRE EVENT ../sync/event.f
REQUIRE WAIT ../sync/mutex.f
\ REQUIRE FAPPEND ../io/file.f
REQUIRE LOG ~nn/lib/log.f
REQUIRE EvtParser evtxml.f
REQUIRE E" ~nn/lib/subst2.f
VARIABLE vEvt
VARIABLE vLog

: EnumResults { hSubs -- }
    BEGIN
        hSubs EVT-NEXT DROP
    WHILE
        DUP EVT-RENDER DROP OVER >R
        \ 2DUP TYPE CR
        2DUP \ S" c:\tmp\events.log" 
        vEvt @ ?DUP 0= IF E" {e: TMP}\events.log" ELSE ASCIIZ> THEN
        LOG
             EvtXPARSE
        EVT-CLOSE DROP
        R> FREE DROP
    REPEAT
    DROP
;

: -log get-string S>ZALLOC vLog ! ;
: -evt get-string S>ZALLOC vEvt ! ;

: MAIN
    { \ hEv hSubs -- }
    1 OUTPUT-ENCODING !
    S" task_events" EVENT THROW DUP TO hEv
    S" *" 
    \ S" Microsoft-Windows-TaskScheduler/Operational" 
    vEvt @ ?DUP 0= IF S" System" ELSE ASCIIZ> THEN 
    EVT-SUBSCRIBE-EVENT THROW TO hSubs
    hSubs EnumResults
    BEGIN -1 hEv WAIT 0= WHILE
        ." wait res=" . CR
        hSubs EnumResults
        hEv ResetEvent DROP
    REPEAT
    ." end..." CR
;

' MAIN TO <MAIN>
0 MAINX !
FALSE TO SPF-INIT?
' NOOP ' OPTIONS JMP 
' NOOP ' CGI-OPTIONS JMP

CR .( End of building.) CR
512 1024 * TO IMAGE-SIZE
128 TO #TEMP

S" evtlogtest.exe" SAVE
BYE
