REQUIRE Control ~nn/lib/win/ui/control.f

WINAPI: TrackMouseEvent user32.dll

CLASS: LinkStatic <SUPER Static
    CELL FIELD OverMe
    CELL FIELD OldColor
    CELL FIELD OldFont
    RECORD: track
        CELL FIELD cbSize
        CELL FIELD dwFlags
        CELL FIELD hwndTrack
        CELL FIELD dwHoverTime
    ;RECORD /track 


M: Install
    Install
    SetOwnProc    
;

W: WM_MOUSEMOVE
\    ." Move" CR
    OverMe @
    IF ToOrigProc 
    ELSE
        1 OverMe !
        /track cbSize !
        TME_LEAVE dwFlags !
        handle @ hwndTrack !
        dwHoverTime 0!
        track TrackMouseEvent DROP
        handle @ GetDC >R 
        GetFont R@ SelectObject OldFont !
        R@ GetTextColor OldColor !
\            OldColor @ HEX . CR DECIMAL
        0x00FF00 R@ SetBkColor DROP
        0xFF00FF R@ SetTextColor DROP
\            R@ GetTextColor HEX . CR DECIMAL
        GetText 0 0 TextOut
\        GetText SetText
        OldFont @ R@ SelectObject DROP
        RDROP

        0
    THEN
;
W: WM_MOUSELEAVE
\    ." Leave" CR
    OverMe 0!
    OldColor @ handle @ GetDC SetTextColor DROP
    GetText SetText
    0
;

W: WM_NCHITTEST HTCLIENT ;

W: WM_LBUTTONDOWN  OnClick GoParent 0 ;

;CLASS