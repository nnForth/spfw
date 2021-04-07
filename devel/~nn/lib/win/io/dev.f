\ $Id: dev.f,v 1.1 2013/10/07 16:53:29 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-07-05 10:07

\ Общий класс для всех видов устройств (диски, windows portable devices etc.)

REQUIRE ITERATOR-CLASS ~nn/lib/list2.f

CLASS: DEVICE-CLASS
    var vDeviceId
    CONSTR: init ( a u -- ) S>ZALLOC vDeviceId ! ;
    DESTR: free vDeviceId @ ?FREE ;
    VM: FullPath ( a u -- a1 u1 ) ;
    VM: IsConnected FALSE ;
    VM: Files ( a u -- iterator)
        \ получение итератора по файлам
    ;
    VM: CreateFile ( a u fam -- h ior )  ;
    VM: OpenFile ( a u fam -- h ior ) ;
    VM: CloseFile ( h -- ior ) ;
    VM: DeleteFile ( a u -- ior )  ;
    VM: CreateDir ( a u -- ior) ;
    VM: CreateDirs ( a u -- ior ) ;
    VM: GetTime ( h -- dw da dc ior ) ;
    VM: SetTime ( dw da dc h -- ior ) ;
	VM: GetAttributes ( a u -- n ior ) ;
	VM: SetAttributes ( n a u -- ior ) ;
    VM: SetSize ( d a u -- ior ) ;
    VM: WriteFile ( buf len h -- ior ) ;
    VM: ReadFile ( buf len h -- len1 ior ) ;
    VM: GetSA ( a u -- sa ior ) ;
    VM: SetSA ( sa a u --  ior ) ;
    VM: FileExist ( a u -- ? ) ;
    VM: IsDir ( a u -- ? ) ;

;CLASS
