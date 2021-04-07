\ $Id: http.f,v 1.12 2013/03/19 18:50:36 nncron38 Exp $
\ File:         http.f
TRUE TO DEBUG?

REQUIRE [T ~nn/lib/tracer.f

REQUIRE SetPropS ~nn/lib/lisp.f
REQUIRE base64 ~nn/lib/encrypt/base64.f
REQUIRE CLASS: ~nn/lib/class.f
REQUIRE SocketLine2 ~nn/lib/net/socketline2.f
REQUIRE RE-MATCH ~nn/lib/regexpw.f
REQUIRE TEMP-FILE-NAME ~nn/lib/win/io/tempfile.f
REQUIRE CREATE-FILE-WITH-DIRS ~nn/lib/win/io/file.f

: BasicAuthVal ( a u -- a1 u1)
   DUP 2* ALLOCATE THROW >R
   R@ 0 TO 64offset base64  F" Basic {s}"
   [ DEBUG? ] [IF]    ." BasicAuthVal: " 2DUP TYPE CR [THEN]
   R> FREE DROP
;

CLASS: HTTPConnection <SUPER SocketLine2
    var vServer
    var vServerPort
    var vPath
    var vProxy
    var vProxyPort
    var vFieldList
    var vURL
    var vFH
    var vUserAgent
    var vAddField
    var vProt
    var vResultCode
    var vProxy-Authorization
    var vAuthorization

M: Proxy! S>ZALLOC vProxy ! ;
M: ProxyPort! vProxyPort ! ;
M: Server! S>ZALLOC vServer ! ;
M: ServerPort! vServerPort ! ;
M: Proxy-Authorization! S>ZALLOC vProxy-Authorization ! ;
    

M: URL ( a u -- )
    2DUP S>ZALLOC vURL !
    {{ REGEXP-MODULE   RE-DATA @ >R RE-DATA 0! }}
    S" /(http\:\/\/)?((.*)@)?([^\/:]*)(\:\d*)?(\/.*)?/i" RE-MATCH
    IF
    {{ RE
        [ DEBUG? ] 
        [IF]
        ." All=" $0 TYPE CR
        ." Auth=" $3 TYPE CR
        ." Server=" $4 TYPE CR
        ." Port=" $5 TYPE CR
        ." Path=" $6 TYPE CR
        [THEN]
        $1 ?DUP 0= IF DROP S" http://" THEN S>ZALLOC vProt !
        $3 ?DUP IF BasicAuthVal S>ZALLOC vAuthorization ! ELSE DROP THEN
        $4 Server!
        $5 ?DUP IF 1 /STRING S>NUM vServerPort ! ELSE DROP THEN
        $6 ?DUP 0= IF DROP S" /" THEN S>ZALLOC vPath !
    }}
    THEN
    {{ REGEXP-MODULE  R> RE-DATA ! }}
;

CONSTR: init ( a u -- )
    init
    80 vServerPort !
    80 vProxyPort !
    URL
    Z" Mozilla/4.0 (compatible; MSIE 6.0; Windows NT 4.0)" vUserAgent !
;

: free-fields 
    [NONAME NodeValue DUP @ ?FREE DUP CELL+ @ ?FREE ?FREE NONAME] 
    vFieldList DoList
    vFieldList FreeList ;

DESTR: free free  
    vPath   @ ?FREE2
    vProxy  @ ?FREE
    vServer @ ?FREE
    vURL    @ ?FREE
    vUserAgent @ ?FREE2
    vProt @ ?FREE2
    vProxy-Authorization @ ?FREE2
    free-fields ;

M: AddField ( a-name u-name a-val u-val -- )  2SWAP vFieldList SetPropS ;

M: GetField ( a u -- a1 u1) vFieldList GetPropS ;

DEBUG?
[IF]
: ShowFields
    vFieldList 
    BEGIN @ ?DUP WHILE
      DUP
      NodeValue DUP @AZ TYPE ." =" CELL+ @AZ TYPE CR
    REPEAT
;
[THEN]

M: SetAddr
    vProxy @
    IF vProxy @AZ
       vProxyPort @ 
    ELSE
       vServer @AZ
       vServerPort @ 
    THEN
    vPort ! Addr!
;
            
M: RequestString ( a1 u1 -- a2 u2)
    0.
    <# S"  HTTP/1.1" HOLDS 
          vProxy @ IF \ vURL @AZ
                       vPath @AZ HOLDS
                       vServerPort @ ?DUP IF S>D #S [CHAR] : HOLD 2DROP THEN
                       vServer @AZ HOLDS
                       vProt @AZ HOLDS
                   ELSE vPath @AZ  HOLDS THEN
          BL HOLD
          2SWAP HOLDS #> 
    [ DEBUG? ] [IF] 2DUP TYPE CR [THEN]
;

M: SendOption ( a1 a2 u2 -- )
    ROT @ ?DUP 
    IF ASCIIZ> <# HOLDS S" : " HOLDS HOLDS 0. #> WriteLine THROW
    ELSE 2DROP THEN ;

M: SendRequest ( a u -- )
    SetAddr
    Create THROW 
    Connect THROW
    RequestString  WriteLine THROW
    vUserAgent S" User-Agent" SendOption
\    Wget/1.8"  WriteLine
    vServer S" Host"          SendOption
    S" Accept: */*"           WriteLine THROW
    vProxy-Authorization S" Proxy-Authorization" SendOption
    vAuthorization S" Authorization" SendOption
    vAddField @ ?DUP IF ASCIIZ> WriteLine THROW THEN
\    S" Connection: Keep-Alive" WriteLine
\    S" Pragma: no-cache"
    WriteCRLF THROW ;

M: GetHeader ( -- )
    {{ REGEXP-MODULE   RE-DATA @ >R RE-DATA 0! }}
    free-fields
    BEGIN 
    ReadLine 
    THROW ?DUP
    WHILE
[ DEBUG? ] [IF]  ." --"  2DUP TYPE CR [THEN]
      2DUP S" /(.*): (.*)/" RE-MATCH
      {{ RE
      IF  $1 $2 AddField THEN
      S" /HTTP\/\d\.\d (\d+) /" RE-MATCH
      IF $1 S>NUM DUP . CR vResultCode ! THEN
      }}
    REPEAT
[ DEBUG? ] [IF] ShowFields [THEN]
    DROP
    {{ REGEXP-MODULE  R> RE-DATA ! }}
;

M: HEAD ( -- ior)
    [NONAME
      S" HEAD" SendRequest
      GetHeader
      Close
    NONAME] CATCH 
    [ DEBUG? ] [IF] ShowFields [THEN]
;

\ MACRO store " cont-len stored - MIN ( a u ) DUP AT stored +! TUCK pos SWAP BMOVE AT pos +! "
var vStoreXT ( a u -- )

MACRO store " DUP AT stored +! vStoreXT @ EXECUTE "

M: (GET-BODY-BY-LENGTH) ( -- )
    { \ buf cont-len stored pos -- a u }
    S" Content-Length" GetField S>NUM TO cont-len
[ DEBUG? ] [IF] ." ...Content-Length=" cont-len . CR [THEN]
    cont-len 
    IF
        0 TO stored
        RestBuf store 
        BEGIN
            stored cont-len <
            DUP IF ReadBuf 0= AND THEN
        WHILE
           RestBuf store
        REPEAT
    THEN
;
MACRO chunk-store " RestBuf chunk-size stored - MIN DUP AT stored +! pos OVER SkipRest BSTORE TO pos "

M: GET-CHUNK ( -- a u )
    { \ chunk-size buf pos stored -- }
    ReadLine THROW
    BASE @ >R HEX S>NUM R> BASE ! 
    DUP TO chunk-size
    TEMP-ALLOC DUP TO buf TO pos
    0 TO stored
    chunk-store
    BEGIN 
        stored chunk-size <
    WHILE
        ReadBuf THROW
        chunk-store
    REPEAT
    2 SkipRest \ пропускаем последний CRLF, он не учтён в размере чанка
    buf stored
;

M: (GET-BODY-CHUNCKED)
    BEGIN
        GET-CHUNK ?DUP
    WHILE
        vStoreXT @ EXECUTE
    REPEAT
    DROP
;

M: (GET-BODY) ( xt -- )
    vStoreXT !
    S" Transfer-Encoding" GetField S" chunked" COMPARE 0=
    IF 
        (GET-BODY-CHUNCKED)
    ELSE
        (GET-BODY-BY-LENGTH)
    THEN
;
var vStoreBuf
var vStoreLen
var vNeedConvert

M: StoreS ( a u -- )
    vNeedConvert @ IF vCP @ >UNICODETEMP CHARS THEN
    vStoreBuf @ 0= 
    IF vStoreBuf OVER CELL+ VMEM-ALLOCATE THROW 
    ELSE vStoreBuf OVER vStoreLen @ CELL+ + VMEM-RESIZE THROW
    THEN
    ( a u )
    vStoreBuf @ vStoreLen @ + SWAP DUP vStoreLen +!
    BMOVE
;

M: GetBodyS ( -- a u )
    vStoreBuf VMEM-FREE THROW
    vStoreBuf 0! vStoreLen 0!
    ['] StoreS (GET-BODY)
    vStoreBuf @ vStoreLen @ 
    vNeedConvert @ 
    IF CHAR/ S>TEMP 
    ELSE DUP TEMP-ALLOC SWAP 2DUP 2>R BMOVE 2R> THEN
    vStoreBuf VMEM-FREE THROW
;

M: GETS ( -- a1 u1 ior )
\ прочитать содержимое страницы в строку
    [NONAME
      S" GET" SendRequest
      GetHeader
      GetBodyS
      Close THROW
    NONAME] CATCH 
    DUP IF S" " ROT THEN
;

M: StoreF ( a u -- ) vFH @ WRITE-FILE THROW ;
M: GetBodyF ['] StoreF (GET-BODY) ;

\ M: GetBody { \ buf len-buf cont-len len -- }
\     S" Content-Length" GetField S>NUM TO cont-len
\ [ DEBUG? ] [IF] ." Content-Length=" cont-len . CR [THEN]
\     512 TO len-buf
\     len-buf CHARS ALLOCATE THROW TO buf 
\     RestBuf DUP TO len  
\     vFH @ WRITE-FILE THROW
\     BEGIN
\       len cont-len < cont-len 0= OR
\       IF
\           buf len-buf Sock ReadSocket DUP -1002 =
\           IF 2DROP FALSE ELSE THROW THEN
\           ?DUP
\       ELSE
\         FALSE
\       THEN
\     WHILE
\        DUP AT len +!
\        buf SWAP \ 2DUP TYPE CR
\        vFH @ WRITE-FILE THROW
\     REPEAT
\     buf FREE THROW
\ ;

M: GETF ( a u -- ior)
    R/W CREATE-FILE-WITH-DIRS THROW vFH !
    [NONAME
      S" GET" SendRequest
      GetHeader
      GetBodyF
      Close THROW
    NONAME] CATCH 
    vFH @ CLOSE-FILE DROP
;

M: Last-Modified ( -- a u ior)
    HEAD ?DUP
    IF S" " ROT 
    ELSE
      S" Last-Modified" GetField ?DUP 0=
      IF DROP  S" Content-Length" GetField THEN
      0
    THEN
;

;CLASS

USER-VALUE HTTP-RESULT
VARIABLE HTTPProxy
VARIABLE HTTPProxyPort   3128 HTTPProxyPort !
VARIABLE HTTPProxy-Authorization
VARIABLE HTTPProxy-Authorization-Type

: HTTPProxy: get-string S>ZALLOC HTTPProxy ! ;
: HTTPProxyPort: get-number HTTPProxyPort ! ;
: HTTPProxy-Authorization: 
    get-string 
    HTTPProxy-Authorization-Type @
    CASE
       0 OF
           DUP 2* ALLOCATE THROW >R
           R@ 0 TO 64offset base64 F" Basic {s}"
            [ DEBUG? ] 
            [IF]
               ." HTTPProxy-Authorization: " 2DUP TYPE CR 
            [THEN]
           R> FREE DROP
       ENDOF
    ENDCASE
    S>ZALLOC HTTPProxy-Authorization !
;

: new-http ( a u -- http )
    { \ * HTTPConnection http -- http }
    HTTPConnection NEW TO http
    HTTPProxy @ ?DUP 
    IF ASCIIZ> http Proxy! HTTPProxyPort @ http ProxyPort! 
        HTTPProxy-Authorization @ ?DUP
        IF ASCIIZ> http Proxy-Authorization! THEN
    THEN 
    http SELF
;

: HTTP-LM ( a u -- a u ior)
    { \ * HTTPConnection http --- }
    new-http TO http
    http Last-Modified
    ?DUP 0= IF S>TEMP 0 THEN
    http vResultCode @ TO HTTP-RESULT
    http Delete
;


: HTTP-SAVE { a-file u-file a u \ * HTTPConnection http -- ior }
    a u new-http TO http
    a-file u-file http GETF
    http vResultCode @ TO HTTP-RESULT
    http Delete
;

: HTTP-GET { a u \ * HTTPConnection http -- a u ior }
    a u new-http TO http
    http GETS
    http vResultCode @ TO HTTP-RESULT
    http Delete
;

S" http://www.nncron.ru/index_ru.shtml" HTTP-GET
.S

\EOF


