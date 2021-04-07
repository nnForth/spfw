\ $Id: file.f,v 1.6 2007/07/16 21:06:44 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2005-03-17 10:28
REQUIRE RAPI-INIT ~nn/lib/ce/rapi.f
REQUIRE CE-DELETE-FILE ~nn/lib/ce/io.f
REQUIRE CE-FOR-FILES ~nn/lib/ce/find.f
REQUIRE FILE-MODULE ~nn/lib/win/io/file.f

ALSO FILE-MODULE

MODULE: CE-FILE-MODULE

WINAPI: CeCreateDirectory   RAPI.DLL
WINAPI: CeRemoveDirectory   RAPI.DLL
WINAPI: CeSetFileAttributes RAPI.DLL
\ WINAPI: CeGetFileAttributes RAPI.DLL
\ WINAPI: SetLastError        KERNEL32.DLL
WINAPI: CeGetFileTime       RAPI.DLL
WINAPI: CeSetFileTime       RAPI.DLL
WINAPI: CeMoveFile          RAPI.DLL


EXPORT 
: CE-CREATE-DIR ( a u -- ior)
    ?RAPI-INIT ?DUP IF NIP NIP EXIT THEN
    S>ZALLOC >R
    0
    R@   
\    ." CREATE-DIR:" DUP ASCIIZ> TYPE CR 
    CeCreateDirectory RAPI-ERR \ DUP .
    DUP IF DUP ERROR_ALREADY_EXISTS = IF DROP 0 THEN THEN
    R> FREE DROP
;

: CE-DROP-RIGHT-DIR ( a u -- a u1 true | -- false)
    OVER SWAP EOS 
    BEGIN  CHAR- 2DUP > 0=  WHILE
      DUP C@  PATH-SEPARATOR?
      IF
        OVER - CHAR/
 \       ." -->" 2DUP TYPE CR
        TRUE EXIT
      THEN
    REPEAT
    2DROP FALSE
;

: CE-CREATE-DIRS { a u -- ior }
    u 1 = IF a C@ [CHAR] \ = IF 0 EXIT THEN THEN
    a u CE-CREATE-DIR ?DUP 0= IF 0 EXIT THEN
\    DUP . CR
    DUP ERROR_PATH_NOT_FOUND? 
    IF DROP
       a u CE-DROP-RIGHT-DIR
       IF
          RECURSE DUP 0=
          IF DROP  a u CE-CREATE-DIR THEN
       ELSE
         ERROR_BAD_PATHNAME
       THEN
    THEN
;

: CE-DELETE-DIR ( a u -- ior )  
    DROP 
    ?RAPI-INIT ?DUP IF NIP EXIT THEN 
    CeRemoveDirectory RAPI-ERR ;

: CE-SET-FILE-ATTRIBUTES ( n a u -- ior )  
    DROP 
    ?RAPI-INIT ?DUP IF NIP NIP EXIT THEN 
    CeSetFileAttributes RAPI-ERR ;

DEFINITIONS

: (CE-DELETE-TREE) ( a u -- ior )
\      ." DEL TREE : " 2DUP TYPE CR
    DEL-LEVEL 1+!
     2DUP S" \*.*" S+ OVER >R
\    2DUP TYPE CR
    ~RECURSIVE
    CE-FOR-FILES
\        ." found: " FOUND-FULLPATH TYPE CR
        IS-DIR?
        IF
            FOUND-FULLPATH RECURSE ?DUP IF DEL-IOR ! THEN
        ELSE
\            ." Delete file: " FOUND-FULLPATH TYPE SPACE
            FOUND-FULLPATH CE-DELETE-FILE ( DUP . CR) ERROR_ACCESS_DENIED =
            IF
                0 FOUND-FULLPATH CE-SET-FILE-ATTRIBUTES DROP
                FOUND-FULLPATH CE-DELETE-FILE DROP
            THEN
        THEN
    ;CE-FOR-FILES
    R> FREE DROP
    ( a u -- )
    DEL-LEVEL @ 1 = DEL-ROOT @ 0= AND 0=
    IF  DEL-IOR @ MAX
\        ." Remove DIR: " 2DUP TYPE CR    
        2DUP DELETE-DIR DUP  ERROR_ACCESS_DENIED = 
        IF \ ." error # " DUP . 
           DROP 2DUP 0 -ROT CE-SET-FILE-ATTRIBUTES DROP
           CE-DELETE-DIR \ DUP . CR
        ELSE -ROT 2DROP THEN
    ELSE 
        2DROP CeGetLastError DUP ERROR_NO_MORE_FILES = IF DROP 0 THEN
    THEN
    -1 DEL-LEVEL +!
;

EXPORT

: CE-DELETE-TREE ( a u -- ior )
    {{ FIND-FILE-MODULE
    FF-FLAGS @ >R
    0 SetLastError DROP
    DEL-IOR OFF
    DEL-ROOT ON DEL-LEVEL OFF   (CE-DELETE-TREE) DEL-IOR @ MAX
    R> FF-FLAGS !
    }}
; 

: CE-EMPTY-TREE ( a u -- ior )
    {{ FIND-FILE-MODULE
    FF-FLAGS @ >R
    0 SetLastError DROP
    DEL-IOR OFF
    DEL-ROOT OFF DEL-LEVEL OFF  (CE-DELETE-TREE) DEL-IOR @ MAX
    R> FF-FLAGS !
    }}
;

: CE-CREATE-FILE-WITH-DIRS ( a u mode -- handle ior)
    >R
    2DUP R@ CE-CREATE-FILE-SHARED DUP
    ERROR_PATH_NOT_FOUND =
    IF 2DROP
       2DUP CE-DROP-RIGHT-DIR
       IF
           CE-CREATE-DIRS ?DUP 0=
           IF R@ CE-CREATE-FILE-SHARED
           ELSE ( a u ior -- ) NIP NIP 0 SWAP THEN
       ELSE 2DROP 0 ERROR_BAD_PATHNAME THEN
    ELSE
        2SWAP 2DROP
    THEN
    RDROP
;

: CE-OPEN/CREATE-FILE ( a u mode -- handle ior)
    >R
    2DUP R@ CE-OPEN-FILE-SHARED
    IF DROP
       R@ CE-CREATE-FILE-WITH-DIRS
    ELSE
        >R 2DROP R> 0
    THEN
    RDROP
;

: CE-DELETE-R/O-FILE ( a u -- ior )
    2DUP FILE_ATTRIBUTE_NORMAL -ROT CE-SET-FILE-ATTRIBUTES DROP
    CE-DELETE-FILE
;


USER CE-PROPER-COPY

: CeCreateDst0 ( -- ior)
\    DST @ ASCIIZ> TYPE CR
    ?RAPI-INIT ?DUP IF EXIT THEN
    FILE_ATTRIBUTE_NORMAL DST @ CeSetFileAttributes DROP
    0 0
    CREATE_ALWAYS
    0
    3 GENERIC_WRITE  DST @ CeCreateFile
    DUP INVALID_HANDLE_VALUE <> RAPI-ERR
    SWAP FH2 !
\  DUP . CR
;

: CeOpenSrc ( -- ior) SRC @ ASCIIZ> R/O CE-OPEN-FILE-SHARED SWAP FH1 ! ;

EXPORT

: CE2WIN-COPY-DIR { a1 u1 a2 u2 \ dir1 dir2 -- ior }
    a1 u1        \   2DUP TYPE CR 
        S>TEMP TO u1 TO dir1
    a2 u2 ?\\?\  \ 2DUP TYPE CR 
        S>TEMP TO u2 TO dir2
    dir2 u2 CREATE-DIR
    DUP 0= COPY-DIR-ATTRIBUTES? @ 0<> AND
    IF
        dir1 CeGetFileAttributes  \ DUP .  GetLastError . CR    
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

: WIN2CE-COPY-DIR { a1 u1 a2 u2 \ dir1 dir2 -- ior }
    a1 u1 ?\\?\ ( 2DUP TYPE CR) S>TEMP TO u1 TO dir1
    a2 u2       ( 2DUP TYPE CR) S>TEMP TO u2 TO dir2
    dir2 u2 CE-CREATE-DIR
    DUP 0= COPY-DIR-ATTRIBUTES? @ 0<> AND
    IF
        dir1 GetFileAttributesW  \ DUP .  GetLastError . CR    
        DUP -1 ( INVALID_FILE_ATTRIBUTES) <>
        IF
            dir2 CeSetFileAttributes \  DUP . GetLastError . 
            DROP
        ELSE DROP THEN
    THEN
;

: CE-COPY-DIR { a1 u1 a2 u2 \ dir1 dir2 -- ior }
    a1 u1 ( 2DUP TYPE CR) S>TEMP TO u1 TO dir1
    a2 u2 ( 2DUP TYPE CR) S>TEMP TO u2 TO dir2
    dir2 u2 CE-CREATE-DIR
    ( ior)
\    ." --- " DUP . CR
    DUP 0= COPY-DIR-ATTRIBUTES? @ 0<> AND
    IF
\        ." Get dir attributes: " dir1 ASCIIZ> TYPE SPACE
        dir1 CeGetFileAttributes  \ DUP .  GetLastError . CR    
\        ." Set dir attributes: " a2 u2 TYPE SPACE 
        DUP -1 ( INVALID_FILE_ATTRIBUTES) <>
        IF
            dir2 CeSetFileAttributes \  DUP . GetLastError . 
            DROP
        ELSE DROP THEN
\         CR
    THEN
\    DUP . CR
;


: CE2WIN-COPY-DIRS { a1 u1 a2 u2 -- ior }
    a1 u1 a2 u2 CE2WIN-COPY-DIR ?DUP 0= IF 0 EXIT THEN
    DUP ERROR_PATH_NOT_FOUND?
    IF DROP
       a1 u1 CE-DROP-RIGHT-DIR
       IF
          a2 u2 DROP-RIGHT-DIR
          IF
             RECURSE ?DUP 0=
             IF  
                 a1 u1 a2 u2 CE2WIN-COPY-DIR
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

: WIN2CE-COPY-DIRS { a1 u1 a2 u2 -- ior }
    a1 u1 a2 u2 WIN2CE-COPY-DIR ?DUP 0= IF 0 EXIT THEN
    DUP ERROR_PATH_NOT_FOUND?
    IF DROP
       a1 u1 DROP-RIGHT-DIR
       IF
          a2 u2 CE-DROP-RIGHT-DIR
          IF
             RECURSE ?DUP 0=
             IF  
                 a1 u1 a2 u2 WIN2CE-COPY-DIR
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

: CE-COPY-DIRS { a1 u1 a2 u2 -- ior }
    a1 u1 a2 u2 CE-COPY-DIR ?DUP 0= IF 0 EXIT THEN
    DUP ERROR_PATH_NOT_FOUND?
    IF DROP
       a1 u1 CE-DROP-RIGHT-DIR
       IF
          a2 u2 CE-DROP-RIGHT-DIR
          IF
             RECURSE ?DUP 0=
             IF  
                 a1 u1 a2 u2 CE-COPY-DIR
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

PRIVATE 

: CE2WIN-SetDstTime&Attrib { \ tc ta tw -- }
    0 0 SP@ TO tc
    0 0 SP@ TO ta
    0 0 SP@ TO tw
    tw ta tc FH1 @ CeGetFileTime
    IF  tw ta tc FH2 @ SetFileTime DROP THEN
    2DROP 2DROP 2DROP
    
    CF-FREE \ for 9x: archive attribute
    
    SRC @ CeGetFileAttributes DUP -1 <>
        IF DST @ SetFileAttributesW THEN DROP
;

: WIN2CE-SetDstTime&Attrib { \ tc ta tw -- }
    0 0 SP@ TO tc
    0 0 SP@ TO ta
    0 0 SP@ TO tw
    tw ta tc FH1 @ GetFileTime
    IF  tw ta tc FH2 @ CeSetFileTime DROP THEN
    2DROP 2DROP 2DROP
    
    CF-FREE \ for 9x: archive attribute
    
    SRC @ GetFileAttributesW DUP -1 <>
        IF DST @ CeSetFileAttributes THEN DROP
;

: CeSetDstTime&Attrib { \ tc ta tw -- }
    0 0 SP@ TO tc
    0 0 SP@ TO ta
    0 0 SP@ TO tw
    tw ta tc FH1 @ CeGetFileTime
    IF  tw ta tc FH2 @ CeSetFileTime DROP THEN
    2DROP 2DROP 2DROP
    
    CF-FREE \ for 9x: archive attribute
    
    SRC @ CeGetFileAttributes DUP -1 <>
        IF DST @ CeSetFileAttributes THEN DROP
;


EXPORT

: CE2WIN-COPY-OR-CREATE-DIRS { a1 u1 a2 u2 -- ior }
." 1:" a1 u1 TYPE CR
." 2:" a2 u2 TYPE CR
    a1 u1 ONLYNAME a2 u2 ONLYNAME COMPARE 0=
    IF  a1 u1 a2 u2 CE2WIN-COPY-DIR ?DUP 0= IF 0 EXIT THEN
        DUP ERROR_PATH_NOT_FOUND?
        IF DROP
           a1 u1 CE-DROP-RIGHT-DIR
           IF
              a2 u2 DROP-RIGHT-DIR
              IF
                 RECURSE ?DUP 0=
                 IF  
                     a1 u1 a2 u2 CE2WIN-COPY-DIR 
                 THEN
              ELSE
                ." ERROR_BAD_PATHNAME1" CR
                ERROR_BAD_PATHNAME
              THEN
           ELSE
              ." ERROR_BAD_PATHNAME2" CR
              ERROR_BAD_PATHNAME
           THEN
        THEN
    ELSE
        a2 u2 CREATE-DIRS
    THEN
    DUP . CR
;

: WIN2CE-COPY-OR-CREATE-DIRS { a1 u1 a2 u2 \ depth -- ior }
\      a1 u1 TYPE CR
\      a2 u2 TYPE CR
    DEPTH TO depth
    a1 u1 ONLYNAME a2 u2 ONLYNAME COMPARE 0=
    IF  
\        ." COPY-DIR: " DEPTH .
        a1 u1 a2 u2 WIN2CE-COPY-DIR 
\        DEPTH . CR
        ?DUP 0= IF 0 EXIT THEN
        DUP ERROR_PATH_NOT_FOUND?
        IF DROP
           a1 u1 DROP-RIGHT-DIR
           IF
              a2 u2 CE-DROP-RIGHT-DIR
              IF
                 RECURSE ?DUP 0=
                 IF  
                     a1 u1 a2 u2 WIN2CE-COPY-DIR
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
        a2 u2 CE-CREATE-DIRS \ ." ->" DUP . CR
    THEN
 \   depth . DEPTH . CR
;

: CE-COPY-OR-CREATE-DIRS { a1 u1 a2 u2 \ depth -- ior }
\      a1 u1 TYPE CR
\      a2 u2 TYPE CR
\    DEPTH TO depth
    a1 u1 ONLYNAME a2 u2 ONLYNAME COMPARE 0=
    IF  a1 u1 a2 u2 COPY-DIR ?DUP 0= IF 0 EXIT THEN
        DUP ERROR_PATH_NOT_FOUND?
        IF DROP
           a1 u1 CE-DROP-RIGHT-DIR
           IF
              a2 u2 CE-DROP-RIGHT-DIR
              IF
                 RECURSE ?DUP 0=
                 IF  
                     a1 u1 a2 u2 CE-COPY-DIR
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
        a2 u2 CE-CREATE-DIRS
    THEN
\    depth . DEPTH . CR
;

PRIVATE

: CE2WIN-CreateDst ( -- ior)
    CreateDst0
    DUP ERROR_PATH_NOT_FOUND?
    IF DROP
       SRC @ ASCIIZ> CE-DROP-RIGHT-DIR
       IF
         DST @ ASCIIZ> DROP-RIGHT-DIR
         IF CE2WIN-COPY-OR-CREATE-DIRS ?DUP 0= IF CreateDst0 THEN
         ELSE ERROR_BAD_PATHNAME THEN
       ELSE ERROR_BAD_PATHNAME THEN
    THEN
\    DUP 0=  IF SetDstTime THEN
;

: WIN2CE-CreateDst ( -- ior)
    CeCreateDst0
    DUP ERROR_PATH_NOT_FOUND?
    IF DROP
       SRC @ ASCIIZ> DROP-RIGHT-DIR
       IF
         DST @ ASCIIZ> CE-DROP-RIGHT-DIR
         IF WIN2CE-COPY-OR-CREATE-DIRS ?DUP 0= IF CeCreateDst0 THEN
         ELSE ERROR_BAD_PATHNAME THEN
       ELSE ERROR_BAD_PATHNAME THEN
    THEN
\    DUP 0=  IF SetDstTime THEN
;

: CE-CreateDst ( -- ior)
    CeCreateDst0
    DUP ERROR_PATH_NOT_FOUND?
    IF DROP
       SRC @ ASCIIZ> CE-DROP-RIGHT-DIR
       IF
         DST @ ASCIIZ> CE-DROP-RIGHT-DIR
         IF CE-COPY-OR-CREATE-DIRS ?DUP 0= IF CeCreateDst0 THEN
         ELSE ERROR_BAD_PATHNAME THEN
       ELSE ERROR_BAD_PATHNAME THEN
    THEN
\    DUP 0=  IF SetDstTime THEN
;

: (CE2WIN-PROPER-COPY)
    BEGIN BUF @ BUF-SIZE FH1 @ CE-READ-FILE THROW ?DUP WHILE
        BUF @ SWAP FH2 @ WRITE-FILE THROW
    REPEAT
;

: (WIN2CE-PROPER-COPY)
    BEGIN BUF @ BUF-SIZE FH1 @ READ-FILE THROW ?DUP WHILE
        BUF @ SWAP FH2 @ CE-WRITE-FILE THROW
    REPEAT
;

: (CE-PROPER-COPY)
    BEGIN BUF @ BUF-SIZE FH1 @ CE-READ-FILE THROW ?DUP WHILE
        BUF @ SWAP FH2 @ CE-WRITE-FILE THROW
    REPEAT
;


EXPORT 

: (CE2WIN-COPY-FILE) ( a1 u1 a2 u2 sa? xt -- )
    PROPER-COPY !
    FH1 0! FH2 0!
    SA? !

    ?\\?\ S>ZTEMP DST ! \ DST @ ZPLACE   
          S>ZTEMP SRC ! \ SRC @ ZPLACE
SRC @ ASCIIZ> TYPE ." ->" DST @ ASCIIZ> TYPE CR

    BUF @ 0= IF BUF-SIZE ALLOCATE THROW BUF ! THEN

    CeOpenSrc THROW
    CE2WIN-CreateDst THROW
    
     PROPER-COPY @ EXECUTE
     CE2WIN-SetDstTime&Attrib \ also perform CF-FREE

;

: (WIN2CE-COPY-FILE) ( a1 u1 a2 u2 sa? xt -- )
    PROPER-COPY !
    FH1 0! FH2 0!
    SA? !
          S>ZTEMP DST ! \ DST @ ZPLACE   
    ?\\?\ S>ZTEMP SRC ! \ SRC @ ZPLACE

    BUF @ 0= IF BUF-SIZE ALLOCATE THROW BUF ! THEN

    DEPTH >R 
    OpenSrc THROW
    WIN2CE-CreateDst THROW
    
    PROPER-COPY @ EXECUTE
    WIN2CE-SetDstTime&Attrib \ also perform CF-FREE
    DEPTH R> 2DUP <> IF . . CR ELSE 2DROP THEN

;

: (CE-COPY-FILE) ( a1 u1 a2 u2 sa? xt -- )
    PROPER-COPY !
    FH1 0! FH2 0!
    SA? !

    S>ZTEMP DST ! \ DST @ ZPLACE   
    S>ZTEMP SRC ! \ SRC @ ZPLACE

    BUF @ 0= IF BUF-SIZE ALLOCATE THROW BUF ! THEN

    CeOpenSrc THROW
    CE-CreateDst THROW
    
     PROPER-COPY @ EXECUTE
     CeSetDstTime&Attrib \ also perform CF-FREE

;


: CE-COPY-FILE ( a1 u1 a2 u2 sa? -- ior )
    ?RAPI-INIT ?DUP IF NIP NIP NIP NIP NIP EXIT THEN
    ['] (CE-PROPER-COPY) ['] (CE-COPY-FILE) CATCH DUP
    IF >R 2DROP 2DROP 2DROP R> CF-FREE THEN
;
: WIN2CE-COPY-FILE ( a1 u1 a2 u2 sa? -- ior )
    ?RAPI-INIT ?DUP IF NIP NIP NIP NIP NIP EXIT THEN
    ['] (WIN2CE-PROPER-COPY) ['] (WIN2CE-COPY-FILE) CATCH DUP
    IF >R 2DROP 2DROP 2DROP R> CF-FREE THEN
;
: CE2WIN-COPY-FILE ( a1 u1 a2 u2 sa? -- ior )
    ?RAPI-INIT ?DUP IF >R 2DROP 2DROP DROP R> EXIT THEN
    ['] (CE2WIN-PROPER-COPY) ['] (CE2WIN-COPY-FILE) CATCH DUP
    IF >R 2DROP 2DROP 2DROP R> CF-FREE THEN
;

: CE-MOVE-FILE ( a1 u1 a2 u2 -- ior )
    ?RAPI-INIT ?DUP IF >R 2DROP 2DROP R> EXIT THEN
    S>ZTEMP -ROT
    S>ZTEMP CeMoveFile RAPI-ERR
;

: CE-FWRITE ( a u a-filename u-filename -- )
    ?RAPI-INIT IF 2DROP 2DROP EXIT THEN
    W/O CE-OPEN/CREATE-FILE THROW >R
    R@ CE-WRITE-FILE THROW
    R> CE-CLOSE-FILE THROW
;

: CE-FAPPEND ( a u a-filename u-filename -- )
    ?RAPI-INIT IF 2DROP 2DROP EXIT THEN
    R/W CE-OPEN/CREATE-FILE THROW >R
    R@ CE->EOF
    R@ CE-WRITE-FILE THROW
    R> CE-CLOSE-FILE THROW
;

: CE-FREAD ( a u a-filename u-filename -- a u1 )
    ?RAPI-INIT IF 2DROP 2DROP S" " EXIT THEN
    R/O CE-OPEN-FILE-SHARED THROW >R
    OVER SWAP R@ CE-READ-FILE  IF DROP 0 THEN
    R> CE-CLOSE-FILE THROW
;
ALSO FIND-FILE-MODULE
: CE-GET-FILE-ATTRIBUTES-EX { buf a u \ ffv -- ior}
    ?RAPI-INIT ?DUP IF EXIT THEN
    a u AT ffv CE-FIND-FILE-INIT
    AT ffv CE-FIND-FILE
    ffv buf 9 CELLS BMOVE
    AT ffv CE-FIND-FILE-CLOSE
    0= IF CeGetLastError ELSE 0 THEN
;
PREVIOUS

;MODULE


WARNING @ WARNING 0!

: CE-FILE-EXIST? { a u \ ffv -- ? }
    a u S" *" SEARCH NIP NIP 0= a u S" ?" SEARCH NIP NIP 0= AND
    IF a u CE-FILE-EXIST?
    ELSE
        a u AT ffv CE-FIND-FILE-INIT
        AT ffv CE-FIND-FILE
        AT ffv CE-FIND-FILE-CLOSE
    THEN
;
WARNING !

: CE-EXIST? CE-FILE-EXIST? ;

\EOF

: test
    S" file.f" S" \Temp\file.f" 0 WIN2CE-COPY-FILE
;
test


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


