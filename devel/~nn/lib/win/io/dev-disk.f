\ $Id: dev-disk.f,v 1.1 2013/10/07 16:53:29 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-07-05 10:15

REQUIRE DEVICE-CLASS ~nn/lib/win/io/dev.f
REQUIRE CREATE-DIR ~nn/lib/win/io/file.f
REQUIRE SetFileSA ~nn/lib/win/sec/file.f
REQUIRE FILES ~nn/lib/win/io/files.f

[IFNDEF] SetLastError WINAPI: SetLastError kernel32.dll [THEN]
\ [IFNDEF] GetFileTime WINAPI: GetFileTime KERNEL32.DLL [THEN]
\ [IFNDEF] SetFileTime WINAPI: SetFileTime KERNEL32.DLL [THEN]

[IFNDEF] OPEN-DIRECTORY
: OPEN-DIRECTORY ( c-addr u fam -- fileid ior )
  >R ?\\?\ DROP >R 
  0 FILE_ATTRIBUTE_ARCHIVE FILE_FLAG_BACKUP_SEMANTICS OR ( template attrs )
  OPEN_EXISTING
  SA ( secur )
  3 ( share )  
  \ GENERIC_READ  GENERIC_WRITE OR ( access=fam )
  R> R> SWAP ( fam filename ) 
  CreateFileW DUP -1 = IF GetLastError ELSE 0 THEN
;
[THEN]

{{ FILE-MODULE
CLASS: DEVICE-DISK <SUPER DEVICE-CLASS
    var vVSFullPath
    CONSTR: init init vVSFullPath 1024 VS-ALLOC  ;
    VM: FullPath ( a u -- a1 u1 ) 
        vDeviceId @AZ vVSFullPath VS!
        vVSFullPath VS+!
        vVSFullPath VS@ ;
        
    VM: IsConnected vDeviceId @AZ FILE-EXIST? ;
    VM: Files FullPath FILES ;
    VM: CreateFile { a u fam -- h ior } a u FullPath fam CREATE-FILE-SHARED ;
    VM: IsDir ( a u -- ? ) FullPath GET-FILE-ATTRIBUTES 0= IF FILE_ATTRIBUTE_DIRECTORY AND 0<> ELSE DROP FALSE THEN ;
    VM: OpenFile { a u fam -- h ior }
        a u IsDir
        IF a u FullPath fam OPEN-DIRECTORY
        ELSE a u FullPath fam OPEN-FILE-SHARED THEN
    ;
    VM: CloseFile ( h -- ior ) CLOSE-FILE ;
    VM: DeleteFile ( a u -- ior )  FullPath DELETE-FILE ;
    VM: CreateDir ( a u -- ior)    FullPath CREATE-DIR ;
    VM: CreateDirs ( a u -- ior )  FullPath CREATE-DIRS ;
    VM: GetCreationTime ( a u -- d ior ) FullPath CREATION-TIME-OF-FILE ;
    VM: GetWriteTime ( a u -- d ior )    FullPath WRITE-TIME-OF-FILE ;
    VM: SetCreationTime ( d a u -- ior ) FullPath SET-CREATION-TIME ;
    VM: SetWriteTime ( d a u -- ior )    FullPath SET-WRITE-TIME ;
    VM: GetTime ( h -- dw dc ior ) >R 0 0 SP@ >R 0 0 SP@ R> 0 ROT R> GetFileTime ERR ;
    VM: SetTime ( dw dc h -- ior ) >R SP@ DUP 2 CELLS + 0 ROT R> SetFileTime ERR >R 2DROP 2DROP R> ;
	VM: GetAttributes ( a u -- n ior ) FullPath DROP GetFileAttributesW DUP INVALID_FILE_ATTRIBUTES <> ERR ;
	VM: SetAttributes ( n a u -- ior ) FullPath DROP SetFileAttributesW ERR ;
    VM: SetSize ( d a u -- ior ) FullPath ( ... ) ;
    VM: WriteFile ( buf len h -- ior ) WRITE-FILE ;
    VM: ReadFile ( buf len h -- len1 ior ) READ-FILE ;
    VM: GetSA ( a u -- sa ior ) FullPath 0 SetLastError DROP GetFileSA ;
    VM: SetSA ( sa a u --  ior ) FullPath ROT SetFileSA ;
    VM: FileExist ( a u -- ? ) FullPath FILE-EXIST? ;
;CLASS
}}

\EOF

: test { \ * DEVICE-DISK dd h -- }
    S" C:\" DEVICE-DISK NEW TO dd
    ." GetSA=" S" home\src\spfw\devel\~nn\lib\win\io\find.f" dd GetSA . CR
    ." IsDir=" S" \home\src\spfw\devel\~nn\lib\win\io\find.f" dd IsDir . CR
    ." IsDir=" S" \home\src\spfw\devel\~nn\lib\win\io" dd IsDir . CR \ "
    ." Time  of '" S" \home\src\spfw\devel\~nn\lib\win\io" 2DUP TYPE ." ' " CR R/O dd OpenFile THROW TO h
    h dd GetTime THROW SWAP FT. SWAP FT. CR  h dd CloseFile THROW
    S" \home\src\spfw\devel\~nn\lib\win\io"  R/O dd OpenFile THROW TO h h dd GetTime THROW h dd CloseFile THROW 
    S" \home\src\spfw\devel\~nn\lib\win\sec" R/W dd OpenFile THROW TO h h dd SetTime THROW h dd CloseFile THROW
    ." Time  of '" S" \home\src\spfw\devel\~nn\lib\win\sec" 2DUP TYPE ." ' " CR R/O dd OpenFile THROW TO h
    h dd GetTime THROW SWAP FT. SWAP FT. CR  h dd CloseFile THROW
    ." Attribs=" S" \home\src\spfw\devel\~nn\lib\win\io\find.f" 2DUP TYPE dd GetAttributes THROW . CR
    ." Attribs=" S" \home\src\spfw\devel\~nn\lib\win\io" 2DUP TYPE        dd GetAttributes THROW . CR
;

test

