\ $Id: evtlogs.f,v 1.6 2013/02/07 05:09:13 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-02-03 22:51


MODULE: EVT-MODULE

WINAPI: EvtOpenLog Wevtapi.dll
\ EVT_HANDLE WIAPI EvtOpenLog(_In_  EVT_HANDLE Session,_In_  LPCWSTR Path,_In_  DWORD Flags);
\ Flags:
1 CONSTANT EvtOpenChannelPath
2 CONSTANT EvtOpenFilePath

WINAPI: EvtClose Wevtapi.dll

WINAPI: EvtQuery Wevtapi.dll
\ EVT_HANDLE WINAPI EvtQuery(_In_  EVT_HANDLE Session,_In_  LPCWSTR Path, _In_  LPCWSTR Query, _In_  DWORD Flags);

WINAPI: EvtNext Wevtapi.dll
\ BOOL WINAPI EvtNext(  __in   EVT_HANDLE ResultSet,  __in   DWORD  EventArraySize,
        \ __in   EVT_HANDLE* EventArray,  __in   DWORD Timeout, __in   DWORD Flags, 
        \ __out  PDWORD Returned);

WINAPI: EvtSubscribe Wevtapi.dll
\ EVT_HANDLE WINAPI EvtSubscribe(__in EVT_HANDLE Session, __in  HANDLE SignalEvent,
    \  __in  LPCWSTR ChannelPath,  __in  LPCWSTR Query,  __in  EVT_HANDLE Bookmark,
    \  __in  PVOID context,  __in  EVT_SUBSCRIBE_CALLBACK Callback, __in  DWORD Flags);

WINAPI: EvtCreateRenderContext Wevtapi.dll
\ EVT_HANDLE WINAPI EvtCreateRenderContext(__in  DWORD ValuePathsCount,
    \ __in  LPCWSTR * ValuePaths,  __in  DWORD Flags);
WINAPI: EvtRender Wevtapi.dll
\ BOOL WINAPI EvtRender(  __in   EVT_HANDLE Context,  __in   EVT_HANDLE Fragment,
    \  __in   DWORD Flags,  __in   DWORD BufferSize,  __in   PVOID Buffer,
    \  __out  PDWORD BufferUsed,  __out  PDWORD PropertyCount );
WINAPI: EvtGetEventInfo Wevtapi.dll
\ BOOL WINAPI EvtGetEventInfo(__in   EVT_HANDLE Event, __in   EVT_EVENT_PROPERTY_ID PropertyId,
    \  __in   DWORD PropertyValueBufferSize,  __in   PEVT_VARIANT PropertyValueBuffer,
    \  __out  PDWORD PropertyValueBufferUsed);


\ typedef enum _EVT_SUBSCRIBE_FLAGS {
1       CONSTANT EvtSubscribeToFutureEvents
2       CONSTANT EvtSubscribeStartAtOldestRecord
3       CONSTANT EvtSubscribeStartAfterBookmark
0x3     CONSTANT EvtSubscribeOriginMask
0x1000  CONSTANT EvtSubscribeTolerateQueryErrors
0x10000 CONSTANT EvtSubscribeStrict 
\ } EVT_SUBSCRIBE_FLAGS;
\ typedef enum _EVT_RENDER_FLAGS {
0 CONSTANT EvtRenderEventValues
1 CONSTANT EvtRenderEventXml
2 CONSTANT EvtRenderBookmark 
\ } EVT_RENDER_FLAGS

EXPORT
USER EvtSession

: EVT-OPEN ( a u -- h ior)
    S>ZALLOC >R
    1 R@ EvtSession @ EvtOpenLog DUP ERR 
    R> FREE DROP
;

: EVT-RENDER { h \ buf size propCnt -- buf size ior }
    AT propCnt AT size 0 0 EvtRenderEventXml h 0 EvtRender DUP ERR  ERROR_INSUFFICIENT_BUFFER =
    IF DROP
        size ALLOCATE THROW TO buf
        AT propCnt AT size buf size EvtRenderEventXml h 0 EvtRender ERR
    THEN
    buf size 2/ ROT
;
: EVT-SUBSCRIBE-EVENT ( hEvent a-query u-query a-channel u-channel -- h ior )
    S>ZTEMP >R S>ZTEMP >R >R
    EvtSubscribeToFutureEvents 0 0 0 R> R> R> ROT    \ query channel event
    EvtSession @ EvtSubscribe DUP ERR 
;

: EVT-SUBSCRIBE-CALLBACK ( winproc-xt a u - ior)
;
: EVT-CLOSE ( h -- ior) EvtClose ERR ;

: EVT-NEXT { hEvents \ numEvents hEvent -- hEvent ? ior }
    AT numEvents 0 -1 AT hEvent 1 hEvents EvtNext ERR
    ?DUP 0= IF hEvent numEvents 1 = 0 ELSE 0 FALSE ROT THEN
;

;MODULE

\EOF
REQUIRE EVENT ../sync/event.f
REQUIRE WAIT ../sync/mutex.f
\ REQUIRE FAPPEND ../io/file.f
REQUIRE LOG ~nn/lib/log.f
REQUIRE EvtParser evtxml.f

: EnumResults { hSubs -- }
    BEGIN
        hSubs EVT-NEXT DROP
    WHILE
        DUP EVT-RENDER DROP
        \ 2DUP TYPE CR
        2DUP S" c:\tmp\events.log" LOG
             EvtXPARSE
        EVT-CLOSE DROP
    REPEAT
    DROP
;

: test
    { \ hEv hSubs -- }
    S" task_events" EVENT THROW DUP TO hEv
    S" *" S" Microsoft-Windows-TaskScheduler/Operational" 
    EVT-SUBSCRIBE-EVENT THROW TO hSubs
    hSubs EnumResults
    BEGIN -1 hEv WAIT 0= WHILE
        ." wait res=" . CR
        hSubs EnumResults
        hEv ResetEvent DROP
    REPEAT
    ." end..." CR
;

: test1
    { \ h -- }
    S" Microsoft-Windows-TaskScheduler/Operational" EVT-OPEN 0=
    IF TO h
 
        h EVT-CLOSE THROW
    ELSE DROP THEN
;
test
