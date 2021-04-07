\ $Id: pipe.f,v 1.1 2007/11/29 13:33:21 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2007-11-29 11:42
REQUIRE AllAllowedSA ~nn/lib/win/sec/sd.f

WINAPI: CreateNamedPipeW KERNEL32.DLL

\ HANDLE CreateNamedPipe(
\   LPCTSTR lpName,
\   DWORD dwOpenMode,
\   DWORD dwPipeMode,
\   DWORD nMaxInstances,
\   DWORD nOutBufferSize,
\   DWORD nInBufferSize,
\   DWORD nDefaultTimeOut,
\   LPSECURITY_ATTRIBUTES lpSecurityAttributes
\ );
\ 
WINAPI: ConnectNamedPipe KERNEL32.DLL
\ BOOL ConnectNamedPipe(
\   HANDLE hNamedPipe,
\   LPOVERLAPPED lpOverlapped
\ );

WINAPI: DisconnectNamedPipe KERNEL32.DLL
WINAPI: FlushFileBuffers KERNEL32.DLL

4096 CONSTANT PIPE-BUFSIZE
: CREATE-PIPE ( a u -- h ior )
    S>ZALLOC >R
    AllAllowedSA
    NMPWAIT_USE_DEFAULT_WAIT
    PIPE-BUFSIZE
    PIPE-BUFSIZE
    PIPE_UNLIMITED_INSTANCES
    PIPE_TYPE_BYTE
    ( PIPE_TYPE_MESSAGE)           \  message type pipe 
    PIPE_READMODE_BYTE
    ( PIPE_READMODE_MESSAGE) OR    \  message-read mode 
    PIPE_WAIT OR
    PIPE_ACCESS_DUPLEX
    R@ CreateNamedPipeW DUP INVALID_HANDLE_VALUE <> ERR
    R> FREE DROP
;

: CONNECT-PIPE ( h -- ? ) 0 SWAP ConnectNamedPipe 0<> ;

:NONAME { hp \ buf1 buf2 -- }
    ." get-from-pipe started: " hp . CR
    PIPE-BUFSIZE CELL+ ALLOCATE THROW TO buf1 
    PIPE-BUFSIZE CELL+ ALLOCATE THROW TO buf2 
    S" hello from pipe" hp WRITE-LINE ." write1=" . CR
    BEGIN buf1 PIPE-BUFSIZE 1 CHARS / hp READ-LINE 
        ?DUP IF DUP ERROR_BROKEN_PIPE = IF 2DROP FALSE ELSE THROW THEN THEN 
    WHILE
        ." read pipe: " buf1 SWAP TYPE CR
    REPEAT
    DROP
   hp FlushFileBuffers DROP
   hp DisconnectNamedPipe DROP
   hp CLOSE-FILE DROP  
; TASK: get-from-pipe


:NONAME { a \ h -- }
    ." put-to-pipe started: " a ASCIIZ> TYPE CR
    1000 PAUSE
    a ASCIIZ> R/W OPEN-FILE ?DUP IF ." error open file # " . CR EXIT THEN TO h
    1000 PAUSE
    ." 1 " S" this is a first line" h WRITE-LINE . CR
    ." 2 " S" this is a second line" h WRITE-LINE . CR
    h CLOSE-FILE . CR
; TASK: put-to-pipe

: test { \ hp -- }
    BEGIN
      S" \\.\pipe\mypipe1" 2DUP CREATE-PIPE THROW TO hp
      DROP put-to-pipe START CLOSE-FILE DROP
      hp CONNECT-PIPE 
      IF
        hp get-from-pipe START CLOSE-FILE DROP
      ELSE hp CLOSE-FILE DROP THEN
      5000 PAUSE
    AGAIN
;

test
