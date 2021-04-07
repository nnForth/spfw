\ Работа с глобальными идентификаторами, общие константы
\ Ю. Жиловец, 22.03.2002

REQUIRE  " ~yz/lib/common.f \ "

16 CONSTANT clsid-len

WINAPI: CoInitializeEx  OLE32.DLL
WINAPI: CoUninitialize  OLE32.DLL

USER COM-INIT?
: ComInit ( -- ?) 0 0 CoInitializeEx ;
: ?ComInit ( -- ?)
  COM-INIT? @ 0=
  IF
     ComInit
     TRUE COM-INIT? !
  ELSE
     FALSE
  THEN
;
: ComDestroy  CoUninitialize DROP ; 
: ?ComDestroy
  COM-INIT? @ 
  IF
     ComDestroy
     COM-INIT? 0!
  THEN
;

WINAPI: CLSIDFromString  OLE32.DLL
WINAPI: CLSIDFromProgID  OLE32.DLL

: >clsid ( z a -- )
  SWAP CLSIDFromString THROW ;

: clsid, ( z --)
  HERE >clsid clsid-len ALLOT ;

: prog>clsid ( z a -- ?)
  SWAP CLSIDFromProgID ;

: CLSID ( z; ->bl ) CREATE clsid, ;

: guid= ( guid1 guid2 -- ?)  16 TUCK COMPARE 0= ;

0 CONSTANT S_OK

4 CONSTANT clsctx_local_server
1 CONSTANT clsctx_inproc_server 
clsctx_local_server clsctx_inproc_server OR CONSTANT clsctx_server

0x80004001 CONSTANT E_NOTIMPL
0x80004002 CONSTANT E_NOINTERFACE

WINAPI: StringFromGUID2 OLE32.DLL

: .guid ( a -- )
  100 PAD ROT StringFromGUID2 DROP PAD ASCIIZ> TYPE ;
    
