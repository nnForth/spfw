\ $Id: sqldb_lite.f,v 1.16 2013/03/29 12:11:19 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2011-02-27 18:42

REQUIRE SQL-TABLE ~nn/lib/db/sqldb.f
REQUIRE DB-OPEN ~nn/lib/db/sqlite.f
REQUIRE LLOG ~nn/lib/llog.f

{{ SQLite-MODULE

WITH SQL-TABLE

CLASS: SQLite-CONN <SUPER SQL-CONN
    var vLastIOR
    var vNumCols
    var vCurCol
    var vExecXT
    var vMutex
    var vStack

    M: DbERRMSG ( -- a u ) vH @ DB-ERRMSG ;
    M: DbTHROW ( n -- )
        DUP 0= OVER 101 = OR OVER 100 = OR
        IF DROP 0 THEN
        vLastIOR ! \ DbERRMSG LOG-ERROR
    ;
    M: NoSuchTable? vH @ DB-ERRMSG S" no such table" ISEARCH NIP NIP 0<> ; 
    M: DbOPEN ( a u -- ) DB-OPEN DUP vLastIOR ! THROW vH ! ;
    M: DbPREPARE1 ( a u -- ) vH @ DB-PREPARE1 DbTHROW vStmt ! ;
    M: DbSTEP ( -- ?) vStmt @ DB-STEP DUP vLastIOR ! ;
    M: DbEXEC ( a u -- ) vExecXT @ vH @ DB-EXEC DbTHROW ;  
    M: DbFINALIZE ( -- ) vStmt @ DB-FINALIZE DbTHROW ;
    M: DbCOL-INT ( i -- n ) vStmt @ COL-INT ;
    M: DbCOL-INT64 ( i -- d ) vStmt @ COL-INT64 ;
    M: DbCOL-TEXT ( i -- a u ) vStmt @ COL-TEXT16 ASCIIZ> ;
    M: DbBIND-INT ( n i -- ) vStmt @ BIND-INT DbTHROW ;
    M: DbBIND-INT64 ( d i -- ) vStmt @ BIND-INT64 DbTHROW ;
    M: DbBIND-TEXT ( a u i -- ) vStmt @ BIND-TEXT DbTHROW ;
    M: DbBIND-NULL ( i -- ) vStmt @ BIND-NULL DbTHROW ;
    M: DbBEGIN vMutex GET S" BEGIN TRANSACTION;" DbEXEC ;
    M: DbCOMMIT S" COMMIT TRANSACTION;" DbEXEC vMutex RELEASE ;
    M: DbEXTENDED-RC ( on/off -- ) vH @ DB-EXTENDED-RC DbTHROW ;
    M: DbLAST-ROWID vH @ DB-LAST-ROWID ;

    CONSTR: init ( a u -- ) 
        S" filename" setProp 
        128 vStack STACK-INIT
    ;
    DESTR: free 
        vStack STACK-FREE
    ;
    VM: Open ( -- ) S" filename" getProp DbOPEN 
        1 DbEXTENDED-RC 
        S" PRAGMA foreign_keys = ON;" DbEXEC 
        ;

    M: ?Open vH @ 0= IF Open THEN ;
    VM: PrepareTable ( a u class -- )
        ?Open
        vTableClass @ vStack PUSH
        vStmt @ vStack PUSH
        DUP vTableClass ! 
        SELECT-STMT 2DUP LOG-DEBUG
        DbPREPARE1 
        vTableClass @ NEW vTableObject !
    ;
    VM: StepTable ( -- obj/?)
        vTableObject @ 0= ABORT" StepTable without PrepareTable."
        vTableObject @ ->CLASS SQL-TABLE FreeTEXTs \ если это не первый StepTable, то нужно освободить строки 
        vStmt @ 
        IF
            DbSTEP SQLITE_ROW = 
            IF
                vNumCols 0!
                vTableClass @ .SQL-LIST
                BEGIN @ ?DUP WHILE DUP field? IF DUP vNumCols 1+! THEN REPEAT
                vNumCols @ 0 
                DO
                    DUP CELL+ @         \ DUP COUNT TYPE CR
                    NAME> >BODY vTableObject @ SWAP EXECUTE ( DUP . DUP 10 DUMP CR) vCurCol !
                    DUP tag@ INT-TAG = 
                    IF DROP I DbCOL-INT64 vCurCol @ 2!  ELSE
                    DUP tag@ TEXT-TAG =
                    IF DROP I DbCOL-TEXT S>ZTEMP vCurCol @ ! ELSE
                        DROP THEN THEN 
                LOOP
                vTableObject @
            ELSE
                0
            THEN
        ELSE 0 THEN
    ;
    VM: FinalizeTable ( -- )
        vStmt @ DB-FINALIZE DbTHROW
        vTableObject @ DELETE
        vStack POP vStmt !
        vStack POP vTableClass ! 
    ;

    WITH SQL-TABLE
    M: BindValues { obj \ tag1 tag2 iCol -- }
        obj -> PARENT @ .SQL-LIST 0 SWAP
        BEGIN @ ?DUP WHILE DUP field? IF DUP THEN REPEAT
        0 TO iCol
        BEGIN ?DUP WHILE
            AT iCol 1+!
            DUP tag@ 
            TO tag1 
            DUP tag2@ 
            TO tag2
            obj SWAP >field-a-ext
            tag1 INT-TAG = 
            IF 2@ 
                2DUP 
                OR 
                0= 
                tag2 AI-TAG2 
                AND 0<> 
                AND 
                IF 
                    2DROP iCol DbBIND-NULL 
                ELSE 
                    iCol DbBIND-INT64 
                    THEN
            ELSE
            tag1 TEXT-TAG =
            IF @ ?DUP IF ASCIIZ> iCol DbBIND-TEXT ELSE iCol DbBIND-NULL THEN ELSE
                iCol DbBIND-NULL THEN THEN 
        REPEAT
    ;
    ENDWITH
    M: BindAndExec ( obj a u -- )
        ['] DbPREPARE1 CATCH ?DUP 0=
        IF 
            BindValues
            DbSTEP DROP 
            DbFINALIZE
        ELSE 
            NIP NIP NIP THROW 
        THEN
    ;
    M: InsertIntoTable ( obj -- )
        DUP ->CLASS SQL-TABLE INSERT-STMT-TO-BIND 
        BindAndExec
    ;
    M: UpdateTable
        DUP ->CLASS SQL-TABLE UPDATE-STMT-TO-BIND BindAndExec
    ;
    M: CreateTable ( class -- )
        ?Open vExecXT 0!
        CREATE-TABLE-STMT 2DUP LOG-DEBUG
        DbEXEC
    ;

    M: DropTable ( table-class -- )
        ?Open vExecXT 0!
        DROP-TABLE-STMT 2DUP LOG-DEBUG
        DbEXEC
    ;

    M: SaveTable { * SQL-TABLE obj -- }
        obj ROWID-IS-NULL?
        obj ROWID? 0= 
        OR
        IF
            obj SELF InsertIntoTable
            obj ROWID? 
            IF DbLAST-ROWID obj ROWID! THEN
        ELSE
            obj SELF UpdateTable 
        THEN
    ;
;CLASS
ENDWITH
}}

