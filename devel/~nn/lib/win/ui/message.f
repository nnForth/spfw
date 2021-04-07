REQUIRE STR-SUBST ~nn/lib/string.f

WINAPI: FormatMessageW KERNEL32.DLL

: MAKELANGID ( p s -- langid )
  10 LSHIFT OR
;
\       ((((WORD  )(s)) << 10) | (WORD  )(p))

USER EMBUF

: WinErrorMessage ( errcode -- addr u )
  >R
  EMBUF @ ?DUP IF FREE DROP EMBUF 0! THEN
  0 0 EMBUF
  LANG_NEUTRAL SUBLANG_DEFAULT MAKELANGID
  R> 0
  FORMAT_MESSAGE_ALLOCATE_BUFFER  FORMAT_MESSAGE_FROM_SYSTEM OR
  FormatMessageW
  ?DUP IF EMBUF @ SWAP 
          CRLF S"  " STR-SUBST 
          2DUP S>TEMP 2SWAP DROP FREE DROP
  ( 2-) ELSE S"" THEN   \ "
;
