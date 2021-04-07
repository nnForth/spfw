\ $Id: file.f,v 1.34 2013/10/07 16:53:29 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2005-03-17 10:28
REQUIRE S>ZALLOC ~nn/lib/string.f
REQUIRE { lib/ext/locals.f
REQUIRE SetFileSA ~nn/lib/win/sec/file.f
REQUIRE FOR-FILES ~nn/lib/win/io/find.f
REQUIRE EVENT ~nn/lib/win/sync/event.f

MODULE: FILE-MODULE

WINAPI: SetCurrentDirectoryW KERNEL32.DLL
WINAPI: CreateDirectoryW KERNEL32.DLL
WINAPI: RemoveDirectoryW KERNEL32.DLL
WINAPI: SetFileAttributesW KERNEL32.DLL
WINAPI: GetFileAttributesW KERNEL32.DLL
WINAPI: SetLastError KERNEL32.DLL
WINAPI: GetFileTime KERNEL32.DLL
WINAPI: SetFileTime KERNEL32.DLL
WINAPI: MoveFileW KERNEL32.DLL
WINAPI: LockFileEx KERNEL32.DLL
WINAPI: AssocQueryStringW shlwapi.dll
\ AssocQueryString(ASSOCF_OPEN_BYEXENAME,
\                  ASSOCSTR_EXECUTABLE,
\                  pszExecutableName,
\                  NULL,
\                  pszPath,
\                  pcchOut);


USER MAKE-DIR-SA

: ERROR_PATH_NOT_FOUND? ( ior -- ?)  ERROR_PATH_NOT_FOUND = ;

EXPORT 
: CREATE-DIR ( a u -- ior)
    ?\\?\ DROP >R
    0
    R@  ( ." CREATE-DIR:" DUP ASCIIZ> TYPE CR) CreateDirectoryW ERR \ DUP .
    DUP IF DUP ERROR_ALREADY_EXISTS = IF DROP 0 THEN THEN
    DUP 0= MAKE-DIR-SA @ 0<> AND IF R@ ASCIIZ> MAKE-DIR-SA @ SetFileSA DROP THEN
    RDROP
;

: CREATE-DIR-SA ( sa a u -- ior) ROT MAKE-DIR-SA ! CREATE-DIR ;

: DROP-RIGHT-DIR ( a u -- a u1 true | -- false)
    OVER SWAP EOS 
    BEGIN  CHAR- 2DUP <   WHILE
      DUP C@  PATH-SEPARATOR?
      IF
        OVER - CHAR/
\        ." -->" 2DUP TYPE CR
        TRUE EXIT
      THEN
    REPEAT
    2DROP FALSE
;

: CREATE-DIRS { a u -- ior }
    u 2 = IF a CHAR+ C@ [CHAR] : = IF 0 EXIT THEN THEN
    u 3 = IF a CHAR+ DUP C@ [CHAR] : =
             SWAP CHAR+ C@ PATH-SEPARATOR? AND IF 0 EXIT THEN THEN  
    a u CREATE-DIR ?DUP 0= IF 0 EXIT THEN
    DUP ERROR_PATH_NOT_FOUND? 
    IF DROP
       a u DROP-RIGHT-DIR
       IF
          RECURSE DUP 0=
          IF DROP  a u CREATE-DIR THEN
       ELSE
         ERROR_BAD_PATHNAME
       THEN
    THEN
;

: DELETE-DIR ( a u -- ior )  ?\\?\  DROP RemoveDirectoryW ERR ;
: SET-FILE-ATTRIBUTES ( n a u -- ior )  ?\\?\ DROP SetFileAttributesW ERR ;
: GET-FILE-ATTRIBUTES ( a u -- n ior )  ?\\?\ DROP GetFileAttributesW DUP INVALID_FILE_ATTRIBUTES - ERR ; 

DEFINITIONS

USER DEL-LEVEL
USER DEL-ROOT
USER DEL-IOR

: (DELETE-TREE) ( a u -- ior )
\      ." DEL TREE : " 2DUP TYPE CR
    DEL-LEVEL 1+!
     2DUP S" \*.*" S+ OVER >R
\    2DUP TYPE CR
    ~RECURSIVE
    FOR-FILES
\        ." found: " FOUND-FULLPATH TYPE CR
        IS-DIR?
        IF
            FOUND-FULLPATH RECURSE ?DUP IF DEL-IOR ! THEN
        ELSE
\            ." Delete file: " FOUND-FULLPATH TYPE SPACE
            FOUND-FULLPATH DELETE-FILE ( DUP . CR) ERROR_ACCESS_DENIED =
            IF
                0 FOUND-FULLPATH SET-FILE-ATTRIBUTES DROP
                FOUND-FULLPATH DELETE-FILE DROP
            THEN
        THEN
    ;FOR-FILES
    R> FREE DROP
    ( a u -- )
    DEL-LEVEL @ 1 = DEL-ROOT @ 0= AND 0=
    IF  DEL-IOR @ MAX
\        ." Remove DIR: " 2DUP TYPE CR    
        2DUP DELETE-DIR DUP  ERROR_ACCESS_DENIED = 
        IF \ ." error # " DUP . 
           DROP 2DUP 0 -ROT SET-FILE-ATTRIBUTES DROP
           DELETE-DIR \ DUP . CR
        ELSE -ROT 2DROP THEN
    ELSE 
        2DROP GetLastError DUP ERROR_NO_MORE_FILES = IF DROP 0 THEN
    THEN
    -1 DEL-LEVEL +!
;

EXPORT

: DELETE-TREE ( a u -- ior )
    {{ FIND-FILE-MODULE
    FF-FLAGS @ >R
    0 SetLastError DROP
    DEL-IOR OFF
    DEL-ROOT ON DEL-LEVEL OFF   (DELETE-TREE) DEL-IOR @ MAX
    R> FF-FLAGS !
    }}
; 

: EMPTY-TREE ( a u -- ior )
    {{ FIND-FILE-MODULE
    FF-FLAGS @ >R
    0 SetLastError DROP
    DEL-IOR OFF
    DEL-ROOT OFF DEL-LEVEL OFF  (DELETE-TREE) DEL-IOR @ MAX
    R> FF-FLAGS !
    }}
;

: CREATE-FILE-WITH-DIRS ( a u mode -- handle ior)
    >R
    2DUP R@ CREATE-FILE-SHARED DUP
    ERROR_PATH_NOT_FOUND =
    IF 2DROP
       2DUP DROP-RIGHT-DIR
       IF
           MAKE-DIR-SA 0!  CREATE-DIRS ?DUP 0=
           IF R@ CREATE-FILE-SHARED
           ELSE ( a u ior -- ) NIP NIP 0 SWAP THEN
       ELSE 2DROP 0 ERROR_BAD_PATHNAME THEN
    ELSE
        2SWAP 2DROP
    THEN
    RDROP
;

: OPEN/CREATE-FILE ( a u mode -- handle ior)
    >R
    2DUP R@ OPEN-FILE-SHARED
    IF DROP
       R@ CREATE-FILE-WITH-DIRS
    ELSE
        >R 2DROP R> 0
    THEN
    RDROP
;

: DELETE-R/O-FILE ( a u -- ior )
    2DUP FILE_ATTRIBUTE_NORMAL -ROT SET-FILE-ATTRIBUTES DROP
    DELETE-FILE
;

WINAPI: GetDiskFreeSpaceExW KERNEL32.DLL

: DISK-FREE-SPACE { a u \ spc bps nfc tnc tnfb1 tnfb0 tnb1 tnb0 fba1 fba0  -- kb }
    AT tnfb0 AT tnb0 AT fba0
    a GetDiskFreeSpaceExW ERR THROW
    fba0 fba1
    1024 UM/MOD NIP
;

\ CREATE FRSP 0 C, CHAR : C, CHAR \ C, 0 C, 
: FREE-SPACE ( c  -- kb )
    SP@ 1 S" :/" STRING+ ROT DROP DISK-FREE-SPACE
;

\ FILE-ATTRIBUTES ( buf a u -- ior)
: (FILE-OP) ( a u xt -- ... )
    >R SP@ 48 - DUP 36 ERASE DUP >R -ROT GET-FILE-ATTRIBUTES-EX 0= R> SWAP R> EXECUTE
;

: ATTRIBUTES-OF-FILE    [NONAME IF @ ELSE DROP 0 THEN NONAME] (FILE-OP) ;
: CREATION-TIME-OF-FILE [NONAME IF 1 CELLS + 2@ SWAP UTC>LOCAL ELSE DROP 0. THEN NONAME] (FILE-OP) ;
: ACCESS-TIME-OF-FILE   [NONAME IF 3 CELLS + 2@ SWAP UTC>LOCAL ELSE DROP 0. THEN NONAME] (FILE-OP) ;
: WRITE-TIME-OF-FILE    [NONAME IF 5 CELLS + 2@ SWAP UTC>LOCAL ELSE DROP 0. THEN NONAME] (FILE-OP) ;
: SIZE-OF-FILE          [NONAME IF 7 CELLS + 2@ ELSE DROP 0. THEN NONAME] (FILE-OP) ;
: CDATE-OF-FILE CREATION-TIME-OF-FILE TIME>DATE ;
: ADATE-OF-FILE ACCESS-TIME-OF-FILE TIME>DATE ;
: WDATE-OF-FILE WRITE-TIME-OF-FILE TIME>DATE ;

: SET-CREATION-TIME ( d a u -- ior ) ;

: SET-WRITE-TIME ( d a u -- ior ) ;

WINAPI: SearchPathW KERNEL32.DLL

\ DWORD SearchPath(
\   LPCTSTR lpPath,      // search path
\   LPCTSTR lpFileName,  // file name
\   LPCTSTR lpExtension, // file extension
\   DWORD nBufferLength, // size of buffer
\   LPTSTR lpBuffer,     // found file name buffer
\   LPTSTR *lpFilePart   // file component
\ );

: SEARCH-PATH { a u a-path u-path \ buf lpFilePart -- a1 u1 ior }
    MAX_PATH 1+ CHARS TEMP-ALLOC TO buf 
    0 SetLastError DROP
    AT lpFilePart buf MAX_PATH 0 a  
    u-path 0= IF 0 ELSE a-path THEN SearchPathW
    buf SWAP DUP ERR
;

VARIABLE ZeroErrorSector	\ флаг не прерывания на ошибочном секторе, а обнулении его

PRIVATE

USER-VALUE BUF-SIZE
102400 CONSTANT DFLT-BUF-SIZE

VARIABLE COPY-DIR-ATTRIBUTES? TRUE COPY-DIR-ATTRIBUTES? !

USER FH1
USER FH2
USER BUF
USER SRC
USER DST

EXPORT 

USER SA?
USER PROPER-COPY

: CreateDst0 ( -- ior)
\    DST @ ASCIIZ> TYPE CR
    FILE_ATTRIBUTE_NORMAL DST @ SetFileAttributesW DROP
    0 0
    CREATE_ALWAYS
    SA? @ IF 
\        DST @ DeleteFileW DROP
\        DST @ ASCIIZ> TYPE SPACE . CR
        SRC @ ASCIIZ> GetFileSA 
    ELSE 0 THEN
    3 GENERIC_WRITE  DST @ CreateFileW
    DUP INVALID_HANDLE_VALUE <> ERR
    SWAP FH2 !
    SA? @ IF DST @ ASCIIZ> SRC @ ASCIIZ> GetFileSA SetFileSA DROP THEN
\  DUP . CR
;

: OpenSrc ( -- ior) SRC @ ASCIIZ> R/O OPEN-FILE-SHARED SWAP FH1 ! ;

EXPORT

: COPY-DIR { a1 u1 a2 u2 \ dir1 dir2 -- ior }
    a1 u1 ?\\?\ ( 2DUP TYPE CR) S>TEMP TO u1 TO dir1
    a2 u2 ?\\?\ ( 2DUP TYPE CR) S>TEMP TO u2 TO dir2
    SA? @ IF dir1 u1 GetFileSA ELSE 0 THEN
    dir2 u2 CREATE-DIR-SA
    ( ior)
\    ." --- " DUP . CR
    DUP 0= COPY-DIR-ATTRIBUTES? @ 0<> AND
    IF
\        ." Get dir attributes: " dir1 ASCIIZ> TYPE SPACE
        dir1 GetFileAttributesW  \ DUP .  GetLastError . CR    
\        ." Set dir attributes: " a2 u2 TYPE SPACE 
        DUP -1 ( INVALID_FILE_ATTRIBUTES) <>
        IF
            dir2 SetFileAttributesW \  DUP . GetLastError . 
            DROP
        ELSE DROP THEN
\         CR
    THEN
\    DUP . CR
;

: COPY-DIRS { a1 u1 a2 u2 -- ior }
\      a1 u1 TYPE CR
\      a2 u2 TYPE CR
    a1 u1 a2 u2 COPY-DIR ?DUP 0= IF 0 EXIT THEN
    DUP ERROR_PATH_NOT_FOUND?
    IF DROP
       a1 u1 DROP-RIGHT-DIR
       IF
          a2 u2 DROP-RIGHT-DIR
          IF
             RECURSE ?DUP 0=
             IF  
                 a1 u1 a2 u2 COPY-DIR
             THEN
          ELSE
\            ." ERROR_BAD_PATHNAME1" CR
            ERROR_BAD_PATHNAME
          THEN
       ELSE
\          ." ERROR_BAD_PATHNAME2" CR
          ERROR_BAD_PATHNAME
       THEN
    THEN
;

: COPY-DIRS-SA ( a1 u1 a2 u2 sa? -- ior ) SA? ! COPY-DIRS ;

PRIVATE 

\ : CopyDirs ( asrc usrc adst udst  -- ior ) COPY-DIRS ;

: FH2-CLOSE FH2 @ ?DUP IF CLOSE-FILE DROP FH2 0! THEN ;
: FH1-CLOSE FH1 @ ?DUP IF CLOSE-FILE DROP FH1 0! THEN ;

: CF-FREE
\    DST @ ?FREE
\    SRC @ ?FREE
\    BUF @ ?FREE
    FH1-CLOSE
    FH2-CLOSE
;


: SetDstTime&Attrib { \ tc ta tw -- }
    0 0 SP@ TO tc
    0 0 SP@ TO ta
    0 0 SP@ TO tw
    tw ta tc FH1 @ GetFileTime
    IF  tw ta tc FH2 @ SetFileTime DROP 
        tw ta tc FH1 @ SetFileTime DROP 
    THEN
    2DROP 2DROP 2DROP
    
    CF-FREE \ for 9x: archive attribute
    
    SRC @ GetFileAttributesW DUP -1 <>
        IF DST @ SetFileAttributesW THEN DROP
;

EXPORT

: COPY-OR-CREATE-DIRS { a1 u1 a2 u2 -- ior }
\      a1 u1 TYPE CR
\      a2 u2 TYPE CR
    a1 u1 ONLYNAME a2 u2 ONLYNAME COMPARE 0=
    IF  a1 u1 a2 u2 COPY-DIR ?DUP 0= IF 0 EXIT THEN
        DUP ERROR_PATH_NOT_FOUND?
        IF DROP
           a1 u1 DROP-RIGHT-DIR
           IF
              a2 u2 DROP-RIGHT-DIR
              IF
                 RECURSE ?DUP 0=
                 IF  
                     a1 u1 a2 u2 COPY-DIR
                 THEN
              ELSE
    \            ." ERROR_BAD_PATHNAME1" CR
                ERROR_BAD_PATHNAME
              THEN
           ELSE
    \          ." ERROR_BAD_PATHNAME2" CR
              ERROR_BAD_PATHNAME
           THEN
        THEN
    ELSE
        a2 u2 CREATE-DIRS
    THEN
;

: COPY-OR-CREATE-DIRS-SA ( a1 u1 a2 u2 sa? -- ior ) SA? ! COPY-OR-CREATE-DIRS ;

PRIVATE

: CreateDst ( -- ior)
    CreateDst0
    DUP ERROR_PATH_NOT_FOUND?
    IF DROP
       SRC @ ASCIIZ> DROP-RIGHT-DIR
       IF
         DST @ ASCIIZ> DROP-RIGHT-DIR
         IF COPY-OR-CREATE-DIRS ?DUP 0= IF CreateDst0 THEN
         ELSE ERROR_BAD_PATHNAME THEN
       ELSE ERROR_BAD_PATHNAME THEN
    THEN
\    DUP 0=  IF SetDstTime THEN
;

512 CONSTANT SECTOR-SIZE-ON-ERROR
: READ-BUFFER ( -- size ior )
    BUF @ BUF-SIZE FH1 @ READ-FILE
    DUP 0<> ZeroErrorSector @ 0<> AND
    IF
        2DROP
		BUF-SIZE SECTOR-SIZE-ON-ERROR = \ уже размер буфера уменьшен и дальше читаем только маленькими порциями
        IF
            FH1 @ FILE-POSITION THROW
                SECTOR-SIZE-ON-ERROR S>D D+ FH1 @ REPOSITION-FILE THROW
            BUF @ SECTOR-SIZE-ON-ERROR ERASE
            SECTOR-SIZE-ON-ERROR 0
            [ DEBUG? ] [IF] ." *" [THEN]
        ELSE
            SECTOR-SIZE-ON-ERROR TO BUF-SIZE
            RECURSE
        THEN
    ELSE
        [ DEBUG? ] 
        [IF]
		    BUF-SIZE SECTOR-SIZE-ON-ERROR =
            IF ." ." THEN
        [THEN]
    THEN
;

: (PROPER-COPY)
    BEGIN READ-BUFFER THROW ?DUP WHILE
        BUF @ SWAP FH2 @ WRITE-FILE THROW
    REPEAT
;

EXPORT 

VARIABLE ERROR_NETNAME_DELETED-MAX-NUMBER 1 ERROR_NETNAME_DELETED-MAX-NUMBER !
: (COPY-FILE) ( a1 u1 a2 u2 sa? xt -- )
    PROPER-COPY !
\    DST 0! SRC 0!
    FH1 0! FH2 0!
\    BUF 0!
    SA? !

\    DST @ 0= IF
\                MAX_PATH ALLOCATE THROW DST !
\                MAX_PATH ALLOCATE THROW SRC ! THEN
    ?\\?\ S>ZTEMP DST ! \ DST @ ZPLACE   
    ?\\?\ S>ZTEMP SRC ! \ SRC @ ZPLACE

    DFLT-BUF-SIZE TO BUF-SIZE
    BUF @ 0= IF BUF-SIZE ALLOCATE THROW BUF ! THEN

    OpenSrc THROW
    CreateDst THROW
    
\     ERROR_NETNAME_DELETED-MAX-NUMBER @ 0
\     DO
\         PROPER-COPY @ CATCH ?DUP
\         IF DUP ERROR_NETNAME_DELETED <> 
\             IF THROW ELSE 
\                 DBG( ." ERROR_NETNAME_DELETED" CR )
\                 DROP 
\             THEN
\         ELSE LEAVE THEN
\     LOOP
     PROPER-COPY @ EXECUTE
     SetDstTime&Attrib \ also perform CF-FREE

;


: COPY-FILE ( a1 u1 a2 u2 sa? -- ior )
    ['] (PROPER-COPY) ['] (COPY-FILE) CATCH DUP
    IF >R 2DROP 2DROP 2DROP R> CF-FREE THEN
;

: MOVE-FILE ( a1 u1 a2 u2 -- ior )
    ?\\?\ S>ZTEMP -ROT
    ?\\?\ S>ZTEMP MoveFileW ERR
;

: COPY-TREE ( a1 u1 a2 u2 -- ior)
    
;

: FWRITE ( a u a-filename u-filename -- )
    W/O OPEN/CREATE-FILE THROW >R
    R@ WRITE-FILE THROW
    R> CLOSE-FILE THROW
;

: FAPPEND ( a u a-filename u-filename -- )
    R/W OPEN/CREATE-FILE THROW >R
    R@ >EOF
    R@ WRITE-FILE THROW
    R> CLOSE-FILE THROW
;

: FREAD ( a u a-filename u-filename -- a u1 )
    R/O OPEN-FILE-SHARED THROW >R
    OVER SWAP R@ READ-FILE  IF DROP 0 THEN
    R> CLOSE-FILE THROW
;

: [MODULEPATH/]FILENAME? ( a1 u1 -- a2 u2 ?)
  2DUP FILE-EXIST? IF TRUE EXIT THEN
  2DUP +ModuleDirName  2DUP FILE-EXIST? IF 2SWAP 2DROP TRUE EXIT ELSE 2DROP THEN
  FALSE
;
: WHICH-FILENAME? { a-name u-name a-path u-path  -- a1 u1 ? }
    a-path u-path
    BEGIN [CHAR] ; SPARSE ?DUP WHILE
        a-name u-name 2SWAP F" {s}\{s}"  \   2DUP TYPE CR
        2DUP FILE-EXIST? 
        IF 2SWAP 2DROP TRUE EXIT ELSE 2DROP THEN
    REPEAT
    DROP 2DROP
    a-name u-name 2DUP FILE-EXIST?    \ в текущем каталоге
;

: WHICH-EXECUTABLE? { a u a-path u-path \ ext -- a1 u1 ? }
    S" PATHEXT" GETENV IF 2DROP S" .EXE;.BAT;.CMD;.JS;.VBS" THEN
    S>SZ OVER TO ext
    BEGIN [CHAR] ; SPARSE ?DUP WHILE
        a u F" {s}{s}"         \  2DUP TYPE CR
        a-path u-path WHICH-FILENAME?
        IF 2SWAP 2DROP TRUE EXIT ELSE 2DROP THEN
    REPEAT
    DROP 2DROP
    a u FALSE
    ext FREE DROP
;

\ BOOL LockFileEx(
\   HANDLE hFile,                   // handle to file
\   DWORD dwFlags,                  // lock options
\   DWORD dwReserved,               // reserved
\   DWORD nNumberOfBytesToLockLow,  // low-order word of length 
\   DWORD nNumberOfBytesToLockHigh, // high-order word of length
\   LPOVERLAPPED lpOverlapped       // contains starting offset
\ );
\ BOOL UnlockFileEx(
\   HANDLE hFile,                     // handle to file
\   DWORD dwReserved,                 // reserved
\   DWORD nNumberOfBytesToUnlockLow,  // low-order part of length
\   DWORD nNumberOfBytesToUnlockHigh, // high-order part of length
\   LPOVERLAPPED lpOverlapped         // unlock region start
\ );
\ 
0 \ typedef struct _OVERLAPPED { 
CELL -- ovldInternal        \   ULONG_PTR  Internal; 
CELL -- ovldInternalHigh    \   ULONG_PTR  InternalHigh; 
CELL -- ovldOffset          \   DWORD  Offset; 
CELL -- ovldOffsetHigh      \   DWORD  OffsetHigh; 
CELL -- ovldhEvent          \   HANDLE hEvent; 
\ } OVERLAPPED; 
CONSTANT /OVERLAPPED

: FILE-OVERLAPPED ( d -- a ior )
    /OVERLAPPED ALLOCATE ?DUP IF EXIT THEN >R
    R@ /OVERLAPPED ERASE
    R@ ovldOffsetHigh !
    R@ ovldOffset !
    S" EVENT-FILE-OVERLAPPED-%GetCurrentThreadId%" EVAL-SUBST EVENT
    R@ ovldhEvent !
;

: FILE-LOCK-WAIT { ms h \ overlapped -- ior }
    0. FILE-OVERLAPPED TO overlapped
    0 1 0 LOCKFILE_EXCLUSIVE_LOCK h LockFileEx
;

: FILE-UNLOCK-WAIT ( h -- ior)

;

: GET-EXE-ASSOC { a u \ buf ext len -- a1 u1 ior }
\ ru: получение пути исполняемого файла по расширению, {CLSID}, ProgID (например, Word.Document.8),
    a u S>ZTEMP TO ext
    1024 TO len 
    len CHARS TEMP-ALLOC TO buf
    AT len buf Z" OPEN" ext
    ( ASSOCSTR_EXECUTABLE) 2
    0x68 AssocQueryStringW 
    DUP IF 0 ELSE len 1- THEN
    buf SWAP ROT
;

: COMMAND-LINE-SPLIT { a u -- a-args u-args a-exe u-exe ? }
    a u sget-string ( a u a1 u1 a2 u2 --)
    2DUP FILENAME-SPLIT 2SWAP 2DROP ?DUP 
    IF
        F" .{s}" GET-EXE-ASSOC 0=
        IF
            2DUP S" %1" COMPARE 0= 
            IF \ сам файл и executable
                2DROP
            ELSE 
                ( a1 u1 a2 u2 a-exe u-exe )
                ?DUP
                IF \ вернули не пустую строку
                    2>R 2DROP 2DROP 2R>
                    a u 2SWAP
                THEN
            THEN
        ELSE
            2DROP
            2DUP GET-EXE-ASSOC 0=
            IF
                2>R 2DROP 2DROP 2R>
                a u 2SWAP
            ELSE 2DROP THEN
        THEN
        GET-PATH WHICH-FILENAME?
    ELSE    \ нет расширения
        DROP
        ( a1 u1 a2 u2 )
        GET-PATH WHICH-EXECUTABLE?
    THEN
;

: SET-CURRENT-DIR ( a u -- ior ) S>ZTEMP SetCurrentDirectoryW ERR ;

;MODULE

\EOF
: test
    S" spf3.ini" [MODULEPATH/]FILENAME? . TYPE CR
;
test
BYE

: test
    S" e:\home\src\backup2\nnbackup.exe" S" e:\tmp\test3\home\src\backup2\nnbackup.exe"
    TRUE COPY-FILE . CR
;
test

\ S" e:\tmp\t1\t2\t3\t4\t5\t6" CREATE-DIRS THROW
\ .( ...) 3000 PAUSE
\ S" e:\tmp\t1" EMPTY-TREE THROW
