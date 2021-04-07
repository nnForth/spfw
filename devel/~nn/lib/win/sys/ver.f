REQUIRE EVAL-SUBST ~nn/lib/subst.f

WINAPI: GetModuleHandleW KERNEL32.DLL

: WinVerSuffix
    WinNT?
    IF
        Win2k? 
        IF
            WinXP? 
            IF 
                Win2003?
                IF
                    S" Server 2003"
                ELSE S" XP" THEN
            ELSE
                WinVista?
                IF
                    S" Vista"
                ELSE
                    S" 2000" 
                THEN
            THEN
        ELSE
            S" NT"
        THEN
    ELSE
        Win95? IF S" 95" EXIT THEN
        Win98? IF S" 98" EXIT THEN
        WinME? IF S" ME" EXIT THEN
    THEN
;

: VerM.M.B ( major minor build -- a u )
    <#
        S>D #S [CHAR] . HOLD 2DROP
        S>D #S [CHAR] . HOLD 2DROP
        S>D #S
    #>
;


: WinVersionString
    S" Windows %WinVerSuffix% (%WinVerMajor WinVerMinor WinVerBuild VerM.M.B%) %WinVerServicePack%" EVAL-SUBST
;

: LoadOrGetLibrary ( a u -- h)
    DROP DUP GetModuleHandleW ?DUP 0=
    IF
        LoadLibraryW
    ELSE
        NIP
    THEN
;

: DllGetVersion { a u \ buf -- major minor build  }
    5 CELLS ALLOCATE THROW TO buf
    5 CELLS buf !
    S" DllGetVersion" DROP a u LoadOrGetLibrary GetProcAddress ?DUP
    IF buf SWAP API-CALL DROP THEN
    buf 1 CELLS + @
    buf 2 CELLS + @
    buf 3 CELLS + @
    buf FREE DROP
;
WinVerServicePack TYPE CR
WinVersionString TYPE CR
\ S" shell32.dll" 2DUP TYPE SPACE DllGetVersion VerM.M.B TYPE CR

