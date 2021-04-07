\ File: sqlite.f
REQUIRE #define ~nn/lib/define.f
REQUIRE MODULE: ~nn/lib/spf4/spf_modules.f
REQUIRE STR-SUBST ~nn/lib/string.f

MODULE: SQLite-MODULE
\ Constants Defining Special Destructor Behavior

\ Return values for sqlite3_exec() and sqlite3_step()
#define SQLITE_OK           0   \ Successful result */
#define SQLITE_ERROR        1   \ SQL error or missing database */
#define SQLITE_INTERNAL     2   \ An internal logic error in SQLite */
#define SQLITE_PERM         3   \ Access permission denied */
#define SQLITE_ABORT        4   \ Callback routine requested an abort */
#define SQLITE_BUSY         5   \ The database file is locked */
#define SQLITE_LOCKED       6   \ A table in the database is locked */
#define SQLITE_NOMEM        7   \ A malloc() failed */
#define SQLITE_READONLY     8   \ Attempt to write a readonly database */
#define SQLITE_INTERRUPT    9   \ Operation terminated by sqlite_interrupt() */
#define SQLITE_IOERR       10   \ Some kind of disk I/O error occurred */
#define SQLITE_CORRUPT     11   \ The database disk image is malformed */
#define SQLITE_NOTFOUND    12   \ (Internal Only) Table or record not found */
#define SQLITE_FULL        13   \ Insertion failed because database is full */
#define SQLITE_CANTOPEN    14   \ Unable to open the database file */
#define SQLITE_PROTOCOL    15   \ Database lock protocol error */
#define SQLITE_EMPTY       16   \ (Internal Only) Database table is empty */
#define SQLITE_SCHEMA      17   \ The database schema changed */
#define SQLITE_TOOBIG      18   \ Too much data for one row of a table */
#define SQLITE_CONSTRAINT  19   \ Abort due to contraint violation */
#define SQLITE_MISMATCH    20   \ Data type mismatch */
#define SQLITE_MISUSE      21   \ Library used incorrectly */
#define SQLITE_NOLFS       22   \ Uses OS features not supported on host */
#define SQLITE_AUTH        23   \ Authorization denied */
#define SQLITE_ROW         100  \ sqlite_step() has another row ready */
#define SQLITE_DONE        101  \ sqlite_step() has finished executing */

\ ** A function to executes one or more statements of SQL.
\ **
\ ** If one or more of the SQL statements are queries, then
\ ** the callback function specified by the 3rd parameter is
\ ** invoked once for each row of the query result.  This callback
\ ** should normally return 0.  If the callback returns a non-zero
\ ** value then the query is aborted, all subsequent SQL statements
\ ** are skipped and the sqlite3_exec() function returns the SQLITE_ABORT.
\ **
\ ** The 4th parameter is an arbitrary pointer that is passed
\ ** to the callback function as its first parameter.
\ **
\ ** The 2nd parameter to the callback function is the number of
\ ** columns in the query result.  The 3rd parameter to the callback
\ ** is an array of strings holding the values for each column.
\ ** The 4th parameter to the callback is an array of strings holding
\ ** the names of each column.
\ **
\ ** The callback function may be NULL, even for queries.  A NULL
\ ** callback is not an error.  It just means that no callback
\ ** will be invoked.
\ **
\ ** If an error occurs while parsing or evaluating the SQL (but
\ ** not while executing the callback) then an appropriate error
\ ** message is written into memory obtained from malloc() and
\ ** *errmsg is made to point to that message.  The calling function
\ ** is responsible for freeing the memory that holds the error
\ ** message.   Use sqlite3_free() for this.  If errmsg==NULL,
\ ** then no error message is ever written.
\ **
\ ** The return value is is SQLITE_OK if there are no errors and
\ ** some other return code if there is an error.  The particular
\ ** return value depends on the type of error. 
\ **
\ ** If the query could not be executed because a database file is
\ ** locked or busy, then this function returns SQLITE_BUSY.  (This
\ ** behavior can be modified somewhat using the sqlite3_busy_handler()
\ ** and sqlite3_busy_timeout() functions below.)
\ */
\ int sqlite3_exec(
\   sqlite3*,                     /* An open database */
\   const char *sql,              /* SQL to be executed */
\   sqlite3_callback,             /* Callback function */
\   void *,                       /* 1st argument to callback function */
\   char **errmsg                 /* Error msg written here */
\ );
\ 
\ ** The type for a callback function.
\ typedef int (*sqlite3_callback)(void*,int,char**, char**);
 
WINAPI: sqlite3_exec sqlite3.dll

\ ** Each entry in an SQLite table has a unique integer key.  (The key is
\ ** the value of the INTEGER PRIMARY KEY column if there is such a column,
\ ** otherwise the key is generated at random.  The unique key is always
\ ** available as the ROWID, OID, or _ROWID_ column.)  The following routine
\ ** returns the integer key of the most recent insert in the database.
\ **
\ ** This function is similar to the mysql_insert_id() function from MySQL.
\ sqlite_int64 sqlite3_last_insert_rowid(sqlite3*);
WINAPI: sqlite3_last_insert_rowid sqlite3.dll


\ ** Open the sqlite database file "filename".  The "filename" is UTF-8
\ ** encoded for sqlite3_open() and UTF-16 encoded in the native byte order
\ ** for sqlite3_open16().  An sqlite3* handle is returned in *ppDb, even
\ ** if an error occurs. If the database is opened (or created) successfully,
\ ** then SQLITE_OK is returned. Otherwise an error code is returned. The
\ ** sqlite3_errmsg() or sqlite3_errmsg16()  routines can be used to obtain
\ ** an English language description of the error.
\ **
\ ** If the database file does not exist, then a new database is created.
\ ** The encoding for the database is UTF-8 if sqlite3_open() is called and
\ ** UTF-16 if sqlite3_open16 is used.
\ **
\ ** Whether or not an error occurs when it is opened, resources associated
\ ** with the sqlite3* handle should be released by passing it to
\ ** sqlite3_close() when it is no longer required.
\ int sqlite3_open(
\   const char *filename,   /* Database filename (UTF-8) */
\   sqlite3 **ppDb          /* OUT: SQLite db handle */ );
WINAPI: sqlite3_open sqlite3.dll 

\ int sqlite3_open16(
\   const void *filename,   /* Database filename (UTF-16) */
\   sqlite3 **ppDb          /* OUT: SQLite db handle */ );
WINAPI: sqlite3_open16 sqlite3.dll 

\ ** A function to close the database.
\ **
\ ** Call this function with a pointer to a structure that was previously
\ ** returned from sqlite3_open() and the corresponding database will by closed.
\ **
\ ** All SQL statements prepared using sqlite3_prepare() or
\ ** sqlite3_prepare16() must be deallocated using sqlite3_finalize() before
\ ** this routine is called. Otherwise, SQLITE_BUSY is returned and the
\ ** database connection remains open.
\ int sqlite3_close(sqlite3 *);
WINAPI: sqlite3_close sqlite3.dll 

\ ** Return the error code for the most recent sqlite3_* API call associated
\ ** with sqlite3 handle 'db'. SQLITE_OK is returned if the most recent 
\ ** API call was successful.
\ **
\ ** Calls to many sqlite3_* functions set the error code and string returned
\ ** by sqlite3_errcode(), sqlite3_errmsg() and sqlite3_errmsg16()
\ ** (overwriting the previous values). Note that calls to sqlite3_errcode(),
\ ** sqlite3_errmsg() and sqlite3_errmsg16() themselves do not affect the
\ ** results of future invocations.
\ **
\ ** Assuming no other intervening sqlite3_* API calls are made, the error
\ ** code returned by this function is associated with the same error as
\ ** the strings  returned by sqlite3_errmsg() and sqlite3_errmsg16().
\ int sqlite3_errcode(sqlite3 *db);
WINAPI: sqlite3_errcode sqlite3.dll

\ char *sqlite3_mprintf(const char*,...);
WINAPI: sqlite3_mprintf sqlite3.dll
\ void sqlite3_free(char *z);
WINAPI: sqlite3_free sqlite3.dll


\ ** This function returns the number of database rows that were changed
\ ** (or inserted or deleted) by the most recent called sqlite3_exec().
\ **
\ ** All changes are counted, even if they were later undone by a
\ ** ROLLBACK or ABORT.  Except, changes associated with creating and
\ ** dropping tables are not counted.
\ **
\ ** If a callback invokes sqlite3_exec() recursively, then the changes
\ ** in the inner, recursive call are counted together with the changes
\ ** in the outer call.
\ **
\ ** SQLite implements the command "DELETE FROM table" without a WHERE clause
\ ** by dropping and recreating the table.  (This is much faster than going
\ ** through and deleting individual elements form the table.)  Because of
\ ** this optimization, the change count for "DELETE FROM table" will be
\ ** zero regardless of the number of elements that were originally in the
\ ** table. To get an accurate count of the number of rows deleted, use
\ ** "DELETE FROM table WHERE 1" instead.
\ */
\ int sqlite3_changes(sqlite3*);
WINAPI: sqlite3_changes sqlite3.dll

\ ** This function returns the number of database rows that have been
\ ** modified by INSERT, UPDATE or DELETE statements since the database handle
\ ** was opened. This includes UPDATE, INSERT and DELETE statements executed
\ ** as part of trigger programs. All changes are counted as soon as the
\ ** statement that makes them is completed (when the statement handle is
\ ** passed to sqlite3_reset() or sqlite_finalise()).
\ **
\ ** SQLite implements the command "DELETE FROM table" without a WHERE clause
\ ** by dropping and recreating the table.  (This is much faster than going
\ ** through and deleting individual elements form the table.)  Because of
\ ** this optimization, the change count for "DELETE FROM table" will be
\ ** zero regardless of the number of elements that were originally in the
\ ** table. To get an accurate count of the number of rows deleted, use
\ ** "DELETE FROM table WHERE 1" instead.
\ */
\ int sqlite3_total_changes(sqlite3*);
WINAPI: sqlite3_total_changes sqlite3.dll

\ /* This function causes any pending database operation to abort and
\ ** return at its earliest opportunity.  This routine is typically
\ ** called in response to a user action such as pressing "Cancel"
\ ** or Ctrl-C where the user wants a long query operation to halt
\ ** immediately.
\ */
\ void sqlite3_interrupt(sqlite3*);
WINAPI: sqlite3_interrupt sqlite3.dll

\ /* These functions return true if the given input string comprises
\ ** one or more complete SQL statements. For the sqlite3_complete() call,
\ ** the parameter must be a nul-terminated UTF-8 string. For
\ ** sqlite3_complete16(), a nul-terminated machine byte order UTF-16 string
\ ** is required.
\ **
\ ** The algorithm is simple.  If the last token other than spaces
\ ** and comments is a semicolon, then return true.  otherwise return
\ ** false.
\ */
\ int sqlite3_complete(const char *sql);
\ int sqlite3_complete16(const void *sql);
WINAPI: sqlite3_complete sqlite3.dll
WINAPI: sqlite3_complete16 sqlite3.dll


\ ** This routine identifies a callback function that is invoked
\ ** whenever an attempt is made to open a database table that is
\ ** currently locked by another process or thread.  If the busy callback
\ ** is NULL, then sqlite3_exec() returns SQLITE_BUSY immediately if
\ ** it finds a locked table.  If the busy callback is not NULL, then
\ ** sqlite3_exec() invokes the callback with three arguments.  The
\ ** second argument is the name of the locked table and the third
\ ** argument is the number of times the table has been busy.  If the
\ ** busy callback returns 0, then sqlite3_exec() immediately returns
\ ** SQLITE_BUSY.  If the callback returns non-zero, then sqlite3_exec()
\ ** tries to open the table again and the cycle repeats.
\ **
\ ** The default busy callback is NULL.
\ **
\ ** Sqlite is re-entrant, so the busy handler may start a new query. 
\ ** (It is not clear why anyone would every want to do this, but it
\ ** is allowed, in theory.)  But the busy handler may not close the
\ ** database.  Closing the database from a busy handler will delete 
\ ** data structures out from under the executing query and will 
\ ** probably result in a coredump.
\ int sqlite3_busy_handler(sqlite3*, int(*)(void*,int), void*);
WINAPI: sqlite3_busy_handler sqlite3.dll

\ ** This routine sets a busy handler that sleeps for a while when a
\ ** table is locked.  The handler will sleep multiple times until 
\ ** at least "ms" milleseconds of sleeping have been done.  After
\ ** "ms" milleseconds of sleeping, the handler returns 0 which
\ ** causes sqlite3_exec() to return SQLITE_BUSY.
\ **
\ ** Calling this routine with an argument less than or equal to zero
\ ** turns off all busy handlers.
\ int sqlite3_busy_timeout(sqlite3*, int ms);
WINAPI: sqlite3_busy_timeout sqlite3.dll

\ ** This next routine is really just a wrapper around sqlite3_exec().
\ ** Instead of invoking a user-supplied callback for each row of the
\ ** result, this routine remembers each row of the result in memory
\ ** obtained from malloc(), then returns all of the result after the
\ ** query has finished. 
\ **
\ ** As an example, suppose the query result where this table:
\ **
\ **        Name        | Age
\ **        -----------------------
\ **        Alice       | 43
\ **        Bob         | 28
\ **        Cindy       | 21
\ **
\ ** If the 3rd argument were &azResult then after the function returns
\ ** azResult will contain the following data:
\ **
\ **        azResult[0] = "Name";
\ **        azResult[1] = "Age";
\ **        azResult[2] = "Alice";
\ **        azResult[3] = "43";
\ **        azResult[4] = "Bob";
\ **        azResult[5] = "28";
\ **        azResult[6] = "Cindy";
\ **        azResult[7] = "21";
\ **
\ ** Notice that there is an extra row of data containing the column
\ ** headers.  But the *nrow return value is still 3.  *ncolumn is
\ ** set to 2.  In general, the number of values inserted into azResult
\ ** will be ((*nrow) + 1)*(*ncolumn).
\ **
\ ** After the calling function has finished using the result, it should 
\ ** pass the result data pointer to sqlite3_free_table() in order to 
\ ** release the memory that was malloc-ed.  Because of the way the 
\ ** malloc() happens, the calling function must not try to call 
\ ** malloc() directly.  Only sqlite3_free_table() is able to release 
\ ** the memory properly and safely.
\ **
\ ** The return value of this routine is the same as from sqlite3_exec().
\ int sqlite3_get_table(
\   sqlite3*,               /* An open database */
\   const char *sql,       /* SQL to be executed */
\   char ***resultp,       /* Result written to a char *[]  that this points to */
\   int *nrow,             /* Number of result rows written here */
\   int *ncolumn,          /* Number of result columns written here */
\   char **errmsg          /* Error msg written here */ );
WINAPI: sqlite3_get_table sqlite3.dll

\ ** Call this routine to free the memory that sqlite3_get_table() allocated.
\ void sqlite3_free_table(char **result);
WINAPI: sqlite3_free_table sqlite3.dll

\ The sqlite3_prepare interface compiles a single SQL statement into byte code for later execution.
\ This interface is now the preferred way of accessing the database.
\ 
\ The SQL statement is a UTF-8 string for sqlite3_prepare(). The sqlite3_prepare16() works the same
\ way except that it expects a UTF-16 string as SQL input. Only the first SQL statement in the input
\ string is compiled. The fourth parameter is filled in with a pointer to the next (uncompiled)
\ SQLite statement in the input string, if any. The sqlite3_finalize() routine deallocates a prepared
\ SQL statement. All prepared statements must be finalized before the database can be closed.
\ The sqlite3_reset() routine resets a prepared SQL statement so that it can be executed again.
\ 
\ The SQL statement may contain tokens of the form "?" or "?nnn" or ":aaa" where "nnn" is an integer
\ and "aaa" is an identifier. Such tokens represent unspecified literal values (or "wildcards") to be
\ filled in later by the sqlite3_bind interface. Each wildcard has an associated number which is its
\ sequence in the statement or the "nnn" in the case of a "?nnn" form. It is allowed for the same
\ wildcard to occur more than once in the same SQL statement, in which case all instance of that
\ wildcard will be filled in with the same value. Unbound wildcards have a value of NULL. 

\ int sqlite3_prepare16(sqlite3*, const void*, int, sqlite3_stmt**, const void**);
WINAPI: sqlite3_prepare16_v2 sqlite3.dll

\ int sqlite3_bind_blob(sqlite3_stmt*, int, const void*, int n, void(*)(void*));
WINAPI: sqlite3_bind_blob sqlite3.dll

\ int sqlite3_bind_double(sqlite3_stmt*, int, double);
WINAPI: sqlite3_bind_double sqlite3.dll

\ int sqlite3_bind_int(sqlite3_stmt*, int, int);
WINAPI: sqlite3_bind_int sqlite3.dll

\ int sqlite3_bind_int64(sqlite3_stmt*, int, long long int);
WINAPI: sqlite3_bind_int64 sqlite3.dll

\ int sqlite3_bind_null(sqlite3_stmt*, int);
WINAPI: sqlite3_bind_null sqlite3.dll

\ int sqlite3_bind_text16(sqlite3_stmt*, int, const void*, int n, void(*)(void*));
WINAPI: sqlite3_bind_text16 sqlite3.dll

#define SQLITE_STATIC      0
#define SQLITE_TRANSIENT   -1

\ const void *sqlite3_column_blob(sqlite3_stmt*, int iCol);
WINAPI: sqlite3_column_blob sqlite3.dll

\ int sqlite3_column_bytes(sqlite3_stmt*, int iCol);
WINAPI: sqlite3_column_bytes sqlite3.dll

\ int sqlite3_column_bytes16(sqlite3_stmt*, int iCol);
WINAPI: sqlite3_column_bytes16 sqlite3.dll

\ double sqlite3_column_double(sqlite3_stmt*, int iCol);
WINAPI: sqlite3_column_double sqlite3.dll

\ int sqlite3_column_int(sqlite3_stmt*, int iCol);
WINAPI: sqlite3_column_int sqlite3.dll

\ long long int sqlite3_column_int64(sqlite3_stmt*, int iCol);
WINAPI: sqlite3_column_int64 sqlite3.dll

\ const unsigned char *sqlite3_column_text(sqlite3_stmt*, int iCol);
WINAPI: sqlite3_column_text sqlite3.dll

\ const void *sqlite3_column_text16(sqlite3_stmt*, int iCol);
WINAPI: sqlite3_column_text16 sqlite3.dll

\ int sqlite3_column_type(sqlite3_stmt*, int iCol);
WINAPI: sqlite3_column_type sqlite3.dll

#define SQLITE_INTEGER  1
#define SQLITE_FLOAT    2
#define SQLITE_TEXT     3
#define SQLITE_BLOB     4
#define SQLITE_NULL     5

\ int sqlite3_column_count(sqlite3_stmt *pStmt);
WINAPI: sqlite3_column_count sqlite3.dll

\ const void *sqlite3_column_name16(sqlite3_stmt*,int);
WINAPI: sqlite3_column_name16 sqlite3.dll

\ int sqlite3_data_count(sqlite3_stmt *pStmt)
WINAPI: sqlite3_data_count sqlite3.dll

\ const void *sqlite3_errmsg16(sqlite3*);
WINAPI: sqlite3_errmsg16 sqlite3.dll

\ int sqlite3_finalize(sqlite3_stmt *pStmt);
WINAPI: sqlite3_finalize sqlite3.dll

\ int sqlite3_step(sqlite3_stmt*);
WINAPI: sqlite3_step sqlite3.dll

\ int sqlite3_reset(sqlite3_stmt *pStmt);
WINAPI: sqlite3_reset sqlite3.dll

\ int sqlite3_clear_bindings(sqlite3_stmt*);
WINAPI: sqlite3_clear_bindings sqlite3.dll

\ int sqlite3_extended_result_codes(sqlite3*, int onoff);
WINAPI: sqlite3_extended_result_codes sqlite3.dll

EXPORT
: DB-OPEN { a u \ db -- h ior }
    0 TO db
    AT db a sqlite3_open16 NIP NIP db SWAP ;

: DB-ERRMSG ( h -- a u ) sqlite3_errmsg16 NIP ASCIIZ> ;

: DB-PREPARE { a u h \ stmt tail ior -- a1 u1 stmt ior }
    AT tail AT stmt u CHARS a h sqlite3_prepare16_v2 TO ior
    2DROP 2DROP DROP tail ?DUP IF ASCIIZ> ELSE S"" ( ") THEN stmt ior
;
: DB-PREPARE1 ( a u h -- stmt ior) \ для одного SQL предложения
    DB-PREPARE 2SWAP 2DROP
;
: DB-STEP ( stmt -- ior) sqlite3_step NIP ;
: DB-FINALIZE ( stmt -- ior ) sqlite3_finalize NIP ;
: DB-CLOSE ( h -- ior ) sqlite3_close NIP ;
: DB-RESET ( stmt -- ior) sqlite3_reset NIP ;
: DB-CLEAR-BIND ( stmt -- ior) sqlite3_clear_bindings NIP ; 
: DB-EXEC { a u xt h \ stmt -- ior }
   a u CRLF S"" ( ") STR-SUBST ( 2DUP TYPE)  TO u TO a 
   0
   BEGIN 
    DROP
    \    ." ->" 2DUP TYPE CR 
       a u h DB-PREPARE ( ." DB-PREPARE=" DUP . CR) 2SWAP TO u TO a ?DUP IF NIP EXIT THEN TO stmt
       [NONAME
           BEGIN
             stmt DB-STEP 
             DUP SQLITE_ROW = OVER SQLITE_DONE = OR 0= IF THROW THEN
             SQLITE_ROW =
           WHILE
              xt 
              IF
                stmt xt CATCH THROW
                IF EXIT THEN
              THEN
           REPEAT
       NONAME] CATCH 
    \   rest-a rest-u ." <-" TYPE CR
       stmt DB-FINALIZE DROP
       a u -TRAILING NIP 0=
   UNTIL
\   ?DUP IF EXIT THEN
   DUP SQLITE_DONE = IF DROP 0 THEN
;
: DB-LAST-ROWID ( db -- d ) sqlite3_last_insert_rowid WINAPI>D ROT DROP ;
: COL-BLOB ( iCol stmt -- a ) sqlite3_column_blob NIP NIP ;
: COL-BYTES ( iCol stmt -- a ) sqlite3_column_bytes NIP NIP ;
: COL-BYTES16 ( iCol stmt -- a ) sqlite3_column_bytes16 NIP NIP ;
: COL-DOUBLE ( iCol stmt -- d ) sqlite3_column_double WINAPI>D 2SWAP 2DROP ;
: COL-INT ( iCol stmt -- n ) sqlite3_column_int NIP NIP ;
: COL-INT64 ( iCol stmt -- d ) sqlite3_column_int64 WINAPI>D 2SWAP 2DROP ;
: COL-TEXT ( iCol stmt -- a ) sqlite3_column_text NIP NIP ;
: COL-TEXT16 ( iCol stmt -- a ) sqlite3_column_text16 NIP NIP ;
: COL-TYPE ( iCol stmt -- n ) sqlite3_column_type NIP NIP ;

: BIND-INT ( n npar stmt -- ior ) sqlite3_bind_int NIP NIP NIP ;
: BIND-INT64 ( d npar stmt -- ior ) 2SWAP SWAP 2SWAP sqlite3_bind_int64 >R 2DROP 2DROP R> ;
: BIND-TEXT ( a u npar stmt -- ior ) 
    2>R SQLITE_TRANSIENT ROT ROT CHARS SWAP 2R> sqlite3_bind_text16 >R 2DROP 2DROP DROP R> ;
: BIND-NULL ( npar stmt -- ior ) sqlite3_bind_null NIP NIP ;
: ?DB-THROW ( n db -- )
    OVER
    IF
        DB-ERRMSG TYPE CR
        THROW
    ELSE
        2DROP
    THEN
;
: DB-EXTENDED-RC ( onoff db -- ior ) sqlite3_extended_result_codes NIP NIP ;
;MODULE

\EOF
REQUIRE EVAL-SUBST ~nn/lib/subst.f
REQUIRE RANDOM ~nn/lib/ran4.f

VARIABLE db
VARIABLE err_msg
VARIABLE stmt
VARIABLE zTail

: file.db S" %TMP%\test.db" EVAL-SUBST ;
: test
    file.db DELETE-FILE DROP
    file.db DB-OPEN OVER ?DB-THROW db !
    S" CREATE TABLE table1 (table1_id INTEGER PRIMARY KEY AUTOINCREMENT, col1 INTEGER8, col2 TEXT, col3 TEXT, table2_id INTEGER);" 0 db @ DB-EXEC db @ ?DB-THROW
    S" CREATE TABLE table2 (table2_id INTEGER PRIMARY KEY AUTOINCREMENT, col1 TEXT, col2 TEXT, col3 TEXT);" 0 db @ DB-EXEC db @ ?DB-THROW
    S" INSERT INTO table1 (col1,col2,col3) VALUES(16,'16','');" 0 db @ DB-EXEC db @ ?DB-THROW
    S" INSERT INTO table1 (col1,col2,col3) VALUES(20,'20','');" 0 db @ DB-EXEC db @ ?DB-THROW
    S" INSERT INTO table1 (col1,col2,col3) VALUES(32,'32','');" 0 db @ DB-EXEC db @ ?DB-THROW
    db @ DB-CLOSE DROP
;
test

\EOF

: test
    S" e:\tmp\test.db" DB-OPEN . db !
    db @ DB-ERRMSG TYPE CR
    S" test.sql" FILE db @ DB-PREPARE . stmt !
    db @ DB-ERRMSG TYPE CR
    stmt @ DB-STEP . CR
    stmt @ DB-FINALIZE . CR
    db @ DB-CLOSE . CR
;

test
\EOF

: test
    db S" e:\tmp\test.db" DROP sqlite3_open . CR
    db @ . CR
    err_msg 0 0 S" test.sql" FILE DROP db @ sqlite3_exec . CR
    err_msg @ . CR
;
test
