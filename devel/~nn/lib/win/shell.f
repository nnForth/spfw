\ $Id: shell.f,v 1.1 2007/11/28 20:38:09 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2007-11-28 23:07

REQUIRE S>ZALLOC ~nn/lib/string.f

WINAPI: AssocQueryStringW shlwapi.dll
\ AssocQueryString(ASSOCF_OPEN_BYEXENAME,
\                  ASSOCSTR_EXECUTABLE,
\                  pszExecutableName,
\                  NULL,
\                  pszPath,
\                  pcchOut);

: GET-EXE-BY-EXT { a u \ buf ext len -- a1 u1 }
    a u S>ZALLOC TO ext
    1024 TO len 
    len CHARS TEMP-ALLOC TO buf
    AT len buf 0 ext
    ( ASSOCSTR_EXECUTABLE) 2
    0  AssocQueryStringW 
    IF 0 TO len 0 buf C! THEN
    ext FREE DROP
    buf len
;

REQUIRE \EOF ~nn/lib/tools.f
\ EOF
S" .txt" GET-EXE-BY-EXT TYPE CR
