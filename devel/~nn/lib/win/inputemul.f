\ $Id: inputemul.f,v 1.2 2013/03/27 10:35:12 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-03-26 20:05

REQUIRE [T ~nn/lib/tracer.f

MODULE: HIDDEN

WINAPI: SendInput USER32.DLL
WINAPI: GetKeyState USER32.DLL

CLASS: INPUT-CLASS
    var type
    VM: Size 0 ;
    M: send-input 28 type 1 SendInput type CELL+ Size ERASE ERR THROW ;
;CLASS

CLASS: INPUT-KEYBOARD <SUPER INPUT-CLASS
    RECORD: KEYBDINPUT      \ typedef struct tagKEYBDINPUT {
        2 FIELD wVk         \   WORD      wVk;
        2 FIELD wScan       \   WORD      wScan;
        var dwFlags         \   DWORD     dwFlags;
        var time            \   DWORD     time;
        var dwExtraInfo     \   ULONG_PTR dwExtraInfo; } KEYBDINPUT, *PKEYBDINPUT;
    ;RECORD /KEYBDINPUT
    VM: Size /KEYBDINPUT  ;
    CONSTR: init 1 type ! ;

    M: scan-input ( scan flags -- ) dwFlags ! wScan W! 0 wVk W! send-input ;
    M: vk-input ( vk flags -- ) dwFlags ! wVk W! 0 wScan W! send-input ;

    M: CharDown  KEYEVENTF_UNICODE                       scan-input ;
    M: CharUp    KEYEVENTF_KEYUP KEYEVENTF_UNICODE OR    scan-input ;
    M: Char DUP CharDown CharUp ;
    
    M: VkDown   0               vk-input ;
    M: VkUp     KEYEVENTF_KEYUP vk-input ;
    M: Vk DUP VkDown VkUp ;
;CLASS

CLASS: INPUT-MOUSE <SUPER INPUT-CLASS
    RECORD: MOUSEINPUT  \ typedef struct tagMOUSEINPUT {
        var dx          \   LONG      dx;
        var dy          \   LONG      dy;
        var mouseData   \   DWORD     mouseData;
        var dwFlags     \   DWORD     dwFlags;
        var time        \   DWORD     time;
        var dwExtraInfo \   ULONG_PTR dwExtraInfo;
    ;RECORD /MOUSEINPUT \ } MOUSEINPUT, *PMOUSEINPUT;
    VM: Size /MOUSEINPUT ;
    CONSTR: init 0 type ! ;
;CLASS

CLASS: INPUT-HARDWARE <SUPER INPUT-CLASS
    RECORD: HARDWAREINPUT   \ typedef struct tagHARDWAREINPUT {
        var uMsg            \   DWORD uMsg;
        var wParamL         \   WORD  wParamL;
        var wParamH         \   WORD  wParamH;
    ;RECORD /HARDWAREINPUT  \ } HARDWAREINPUT, *PHARDWAREINPUT;
    VM: Size /HARDWAREINPUT ;
    CONSTR: init 2 type ! ;
;CLASS

INPUT-MOUSE     USER-POINTER pMouse
INPUT-KEYBOARD  USER-POINTER pKeyb
INPUT-HARDWARE  USER-POINTER pHard

: ?pKeyb pKeyb NULL? IF INPUT-KEYBOARD NEW TO pKeyb THEN ;
: ?pMouse pMouse NULL? IF INPUT-MOUSE NEW TO pMouse THEN ;

: specChar ( vk -- )  ?pKeyb pKeyb Vk ;
: normalChar ( c -- ) ?pKeyb pKeyb Char ;
: specCharDown ?pKeyb pKeyb VkDown ;
: specCharUp   ?pKeyb pKeyb VkUp ;

0 VALUE SPEC-WID

MODULE: SPEC-KEYS
CONTEXT @ TO SPEC-WID
    
: BACKSPACE VK_BACK normalChar ;
: BS BACKSPACE ; 
: BKSP BACKSPACE ;
\ BREAK {BREAK}
: BREAK VK_PAUSE specChar ;

: CAPSLOCK  VK_CAPITAL     specChar ;
: DOWN      VK_DOWN         specChar ;
: END       VK_END          specChar ;
: ENTER VK_RETURN normalChar ;
: ESC VK_ESCAPE specChar ;
\ HELP {HELP}
: HOME      VK_HOME         specChar ;
: INSERT    VK_INSERT       specChar ;
: LEFT      VK_LEFT         specChar ;
: NUMLOCK   VK_NUMLOCK      specChar ;
: PAGEDOWN  VK_NEXT    specChar ;
    : PGDN PAGEDOWN ;
: PAGEUP    VK_PRIOR   specChar ;
    : PGUP PAGEUP ;
: PRINTSCREEN  VK_SNAPSHOT specChar ;
    : PRTSC PRINTSCREEN ;
: RIGHT     VK_RIGHT        specChar ;
: SCROLLLOCK VK_SCROLL specChar ;
: TAB VK_TAB specChar ;
: UP  VK_UP                 specChar ;
: F1  VK_F1                 specChar ;
: F2  VK_F2                 specChar ;
: F3  VK_F3                 specChar ;
: F4  VK_F4                 specChar ;
: F5  VK_F5                 specChar ;
: F6  VK_F6                 specChar ;
: F7  VK_F7                 specChar ;
: F8  VK_F8                 specChar ;
: F9  VK_F9                 specChar ;
: F10 VK_F10                specChar ;
: F11 VK_F11                specChar ;
: F12 VK_F12                specChar ;
: F13 VK_F13                specChar ;
: F14 VK_F14                specChar ;
: F15 VK_F15                specChar ;
: F16 VK_F16                specChar ;
: WIN VK_LWIN               specChar ;

: NUMPAD0 VK_NUMPAD0 specChar ;
: NUMPAD1 VK_NUMPAD1 specChar ;
: NUMPAD2 VK_NUMPAD2 specChar ;
: NUMPAD3 VK_NUMPAD3 specChar ;
: NUMPAD4 VK_NUMPAD4 specChar ;
: NUMPAD5 VK_NUMPAD5 specChar ;
: NUMPAD6 VK_NUMPAD6 specChar ;
: NUMPAD7 VK_NUMPAD7 specChar ;
: NUMPAD8 VK_NUMPAD8 specChar ;
: NUMPAD9 VK_NUMPAD9 specChar ;
: MULTIPLY VK_MULTIPLY specChar ;
: ADD   VK_ADD specChar ;
\ : SEPARATOR VK_SEPARATOR specChar ;
: SUBTRACT VK_SUBTRACT specChar ;

WARNING @ WARNING 0!
: DELETE    VK_DELETE       specChar ;
: DECIMAL VK_DECIMAL specChar ;
WARNING !

: DIVIDE VK_DIVIDE specChar ;

: APP 0x5D specChar ;
\ : RMENU VK_RMENU specChar ;
\ : LMENU VK_LMENU specChar ;


: BROWSER_BACK VK_BROWSER_BACK specChar ;
: BROWSER_FORWARD VK_BROWSER_FORWARD specChar ;
: BROWSER_REFRESH VK_BROWSER_REFRESH specChar ;
: BROWSER_STOP VK_BROWSER_STOP specChar ;
: BROWSER_SEARCH VK_BROWSER_SEARCH specChar ;
: BROWSER_FAVORITES VK_BROWSER_FAVORITES specChar ;
: BROWSER_HOME VK_BROWSER_HOME specChar ;

: VOLUME_MUTE VK_VOLUME_MUTE specChar ;
: VOLUME_DOWN VK_VOLUME_DOWN specChar ;
: VOLUME_UP VK_VOLUME_UP specChar ;
: MEDIA_NEXT_TRACK VK_MEDIA_NEXT_TRACK specChar ;
: MEDIA_PREV_TRACK VK_MEDIA_PREV_TRACK specChar ;
: MEDIA_STOP VK_MEDIA_STOP specChar ;
: MEDIA_PLAY_PAUSE VK_MEDIA_PLAY_PAUSE specChar ;
: LAUNCH_MAIL VK_LAUNCH_MAIL specChar ;
: LAUNCH_MEDIA_SELECT VK_LAUNCH_MEDIA_SELECT specChar ;
: LAUNCH_APP1 VK_LAUNCH_APP1 specChar ;
: LAUNCH_APP2 VK_LAUNCH_APP2 specChar ;

\ : DELAY sget-number PAUSE ;
\ : QUOTE [CHAR] ' ShiftKey ;
\ : q QUOTE ;

;MODULE

VECT send_keys
    
: specKey 
    [CHAR] } SPARSE 2DUP SPEC-WID SEARCH-WORDLIST
    IF EXECUTE 2DROP ELSE DROP C@ normalChar THEN
;

: specGroup { vk \ flag -- }
\ [T
    vk GetKeyState 
    0x80 AND 
    DUP TO flag 0= 
    IF vk specCharDown THEN
    SGET-CHAR
    IF
        DUP [CHAR] ( =
        IF DROP
            [CHAR] ) SPARSE send_keys
        ELSE
        DUP [CHAR] { =
        IF 
            DROP specKey
        ELSE  
            specChar ( normalChar) 
        THEN THEN
    ELSE DROP THEN
    flag 0= IF vk specCharUp THEN
\ T]
;

: SendKeys ( a u -- )
    BEGIN SGET-CHAR WHILE
        CASE
            [CHAR] { OF specKey              ENDOF
            [CHAR] + OF VK_SHIFT   specGroup ENDOF
            [CHAR] ^ OF VK_CONTROL specGroup ENDOF
            [CHAR] @ OF VK_MENU    specGroup ENDOF
            [CHAR] $ OF VK_LWIN    specGroup ENDOF
            10       OF ( nothing) ENDOF
            DUP normalChar
        ENDCASE
    REPEAT 
    DROP 2DROP
;
' SendKeys TO send_keys

EXPORT

: SEND-KEYS ( a u -- )
    [NONAME
        SendKeys
    NONAME] CATCH ?DUP IF . CR 2DROP THEN
;

;MODULE

\ EOF
CP_UTF8 INPUT-ENCODING !
1 OUTPUT-ENCODING !

: test S" $r" 2DUP TYPE CR
SEND-KEYS ;

test

