\ $Id: cecopy.f,v 1.2 2007/07/09 20:05:32 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2007-07-09 16:38

REQUIRE get-string ~nn/lib/string.f
REQUIRE EVAL-SUBST ~nn/lib/subst.f

WINAPI: CeCopyFile RAPI.DLL
WINAPI: CeGetLastError RAPI.DLL
WINAPI: CeRapiGetError RAPI.DLL
WINAPI: CeRapiInit RAPI.DLL
WINAPI: CeCreateFile RAPI.DLL

: CE-COPY-FILE ( from to  -- )
    0 ROT ROT SWAP CeCopyFile CeGetLastError CeRapiGetError . . . CR
;

VARIABLE FROM-PATH
VARIABLE TO-PATH


: MY-OPTIONS ( -> ) \ интерпретировать командную строку
  SAVE-SOURCE N>R  
  -1 TO SOURCE-ID \ чтобы REFILL не делал ( как по EVALUATE ), т.к. буфер не ATIB.
  GetCommandLineW ASCIIZ>  SOURCE!
  PeekChar [CHAR] " = IF [CHAR] " ELSE BL THEN  
  WORD DROP  \ имя программы
  get-string S>ZALLOC FROM-PATH !
  get-string S>ZALLOC TO-PATH !  
  NR> RESTORE-SOURCE
;

: main
    MY-OPTIONS
    CeRapiInit . CR
    FROM-PATH @ DUP ASCIIZ> TYPE CR TO-PATH @ DUP ASCIIZ> TYPE CR CE-COPY-FILE
    BYE
;

FALSE TO SPF-INIT?
' main TO <MAIN>
0 MAINX !

S" cecopy.exe" SAVE
BYE
