\ $Id: db_sqlite.f,v 1.3 2011/02/26 19:55:38 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2008-12-10 17:00

REQUIRE DB-CONN-CLASS ~nn/lib/db/db.f
REQUIRE SQLite-MODULE ~nn/lib/db/sqlite.f

CLASS: DB-SQLITE <SUPER DB-CONN-CLASS

VM: Open ( -- ior)
   S" filename" getProp ?DUP
   IF
        DB-OPEN SWAP vH !
   ELSE DROP -1 ( не задано имя файла) THEN
;

VM: Close ( -- ior) vH @ DB-CLOSE ;
;CLASS

CLASS: DB-SQLITE-RECORD <SUPER DB-RECORD
    var stmt
    CONSTR: init init ;
    DESTR: free free ;
    M: TEXT@ ( i -- a u ) stmt @ COL-TEXT16 ASCIIZ> ;
    M: INT32@ ( i -- n ) stmt @ COL-INT ;
    M: INT64@ ( i -- d ) stmt @ COL-INT64 ;
    VM: GetFieldsFromDB 
        SelectStatement vConn @ DB-PREPARE1 THROW stmt !
        stmt @ DB-STEP THROW stmt @ DB-FINALIZE THROW ;
    VM: SetFieldsToDB ;
;CLASS
