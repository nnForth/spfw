\ $Id: windows.f,v 1.3 2013/03/13 03:16:42 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-03-11 22:38

REQUIRE APPEND-NODE ~nn/lib/list2.f
REQUIRE WC|RE-COMPARE ~nn/lib/regexpw.f
REQUIRE [T ~nn/lib/tracer.f

MODULE: HIDDEN
[IFNDEF] GetWindowTextW   WINAPI: GetWindowTextW USER32.DLL [THEN]
[IFNDEF] GetClassNameW    WINAPI: GetClassNameW USER32.DLL [THEN]
[IFNDEF] SendMessageW     WINAPI: SendMessageW USER32.DLL [THEN]
[IFNDEF] EXACT-MATCH?     USER-VALUE EXACT-MATCH? [THEN]

WINAPI: GetWindowTextLengthW USER32.DLL
WINAPI: EnumWindows USER32.DLL
WINAPI: EnumChildWindows USER32.DLL

: GetWindowTextByMessage ( n a h -- n1) >R SWAP WM_GETTEXT R> SendMessageW ;

EXPORT

: WIN-TITLE ( hwnd -- a u )
    DUP GetWindowTextLengthW ?DUP
    IF
        1+ DUP CHARS TEMP-ALLOC ( hwnd len a ) 
        DUP >R
        ROT GetWindowTextW R> SWAP
    ELSE DROP S" " THEN
;

: WIN-CLASS ( hwnd -- a u )
    128 DUP CHARS TEMP-ALLOC ( hwnd len a ) DUP >R
    ROT GetClassNameW R> SWAP
;

PRIVATE 

CLASS: FIND-WINDOW-PAR
    var vList   \ список найденных окон (hwnd)
    var vMask   \ маска (wc или re)
    var vGetText    \ xt слова, которое получает текст окна
    var vHWND
    CONSTR: init ( a u -- )
        2DUP S>ZALLOC vMask ! 
        S>NUM vHWND !
        ['] WIN-TITLE vGetText !
    ;
    DESTR: free vMask @ ?FREE vList FREE-LIST ;
;CLASS

:NONAME { * FIND-WINDOW-PAR p hwnd \ procid -- }
    hwnd p vGetText @ EXECUTE 
    p vMask @AZ WC|RE-COMPARE p vHWND @ hwnd = OR
    IF
        hwnd p vList APPEND-NODE
    THEN
    TRUE
; QWNDPROC: FIND-WINDOW-ENUM-PROC

CLASS: WINDOW-ITERATOR <SUPER ITERATOR-CLASS
    FIND-WINDOW-PAR PTR pPar
    var vParentHWND
    var vCurPos
    CONSTR: init ( a u hwnd -- ) 
        vParentHWND ! FIND-WINDOW-PAR NEW TO pPar 
        -1 vCurPos !
    ;
    DESTR: free pPar Delete ;
    VM: Next ( -- hwnd )
        vCurPos @ -1 = 
        IF 
            pPar SELF
            ['] FIND-WINDOW-ENUM-PROC 
            vParentHWND @ ?DUP
            IF  EnumChildWindows
            ELSE EnumWindows THEN
            DROP
            pPar vList @ vCurPos !
        THEN
        vCurPos @ DUP
        IF DUP NodeValue SWAP @ vCurPos ! THEN
    ;
;CLASS

EXPORT

: CHILD-WINDOWS ( a u hwnd -- iterator ) WINDOW-ITERATOR NEW ;

: WINDOWS ( a u -- iterator ) 0 CHILD-WINDOWS ;

: WIN-EXIST? ( a u -- hwnd/0 )  WINDOWS DUP ->CLASS WINDOW-ITERATOR Next SWAP DELETE ;

;MODULE

\ EOF

: test ( a u -- ) 
    WINDOWS 
    FOR-EACH 
        DUP WIN-CLASS TYPE SPACE ." '" DUP WIN-TITLE TYPE ." '" CR 
        S" *" ROT CHILD-WINDOWS
        FOR-EACH
            5 SPACES DUP WIN-CLASS TYPE ." '" WIN-TITLE TYPE ." '" CR
        REPEAT
    REPEAT ;

\ S" *GVIM*" test
S" 0x1406B2" test


