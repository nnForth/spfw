\ $Id: sqldb.f,v 1.13 2013/03/28 20:52:06 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2011-02-26 18:01

REQUIRE CLASS: ~nn/lib/class.f
REQUIRE EVAL-SUBST ~nn/lib/subst.f
REQUIRE DB-CONN-CLASS ~nn/lib/db/db.f

ALSO OOP DEFINITIONS
/CLASS 
CELL -- .SQL-LIST       \ список полей класса
CELL -- .SQL-FIELDS     \ строка, в которой перечислены все поля через запятую
CELL -- .SQL-ROWID
TO /CLASS
PREVIOUS DEFINITIONS

USER sql-stmt-string
: sss-init 
    sql-stmt-string @ 0=
    IF  sql-stmt-string 1024 VS-ALLOC THEN
    S" " sql-stmt-string VS! 
;
: ?sss-init sql-stmt-string @ 0= IF sss-init THEN ;
: sss+ ( a u -- ) ?sss-init sql-stmt-string VS+! ;

CLASS: SQL-TABLE
    0x01 CONSTANT BLOB-TAG
    0x02 CONSTANT INT-TAG
\    0x04 CONSTANT INT64-TAG
    0x08 CONSTANT TEXT-TAG
    0x10 CONSTANT PKEY-TAG
    0x20 CONSTANT FKEY-TAG

    0x01 CONSTANT AI-TAG2    \ autoincrement tag
    
    : (S",) ( a u --) HERE SWAP DUP CHARS ALLOT CMOVE ;

    : SQL-FIELD ( tag size -- )
        FIELD 
        HERE CURR .SQL-LIST @ , CURR .SQL-LIST ! 
        LATEST , ( адрес имени)
        ( tag ) B, 0 B, ( tag2) 
        [CHAR] \ PARSE -TRAILING S", 0 C,
            1 PARSE 2DROP
        ;
    : SQL-CONSTR ( tag -- )
        HERE CURR .SQL-LIST @ , CURR .SQL-LIST !
        HERE CELL 1+ + ( адрес строки) , ( tag) B,
        1 PARSE S", 0 C, \ " в конце ноль на всякий случай
    ;
    : INT INT-TAG 2 CELLS SQL-FIELD ;
    : tag2! ( tag2 -- ) 
        \ HERE 1- 
        LATEST NAME> 24 +
        DUP B@ ROT OR SWAP B! 
    ;
    : AUTOINCREMENT AI-TAG2 tag2! ;
    : ROWID INT LATEST NAME> CURR .SQL-ROWID ! AUTOINCREMENT ;
    : TEXT TEXT-TAG CELL SQL-FIELD ;
    : BLOB BLOB-TAG CELL SQL-FIELD ;
    : PKEY PKEY-TAG SQL-CONSTR ;
    : FKEY FKEY-TAG SQL-CONSTR ;
    : tag@ ( a-link -- n) 2 CELLS + B@ ;
    : tag2@ ( a-link -- n) 2 CELLS + 1+ B@ ;
    : field? ( a-link -- ? ) tag@ 0x0F AND 0<> ;
    : >field-a ( a-link -- field-a ) CELL+ @ NAME> EXECUTE ;
    : >field-a-ext ( a-link -- field-a ) CELL+ @ NAME> >BODY EXECUTE ;
    : is-rowid? ( a-link -- ?) CELL+ @ NAME> PARENT @ .SQL-ROWID @ = ; 
    : field-name ( a-link -- a u) CELL+ @ COUNT ;
    : rest-field-def ( a-link -- a u) 2 CELLS + 2+ COUNT ;
\     M: GoAllFields ( xt -- )
        \ слово должно обрабатывать: ( адрес тег -- )
\         PARENT @ .SQL-LIST 0 SWAP
\         BEGIN @ ?DUP WHILE DUP field? IF DUP THEN REPEAT
\         BEGIN ?DUP WHILE
\         REPEAT
\     ;
    M: FreeTEXTs 
        \ Освобождаем все строковые ресурсы
        PARENT @ .SQL-LIST 0 SWAP
        BEGIN @ ?DUP WHILE DUP field? IF DUP THEN REPEAT
        BEGIN ?DUP WHILE
            DUP tag@ TEXT-TAG =
            IF DUP CELL+ @ NAME> EXECUTE @ ?DUP IF FREE DROP THEN THEN
            DROP
        REPEAT
    ;
    DESTR: free FreeTEXTs ;
    M: ROWID? ( -- ?) PARENT @ .SQL-ROWID @ 0<> ;
    M: ROWID@ ROWID? IF PARENT @ .SQL-ROWID @ EXECUTE 2@ ELSE 0 0 THEN ;
    M: ROWID! ROWID? IF PARENT @ .SQL-ROWID @ EXECUTE 2! ELSE 2DROP THEN ;
    M: ROWID-IS-NULL? ( -- ?) ROWID? IF ROWID@ OR 0= ELSE FALSE THEN ;
    M: SQL-FIELDS ( -- a u) PARENT @ .SQL-FIELDS @ COUNT ;
    M: TableName PARENT @ >NAME COUNT ;
    : (TableName) CURR >NAME COUNT ;

    : NUM-OR-NULL ;
    M: SQL-VALUES-sss+
        { \ tag1 tag2 saved-base -- }
        BASE @ TO saved-base DECIMAL
        PARENT @ .SQL-LIST 0 SWAP
        BEGIN @ ?DUP WHILE DUP field? IF DUP THEN REPEAT
        BEGIN ?DUP WHILE
            DUP tag@ TO tag1 DUP tag2@ TO tag2
            >field-a
            tag1 INT-TAG = 
            IF 2@ 2DUP OR 0= tag2 AI-TAG2 AND 0<> AND 
                IF 2DROP S" NULL" ELSE DOUBLE>S THEN    ELSE
            tag1 TEXT-TAG =
            IF S" '" sss+ @AZ sss+ S" '" ELSE
                S" ''" THEN THEN 
            sss+
            DUP IF S" ," sss+ THEN
        REPEAT
        saved-base BASE !
    ;
    M: SQL-?VALUES-sss+
        PARENT @ .SQL-LIST 0 SWAP
        BEGIN @ ?DUP WHILE DUP field? IF DUP THEN REPEAT
        BEGIN ?DUP WHILE
            DROP
\             is-rowid? 
\             IF
\                 ROWID@ 2DUP OR 0= IF 2DROP S" NULL" ELSE DOUBLE>S THEN
\             ELSE
                S" ?" 
\             THEN
            sss+
            DUP IF S" ," sss+ THEN
        REPEAT
    ;
    M: INSERT-STMT ( -- a u)
        sss-init
        S" INSERT INTO " sss+
        TableName sss+
        S"  (" sss+ SQL-FIELDS sss+ S" ) VALUES (" sss+
        SQL-VALUES-sss+ S" );" sss+
        sql-stmt-string VS@
    ;
    M: INSERT-STMT-TO-BIND ( -- a u)
        sss-init
        S" INSERT INTO " sss+ 
        TableName 
        sss+
        S"  (" sss+ SQL-FIELDS sss+ S" ) VALUES (" sss+
        SQL-?VALUES-sss+ S" );" sss+
        sql-stmt-string VS@
    ;
    : ### ( n -- a u) S>D <# # # # #> ;
    M: UPDATE-STMT-TO-BIND ( -- a u )
        { \ iCol iRowid a-rowid u-rowid -- a u }
        sss-init
        S" UPDATE " sss+ TableName sss+ S"  SET " sss+
        PARENT @ .SQL-LIST 0 SWAP
        BEGIN @ ?DUP WHILE DUP field? IF DUP THEN REPEAT
        0 TO iCol
        BEGIN ?DUP WHILE
            AT iCol 1+!
            DUP is-rowid?
            IF
                field-name TO u-rowid TO a-rowid
                iCol TO iRowid
            ELSE
                field-name sss+ S" =?" sss+ iCol ### sss+
                DUP IF S" , " sss+ THEN
            THEN
        REPEAT
        S"  WHERE " sss+ a-rowid u-rowid sss+ S" =?" sss+ iRowid ### sss+
        S" ;" sss+
        sql-stmt-string VS@
    ;
    : SQL-FIELDS,
        HERE >R 0 C,
        CURR .SQL-LIST 0 SWAP
        BEGIN @ ?DUP WHILE DUP field? IF DUP THEN REPEAT
        BEGIN ?DUP WHILE
            DUP CELL+ @ COUNT (S",)
            DROP
            DUP IF S" ," (S",) THEN
        REPEAT
        R> HERE OVER - CHAR/ 1- OVER C! 0 C, \ на всякий случай 0 на конце
        CURR .SQL-FIELDS !
    ;
    : ;SQL-TABLE SQL-FIELDS,  ;CLASS ;
;CLASS

WITH SQL-TABLE
: CREATE-TABLE-STMT { class -- a u }
    sss-init
    S" CREATE TABLE " sss+ class >NAME COUNT sss+ S" (" sss+ 
    class .SQL-LIST 0 SWAP
    BEGIN @ ?DUP WHILE DUP REPEAT
    ( 0 afn afn-1 ... af1 )
    BEGIN ?DUP WHILE
       DUP field?
       IF
            DUP CELL+ @ COUNT sss+
            DUP tag@ DUP INT-TAG = 
            IF DROP S"  INTEGER" sss+ 
                DUP CELL+ @ NAME> class .SQL-ROWID @ = 
                IF S"  PRIMARY KEY AUTOINCREMENT NOT NULL" sss+ THEN
            ELSE
            DUP TEXT-TAG =
            IF DROP S"  VARCHAR" sss+ ELSE
                DROP S"  BLOB" sss+ THEN THEN
            DUP rest-field-def ?DUP IF S"  " sss+ sss+ ELSE DROP THEN
       ELSE
            DUP tag@ PKEY-TAG =
            IF S" PRIMARY KEY " ELSE S" FOREIGN KEY " THEN sss+
            DUP CELL+ @ COUNT sss+
       THEN
       DROP
       DUP IF S" , " sss+ THEN
    REPEAT
    S" );" sss+
    sql-stmt-string VS@
;

: DROP-TABLE-STMT { class -- a u }
    sss-init
    S" drop table if exists " sss+  
    class >NAME COUNT sss+
    S" ;" sss+
    sql-stmt-string VS@
;
: SELECT-STMT 
    { a-where u-where class  -- a u } \ {}
    sss-init
    S" SELECT " sss+  
    class .SQL-FIELDS @ COUNT sss+
    S"  FROM " sss+ class >NAME COUNT sss+
    u-where IF S"  WHERE " sss+ a-where u-where sss+  THEN
    S" ;" sss+
    sql-stmt-string VS@
;
ENDWITH

: SQL-TABLE: CLASS: SQL-TABLE [ ALSO OOP ] SUPER [ PREVIOUS ] ;

CLASS: SQL-CONN <SUPER DB-CONN-CLASS
    var vStmt    \ prepared statement
    var vTableObject
    var vTableClass

    VM: PrepareTable ( a-where u-where table-class -- ) ;
    VM: StepTable ( -- obj/0) ;
    VM: FinalizeTable ( -- ) ;
;CLASS

\EOF

SQL-TABLE: jobs
    INT job_id
    TEXT name
    TEXT description
    PKEY (job_id)
    FKEY (job_id) REFERENCES jobs(job_id) ON DELETE CASCADE
    VM: Where job_id 2@ OR 
        IF job_id 2@ DOUBLE>S S" job_id=%1 esPICKS%" EVAL-SUBST 
        ELSE S" " THEN ;
;SQL-TABLE

\EOF

jobs OBJECT: jt
111. jt job_id 2!
S" this is a name" S>ZALLOC jt name !
S" this is a multiline%CRLF%description%CRLF%line 3" EVAL-SUBST S>ZALLOC jt description !
jt description @AZ TYPE CR
jt SQL-FIELDS TYPE CR
jt INSERT-STMT TYPE CR
S" job_id=123" jobs SELECT-STMT TYPE CR
jobs CREATE-TABLE-STMT TYPE CR 
REQUIRE DB-OPEN ~nn/lib/db/sqlite.f

: file.db S" %TMP%\test.db" EVAL-SUBST ;
VARIABLE db
: test
    file.db DELETE-FILE DROP
    file.db DB-OPEN OVER ?DB-THROW db !
    jobs CREATE-TABLE-STMT 0 db @ DB-EXEC db @ ?DB-THROW
    jt INSERT-STMT 0 db @ DB-EXEC db @ ?DB-THROW
\    jt SELECT-STMT 0 db @ DB-EXEC db @ ?DB-THROW
    S" " jobs SELECT-STMT TYPE CR
    db @ DB-CLOSE DROP
;
test
