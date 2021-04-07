\ Windows Sockets

MODULE: SOCK-MODULE
WINAPI: socket          WSOCK32.DLL
WINAPI: listen          WSOCK32.DLL
WINAPI: accept          WSOCK32.DLL
WINAPI: connect         WSOCK32.DLL
WINAPI: send            WSOCK32.DLL
WINAPI: recv            WSOCK32.DLL
WINAPI: closesocket     WSOCK32.DLL
WINAPI: bind            WSOCK32.DLL
WINAPI: ioctlsocket     WSOCK32.DLL
WINAPI: WSAGetLastError WSOCK32.DLL
WINAPI: gethostbyaddr   WSOCK32.DLL
WINAPI: gethostbyname   WSOCK32.DLL
\ WINAPI: gethostname     WS2_32.DLL
WINAPI: gethostname     WSOCK32.DLL
WINAPI: getpeername     WSOCK32.DLL
WINAPI: WSAStartup      WSOCK32.DLL
WINAPI: WSACleanup      WSOCK32.DLL
WINAPI: inet_addr       WSOCK32.DLL
WINAPI: inet_ntoa       WSOCK32.DLL
WINAPI: setsockopt      WSOCK32.DLL
WINAPI: shutdown        WSOCK32.DLL
\ WINAPI: WSASocketA      WSOCK32.DLL
WINAPI: sendto          WSOCK32.DLL
WINAPI: recvfrom        WSOCK32.DLL
WINAPI: WSASetLastError WSOCK32.DLL

(  
1  CONSTANT SOCK_STREAM
2  CONSTANT SOCK_DGRAM
-1 CONSTANT INVALID_SOCKET
-1 CONSTANT SOCKET_ERROR
2  CONSTANT PF_INET
2  CONSTANT AF_INET
6  CONSTANT IPPROTO_TCP
17 CONSTANT IPPROTO_UDP

BASE @ HEX
FFFF CONSTANT SOL_SOCKET
0080 CONSTANT SO_LINGER
0020 CONSTANT SO_BROADCAST
1005 CONSTANT SO_SNDTIMEO
1006 CONSTANT SO_RCVTIMEO
BASE !
)

\ typedef struct WSAData {
\   WORD           wVersion;
\   WORD           wHighVersion;
\   char           szDescription[WSADESCRIPTION_LEN+1];
\   char           szSystemStatus[WSASYS_STATUS_LEN+1];
\   unsigned short iMaxSockets;
\   unsigned short iMaxUdpDg;
\   char FAR       *lpVendorInfo;
\ } WSADATA, *LPWSADATA;

0 VALUE WSADATA
0 
2                       -- wVersion
2                       -- wHighVersion
WSADESCRIPTION_LEN 1+   -- szDescription
WSASYS_STATUS_LEN 1+    -- szSystemStatus
2                       -- iMaxSockets
2                       -- iMaxUdpDg
CELL                    -- lpVendorInfo
CONSTANT /WSADATA

0
2 -- sin_family
2 -- sin_port
4 -- sin_addr
8 -- sin_zero
CONSTANT /sockaddr_in

EXPORT

\ CREATE sock_addr HERE /sockaddr_in DUP ALLOT ERASE
\ AF_INET sock_addr sin_family W!

CREATE LINGER 1 W, 6000 W,
CREATE BROADCAST -1 ,

: CreateSocket ( -- socket ior )
  IPPROTO_TCP SOCK_STREAM PF_INET
  socket DUP INVALID_SOCKET =
  IF WSAGetLastError
  ELSE 0
       OVER >R 4 LINGER SO_LINGER SOL_SOCKET R>
       setsockopt OR
  THEN
;

CREATE TIMEOUT 600000 ,

: CreateSocketWithTimeout ( -- socket ior )
  IPPROTO_TCP SOCK_STREAM PF_INET
  socket DUP INVALID_SOCKET =
  IF WSAGetLastError
  ELSE 0
       OVER >R 4 LINGER SO_LINGER SOL_SOCKET R>
       setsockopt OR
       OVER >R 4 TIMEOUT SO_SNDTIMEO SOL_SOCKET R>
       setsockopt OR
       OVER >R 4 TIMEOUT SO_RCVTIMEO SOL_SOCKET R>
       setsockopt OR
  THEN
;
: SetSocketTimeout ( timeout socket -- ior )
  SWAP TIMEOUT !
  DUP >R 4 TIMEOUT SO_SNDTIMEO SOL_SOCKET R>
  setsockopt
  SWAP >R 4 TIMEOUT SO_RCVTIMEO SOL_SOCKET R>
  setsockopt OR
;
: CreateUdpSocket ( -- socket ior )
  IPPROTO_UDP SOCK_DGRAM PF_INET
  socket DUP INVALID_SOCKET =
  IF WSAGetLastError
  ELSE 0
\       OVER >R 4 LINGER SO_LINGER SOL_SOCKET R>
\       setsockopt OR
  THEN
;
: CreateBroadcastSocket ( -- socket ior )
  IPPROTO_UDP SOCK_DGRAM PF_INET
  socket DUP INVALID_SOCKET =
  IF WSAGetLastError
  ELSE 0
       OVER >R 4 BROADCAST SO_BROADCAST SOL_SOCKET R>
       setsockopt OR
  THEN
;
: ToRead ( socket -- n ior )
  \ сколько байт можно сейчас прочесть из сокета
  \ можно использовать перед ReadSocket для того чтобы
  \ избежать блокирования при n=0
  4 ALLOCATE THROW >R R@ 0!
  R@ [ HEX ] 4004667F [ DECIMAL ] ROT ioctlsocket SOCKET_ERROR =
  IF 0 WSAGetLastError ELSE R@ @ 0 THEN R> FREE THROW
;

: ConnectSocket ( IP port socket -- ior )
    { s \ sock_addr -- }
    /sockaddr_in ALLOCATE ?DUP IF >R 2DROP R> EXIT THEN TO sock_addr
    AF_INET sock_addr sin_family W!
  256 /MOD SWAP 256 * +
  sock_addr sin_port W!
  sock_addr sin_addr !
  /sockaddr_in sock_addr s connect SOCKET_ERROR =
  IF WSAGetLastError ELSE 0 THEN
  sock_addr FREE DROP
;
: CloseSocket ( s -- ior )
  DUP >R 4 LINGER SO_LINGER SOL_SOCKET R> setsockopt DROP
\  2 OVER shutdown DROP
  closesocket SOCKET_ERROR =
  IF WSAGetLastError ELSE 0 THEN
;
: WriteSocket ( addr u s -- ior )
  >R SWAP 2>R 0 2R> R> send SOCKET_ERROR =
  IF WSAGetLastError ELSE 0 THEN
;
: WriteSocketLine ( addr u s -- ior )
  DUP >R WriteSocket ?DUP IF RDROP EXIT THEN
  LT LTL @ R> WriteSocket
;
: WriteSocketCRLF ( s -- ior )
  S" " ROT WriteSocketLine
;
: ReadSocket ( addr u s -- rlen ior )
  >R SWAP 2>R 0 2R> R> recv 
  DUP SOCKET_ERROR =
  IF WSAGetLastError ELSE 0 THEN
  OVER 0= IF DROP -1002 THEN
  ( если принято 0, то обрыв соединения )
;
: GetHostName { IP -- addr u ior }
  PF_INET 4 AT IP gethostbyaddr
  ?DUP IF @ BASCIIZ> ANSI>TEMP 0 ELSE S" " WSAGetLastError THEN
;
: Get.Host.Name ( addr u -- addr u ior )
  >ANSITEMP
  DROP inet_addr GetHostName >R ANSI>TEMP R>
;
: GetHostIP ( addr u -- IP ior )
  >ANSITEMP
  OVER inet_addr DUP -1 <> IF NIP NIP 0 EXIT ELSE DROP THEN
  DROP gethostbyname DUP IF 3 CELLS + @ @ @ 0
                         ELSE WSAGetLastError THEN
;
\ CREATE sock_addr2 HERE /sockaddr_in DUP ALLOT ERASE
\ AF_INET sock_addr2 sin_family W!

: GetPeerName { s \ sock_addr len -- addr u ior }
    /sockaddr_in ALLOCATE ?DUP IF  EXIT THEN TO sock_addr
    AF_INET sock_addr sin_family W!
  /sockaddr_in TO len 
  AT len sock_addr s getpeername SOCKET_ERROR =
  IF S" " WSAGetLastError
  ELSE sock_addr sin_addr @ GetHostName THEN
  sock_addr FREE DROP
;
: GetPeerIP ( s -- IP ior )
  /sockaddr_in CELL+ ALLOCATE THROW >R
  /sockaddr_in R@ !
  R@ DUP CELL+ ROT getpeername SOCKET_ERROR =
  IF 0 WSAGetLastError
  ELSE R@ CELL+ sin_addr @ 0 THEN
  R> FREE THROW
;
: GetPeerIP&Port ( s -- IP port ior )
  /sockaddr_in CELL+ ALLOCATE THROW >R
  /sockaddr_in R@ !
  R@ DUP CELL+ ROT getpeername SOCKET_ERROR =
  IF 0 0 WSAGetLastError
  ELSE R@ CELL+ sin_addr @ R@ CELL+ sin_port W@ 256 /MOD SWAP 256 * + 0 THEN
  R> FREE THROW
;

: SocketsStartup ( -- ior )
    /WSADATA GLOBAL-ALLOCATE THROW TO WSADATA
    WSADATA 257 WSAStartup
;
: SocketsCleanup ( -- ior )
    WSACleanup
;

: BindSocket ( port s -- ior )
  >R /sockaddr_in ALLOCATE ?DUP IF NIP R> DROP EXIT THEN
  >R
  256 /MOD SWAP 256 * +
  R@ sin_port W!
  AF_INET R@ sin_family W!
  R@
  0 R@ sin_addr !
  /sockaddr_in R> R> bind SWAP FREE DROP SOCKET_ERROR =
  IF WSAGetLastError ELSE 0 THEN
;
: ListenSocket ( s -- ior )
  2 SWAP listen SOCKET_ERROR =
  IF WSAGetLastError ELSE 0 THEN
;
CREATE SINLEN /sockaddr_in ,

: AcceptSocket ( s -- s2 ior )
  SINLEN HERE ROT accept DUP INVALID_SOCKET =
  IF WSAGetLastError
  ELSE 0
       OVER >R 4 LINGER SO_LINGER SOL_SOCKET R>
       setsockopt OR
  THEN
;
: IP>S ( IP -- addr u )
  >R 0 0 <# 2DROP R@  0x1000000 U/ 0xFF AND 0 #S [CHAR] . HOLD
            2DROP R@    0x10000 U/ 0xFF AND 0 #S [CHAR] . HOLD
            2DROP R@      0x100 U/ 0xFF AND 0 #S [CHAR] . HOLD
            2DROP R>               0xFF AND 0 #S
         #>
;


: GET-TR ( addr u - addr1 u1 u2)
    DUP IF  
            0 0 2SWAP >NUMBER
            DUP IF 1- SWAP CHAR+ SWAP THEN
            2SWAP D>S 0xFF AND 
        ELSE 0 THEN ;
: (S>IP) ( a u -- a1 u1 ip )
    BASE @ >R DECIMAL
    GET-TR                   >R
    GET-TR 0x100      * R> + >R
    GET-TR 0x10000    * R> + >R
    GET-TR 0x1000000  * R> + >R
    R>
    R> BASE !
;
: S>IP ( addr u -- IP) (S>IP) NIP NIP ;

: S>IP/MASK ( addr u -- IP MASK )
    (S>IP) >R
    ?DUP 
    IF
        DUP 6 > IF (S>IP) NIP NIP 
        ELSE S>NUM 0 MAX 32 MIN 32 SWAP - 0xFFFFFFFF SWAP RSHIFT THEN
    ELSE
        DROP 0xFFFFFFFF
    THEN
    R> SWAP
;

: IP-IN-NETWORK? ( ip network-ip network-mask -- ? )
    TUCK AND >R AND R> =
;

: IP-IN-NETWROK-LIST? ( ip list -- ?) 
    BEGIN @ ?DUP WHILE >R
      DUP R@ NodeValue ASCIIZ> S>IP/MASK IP-IN-NETWORK?
      IF DROP RDROP TRUE EXIT THEN
      R>
    REPEAT
    DROP
    FALSE
;
: FIT-IP? { ip list xlist -- ? }
    TRUE  list  ?DUP IF @ IF DROP ip list  IP-IN-NETWROK-LIST? THEN THEN 
    FALSE xlist ?DUP IF @ IF DROP ip xlist IP-IN-NETWROK-LIST? THEN THEN
    0= AND 
;

;MODULE

\ : GET-SOCK-MESSAGE ( num -- c-addr u)
\    S" E:\BIN\SPF\EXT\SOCKETS\SOCKETS.ERR" GET-MESSAGE DROP ;
