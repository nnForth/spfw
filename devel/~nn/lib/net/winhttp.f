\ $Id: winhttp.f,v 1.6 2013/05/28 08:50:03 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-03-19 22:05

REQUIRE SetPropS ~nn/lib/lisp.f
REQUIRE base64 ~nn/lib/encrypt/base64.f
REQUIRE RE-MATCH ~nn/lib/regexpw.f
REQUIRE [T ~nn/lib/tracer.f
REQUIRE JSON-PARSE ~nn/lib/json.f

CLASS: WIN-HTTP

WINAPI: WinHttpOpen winhttp.dll
\     HINTERNET WINAPI WinHttpOpen( _In_opt_  LPCWSTR pwszUserAgent, _In_      DWORD dwAccessType,
\       _In_      LPCWSTR pwszProxyName, _In_      LPCWSTR pwszProxyBypass, _In_      DWORD dwFlags);
WINAPI: WinHttpCloseHandle winhttp.dll
\ BOOL WINAPI WinHttpCloseHandle(_In_  HINTERNET hInternet);

WINAPI: WinHttpOpenRequest winhttp.dll
\ HINTERNET WINAPI WinHttpOpenRequest(  _In_  HINTERNET hConnect,  _In_  LPCWSTR pwszVerb,
\   _In_  LPCWSTR pwszObjectName,  _In_  LPCWSTR pwszVersion,  _In_  LPCWSTR pwszReferrer,
\   _In_  LPCWSTR *ppwszAcceptTypes,  _In_  DWORD dwFlags);

WINAPI: WinHttpConnect winhttp.dll
\ HINTERNET WINAPI WinHttpConnect(  _In_        HINTERNET hSession,  _In_        LPCWSTR pswzServerName,
\   _In_        INTERNET_PORT nServerPort,  _Reserved_  DWORD dwReserved);

WINAPI: WinHttpSendRequest winhttp.dll
\ BOOL WINAPI WinHttpSendRequest(_In_ HINTERNET hRequest, _In_opt_ LPCWSTR pwszHeaders, _In_ DWORD dwHeadersLength,
\   _In_opt_ LPVOID lpOptional, _In_ DWORD dwOptionalLength, _In_ DWORD dwTotalLength, _In_ DWORD_PTR dwContext);

WINAPI: WinHttpReceiveResponse winhttp.dll
\ BOOL WINAPI WinHttpReceiveResponse(_In_ HINTERNET hRequest, _Reserved_ LPVOID lpReserved );

WINAPI: WinHttpQueryHeaders winhttp.dll
\ BOOL WINAPI WinHttpQueryHeaders(_In_ HINTERNET hRequest, _In_ DWORD dwInfoLevel, _In_opt_ LPCWSTR pwszName,
\   _Out_ LPVOID lpBuffer, _Inout_ LPDWORD lpdwBufferLength, _Inout_ LPDWORD lpdwIndex );

WINAPI: WinHttpQueryDataAvailable winhttp.dll
\ BOOL WINAPI WinHttpQueryDataAvailable(_In_   HINTERNET hRequest, _Out_  LPDWORD lpdwNumberOfBytesAvailable);

WINAPI: WinHttpReadData winhttp.dll
\ BOOL WINAPI WinHttpReadData(_In_   HINTERNET hRequest, _Out_ LPVOID lpBuffer, _In_ DWORD dwNumberOfBytesToRead,
\   _Out_  LPDWORD lpdwNumberOfBytesRead);


    var vHS \ session handle
    var vHC \ connect handle
    var vHR \ request handle
    var vUserAgent
    var vProxy
    var vProxyBypass
    var vServer
    var vServerPort
    var vPath
    var vURL
    var vProt
    var vProxy-Authorization
    var vAuthorization
    var vReqHeaders    \ дополнительные строки заголовка запроса (Content-Length: 68719476735<crlf>...)
    var vReqOptional        \ A pointer to a buffer that contains any optional data to send immediately after 
                            \ the request headers. This parameter is generally used for POST and PUT operations.
                            \ The optional data can be the resource or data posted to the server.
                            \ This parameter can be WINHTTP_NO_REQUEST_DATA if there is no optional data to send.
                            \ If the dwOptionalLength parameter is 0, this parameter is ignored and set to NULL.
                            \ This buffer must remain available until the request handle is closed or the call 
                            \ to WinHttpReceiveResponse has completed.
    var vReqOptionalLength  \ An unsigned long integer value that contains the length, in bytes, of the optional data.
                            \ This parameter can be zero if there is no optional data to send.
                            \ This parameter must contain a valid length when the lpOptional parameter is not NULL.
                            \ Otherwise, lpOptional is ignored and set to NULL.
    var vReqTotalLength     \ An unsigned long integer value that contains the length, in bytes, of the optional data.
                            \ This parameter can be zero if there is no optional data to send.
                            \ This parameter must contain a valid length when the lpOptional parameter is not NULL.
                            \ Otherwise, lpOptional is ignored and set to NULL.

    var vHeaderList \ список полей заголовка ответа

    M: Open ( -- ior )
        0 \ dwFlags
        vProxy @ ?DUP
        IF
            vProxyBypass @
            SWAP
            WINHTTP_ACCESS_TYPE_NAMED_PROXY 
        ELSE
            0 \ WINHTTP_NO_PROXY_BYPASS
            0 \ WINHTTP_NO_PROXY_NAME
            WINHTTP_ACCESS_TYPE_NO_PROXY
        THEN
        vUserAgent @ WinHttpOpen DUP ERR SWAP vHS !
    ;

    M: Connect ( -- ior )
        0 vServerPort @ vServer @  vHS @ 
        WinHttpConnect DUP vHC ! ERR
    ;

    : BasicAuthVal ( a u -- a1 u1)
       DUP 2* ALLOCATE THROW >R
       R@ 0 TO 64offset base64  F" Basic {s}"
       [ DEBUG? ] [IF]    ." BasicAuthVal: " 2DUP TYPE CR [THEN]
       R> FREE DROP
    ;

    M: URL ( a u -- )
        2DUP S>ZALLOC vURL !
        {{ REGEXP-MODULE   RE-DATA @ >R RE-DATA 0! }}
        S" /(http[s]?\:\/\/)?((.*)@)?([^\/:]*)(\:\d*)?(\/.*)?/i" RE-MATCH
        IF
        {{ RE
            [ DEBUG? ] 
            [IF]
            ." All=" $0 TYPE CR
            ." Prot=" $1 TYPE CR
            ." Auth=" $3 TYPE CR
            ." Server=" $4 TYPE CR
            ." Port=" $5 TYPE CR
            ." Path=" $6 TYPE CR
            [THEN]
            $1 ?DUP 0= IF DROP S" http://" THEN S>ZALLOC vProt !
            $3 ?DUP IF BasicAuthVal S>ZALLOC vAuthorization ! ELSE DROP THEN
            $4 S>ZALLOC vServer !
            $5 ?DUP IF 1 /STRING S>NUM vServerPort ! ELSE DROP THEN
            $6 ?DUP 0= IF DROP S" /" THEN S>ZALLOC vPath !
        }}
        THEN
        {{ REGEXP-MODULE  R> RE-DATA ! }}
    ;

    M: Secure? vProt @ Z" https://" ZCOMPARE 0= ;
    CONSTR: init ( a u -- )
        Z" Mozilla/4.0 (compatible; MSIE 6.0; Windows NT 4.0)" vUserAgent !
        Z" <local>" vProxyBypass !
        URL
        vServerPort @ 0= IF Secure? IF 443 ELSE 80 THEN THEN  vServerPort !
    ;
    : ?HTTP-CLOSE ?DUP IF WinHttpCloseHandle DROP THEN ;

    M: CloseRequest vHR @ ?HTTP-CLOSE ;
    DESTR: free 
        vHS @ ?HTTP-CLOSE
        vHC @ ?HTTP-CLOSE
        CloseRequest
        vPath   @ ?FREE2
        vProxy  @ ?FREE
        vServer @ ?FREE
        vURL    @ ?FREE
        vUserAgent @ ?FREE2
        vProt @ ?FREE2
        vProxyBypass @ ?FREE2
        vProxy-Authorization @ ?FREE2
    ;

    M: SendRequest { az-path az-verb \ hrequest -- ior }
        0 Secure? IF 0x00800000 ( WINHTTP_FLAG_SECURE) OR THEN
        0 \ WINHTTP_DEFAULT_ACCEPT_TYPES
        0 \ WINHTTP_NO_REFERER 
        0 az-path az-verb vHC @
        WinHttpOpenRequest DUP vHR ! ERR ?DUP IF EXIT THEN

        0 vReqTotalLength @ vReqOptionalLength @ vReqOptional @
        -1 vReqHeaders @
        vHR @
        WinHttpSendRequest ERR
    ;
    
    M: ReceiveResponse ( -- ior ) 0 vHR @ WinHttpReceiveResponse ERR ;

    M: (GetHeader) { az query \ buf len -- a u ior }
        0 \ WINHTTP_NO_HEADER_INDEX 
        AT len 
        0 \ WINHTTP_NO_OUTPUT_BUFFER 
        az query vHR @ WinHttpQueryHeaders ERR DUP ERROR_INSUFFICIENT_BUFFER =
        IF DROP
            len TEMP-ALLOC TO buf
            0 \ WINHTTP_NO_HEADER_INDEX 
            AT len buf
            az query vHR @ WinHttpQueryHeaders ERR
            buf len CHAR/ ROT
        ELSE S" " ROT THEN
    ;

    M: GetHeaderValue ( az -- a u ior ) WINHTTP_QUERY_CUSTOM (GetHeader) ;

    M: GetHeaders ( -- a u ior ) 
        0 \ WINHTTP_HEADER_NAME_BY_INDEX
        WINHTTP_QUERY_RAW_HEADERS_CRLF 
        (GetHeader) 
    ;

    M: QueryDataAvailable ( -- n ior ) 0 SP@ vHR @ WinHttpQueryDataAvailable ERR ;

    M: (GetBody) ( -- a u )
        { \ tbuf len part-len bytesRead -- }
        0 TO len 0 TO tbuf
        BEGIN
            QueryDataAvailable THROW 
            ?DUP
        WHILE
            TO part-len
            tbuf 0= IF part-len CELL+ TEMP-ALLOC TO tbuf THEN
            tbuf len part-len + ?TEMP-RESIZE TO tbuf
            AT bytesRead part-len tbuf len + 
            vHR @ WinHttpReadData ERR THROW
            bytesRead AT len +!
        REPEAT
        tbuf len
    ;

    M: GetBody ( -- a u ior) ['] (GetBody) CATCH DUP IF S" " ROT THEN ;

    M: ?Open vHS @ 0= IF Open THROW THEN ;
    M: ?Connect vHC @ 0= IF Connect THROW THEN ;
    M: GET ( a u -- a u ior )
        S>ZTEMP
        [NONAME
            vReqOptional 0! vReqOptionalLength 0! vReqTotalLength 0!
            ?Open ?Connect
            Z" GET" SendRequest THROW
            ReceiveResponse THROW
\            GetHeaders THROW TYPE CR
            GetBody THROW
            CloseRequest
        NONAME] CATCH
        DUP IF DROP S" " ROT THEN
    ;

    M: POST ( a1 u1 a2 u2 -- a1 u1 ior )
        S>ZTEMP >R \ путь
        0 UNICODE>TEMP DUP vReqOptionalLength ! vReqTotalLength ! vReqOptional !
        R>
        [NONAME
            ?Open ?Connect
            Z" POST" SendRequest THROW
            ReceiveResponse THROW
            GetBody THROW
            CloseRequest
        NONAME] CATCH
        DUP IF DROP S" " ROT THEN
    ;

;CLASS

\EOF

REQUIRE FWRITE ~nn/lib/win/io/file.f

: test { \ * WIN-HTTP wh * JSON-OBJECT obj -- }
    S" https://www.google.com" WIN-HTTP NEW TO wh
    S" /calendar/render?hl=ru" wh GET . CR
    S" c:\tmp\g.html" FWRITE
    wh Delete
    S" https://accounts.google.com" WIN-HTTP NEW TO wh
    Z" 127.0.0.1:8888" wh vProxy !
    Z" Content-type: application/x-www-form-urlencoded" wh vReqHeaders !
    S" response_type=code&client_id=xxxxxxxx.apps.googleusercontent.com&redirect_uri=urn:ietf:wg:oauth:2.0:oob&scope=https%3A%2F%2Fwww.googleapis.com%2Fauth%2Fcalendar&state=x"
    S" /o/oauth2/auth" wh POST . CR
;

test

