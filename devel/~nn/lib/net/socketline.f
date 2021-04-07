\ REQUIRE { ~nn/lib/locals.f
REQUIRE Socket ~nn/lib/net/socket.f


CLASS: SocketLine <SUPER Socket
    var vReadBuf
    var vInBuf
    var vRestPos
    var vRestLen
    var vRetVS     \ буфер, в котором собирается строка, которую нужно вернуть по ReadLine
    var vCP     \ Code Page for i/o translating

1024 VALUE LINE_BUFF_SIZE         \ размер буфера

\ 0                                  \ структура "строчный сокет"
\ 4 -- sl_socket                     \ читаемый сокет
\ 4 -- sl_point                      \ смещение в буфере текущей позиции чтения
\ 4 -- sl_last                       \ адрес в буфере текущей позиции выборки
\ CONSTANT /sl

M: InitRest  vInBuf @ vRestPos ! vRestLen 0! ;

CONSTR: init
    init
    LINE_BUFF_SIZE ALLOCATE THROW vReadBuf !
    LINE_BUFF_SIZE CHARS ALLOCATE THROW vInBuf !
    vRetVS LINE_BUFF_SIZE VS-ALLOC
    InitRest  
    vCP 0!
    ;
DESTR: free 
    vReadBuf @ ?FREE
    vInBuf @ ?FREE
    free ;

M: SetCP vCP ! ;
M: SetUNICODE CP_UNICODE SetCP ;
M: IsUNICODE? CP_UNICODE vCP @ = ;
M: ReadU ( -- a1 len ior)
\ Возвращает уже декодированную строку
    vReadBuf @ LINE_BUFF_SIZE
    Read >R ( ior в R)
    ?DUP    ( len a len)
    IF
        vReadBuf @ SWAP vCP @ >UNICODETEMP 
    ELSE
        S" "
    THEN
    R> 
;

M: NextChar ( -- c ? ior)
    0 >R ( ior)
    vRestLen @ 0= 
    IF InitRest
       ReadU RDROP >R 
\       ." <" 2DUP TYPE ." >" CR
       DUP vRestLen ! vInBuf @ SWAP CMOVE 
    THEN
    vRestLen @ ?DUP 
    IF 
        1- vRestLen ! vRestPos @ DUP C@ SWAP CHAR+ vRestPos ! TRUE 
    ELSE
        0 FALSE
    THEN
    R>
;

M: ReadLine ( -- a u ior )
    0 vRetVS @ C!
    0 >R ( ior)
    BEGIN NextChar ?DUP IF RDROP >R THEN WHILE
        DUP 13 =
        IF DROP vRetVS VS@ R> EXIT THEN
        DUP 10 <> IF vRetVS VSC+! ELSE DROP THEN
    REPEAT
    DROP
    vRetVS VS@
    R>
;

M: Write ( a u -- ior) vCP @ UNICODE>TEMP Write ;
M: WriteLine ( a u -- ior) vCP @ UNICODE>TEMP WriteLine ;

M: AcceptSocketLine ( -- new-socket-object ior)
    Sock AcceptSocket sIOR! >R
    SocketLine NEW  >R R@ => vSock ! R> R>
;

;CLASS

\EOF

