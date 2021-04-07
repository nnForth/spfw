\ $Id: wndclass.f,v 1.1 2013/03/25 20:45:16 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-03-25 22:39
?WINAPI: LoadIconW USER32.DLL
?WINAPI: LoadCursorW USER32.DLL
?WINAPI: RegisterClassExW USER32.DLL
?WINAPI: UnregisterClassW USER32.DLL

CLASS: WNDCLASS
 RECORD: WNDCLASSEX
     var cbSize
     var style
     var lpfnWndProc
     var cbClsExtra
     var cbWndExtra
     var hInstance
     var hIcon
     var hCursor
     var hbrBackground
     var lpszMenuName
     var lpszClassName
     var hIconSm
     
 ;RECORD /WNDCLASSEX

    VM: WndProc DefWindowProcW ;

:NONAME ( lparam wparam uint hwnd \ heap dep -- )
    SP@ 4 CELLS + S0 !
    WndProc
    DEPTH 0= IF 0 THEN
; QWNDPROC: DefWndProc

CONSTR: init ( a u -- )
    S>ZALLOC lpszClassName !
    /WNDCLASSEX cbSize !
    CS_DBLCLKS CS_HREDRAW OR CS_VREDRAW OR CS_OWNDC OR style !
\    Z" spfwinclass" lpszClassName !
    ( HINST) IMAGE-BASE hInstance !
    ( COLOR_WINDOW)  COLOR_BTNFACE ( COLOR_BACKGROUND) GetSysColorBrush hbrBackground !
    ['] DefWndProc lpfnWndProc !
;             

;CLASS
