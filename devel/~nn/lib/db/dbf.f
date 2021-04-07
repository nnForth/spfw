\ $Id: dbf.f,v 1.6 2011/11/20 15:19:44 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2008-02-21 10:22

REQUIRE CLASS: ~nn/lib/class.f

CLASS: DBF-FIELD-CLASS
    var vName
    var vType
    var vSize
    var vOffset
    CONSTR: init ( a u c n o -- )
        vOffset ! vSize !
        vType ! S>ZALLOC vName !
    ;
    DESTR: free  vName @ ?FREE  ;
;CLASS
CLASS: DBF-TABLE-CLASS
    var vFilename
    var vFile
    var vRecBuf
    var vRecSize
    var vFldBuf \ массив смещений полей для быстрого доступа к полю
    var vFldList
    var vFldCnt
    RECORD: DBF-HEADER
        1 FIELD vDBFFlag
        3 FIELD vDBFDate
        4 FIELD vDBFNumRec
        2 FIELD vDBFHdrSize
        2 FIELD vDBFRecSize
        20 FIELD vDBFReserve
    ;RECORD /DBF-HEADER

    RECORD: DBF-FIELD
        11 FIELD vFLDName
        1  FIELD vFLDType
        4  FIELD vFLDAdr
        1  FIELD vFLDSize
        15 FIELD vFLDReserve
    ;RECORD /DBF-FIELD

    CONSTR: init ;
    DESTR: free ;

    M: ParseHeader
        vDBFFlag /DBF-HEADER vFile @ READ-FILE THROW DROP
        vDBFHdrSize W@ /DBF-HEADER - 1- /DBF-FIELD / vFldCnt !
        vFldCnt @ CELLS ALLOCATE THROW vFldBuf !
        vFldList 0!
        1 vRecSize !
        vFldCnt @ 0 ?DO
            vFLDName /DBF-FIELD vFile @ READ-FILE THROW DROP
            vFLDName BASCIIZ> ANSI>TEMP ( 2DUP TYPE SPACE) vFLDType B@ ( DUP EMIT SPACE) vFLDSize B@ ( DUP . CR)
            vRecSize @ DBF-FIELD-CLASS NEW vFldList AppendNode
            vRecSize @ vFldBuf @ I CELLS + !
            vFLDSize B@ vRecSize +!
        LOOP
        0 SP@ 1 vFile @ READ-FILE THROW DROP DROP
        vRecSize @ ALLOCATE THROW vRecBuf !
    ;
    M: Open ( a u -- )
        vFile 0!
        S>ZALLOC DUP vFilename !
        ASCIIZ> R/O OPEN-FILE-SHARED THROW vFile !
        ParseHeader
    ;

    M: Close 
        vFile @ ?DUP IF CLOSE-FILE DROP THEN 
        vFilename @ ?DUP IF FREE DROP THEN
        vFile 0!
        vFilename 0!
    ;


    M: GetField ( n -- a )  CELLS vFldBuf @ + @ vRecBuf @ + ;
    M: NextRecord 
        vRecBuf @ vRecSize @ vFile @ READ-FILE THROW DROP
    ;
    M: First vDBFHdrSize W@ S>D vFile @ REPOSITION-FILE THROW ;
    
    M: Seek ( n -- ?)
    \ установить позицию на указанную запись
        1- vDBFRecSize W@ M* vDBFHdrSize W@ S>D D+ vFile @ REPOSITION-FILE THROW
        ;
    M: Eof?
        vFile @ FILE-SIZE THROW
        vFile @ FILE-POSITION THROW DNEGATE D+ 
        vDBFRecSize W@ S>D D<
    ;

;CLASS

\EOF

DBF-TABLE-CLASS POINTER dbf
: test
    DBF-TABLE-CLASS NEW TO dbf
    S" E:\home\nn\haltura\VDK\Telemetria2\2008\01\kns_02.dat" dbf Open
    dbf NextRecord
    0 dbf GetField 32 DUMP CR

;
