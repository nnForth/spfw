\ $Id
WINAPI: GetVersionExW KERNEL32.DLL

DECIMAL

1 CONSTANT VER_PLATFORM_WIN32_WINDOWS
2 CONSTANT VER_PLATFORM_WIN32_NT
3 CONSTANT VER_NT_SERVER

\ typedef struct _OSVERSIONINFOEX {
\   DWORD dwOSVersionInfoSize;
\   DWORD dwMajorVersion;
\   DWORD dwMinorVersion;
\   DWORD dwBuildNumber;
\   DWORD dwPlatformId;
\   TCHAR szCSDVersion[128];
\   WORD  wServicePackMajor;
\   WORD  wServicePackMinor;
\   WORD  wSuiteMask;
\   BYTE  wProductType;
\   BYTE  wReserved;
\ } OSVERSIONINFOEX, *POSVERSIONINFOEX, *LPOSVERSIONINFOEX;

5 CELLS 128 2* ( CHARS не работает) + CONSTANT /WIN-VER
5 CELLS 128 2* + 8 + CONSTANT /WIN-VER-EX

CREATE (WIN-VER) [T] HERE 284 ERASE 284 ALLOT [I]
VECT (GET-VER) 

: GET-VER ( -- minor major platform)
    (GET-VER)
    (WIN-VER) 2 CELLS + @
    (WIN-VER) 1 CELLS + @ 
    (WIN-VER) 4 CELLS + @
;

: WinVerMajor (GET-VER) (WIN-VER) 1 CELLS + @ ;
: WinVerMinor (GET-VER) (WIN-VER) 2 CELLS + @ ;
: WinVerPlatform (GET-VER) (WIN-VER) 4 CELLS + @ ;
: WinVerServicePack (GET-VER) (WIN-VER) 5 CELLS + ASCIIZ> ;
: WinVerEx (GET-VER) (WIN-VER) /WIN-VER + ;
: WinVerServicePackMajor WinVerEx W@ ;
: WinVerServicePackMinor WinVerEx 2 + W@ ;
: WinVerSuiteMask   WinVerEx 4 + W@ ;
: WinVerProductType WinVerEx 6 + B@ ;

: WinNT? ( -- flag ) WinVerPlatform VER_PLATFORM_WIN32_NT = ;

: WinVerBuild (GET-VER) (WIN-VER) 3 CELLS + @ WinNT? 0= IF 65535 AND THEN ;

: Win2k? ( -- ?) WinNT? WinVerMajor 4 > AND ;

: Win2kServ?  Win2k? WinVerProductType VER_NT_SERVER = AND ;

: WinXP? ( -- ?) Win2k? WinVerMinor 0 > AND ;
: WinXP>= ( -- ?)
    WinVerMajor 5 = WinVerMinor 0 > AND
    WinVerMajor 5 > OR ;

: WinVista? ( -- ?) WinNT? WinVerMajor 5 > AND ;
: Win2008? WinVista? ;

: Win2003? ( -- ?) Win2k? WinVerMinor 1 > AND ;

: WinTS? WinVerSuiteMask 16 AND 0<> ;

: WinSingleuserTS? WinTS? WinVerSuiteMask 256 AND 0<> AND ;

: WIN-VER ( -- num ) GET-VER DROP NIP ;

: Win9x? WinVerPlatform VER_PLATFORM_WIN32_WINDOWS = ;
: Win95? Win9x? WinVerMinor 0= AND ;
: Win98? Win9x? WinVerMinor 10 = AND ;
: WinME? Win9x? WinVerMinor 90 = AND ;

: GET-VER1
    (WIN-VER) @ 0= 
    IF /WIN-VER (WIN-VER) ! (WIN-VER) GetVersionExW DROP \ ERR THROW
        Win2k? 
        IF
          /WIN-VER-EX (WIN-VER) ! (WIN-VER) GetVersionExW DROP \ ERR THROW
        THEN
    THEN
; 
' GET-VER1 (TO) (GET-VER)

