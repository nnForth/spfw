REQUIRE CLASS: ~nn/lib/class.f
REQUIRE CreateSocket ~nn/lib/net/sock.f
REQUIRE S>ZALLOC ~nn/lib/string.f
REQUIRE GET ~nn/lib/win/sync/mutex.f

CLASS: Socket
    var vSock
    var vPort
    var vAddr   \ az IP or hostname
    var vIOR    \ i/o result

    M: Sock vSock @ ;
VARIABLE SOCKET-INIT
VARIABLE SOCKET-RES

: sIOR! ( ior -- ior ) DUP vIOR ! ;

: ?INIT
    SOCKET-RES GET
    SOCKET-INIT @ 0=
    IF 
        SocketsStartup ELSE 0 THEN
    SOCKET-INIT 1+!
    SOCKET-RES RELEASE    
    vIOR !
;

: ?CLEAN
    SOCKET-RES GET
    SOCKET-INIT @ 0 >
    IF -1 SOCKET-INIT +! THEN
    SOCKET-INIT @ 0=
    IF SocketsCleanup ELSE 0 THEN
    SOCKET-RES RELEASE
    vIOR !
;

M: Close ( -- ior)
    Sock ?DUP
    IF
\ [ DEBUG? ] [IF] ." CloseSocket " DUP . CR [THEN]    
        vSock 0! CloseSocket 
\ [ DEBUG? ] [IF] ." CloseSocket res " DUP . CR [THEN]
           sIOR! 
    ELSE 0 THEN ;

CONSTR: init ?INIT ;
DESTR: free Close DROP ?CLEAN ;

M: Addr! ( a u -- ) S>ZALLOC vAddr ! ;
M: Create ( -- ior ) CreateSocket sIOR! SWAP vSock ! ;
M: Bind   ( -- ior )  vPort @ Sock BindSocket sIOR! ;
M: Listen ( -- ior ) Sock ListenSocket sIOR! ;
M: Read ( a u -- rlen ior) Sock ReadSocket sIOR! ;
M: Write ( a u -- ior) Sock WriteSocket sIOR! ;
M: WriteLine ( a u -- ior) Sock WriteSocketLine sIOR! ;
M: WriteCRLF ( a u -- ior) Sock WriteSocketCRLF sIOR! ;
M: Accept ( -- new-socket ior) Sock AcceptSocket sIOR! ;
M: AcceptSocket ( -- new-socket-object/0 ior )
    Accept ?DUP 0= 
    IF Socket NEW  >R R@ -> vSock ! R> 0 THEN
;
M: PeerName ( -- a u ior ) Sock GetPeerName sIOR! ;
M: PeerIP ( -- n ior) Sock GetPeerIP sIOR! ;
M: SetTimeout ( timeout -- ior ) Sock SetSocketTimeout sIOR! ;
M: ToRead ( -- n ior) Sock ToRead sIOR! ;

M: IPAddr ( -- IP ior)
    vAddr @ 0= ABORT" vAddr is 0"
    vAddr @AZ GetHostIP sIOR! ;

M: Connect ( -- ior) IPAddr DROP vPort @ Sock ConnectSocket sIOR! ;

;CLASS

WARNING @ WARNING 0!
WITH Socket
: SAVE
    SOCKET-INIT 0!
    SOCKET-RES 0!
    SAVE
;
ENDWITH
WARNING !
