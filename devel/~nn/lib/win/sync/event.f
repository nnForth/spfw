\ $Id: event.f,v 1.3 2013/02/13 04:59:35 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2006-04-11 15:42

REQUIRE S>ZTEMP ~nn/lib/string.f
REQUIRE EVAL-SUBST ~nn/lib/subst.f

WINAPI: CreateEventW KERNEL32.DLL

WINAPI: ResetEvent KERNEL32.DLL
WINAPI: SetEvent KERNEL32.DLL
\ BOOL WINAPI ResetEvent( __in  HANDLE hEvent );

: EVENT ( a u -- h ior )  
    ?DUP IF S>ZTEMP ELSE DROP 0 THEN 
    0 1 0 CreateEventW DUP ERR ;

USER evtCOUNT
: AUTO-NAME-EVENT ( -- h ior )
    evtCOUNT 1+! S" Event-%evtCOUNT @%-%GetCurrentThreadId%-%hh%-%mm%-%ss%" EVAL-SUBST
    EVENT ;

