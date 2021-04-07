\ $Id: find.f,v 1.3 2007/07/11 13:35:01 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2005-03-04 10:05
REQUIRE { lib/ext/locals.f
REQUIRE S>ZALLOC ~nn/lib/string.f
REQUIRE ?ERR" ~nn/lib/tools.f        \ "
REQUIRE UTC>LOCAL ~nn/lib/win/sys/time.f
REQUIRE ?WIN-CONST-SLITERAL ~nn/lib/win/const.f
REQUIRE FILENAME-FRACT ~nn/lib/win/io/filename.f
REQUIRE RAPI-INIT ~nn/lib/ce/rapi.f
REQUIRE FIND-FILE-MODULE ~nn/lib/win/io/find.f

ALSO FIND-FILE-MODULE

MODULE: CE-FIND-FILE-MODULE

\ 0                             \ typedef struct _WIN32_FIND_DATA { // wfd
\ 1 CELLS -- dwFileAttributes   \    DWORD    dwFileAttributes;
\ 2 CELLS -- ftCreationTime     \    FILETIME ftCreationTime;
\ 2 CELLS -- ftLastAccessTime   \    FILETIME ftLastAccessTime;
\ 2 CELLS -- ftLastWriteTime    \    FILETIME ftLastWriteTime;
\ 1 CELLS -- nFileSizeHigh      \    DWORD    nFileSizeHigh;
\ 1 CELLS -- nFileSizeLow       \    DWORD    nFileSizeLow;
\ 1 CELLS -- dwOID              \    DWORD    dwOID 
4 CELLS 3 2 * CELLS +
MAX_PATH CHARS  -- cecFileName          \    TCHAR    cFileName[ MAX_PATH ];
DUP CONSTANT /CE-WIN32_FIND_DATA     \ } WIN32_FIND_DATA;
1 CELLS -- cefindHandle
1 CELLS -- cefindMask
CONSTANT /CE-FIND_DATA

\ 18 CONSTANT ERROR_NO_MORE_FILES

WINAPI: CeFindFirstFile   RAPI.dll
\ HANDLE FindFirstFile(LPCTSTR lpFileName, LPWIN32_FIND_DATA lpFindFileData)
\ If the function succeeds, the return value is a search handle used in
\ a subsequent call to FindNextFile or FindClose.
\ If the function fails, the return value is INVALID_HANDLE_VALUE(-1).
\ To get extended error information, call GetLastError. 

WINAPI: CeFindNextFile    RAPI.dll
\ BOOL FindNextFile( HANDLE hFindFile, LPWIN32_FIND_DATA lpFindFileData)
\ If the function succeeds, the return value is nonzero.
\ If the function fails, the return value is zero.
\ To get extended error information, call GetLastError.
\ If no matching files can be found, the GetLastError function returns
\ ERROR_NO_MORE_FILES. 

WINAPI: CeFindClose       RAPI.dll
\ BOOL FindClose(HANDLE hFindFile)    // file search handle 

: CE-FIND-RESULT ( err? -- ?)
    IF 
        CeGetLastError 
        DUP ERROR_NO_MORE_FILES <> OVER ERROR_FILE_NOT_FOUND <> AND
        OVER ERROR_PATH_NOT_FOUND <> AND
        IF THROW ELSE DROP THEN
        FALSE
    ELSE TRUE THEN ;

EXPORT

: CE-FIND-FILE-INIT { a u ffv -- }
    /CE-FIND_DATA ALLOCATE ?THROW" FIND-FILE-INIT: ALLOCATE" ffv !
    a u S>ZALLOC ffv @ cefindMask !
    ffv @ cefindHandle 0!
;

: CE-FIND-FILE { ffv -- ? }
    ffv ?FIND-VAR
    ffv @ cefindHandle @ ?DUP 0= 
    IF
        ffv @ DUP cefindMask @ CeFindFirstFile DUP -1 <>
        IF DUP ffv @ cefindHandle ! THEN
        -1 =
    ELSE
        ffv @ SWAP CeFindNextFile
        DUP ERROR_NO_MORE_FILES = SWAP 0= OR
    THEN
    CE-FIND-RESULT
;

: CE-FIND-FILE-CLOSE ( ffv -- )
\    DUP . DUP @ . CR
    DUP ?FIND-VAR
    DUP @ cefindHandle @ ?DUP IF CeFindClose ?ERR" CE-FIND-FILE-CLOSE: CeFindClose" THEN
    DUP @ cefindMask @ ?DUP IF FREE ?THROW" CE-FIND-FILE-CLOSE: cefindMask FREE" THEN
        @ FREE ?THROW" CE-FIND-FILE-CLOSE: FREE"
;

: CE-FOUND-FileName            ?FIND-VAR@ cecFileName ASCIIZ> ;
\ : CE-FOUND-FileAttributes      ?FIND-VAR@ dwFileAttributes @ ;
\ : CE-FOUND-CreationTime        ?FIND-VAR@ ftCreationTime 2@ SWAP UTC>LOCAL ;
\ : CE-FOUND-LastAccessTime      ?FIND-VAR@ ftLastAccessTime  2@ SWAP UTC>LOCAL ;
\ : CE-FOUND-LastWriteTime       ?FIND-VAR@ ftLastWriteTime  2@ SWAP UTC>LOCAL ;
\ : CE-FOUND-FileSize            ?FIND-VAR@ nFileSizeHigh 2@ ;

DEFINITIONS

: ?CE-FIND-NEXT-FILE  ( -- ?)
    FF-DATA ['] CE-FIND-FILE CATCH ?DUP
    IF FF-ERR DROP FALSE THEN
;
: ?CE-FIND-FIRST-FILE ( a u -- ?)
    FF-DATA ['] CE-FIND-FILE-INIT CATCH ?DUP
    IF FF-ERR 2DROP DROP FALSE ELSE ?CE-FIND-NEXT-FILE THEN
;

EXPORT


DEFINITIONS

: CE-FF-BEG ( a u -- ? )
    FF-ADD1 FF-BUF ffPath ASCIIZ> ?CE-FIND-FIRST-FILE
    BEGIN  WHILE
        FF-DATA CE-FOUND-FileName ( 2DUP TYPE CR) FF-ADD1
        FF-DATA CE-FOUND-FileName S" ." COMPARE 0=
        FF-DATA CE-FOUND-FileName S" .." COMPARE 0= OR 0=
\        IS-DIR? 0= IF FOUND-FILENAME FF-BUF ffMask ASCIIZ> WC-COMPARE AND THEN
        IF TRUE EXIT THEN
        ?CE-FIND-NEXT-FILE
    REPEAT
    FALSE
;

: CE-FF-NEXT ( -- ?)
    ?CE-FIND-NEXT-FILE
    IF
        FF-DATA CE-FOUND-FileName ( 2DUP TYPE CR) FF-ADD1
        TRUE
    ELSE FALSE THEN
;

: CE-FF-END  FF-DATA ['] CE-FIND-FILE-CLOSE CATCH IF DROP THEN ;

VECT CE-FF-PASS

: CE-FF-PASS-DIRs
    FF-EXIT? IF EXIT THEN
    S" *" CE-FF-BEG
    BEGIN WHILE
\        FOUND-FULLPATH TYPE CR
        IS-DIR?
        IF
            FLAG-FILESONLY FF? 0=
            IF
                FOUND-FILENAME ffFitMask?
                IF FF-BUF ffXT @ EXECUTE THEN
            THEN
            FLAG-RECURSIVE FF? FF-EXIT? 0= AND FF-CUT? 0= AND
            IF
                FF-BUF ffCurLen @ >R
                FF-BUF ffLevel 1+!
                FOUND-FULLPATH FF-BUF ffCurLen ! DROP
                CE-FF-PASS
                -1 FF-BUF ffLevel +!
                R> FF-BUF ffCurLen !
            THEN
            FLAG-CUT FF-Flag0!
        THEN
        FF-EXIT? IF FALSE ELSE CE-FF-NEXT THEN
    REPEAT
    CE-FF-END
;

: CE-FF-PASS-FILEs
    FF-EXIT? IF EXIT THEN
    FF-BUF ffMask ASCIIZ> CE-FF-BEG
    BEGIN WHILE
        IS-DIR? 0=
        IF FOUND-FILENAME ffFitMask? IF FF-BUF ffXT @ EXECUTE THEN THEN
        FF-EXIT? IF FALSE ELSE CE-FF-NEXT THEN
    REPEAT
    CE-FF-END
;

:NONAME
    FF-DATA @ >R
    FLAG-TODEPTH FF?
    IF
        CE-FF-PASS-DIRs  
        CE-FF-PASS-FILEs
    ELSE
        CE-FF-PASS-FILEs
        FF-BUF ffLastErr @ 0= IF CE-FF-PASS-DIRs THEN
        FF-BUF ffLastErr 0!
    THEN
    R> FF-DATA !
; TO CE-FF-PASS

EXPORT

: (CE-FOR-FILES) ( a u xt -- )
    FF-BUF >R
    /FF-BUF ALLOCATE THROW TO FF-BUF
    FF-BUF ffXT !
    FF-FLAGS @ FF-BUF ffFlags ! FF-FLAGS 0!
    FF-ERROR-XT @ FF-BUF ffXT-ERR ! FF-ERROR-XT 0!

    FF-FRACT

    0 FF-BUF ffLevel !
    CE-FF-PASS
    FF-BUF FREE THROW
    R> TO FF-BUF
;

: CE-FOR-FILES \ compile: ( -- )
            \ execute: ( a u --)
    POSTPONE [NONAME
; IMMEDIATE

: ;CE-FOR-FILES
    POSTPONE NONAME]
    POSTPONE (CE-FOR-FILES)
; IMMEDIATE

;MODULE


PREVIOUS
\EOF
: test
    ?RAPI-INIT DROP
    RECURSIVE
    S" \Windows\*" CE-FOR-FILES
        FOUND-FULLPATH TYPE SPACE [ ALSO FIND-FILE-MODULE ] FF-DATA FOUND-FileSize [ PREVIOUS ] D. CR
    ;CE-FOR-FILES
;

test

\EOF
REQUIRE YYYY ~nn/lib/win/sys/time.f
2VARIABLE f-time
: F-TIME f-time 2@ ;
VARIABLE ff
: test
    ['] EXPLOTABLE-TIME BEHAVIOR >R
    ['] F-TIME TO EXPLOTABLE-TIME 
    S" e:\home\src\spfw\devel\~nn\lib\*.f" ff FIND-FILE-INIT
    BEGIN ff FIND-FILE WHILE
        {{ FIND-FILE-MODULE
        ff FOUND-FileAttributes HEX . DECIMAL ff FOUND-FileSize 5 D.R SPACE ff FOUND-CreationTime f-time 2! .DATE .TIME ff FOUND-FileName TYPE SPACE CR
        }}
    REPEAT
    ff FIND-FILE-CLOSE
    R> TO EXPLOTABLE-TIME
;
: test2
    ['] EXPLOTABLE-TIME BEHAVIOR >R
    ['] F-TIME TO EXPLOTABLE-TIME 
\    RECURSIVE
    S" e:\home\src\spfw\devel\~nn\lib\*"
    FOR-FILES
        FOUND-CREATION-TIME f-time 2!
        .DATE .TIME
        FOUND-RELPATH TYPE CR
    ;FOR-FILES
    R> TO EXPLOTABLE-TIME    
;
test2
\EOF


: FILE-EXIST { a u \ sp res -- ? ior }
    a u S" *" SEARCH NIP NIP 0= a u S" ?" SEARCH NIP NIP 0= AND
    IF a GetFileAttributesW -1 <> DUP ERR  EXIT THEN
    SP@ TO sp
    SP@ /CE-WIN32_FIND_DATA - SP!
    SP@ a u FILE-ATTRIBUTES TO res
    sp SP! res DUP ERR
;

: EXIST? FILE-EXIST DROP ;

0 [IF]
: EXIST? { a u \ sp res -- ? }
    a u S" *" SEARCH NIP NIP 0= a u S" ?" SEARCH NIP NIP 0= AND
    IF a GetFileAttributesA -1 <> EXIT THEN
\    __FFB TO b  __FFH TO h
    SP@ TO sp
    SP@ /WIN32_FIND_DATA - SP!
    SP@ a u FILE-ATTRIBUTES TO res
    sp SP! res
\    SP@ a FIND-FIRST-FILE FIND-CLOSE
\    DUP IF NIP THEN
\    h TO __FFH  b TO __FFB
;
[THEN]

