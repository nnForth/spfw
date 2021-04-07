\ $Id: find.f,v 1.18 2016/02/24 17:54:34 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2005-03-04 10:05
REQUIRE { lib/ext/locals.f
REQUIRE S>ZALLOC ~nn/lib/string.f
REQUIRE ?ERR" ~nn/lib/tools.f        \ "
REQUIRE UTC>LOCAL ~nn/lib/win/sys/time.f
REQUIRE ?WIN-CONST-SLITERAL ~nn/lib/win/const.f
REQUIRE PATH-SPLIT ~nn/lib/win/io/filename.f


MODULE: FIND-FILE-MODULE

EXPORT
0                             \ typedef struct _WIN32_FIND_DATA { // wfd
1 CELLS -- dwFileAttributes   \    DWORD    dwFileAttributes;
2 CELLS -- ftCreationTime     \    FILETIME ftCreationTime;
2 CELLS -- ftLastAccessTime   \    FILETIME ftLastAccessTime;
2 CELLS -- ftLastWriteTime    \    FILETIME ftLastWriteTime;
1 CELLS -- nFileSizeHigh      \    DWORD    nFileSizeHigh;
1 CELLS -- nFileSizeLow       \    DWORD    nFileSizeLow;
DUP CONSTANT /WIN32_FILE_ATTRIBUTE_DATA
1 CELLS -- dwReserved0        \    DWORD    dwReserved0;
1 CELLS -- dwReserved1        \    DWORD    dwReserved1;
260 CHARS  -- cFileName          \    TCHAR    cFileName[ MAX_PATH ];
14  CHARS  -- cAlternateFileName \    TCHAR    cAlternateFileName[ 14 ];
DUP CONSTANT /WIN32_FIND_DATA     \ } WIN32_FIND_DATA;

PRIVATE

1 CELLS -- findHandle
1 CELLS -- findMask
CONSTANT /FIND_DATA

\ 18 CONSTANT ERROR_NO_MORE_FILES

WINAPI: FindFirstFileW   kernel32.dll
\ HANDLE FindFirstFile(LPCTSTR lpFileName, LPWIN32_FIND_DATA lpFindFileData)
\ If the function succeeds, the return value is a search handle used in
\ a subsequent call to FindNextFile or FindClose.
\ If the function fails, the return value is INVALID_HANDLE_VALUE(-1).
\ To get extended error information, call GetLastError. 

WINAPI: FindNextFileW    kernel32.dll
\ BOOL FindNextFile( HANDLE hFindFile, LPWIN32_FIND_DATA lpFindFileData)
\ If the function succeeds, the return value is nonzero.
\ If the function fails, the return value is zero.
\ To get extended error information, call GetLastError.
\ If no matching files can be found, the GetLastError function returns
\ ERROR_NO_MORE_FILES. 

WINAPI: FindClose       kernel32.dll
\ BOOL FindClose(HANDLE hFindFile)    // file search handle 

WINAPI: GetFullPathNameW KERNEL32.DLL
\ DWORD GetFullPathName(
\  LPCTSTR lpFileName,  // pointer to name of file to find path for
\  DWORD nBufferLength, // size, in characters, of path buffer
\  LPTSTR lpBuffer,     // pointer to path buffer
\  LPTSTR *lpFilePart);   // pointer to filename in path

: FIND-RESULT ( err? -- ?)
    IF 
        GetLastError 
        DUP ERROR_NO_MORE_FILES <> OVER ERROR_FILE_NOT_FOUND <> AND
        OVER ERROR_PATH_NOT_FOUND <> AND OVER ERROR_ACCESS_DENIED <> AND 
        IF THROW ELSE DROP THEN
        FALSE
    ELSE TRUE THEN ;

: ?FIND-VAR @ 0= IF ABORT" FIND-FILE variable didn't initialized." THEN ;
: ?FIND-VAR@ DUP ?FIND-VAR @ ;

EXPORT

: FIND-FILE-INIT { a u ffv -- }
    /FIND_DATA ALLOCATE ?THROW" FIND-FILE-INIT: ALLOCATE" ffv !
    a u S>ZALLOC ffv @ findMask !
    ffv @ findHandle 0!
;

: FIND-FILE { ffv -- ? }
    ffv ?FIND-VAR
    ffv @ findHandle @ ?DUP 0= 
    IF
        ffv @ DUP findMask @ ASCIIZ> ?\\?\ DROP FindFirstFileW DUP -1 <>
        IF DUP ffv @ findHandle ! THEN
        -1 =
    ELSE
        ffv @ SWAP FindNextFileW
        DUP ERROR_NO_MORE_FILES = SWAP 0= OR
    THEN
    FIND-RESULT
;

: FIND-FILE-CLOSE ( ffv -- )
\    DUP . DUP @ . CR
    DUP ?FIND-VAR
    DUP @ findHandle @ ?DUP IF FindClose ?ERR" FIND-FILE-CLOSE: FindClose" THEN
    DUP @ findMask @ ?DUP IF FREE ?THROW" FIND-FILE-CLOSE: findMask FREE" THEN
        @ FREE ?THROW" FIND-FILE-CLOSE: FREE"
;

: FOUND-FileName            ?FIND-VAR@ cFileName ASCIIZ> ;
: FOUND-AlternateFileName   ?FIND-VAR@ cAlternateFileName  ASCIIZ> ;
: FOUND-FileAttributes      ?FIND-VAR@ dwFileAttributes @ ;
: FOUND-CreationTime        ?FIND-VAR@ ftCreationTime 2@ SWAP UTC>LOCAL ;
: FOUND-LastAccessTime      ?FIND-VAR@ ftLastAccessTime  2@ SWAP UTC>LOCAL ;
: FOUND-LastWriteTime       ?FIND-VAR@ ftLastWriteTime  2@ SWAP UTC>LOCAL ;
: FOUND-FileSize            ?FIND-VAR@ nFileSizeHigh 2@ ;

WARNING @ WARNING 0!

: FILE-EXIST? { a u \ ffv -- ? }
    a u S" *" SEARCH NIP NIP 0= a u S" ?" SEARCH NIP NIP 0= AND
    IF a u FILE-EXIST?
    ELSE
        a u AT ffv FIND-FILE-INIT
        AT ffv FIND-FILE
        AT ffv FIND-FILE-CLOSE
    THEN
;
WARNING !

: EXIST? FILE-EXIST? ;

#define FILE_ATTRIBUTE_READONLY             0x00000001  
#define FILE_ATTRIBUTE_HIDDEN               0x00000002  
#define FILE_ATTRIBUTE_SYSTEM               0x00000004  
#define FILE_ATTRIBUTE_DIRECTORY            0x00000010  
\ #define FILE_ATTRIBUTE_ARCHIVE              0x00000020  
#define FILE_ATTRIBUTE_DEVICE               0x00000040  
#define FILE_ATTRIBUTE_NORMAL               0x00000080  
#define FILE_ATTRIBUTE_TEMPORARY            0x00000100  
\ #define FILE_ATTRIBUTE_SPARSE_FILE          0x00000200  
\ #define FILE_ATTRIBUTE_REPARSE_POINT        0x00000400  
#define FILE_ATTRIBUTE_COMPRESSED           0x00000800  
#define FILE_ATTRIBUTE_OFFLINE              0x00001000  
\ #define FILE_ATTRIBUTE_NOT_CONTENT_INDEXED  0x00002000  
#define FILE_ATTRIBUTE_ENCRYPTED            0x00004000  

: FOUND-HAS-ATTRIB ( attrib-mask ffv -- ? ) FOUND-FileAttributes AND 0<> ;
: FOUND-IS-DIR?     FILE_ATTRIBUTE_DIRECTORY SWAP FOUND-HAS-ATTRIB ;

PRIVATE

USER-VALUE FF-BUF
USER FF-FLAGS

0
1 CELLS  -- ffFindData
1 CELLS  -- ffBaseLen
1 CELLS  -- ffCurLen
1 CELLS  -- ffFlags
1 CELLS  -- ffXT
1 CELLS  -- ffXT-ERR
1 CELLS  -- ffLevel
1 CELLS  -- ffLastErr
MAX_PATH 8 * CHARS -- ffMask
MAX_PATH 8 * CHARS -- ffPath
CONSTANT /FF-BUF

0x001 CONSTANT FLAG-RECURSIVE
0x002 CONSTANT FLAG-TODEPTH
0x004 CONSTANT FLAG-FILESONLY
0x008 CONSTANT FLAG-EXIT
0x010 CONSTANT FLAG-CUT
0x020 CONSTANT FLAG-SKIPERRORS
0x040 CONSTANT FLAG-NO-ORDER    \ не в глубь и не в ширь, как система отдаёт, так и обрабатывать

: FF-FLAG! FF-FLAGS @ OR FF-FLAGS ! ;
: FF-FLAG0! -1 XOR FF-FLAGS @ AND FF-FLAGS ! ;
: FF-Flag! FF-BUF ffFlags @ OR FF-BUF ffFlags ! ;
: FF-Flag0! -1 XOR FF-BUF ffFlags @ AND FF-BUF ffFlags ! ;

: *.* S" *.*" ;

: ffFitMask?  ( a u -- ?)
    FF-BUF ffMask ASCIIZ> 2DUP *.* COMPARE 0= IF 2DROP S" *" THEN
\    2DUP TYPE SPACE 2OVER TYPE
    WC-COMPARE \ SPACE DUP . CR
;

: FF? FF-BUF ffFlags @ AND 0<> ;
: FF-EXIT? FLAG-EXIT FF? ;
: FF-CUT? FLAG-CUT FF? ;
: FF-DATA FF-BUF ffFindData ;
\ : FF-DATA@ FF-DATA @ ;
: FF-FRACT ( a u -- )
    PATH-SPLIT 
    FF-BUF ffMask ZPLACE
    DUP FF-BUF ffBaseLen !
    DUP FF-BUF ffCurLen !
    FF-BUF ffPath ZPLACE
;

: FF-ADD1 ( a u -- )
    FF-BUF ffPath FF-BUF ffCurLen @ EOS
    DUP S" \" ROT ZPLACE CHAR+ ZPLACE ;    \ "

: FF-ERR ( ior -- )
     DUP FF-BUF ffLastErr !
\    FF-SKIPERRORS FF?
\    IF
        FF-BUF ffXT-ERR @ ?DUP
        IF EXECUTE ELSE THROW THEN
\    ELSE THROW THEN
;

: ?FIND-NEXT-FILE  ( -- ?)
    FF-DATA ['] FIND-FILE CATCH ?DUP
    IF FF-ERR DROP FALSE THEN
;
: ?FIND-FIRST-FILE ( a u -- ?)
    FF-DATA ['] FIND-FILE-INIT CATCH ?DUP
    IF FF-ERR 2DROP DROP FALSE ELSE ?FIND-NEXT-FILE THEN
;

EXPORT

USER FF-ERROR-XT

: FOUND-FILENAME FF-BUF ffPath FF-BUF ffCurLen @ EOS CHAR+ ASCIIZ> ;
: FOUND-FULLPATH  ( -- a u )  FF-BUF ffPath ASCIIZ> ;
: FOUND-RELPATH ( -- a u )   FF-BUF ffPath FF-BUF ffBaseLen @ EOS CHAR+ ASCIIZ> ;
: FOUND-SIZE ( -- d) FF-DATA FOUND-FileSize ;
: FOUND-LEVEL FF-BUF ffLevel @ ;
: FOUND-CREATION-TIME ( -- d) FF-DATA FOUND-CreationTime ;
: FOUND-ACCESS-TIME FF-DATA FOUND-LastAccessTime ;
: FOUND-WRITE-TIME FF-DATA FOUND-LastWriteTime ;
: FOUND-ATTRIBUTES FF-DATA FOUND-FileAttributes ;
: IS-DIR? FF-DATA FOUND-IS-DIR? ;

PRIVATE

: FF-BEG ( a u -- ? )
    FF-ADD1 FF-BUF ffPath ASCIIZ> ?FIND-FIRST-FILE
    BEGIN  WHILE
        FF-DATA FOUND-FileName ( 2DUP TYPE CR) FF-ADD1
        FF-DATA FOUND-FileName S" ." COMPARE 0=
        FF-DATA FOUND-FileName S" .." COMPARE 0= OR 0=
\        IS-DIR? 0= IF FOUND-FILENAME FF-BUF ffMask ASCIIZ> WC-COMPARE AND THEN
        IF TRUE EXIT THEN
        ?FIND-NEXT-FILE
    REPEAT
    FALSE
;

: FF-NEXT ( -- ?)
    ?FIND-NEXT-FILE
    IF
        FF-DATA FOUND-FileName ( 2DUP TYPE CR) FF-ADD1
        TRUE
    ELSE FALSE THEN
;

: FF-END  FF-DATA ['] FIND-FILE-CLOSE CATCH IF DROP THEN ;

VECT FF-PASS

: FF-PASS-DIRs
    FF-EXIT? IF EXIT THEN
    *.* FF-BEG
    BEGIN WHILE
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
                FF-PASS
                -1 FF-BUF ffLevel +!
                R> FF-BUF ffCurLen !
            THEN
            FLAG-CUT FF-Flag0!
        THEN
        FF-EXIT? IF FALSE ELSE FF-NEXT THEN
    REPEAT
    FF-END
;

: FF-PASS-FILEs
    FF-EXIT? IF EXIT THEN
    FF-BUF ffMask ASCIIZ> FF-BEG
    BEGIN WHILE
        IS-DIR? 0=
        IF FOUND-FILENAME ffFitMask? IF FF-BUF ffXT @ EXECUTE THEN THEN
        FF-EXIT? IF FALSE ELSE FF-NEXT THEN
    REPEAT
    FF-END
;

:NONAME
    FF-DATA @ >R
    FLAG-TODEPTH FF?
    IF
        FF-PASS-DIRs  
        FF-PASS-FILEs
    ELSE
        FF-PASS-FILEs 
        FF-BUF ffLastErr @ 0= IF FF-PASS-DIRs THEN
        FF-BUF ffLastErr 0!
    THEN
    R> FF-DATA !
; TO FF-PASS

EXPORT

: RECURSIVE     FLAG-RECURSIVE FF-FLAG! ;
: ~RECURSIVE    FLAG-RECURSIVE FF-FLAG0! ;
: TODEPTH       FLAG-TODEPTH FF-FLAG! ;
: SKIPERRORS    FLAG-SKIPERRORS FF-FLAG! ;
: ~SKIPERRORS   FLAG-SKIPERRORS FF-FLAG0! ;
: FILESONLY     FLAG-FILESONLY FF-FLAG! ;

: FF-EXIT  FLAG-EXIT FF-Flag! RDROP ;
: FF-CUT  FLAG-CUT FF-Flag! RDROP ;

: (FOR-FILES) ( a u xt -- )
    FF-BUF >R
    /FF-BUF ALLOCATE THROW TO FF-BUF
    FF-BUF ffXT !
    FF-FLAGS @ FF-BUF ffFlags ! FF-FLAGS 0!
    FF-ERROR-XT @ FF-BUF ffXT-ERR ! FF-ERROR-XT 0!

    FF-FRACT

    0 FF-BUF ffLevel !
    FF-PASS
    FF-BUF FREE THROW
    R> TO FF-BUF
;

: FOR-FILES \ compile: ( -- )
            \ execute: ( a u --)
    POSTPONE [NONAME
; IMMEDIATE

: ;FOR-FILES
    POSTPONE NONAME]
    POSTPONE (FOR-FILES)
; IMMEDIATE

: GET-FULLPATH { a u \ a1 buf len -- a1 u1 ior }
    a u S>ZTEMP TO a1
    0 0 0 a1 GetFullPathNameW DUP ERR ?DUP IF NIP a u ROT EXIT THEN TO len
    len CHARS TEMP-ALLOC TO buf
    buf
    0 buf len a1 GetFullPathNameW DUP ERR
;

;MODULE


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
    SP@ /WIN32_FIND_DATA - SP!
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

