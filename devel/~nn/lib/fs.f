\ $Id: fs.f,v 1.1 2007/11/19 18:45:44 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2007-11-16 22:39

\ File System
\ Базовые классы для управления файловой системой

CLASS: FileItem
    var vName \ full path
    /WIN32_FILE_ATTRIBUTE_DATA FIELD vData
    var vHandle

    CONSTR: init ;
    DESTR: free ;
    VM: open ;
    VM: close ;
    VM: read ( u -- u2) ;
    VM: write ( a u --) ;
;CLASS

