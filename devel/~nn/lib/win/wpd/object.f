\ $Id: object.f,v 1.2 2013/02/02 20:00:57 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-02-01 17:26

CLASS: PortableDeviceObject
    var vId
    var vParentId
    var vName
    var vPath
    CONSTR: init 
        S>ZALLOC vId !
        S>ZALLOC vParentId !
        S>ZALLOC vName !
        S>ZALLOC vPath !
    ;
    DESTR: free
        vId @ ?FREE
        vParentId @ ?FREE
        vName @ ?FREE
        vPath @ ?FREE
    ;
;CLASS

CLASS: PortableDeviceFile <SUPER PortableDeviceObject
    dvar dSize
    dvar dCreationTime
    dvar dLastWriteTime
;CLASS

CLASS: PortableDeviceFolder <SUPER PortableDeviceObject
    var vFiles
;CLASS

CLASS: PortableDeviceStorage <SUPER PortableDeviceFolder
;CLASS

