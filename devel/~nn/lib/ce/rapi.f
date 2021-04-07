\ $Id: rapi.f,v 1.2 2007/07/10 14:10:03 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2007-07-09 21:31

REQUIRE #define ~nn/lib/tools.f

#define CERAPI_E_ALREADYINITIALIZED     0x80041001

WINAPI: CeGetLastError RAPI.DLL
WINAPI: CeRapiGetError RAPI.DLL
WINAPI: CeRapiInit RAPI.DLL

: RAPI-ERR ( ? -- ior ) IF 0 ELSE CeGetLastError THEN ;

: RAPI-INIT ( -- ior) 
    CeRapiInit 
    DUP CERAPI_E_ALREADYINITIALIZED = OVER 0= OR 
    IF DROP 0 THEN ;

VARIABLE <RAPI-INIT>
: ?RAPI-INIT
    <RAPI-INIT> @ 0=
    IF RAPI-INIT DUP 0= IF 1 <RAPI-INIT> ! THEN
    ELSE 0 THEN
;

