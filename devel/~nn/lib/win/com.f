\ $Id: com.f,v 1.7 2013/02/27 19:08:28 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-01-31 09:49

REQUIRE [[ ~yz/lib/automate.f
REQUIRE CLASS: ~nn/lib/class.f
REQUIRE STR-EVAL ~nn/lib/subst2.f
REQUIRE [GUID] ~nn/lib/win/guid.f
REQUIRE LOG-WARNING ~nn/lib/llog.f
REQUIRE WIN-ERROR ~nn/lib/win/message.f

?WINAPI: CoTaskMemFree OLE32.DLL

: S_OK? S_OK = ;

CLASS: COMClass
    var comObj
    var lastError
    CONSTR: init
        comObj 0!
        lastError 0!
    ;
    DESTR: free    ;
    
    M: err! ( n -- n )
        DUP lastError !
        DUP IF WIN-ERROR-ENG LOG-WARNING THEN
    ;
    M: merr! ( n a -- n )
        OVER DUP lastError !
        IF ( a )
            COUNT lastError @ WIN-ERROR-ENG 2SWAP F" Method: {s} ERROR: {s}" LOG-ERROR
        ELSE DROP THEN
    ;


    VM: InterfaceID IID_NULL ;
    VM: ClassID IID_NULL ;
    M: CreateInstance
        ?ComInit DROP
        lastError 0!
        comObj
        InterfaceID ( DUP .guid) clsctx_inproc_server 0 ClassID ( DUP .guid CR)
        CoCreateInstance [ LATEST ] LITERAL merr!
    ;
    M: Release ( -- ior )
        comObj @ ?DUP IF ::Release [ LATEST ] LITERAL merr! THEN
        Delete
    ;
;CLASS

CLASS: COMInterface <SUPER COMClass
    
    VARIABLE methodName

    M: comObj@ comObj @ ;

    : IM: 
        >IN @ >R
        NextWord S>ZTEMP methodName ! E" Method: .{methodName @AZ}" \ 2DUP TYPE CR
            EVALUATE 
        R> >IN !
        M:
        POSTPONE comObj@
        methodName @AZ F" .{s}" SFIND DROP COMPILE,
        LATEST POSTPONE LITERAL
        POSTPONE merr!
        POSTPONE ;
    ;

;CLASS

: >COMCLASS ( cobObj Class -- Instance ) NEW SWAP OVER ->CLASS COMClass comObj ! ;

\ IID_IUnknown Interface: IID_IPortableDeviceValues {6848f6f2-3155-4f86-b6f5-263eeeab3143}

VARIABLE _comClassName 
VARIABLE _comClassGUID
VARIABLE _comClassIID
VARIABLE _comParentIID
: COMCLASS: ( parent_IID : Name {CLSID} {IID} -- )
    _comParentIID !
    NextWord S>ZALLOC _comClassName !
    NextWord S>ZALLOC _comClassGUID !
    NextWord S>ZALLOC _comClassIID !
    E" CLASS: {_comClassName @AZ} <SUPER COMInterface" \ 2DUP TYPE CR 
        EVALUATE
    _comClassGUID @AZ NIP 2 > 
    IF  E" VM: ClassID [GUID] {_comClassGUID @AZ} ;" \ 2DUP TYPE CR
        EVALUATE THEN
    _comParentIID @ E" Interface: IID_{_comClassName @AZ} {_comClassIID @AZ}" \ 2DUP TYPE CR
        EVALUATE
;
: ;COMCLASS
    Interface;
    E" VM: InterfaceID IID_{_comClassName @AZ} ;" \ 2DUP TYPE CR
    EVALUATE
    [ ALSO OOP ]
    ;CLASS
    [ PREVIOUS ]
;
    
\ CLASS: PortableDeviceValues <SUPER COMInterface
\ IID_IUnknown Interface: IID_IPortableDeviceValues {6848f6f2-3155-4f86-b6f5-263eeeab3143}

\EOF

IID_Unknown
COMCLASS: Interface {clsid} {iid}
    порождает:
    CLASS: Interface <SUPER COMInterface
    IID_Unknown
    Interface: IID_Interface .....
    ...
    
;COMCLASS
