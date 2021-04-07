REQUIRE CLASS:            ~nn/lib/class.f
\ REQUIRE RegisterClassExA  ~nn/lib/win/wfunc.f

?WINAPI: LoadIconW USER32.DLL
?WINAPI: LoadCursorW USER32.DLL
?WINAPI: RegisterClassExW USER32.DLL
?WINAPI: UnregisterClassW USER32.DLL

C" HINST" FIND NIP 0= [IF] IMAGE-BASE CONSTANT HINST [THEN]

VECT WIN-GATE

CLASS: WinClass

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

     var vRegAlready    

CONSTR: init
\    own :init
    /WNDCLASSEX cbSize !
    CS_DBLCLKS CS_HREDRAW OR CS_VREDRAW OR CS_OWNDC OR style !
    Z" spfwinclass" lpszClassName !
    HINST hInstance !
    ( COLOR_WINDOW)  COLOR_BTNFACE ( COLOR_BACKGROUND) GetSysColorBrush hbrBackground !
    ['] WIN-GATE lpfnWndProc !
;             

M: pre
    1 HINST LoadIconW ?DUP 0=
    IF 
        S" icon32" DROP HINST LoadIconW
    THEN
    hIcon !
\     1 HINST LoadIconA DUP . CR  hIcon !
\    2 HINST LoadIconA  => hIconSm
    IDC_ARROW 0 LoadCursorW  hCursor !
;

M: Register ( -- id )
\  ." vRegAlready=" vRegAlready @ . CR
\    0 SetLastError DROP
   vRegAlready @ 0=
   IF
     pre
\     GetLastError . CR     
     WNDCLASSEX
     RegisterClassExW ( .S CR) DUP vRegAlready !
     0= IF GetLastError THROW THEN
   THEN
   vRegAlready @ IF lpszClassName @ ELSE 0 THEN
\    vRegAlready @
\     lpszClassName @ ASCIIZ> TYPE CR
\     ." Register=" DUP . CR   
;

M: Unregister
   vRegAlready @ ?DUP
   IF
     HINST SWAP UnregisterClassW DROP
     vRegAlready 0!
   THEN
;

DESTR: free  Unregister ;
  
;CLASS

WinClass OBJECT: DefWinClass
