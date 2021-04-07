\ REQUIRE { ~nn/lib/locals.f
REQUIRE Socket ~nn/lib/net/socket.f

CLASS: SocketLine2 <SUPER Socket
    var vReadBuf
    var vReadPos
    var vReadLen
    var vRetVS     \ буфер, в котором собирается строка, которую нужно вернуть по ReadLine
    var vCP     \ Code Page for i/o translating

1024 VALUE LINE_BUFF_SIZE         \ размер буфера

M: InitRead vReadLen 0! vReadPos 0! ;

CONSTR: init
    init
    LINE_BUFF_SIZE ALLOCATE THROW vReadBuf !
    vRetVS LINE_BUFF_SIZE VS-ALLOC
    InitRead
    vCP 0!
    ;
DESTR: free 
    vReadBuf @ ?FREE
    free ;

M: SetCP vCP ! ;

M: RestLen vReadLen @ vReadPos @ - ;
M: RestBuf ( -- a u ) \ в байтах
    vReadBuf @ vReadPos @ +
    RestLen
;

M: ReadBuf ( -- ior) 
    vReadBuf @ LINE_BUFF_SIZE Read 
    SWAP vReadLen ! vReadPos 0! 
\    RestBuf DUMP CR
;

M: SkipRest { n \ skip-len -- ior }
\ пропускает n байт (но не больше LINE_BUF_SIZE)
\ может привести к чтению новой порции
    n LINE_BUFF_SIZE MIN TO skip-len
    skip-len RestLen >
    IF  skip-len RestLen - TO skip-len
        ReadBuf vIOR ! \ ior игнорируем
    THEN
    skip-len RestLen MIN vReadPos +!
;


\ : SKIP-LF ( a u -- ) DUP IF OVER B@ 10 = IF 1- SWAP 1+ SWAP THEN THEN ;

M: ReadLine ( -- a u ior )
    0 vRetVS @ C!
    BEGIN
        RestBuf ?DUP 0= 
        IF DROP ReadBuf 
            ?DUP 
            IF 
                RestBuf ?DUP IF vCP @ >UNICODETEMP vRetVS VS+! THEN
                vRetVS VS@ ROT EXIT 
            THEN
            RestBuf
        THEN
        ( a u )
        2DUP CRLF DROP 1 BSEARCH
        IF ( a u a1 u1 )
            ROT SWAP - >R ( a a1 )
            vReadBuf @ - vReadPos !
            2 SkipRest
            R> TRUE
        ELSE
            2DROP FALSE
        THEN
        >R vCP @ >UNICODETEMP vRetVS VS+!
        R>
    UNTIL
    vRetVS VS@ 0
;

M: Write ( a u -- ior) vCP @ UNICODE>TEMP Write ;
M: WriteLine ( a u -- ior) 
    vCP @ UNICODE>TEMP 
\    CR 2DUP DUMP CR
    WriteLine ;

M: AcceptSocketLine ( -- new-socket-object ior)
    Sock AcceptSocket sIOR! >R
    SocketLine2 NEW  >R R@ -> vSock ! R> R>
;

;CLASS

\EOF

