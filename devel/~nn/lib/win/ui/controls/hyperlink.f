REQUIRE Static ~nn/lib/win/ui/control.f
REQUIRE /LOGFONT ~nn/lib/win/ui/font/logfont.f

CLASS: HyperLink <SUPER Static


: ctlcolorstatic { wparam hwnd \ hfont tmpFont hfont1 -- }
   0 0 WM_GETFONT hwnd SendMessageW TO hfont
   \ get our font into a logfont structure
   /LOGFONT ALLOCATE THROW TO tmpFont
   tmpFont /LOGFONT hfont GetObject DROP
   1 tmpFont lfUnderline C!
   tmpFont CreateFontIndirect TO hfont1
   hfont1 wparam SelectObject 
   COLOR_MENU GetSysColor wparam SetBkColor DROP
   hfont1 DeleteObject
   tmpFont FREE DROP
;

:NONAME { lparam wparam umsg hwnd \ hfont tmpFont hfont1 -- ? }
    umsg
    CASE
    WM_CTLCOLORSTATIC OF 
        wparam hwnd ['] ctlcolorstatic CATCH IF 2DROP THEN
        HOLLOW_BRUSH GetStockObject
        ENDOF
    WM_NCHITTEST OF
        1
        ENDOF
    WM_LBUTTONDOWN OF
            0 S" hello" DROP DUP 0 MessagBoxW DROP
            0
        ENDOF
    WM_SETCURSOR OF
        ENDOF
    lparam wparam umsg hwnd  GWL_USERDATA hwnd GetWindowLongW CallWindowProc
    SWAP
    ENDCASE
; WNDPROC: HyperLinkWndProc

VM: AfterCreate

;

;CLASS