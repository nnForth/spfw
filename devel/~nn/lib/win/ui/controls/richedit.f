REQUIRE Edit ~nn/lib/win/ui/control.f

\ typedef struct tagNMHDR {
\    HWND hwndFrom; 
\    UINT idFrom; 
\    UINT code; 
\ } NMHDR; 

CLASS: RichEdit <SUPER Edit
    var vOnUrl
    var vOnSelChange
VM: Type S" RichEdit20A" ;

N: EN_LINK  vOnUrl GoParent  ;

N: EN_SELCHANGE vOnSelChange GoParent ;

;CLASS