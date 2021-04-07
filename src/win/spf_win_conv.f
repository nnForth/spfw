( Преобразование ANSI>OEM.
  Copyright [C] 1992-1999 A.Cherezov ac@forth.org
  Ревизия - сентябрь 1999
)

WINAPI: MultiByteToWideChar KERNEL32.DLL
WINAPI: WideCharToMultiByte KERNEL32.DLL


BASE @ DECIMAL
0 CONSTANT CP_ANSI       \ ANSI
1 CONSTANT CP_OEM     \ OEM
65001 CONSTANT CP_UTF8
21866 CONSTANT CP_KOI8
1200  CONSTANT CP_UNICODE

: >UNICODE ( a1 u1 a2 u2 cp -- u3 ior )
\ Преобразование строки заданной a1 u1 в уникоды.
\ cp задаёт кодовую сраницу исходной строки.
\ a2,u2 - выходной буфер c размером (в wide char символах)
\ u3 - длина результирующей строки (в wide char символах, не в байтах)
    >R
    SWAP 2SWAP DUP
    IF
        SWAP 0 R@ MultiByteToWideChar DUP ERR
    ELSE
        2DROP 2DROP 0 0
    THEN
    RDROP
;

\ int WideCharToMultiByte(
\   __in   UINT CodePage,
\   __in   DWORD dwFlags,
\   __in   LPCWSTR lpWideCharStr,
\   __in   int cchWideChar,
\   __out  LPSTR lpMultiByteStr,
\   __in   int cbMultiByte,
\   __in   LPCSTR lpDefaultChar,
\   __out  LPBOOL lpUsedDefaultChar
\ );

: UNICODE> ( a1 u1 a2 u2 cp  -- u3 ior)
\ Преобразование unicode строки заданной a1 u1 в заданную кодовую страницу.
\ cp задаёт кодовую сраницу результирующей строки.
\ a2,u2 - выходной буфер (длина в байтах)
\ u3 - длина результирующей строки (в байтах)
    >R
    SWAP 2SWAP DUP
    IF
        2>R 2>R 0 0 2R> 2R> SWAP 0 R@ WideCharToMultiByte DUP ERR
    ELSE
        2DROP 2DROP 0 0
    THEN
    RDROP
;

\ : S>UNICODE ( a u1 -- wa u2 ) CP_ANSI (>UNICODE) ;
\ : UNICODE>S ( a1 u1 -- a2 u2 ) CP_ANSI (UNICODE>) ;
\ : UTF8>UNICODE ( a u1 -- wa u2 ) CP_UTF8 (>UNICODE) ;
\ : UNICODE>UTF8 ( a1 u1 -- a2 u2 ) CP_UTF8 (UNICODE>) ;
\ 
\ : S>UTF8 S>UNICODE 2DUP UNICODE>UTF8 2SWAP DROP FREE DROP ;
\ : UTF8>S UTF8>UNICODE 2DUP UNICODE>S 2SWAP DROP FREE DROP ;
\ 
\ : KOI8>UNICODE CP_KOI8 (>UNICODE) ;
\ : UNICODE>KOI8 CP_KOI8 (UNICODE>) ;
\ 
\ : OEM>UNICODE 1 CP_OEM (>UNICODE) ;
\ : UNICODE>OEM 1 CP_OEM (UNICODE>) ;
\ 
BASE !

' NOOP ->VECT ANSI><OEM
