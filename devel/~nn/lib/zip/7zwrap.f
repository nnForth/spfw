MODULE: 7ZIP-MODULE

WINAPI: SevenZipOpen 7zwrap.dll
WINAPI: SevenZipClose 7zwrap.dll
WINAPI: SevenZipAddFileName 7zwrap.dll
WINAPI: SevenZipPassword 7zwrap.dll
WINAPI: SevenZipLevel 7zwrap.dll
WINAPI: SevenZipLog 7zwrap.dll
WINAPI: SevenZipProgress 7zwrap.dll


EXPORT 

VECT 7zipLog        ( az --)    
:NONAME ( az -- ) 
        ASCIIZ> TYPE CR 
; TO 7zipLog

VECT 7zipProgress   ( az --)    
:NONAME ( inSizeD outSizeD perc*100 -- )
    S>D <# # [CHAR] . HOLD #S #> TYPE 
    SPACE D. D. 13 EMIT
; TO 7zipProgress

: 7zipLog! ( cfa 7z -- )  SevenZipLog DROP ;

: 7zipProgress! ( cfa 7z -- ) SevenZipProgress DROP ;

PRIVATE

:NONAME ( az -- )
    DUP 7zipLog
    0
;
WNDPROC: 7zip-log-proc

:NONAME ( perc *outSize *inSize -- )
    DUP 2@ SWAP 3 PICK 2@ SWAP 6 PICK
    7zipProgress
    0
;
WNDPROC: 7zip-progress-proc

EXPORT

: 7zipOpen ( a u -- 7z) 
    S>ZALLOC DUP SevenZipOpen 
    SWAP FREE DROP
    >R
    ['] 7zip-log-proc R@ 7zipLog!
    ['] 7zip-progress-proc R@ 7zipProgress!
    R>
;

: 7zipClose ( 7z -- ior) 
    SevenZipClose 
;
: 7zipPassword! ( a u 7z -- )
    >R S>ZALLOC DUP R> SevenZipPassword DROP
    FREE DROP
;
: 7zipLevel! ( n 7z -- )
    SevenZipLevel DROP
;

: 7zip+ ( a-name u-name a-name-in-zip u-name-in-zip 7z -- ior )
    >R
    S>ZALLOC >R S>ZALLOC R> 2DUP R> ( z1 z2 7z )
    SevenZipAddFileName >R 
    FREE DROP
    FREE DROP
    R>
;


;MODULE

\EOF

: test
    { \ 7zip -- }
    Z" test.7z" 7zipOpen TO 7zip
    7zip . CR
    Z" lib\zip\7zip.f"
    Z" C:\home\src\spfw\devel\~nn\lib\zip\7zip.f" 
        7zip 7zip+ . CR
    Z" zip\zlib.f" 
    Z" ..\..\lib\zip\zlib.f" 
        7zip 7zip+ . CR
    7zip 7zipClose . CR
;
REQUIRE FOR-FILES ~nn/lib/win/io/find.f
REQUIRE LAST-N-DIRS ~nn/lib/win/io/filename.f

VARIABLE 7z

: test2
    S" test_big.7z" 7zipOpen 7z !
    0 7z @ 7zipLevel!
    RECURSIVE
    S" C:\home\Videos\Samsung HMX-H300\*.*"
    FOR-FILES
        IS-DIR?
        0=
        IF
            FOUND-FULLPATH TYPE SPACE FOUND-FILENAME TYPE CR
            FOUND-FILENAME FOUND-FULLPATH 7z @ 7zip+
        THEN
    ;FOR-FILES
    7z @ 7zipClose . CR
;

:NONAME ( az -- )
    DUP ASCIIZ> TYPE CR 
    0
;
WNDPROC: log-proc

:NONAME ( perc *outSize *inSize -- )
    >R OVER R> SWAP
    S>D <# # # [CHAR] . HOLD #S #> TYPE 13 EMIT
    0
;
WNDPROC: progress-proc

: test3
    S" test3.7z" 7zipOpen 7z !
    0 7z @ 7zipLevel!
    S" slovo" 7z @ 7zipPassword!
    RECURSIVE
    \ S" C:\home\src\spfw\devel\~nn\lib\*.*"
    S" C:\home\Videos\*.*"
    FOR-FILES
        IS-DIR?
        0=
        IF
            \ FOUND-FULLPATH TYPE CR
            FOUND-FULLPATH FOUND-LEVEL 1+ LAST-N-DIRS 
            FOUND-FULLPATH 
                7z @ 7zip+ DROP
        THEN
    ;FOR-FILES
    7z @ 7zipClose . CR
;
test3
