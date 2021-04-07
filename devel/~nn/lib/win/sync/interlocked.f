\ $Id: interlocked.f,v 1.1 2011/02/17 15:01:32 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2011-02-17 10:28

MODULE: InterlockFunctions
\  InitializeSListHead (forwarder -> NTDLL.RtlInitializeSListHead)
\  InterlockedCompareExchange
\  InterlockedDecrement
\  InterlockedExchange
\  InterlockedExchangeAdd
\  InterlockedFlushSList (forwarder -> NTDLL.RtlInterlockedFlushSList)
\  InterlockedIncrement
\  InterlockedPopEntrySList (forwarder -> NTDLL.RtlInterlockedPopEntrySList)
\  InterlockedPushEntrySList (forwarder -> NTDLL.RtlInterlockedPushEntrySList)
\  QueryDepthSList (forwarder -> NTDLL.RtlQueryDepthSList)

WINAPI: InterlockedIncrement kernel32.dll
\ LONG __cdecl InterlockedIncrement(
\   __inout  LONG volatile *Addend
\ );
\ A pointer to the variable to be incremented.
\ The function returns the resulting incremented value.
\ The variable pointed to by the Addend parameter must be aligned on a 32-bit boundary;
\ otherwise, this function will behave unpredictably on multiprocessor x86 systems and
\ any non-x86 systems. See _aligned_malloc.
WINAPI: InterlockedDecrement kernel32.dll

8 CONSTANT /SLIST_HEADER
WINAPI: InitializeSListHead kernel32.dll
WINAPI: RtlInitializeSListHead NTDLL.DLL
\ void WINAPI InitializeSListHead(
\   __inout  PSLIST_HEADER ListHead
\ );

WINAPI: InterlockedFlushSList kernel32.dll
WINAPI: RtlInterlockedFlushSList NTDLL.dll
WINAPI: InterlockedPopEntrySList kernel32.dll
WINAPI: RtlInterlockedPopEntrySList NTDLL.dll
WINAPI: InterlockedPushEntrySList kernel32.dll
WINAPI: RtlInterlockedPushEntrySList NTDLL.dll
WINAPI: QueryDepthSList kernel32.dll
WINAPI: RtlQueryDepthSList NTDLL.DLL

EXPORT
: ilVARinit ( v -- ) 4 ALLOCATE THROW SWAP ! ;
: il1+ ( v -- ) @ InterlockedIncrement DROP ;
: il1- ( v -- ) @ InterlockedDecrement DROP ;

\ дальше не работает почему-то (на XP, по крайней мере)
0 [IF]
: ilSLinit ( v -- ) /SLIST_HEADER ALLOCATE THROW DUP ROT ! RtlInitializeSListHead ;

: ilSLpush ( item v -- ) 
    \ первое слово в структуре item должно быть выделено под ссылку, остальное - на усмотрение пользователя 
    \ item должно быть также выравнено на границе слова.
    @ RtlInterlockedPushEntrySList DROP ;
: ilSLpop  ( v -- item ) @ RtlInterlockedPopEntrySList ;
: ilSLfree ( v -- item ) @ InterlockedFlushSList ;
: ilSLsize ( v -- n ) @ RtlQueryDepthSList ;
[THEN]

;MODULE

\EOF

VARIABLE commonBUF

:NONAME ( нумбер-таск - )
 100 0 DO DUP EMIT
            8 ALLOCATE THROW commonBUF ilSLpush
            \ commonBUF @ InterlockedIncrement OVER ." t" . . 
    LOOP
    commonBUF ilSLsize . 
; TASK: incrTask


: test
    commonBUF ilSLinit
    commonBUF ilSLsize .
    [CHAR] + incrTask START DROP
    [CHAR] - incrTask START DROP
;

