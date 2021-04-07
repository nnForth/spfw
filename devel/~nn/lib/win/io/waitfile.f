\ $Id: waitfile.f,v 1.8 2013/03/01 03:15:53 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-02-12 16:28

REQUIRE EVENT-SERVICE ~nn/lib/service.f
REQUIRE /WIN32_FILE_ATTRIBUTE_DATA ~nn/lib/win/io/find.f
REQUIRE WAIT ~nn/lib/win/sync/mutex.f

MODULE: WAIT-FILE-MODULE

EXPORT

0x001 CONSTANT FILE_NOTIFY_CHANGE_FILE_NAME \ Any file name change in the watched directory or subtree causes a change notification wait operation to return. Changes include renaming, creating, or deleting a file.
0x002 CONSTANT FILE_NOTIFY_CHANGE_DIR_NAME \ Any directory-name change in the watched directory or subtree causes a change notification wait operation to return. Changes include creating or deleting a directory.
0x004 CONSTANT FILE_NOTIFY_CHANGE_ATTRIBUTES \ Any attribute change in the watched directory or subtree causes a change notification wait operation to return.
0x008 CONSTANT FILE_NOTIFY_CHANGE_SIZE \ Any file-size change in the watched directory or subtree causes a change notification wait operation to return. The operating system detects a change in file size only when the file is written to the disk. For operating systems that use extensive caching, detection occurs only when the cache is sufficiently flushed.
0x010 CONSTANT FILE_NOTIFY_CHANGE_LAST_WRITE \ Any change to the last write-time of files in the watched directory or subtree causes a change notification wait operation to return. The operating system detects a change to the last write-time only when the file is written to the disk. For operating systems that use extensive caching, detection occurs only when the cache is sufficiently flushed.
0x020 CONSTANT FILE_NOTIFY_CHANGE_LAST_ACCESS \ Any change to the last access time of files in the watched directory or subtree causes a change notification wait operation to return.
0x040 CONSTANT FILE_NOTIFY_CHANGE_CREATION \ Any change to the creation time of files in the watched directory or subtree causes a change notification wait operation to return.
0x100 CONSTANT FILE_NOTIFY_CHANGE_SECURITY \ Any security-descriptor change in the watched directory or subtree causes a change notification wait operation to return.    

PRIVATE

0x200 CONSTANT FILE_NOTIFY_DIRECTORY
0x400 CONSTANT FILE_NOTIFY_SUBTREE

0x1FF CONSTANT FILE_NOTIFY_MASK

?WINAPI: FindFirstChangeNotificationW kernel32.dll
\ HANDLE WINAPI FindFirstChangeNotification(__in  LPCTSTR lpPathName,__in  BOOL bWatchSubtree, 
\   __in  DWORD dwNotifyFilter );
?WINAPI: FindNextChangeNotification kernel32.dll
\ BOOL WINAPI FindNextChangeNotification( __in  HANDLE hChangeHandle );
?WINAPI: FindCloseChangeNotification kernel32.dll
\ BOOL WINAPI FindCloseChangeNotification( __in  HANDLE hChangeHandle );


CLASS: WAIT-FILE-PAR
    var vFlags  \ флаги слежения
    var vPath   \ имя файла или каталога
    CONSTR: init ( a u flags -- ) vFlags !  S>ZALLOC vPath ! ;
    DESTR: free vPath @ GLOBAL-FREE DROP ;
;CLASS

CLASS: WAIT-FILE-EVENT-PAR
    /WIN32_FILE_ATTRIBUTE_DATA FIELD vFileData
    var vDirPath
    DESTR: free vDirPath @ ?FREE ;
;CLASS

EXPORT

CLASS: WAIT-FILE-SERVICE <SUPER EVENT-SERVICE
    /WIN32_FILE_ATTRIBUTE_DATA FIELD vFileData  \ для TestEvent

    WAIT-FILE-EVENT-PAR PTR pEventPar
    M: msgFlags ( -- f )  pMsg vParameter @ ->CLASS WAIT-FILE-PAR vFlags @ ;
    M: msgPath ( -- a u ) pMsg vParameter @ ->CLASS WAIT-FILE-PAR vPath @AZ ;
    VM: InitEvent ( -- ? )
        EVENT-CLASS NEW this -> pEvent !
        WAIT-FILE-EVENT-PAR NEW DUP this -> pEventPar ! pEvent vParam !
        pEventPar vFileData /WIN32_FILE_ATTRIBUTE_DATA ERASE

        msgFlags FILE_NOTIFY_DIRECTORY AND
        IF
            msgPath
        ELSE
            pEventPar vFileData msgPath GET-FILE-ATTRIBUTES-EX DROP \ ошибку игнорируем, если файла нет, значит, ждём создания
            msgPath ONLYDIR
        THEN
        ?\\?\ S>ZALLOC pEventPar vDirPath !
        
        msgFlags DUP FILE_NOTIFY_MASK AND SWAP FILE_NOTIFY_DIRECTORY AND 0<> pEventPar vDirPath @
        FindFirstChangeNotificationW DUP ERR 
            ?DUP IF msgPath ROT F" FindFirstChangeNotificationW ERROR # {d} '{s}'" LL-ERROR svcLOG DROP FALSE EXIT THEN
        pEvent vEvent !
        pMsg SELF pEvent vMsg !
        TRUE
    ;

    VM: ContinueEvent ( -- ?)
        pEvent vEvent @ FindNextChangeNotification ERR DUP
        ?DUP 
        IF msgPath ROT F" FindNextChangeNotificationW ERROR # {d} '{s}'" LL-ERROR svcLOG
        THEN
        0=
    ;

    VM: TestEvent ( -- ? )
\        ." TestEvent" .S
        msgFlags FILE_NOTIFY_DIRECTORY AND
        IF TRUE
        ELSE
            pEvent vParam @ this -> pEventPar !
            vFileData msgPath GET-FILE-ATTRIBUTES-EX DROP
            FALSE
            msgFlags FILE_NOTIFY_CHANGE_ATTRIBUTES  AND IF vFileData dwFileAttributes @  pEventPar vFileData dwFileAttributes @ <> OR THEN
            msgFlags FILE_NOTIFY_CHANGE_SIZE        AND IF vFileData nFileSizeHigh 2@    pEventPar vFileData nFileSizeHigh 2@ D<> OR THEN
            msgFlags FILE_NOTIFY_CHANGE_LAST_WRITE  AND IF vFileData ftLastWriteTime 2@  pEventPar vFileData ftLastWriteTime 2@ D<> OR THEN
            msgFlags FILE_NOTIFY_CHANGE_LAST_ACCESS AND IF vFileData ftLastAccessTime 2@ pEventPar vFileData ftLastAccessTime 2@ D<> OR THEN
            msgFlags FILE_NOTIFY_CHANGE_CREATION    AND IF vFileData ftCreationTime 2@   pEventPar vFileData ftCreationTime 2@ D<> OR THEN
            vFileData pEventPar vFileData /WIN32_FILE_ATTRIBUTE_DATA BMOVE \ на случай "повторных" событий
        THEN
    ;
    
    VM: DeleteCurrentEvent ( -- )
    \ удалить текущий сработавший евент
        pEvent vEvent @ FindCloseChangeNotification DROP
        pEvent SELF vEventList DelNode
        pEvent vParam @ DELETE
        pEvent Delete
    ;

    VM: DeleteMessage 
        pMsg vParameter @ ?DUP IF GLOBAL-DELETE THEN
        pMsg SELF ?DUP IF GLOBAL-DELETE THEN ;
    
;CLASS
    
WAIT-FILE-SERVICE POINTER WaitFileService

: ?WAIT-FILE-SERVICE
    WaitFileService NULL? 
        IF WAIT-FILE-SERVICE GLOBAL-NEW TO WaitFileService 
            WaitFileService Start
        THEN
;

: (GET-WAIT-FILE-EVENT)  { a u flags repeat \ heap event par msg -- event }
    ?WAIT-FILE-SERVICE
    S" " EVENT ?DUP IF NIP FALSE SWAP EXIT THEN TO event
    CUR-HEAP @ TO heap GLOBAL
    a u flags WAIT-FILE-PAR NEW TO par
    0 event par Z" AddEvent" MSG-CLASS NEW TO msg
    repeat msg ->CLASS MSG-CLASS vRepeat !
    heap CUR-HEAP !
    msg WaitFileService QPut
    event
;
: GET-WAIT-FILE-EVENT  ( a u flags \ heap event par msg -- event )
    FALSE (GET-WAIT-FILE-EVENT) ;

: GET-REPEATABLE-WAIT-FILE-EVENT  TRUE (GET-WAIT-FILE-EVENT) ;

: DEL-WAIT-FILE-EVENT { event -- }
    ?WAIT-FILE-SERVICE
    0 event 0 Z" DelEvent" MSG-CLASS GLOBAL-NEW 
    WaitFileService QPut
;

: WAIT-FILE ( timeout a u flags \ heap event par msg -- flag ior )
\ flag - если файл изменился, то истина, иначе истёк таймаут или ошибка
    GET-WAIT-FILE-EVENT DUP >R WAIT R> CLOSE-FILE DROP
;

: WAIT-DIR ( timeout a u flags -- flag ior )
    FILE_NOTIFY_DIRECTORY OR WAIT-FILE
;

: WAIT-SUBTREE ( timeout a u flags -- flag ior)
    FILE_NOTIFY_SUBTREE OR WAIT-DIR
;

;MODULE

WARNING @ WARNING 0!
: SAVE
    0 TO WaitFileService
    SAVE
;
WARNING !
\EOF

LL-DEBUG TO LogLevel

:NONAME
    BEGIN -1 S" C:\tmp\tmp" 1 WAIT-SUBTREE THROW WHILE
        .TIME ." TMP changed" CR
    REPEAT
; TASK: WAIT-TEST

: test 0 WAIT-TEST START CLOSE-FILE DROP ;

test

