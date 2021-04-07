\ $Id: propdb.f,v 1.2 2012/05/31 09:39:20 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2012-05-30 21:00

\ БД для работы со списками свойств

REQUIRE FILE ~nn/lib/subst.f
REQUIRE SQL-TABLE ~nn/lib/db/sqldb.f
REQUIRE SQLite-CONN ~nn/lib/db/sqldb_lite.f
REQUIRE EXIST? ~nn/lib/win/io/find.f

SQL-TABLE: propdb_object
    ROWID object_id 
    TEXT type
;SQL-TABLE

SQL-TABLE: propdb_property
    ROWID property_id
    INT object_id
    TEXT name
    TEXT value
;SQL-TABLE

\ извлечение из списка приводит к чтению из бд
\ добавление/изменение списка приводит к записи бд


SQLite-CONN USER-POINTER propdb_conn

: create-propdb ( a u -- )
    2DUP EXIST? IF 2DUP DELETE-FILE THROW THEN
    SQLite-CONN NEW TO propdb_conn
    propdb_conn Open
    propdb_object               propdb_conn CreateTable
    propdb_property             propdb_conn CreateTable
;
\ EOF
S" prop.db" create-propdb

