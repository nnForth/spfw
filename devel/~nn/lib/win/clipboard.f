REQUIRE { lib/ext/locals.f
REQUIRE GET ~nn/lib/win/sync/mutex.f 
REQUIRE DEBUG? ~nn/lib/tools.f

10240 VALUE MAX-CB-SIZE

WINAPI: SetClipboardViewer USER32.DLL
\ HWND SetClipboardViewer(HWND hWndNewViewer );
WINAPI: ChangeClipboardChain USER32.DLL
\ BOOL ChangeClipboardChain(
\  HWND hWndRemove,  // handle to window to remove
\  HWND hWndNewNext);  // handle to next window

WINAPI: GetClipboardData USER32.DLL
\ HANDLE GetClipboardData( UINT uFormat )

WINAPI: SetClipboardData USER32.DLL
\ HANDLE SetClipboardData(  UINT uFormat, HANDLE hMem);

WINAPI: OpenClipboard USER32.DLL
\ BOOL OpenClipboard(

\   HWND hWndNewOwner   // handle to window opening clipboard

WINAPI: EmptyClipboard USER32.DLL
\ BOOL EmptyClipboard(VOID)

WINAPI: CloseClipboard USER32.DLL

WINAPI: IsClipboardFormatAvailable  USER32.DLL
\ BOOL IsClipboardFormatAvailable(UINT format);

WINAPI: GlobalLock kernel32.DLL
\ LPVOID GlobalLock( HGLOBAL hMem );

WINAPI: GlobalUnlock kernel32.DLL
\ BOOL GlobalUnlock( HGLOBAL hMem );

WINAPI: GlobalAlloc kernel32.DLL

0x21019600 CONSTANT WatchCBTag

VARIABLE <CLIPBOARD>

: FREE-<CLIPBOARD>
    <CLIPBOARD> @ ?DUP IF GLOBAL FREE DROP LOCAL THEN
    <CLIPBOARD> OFF ;

VARIABLE CB-MUTEX

: GET-CB-MUTEX CB-MUTEX GET ;

: FREE-CB-MUTEX  CB-MUTEX RELEASE ;


VECT SHOW-CB-ERR ' TYPE TO SHOW-CB-ERR

: CB-CANT-OPEN S" CLIPBOARD: can't open clipboard." SHOW-CB-ERR ;

: OpenClipboardWait ( cycles -- ? )
    FALSE SWAP
    0 ?DO 0 OpenClipboard IF DROP TRUE LEAVE ELSE 100 PAUSE THEN LOOP
;

CF_TEXT CONSTANT CF_TEXT
CF_OEMTEXT CONSTANT CF_OEMTEXT
CF_UNICODETEXT CONSTANT CF_UNICODETEXT

CF_UNICODETEXT VALUE CB-FORMAT

: CLIPBOARD@ ( -- a u )
[ DEBUG? ] [IF] ." Open clipboard" CR [THEN]
    GET-CB-MUTEX
\ *     <CLIPBOARD> @ 0=
\ *     IF
    FREE-<CLIPBOARD>
       10 OpenClipboardWait
       IF
[ DEBUG? ] [IF] ." Open clipboard ok" CR [THEN]
           CB-FORMAT IsClipboardFormatAvailable
           IF
[ DEBUG? ] [IF] ." CF_TEXT is in clipboard" CR [THEN]
               CB-FORMAT GetClipboardData ?DUP
               IF
                  DUP GlobalLock
                  ASCIIZ> \ 2DUP DUMP CR CR
[ DEBUG? ] [IF] ." CB text is=" 2DUP TYPE CR [THEN]
                  MAX-CB-SIZE MIN
                  DUP CELL+ GLOBAL ALLOCATE LOCAL THROW <CLIPBOARD> !
                  >R
                  <CLIPBOARD> @ R@ CMOVE
                  0 <CLIPBOARD> @ R> CHARS + C!
                  GlobalUnlock DROP
               THEN
           ELSE
\             S" CLIPBOARD: text unavailable." CUR-NODE LOG-NODE
           THEN
           CloseClipboard DROP
       ELSE
[ DEBUG? ] [IF] ." Error open clipboard=" GetLastError . CR [THEN]
        CB-CANT-OPEN
       THEN
\ *     THEN
    <CLIPBOARD> @ ?DUP IF ASCIIZ> ELSE PAD 0! PAD 0 THEN
    FREE-CB-MUTEX
;

: CLIPBOARD! ( a u -- )
    GET-CB-MUTEX
    10 OpenClipboardWait
    IF
        EmptyClipboard DROP
        FREE-<CLIPBOARD>
        DUP 1+ CHARS GMEM_MOVEABLE GMEM_DDESHARE OR GlobalAlloc ?DUP
        IF  DUP GlobalLock
            2SWAP ROT
            2DUP SWAP CHARS + 0 SWAP C!
            SWAP CMOVE
            DUP GlobalUnlock DROP
            CB-FORMAT SetClipboardData DROP
        ELSE
          2DROP S" CLIPBOARD: not enough memory." SHOW-CB-ERR
        THEN
        CloseClipboard DROP
    ELSE
        2DROP
       CB-CANT-OPEN
    THEN
    FREE-CB-MUTEX
;

: (CB@) CLIPBOARD@ RDROP ;

: CLIPBOARD (CB@) [ 0 , ] CLIPBOARD! ;



