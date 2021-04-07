\ $Id: volueme.f,v 1.1 2012/11/29 19:10:33 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2012-11-29 16:56

REQUIRE EVAL-SUBST ~nn/lib/subst.f

WINAPI: GetVolumeInformationW kernel32.dll

\ BOOL GetVolumeInformation(
\   LPCTSTR lpRootPathName,           // root directory
\   LPTSTR lpVolumeNameBuffer,        // volume name buffer
\   DWORD nVolumeNameSize,            // length of name buffer
\   LPDWORD lpVolumeSerialNumber,     // volume serial number
\   LPDWORD lpMaximumComponentLength, // maximum file name length
\   LPDWORD lpFileSystemFlags,        // file system options
\   LPTSTR lpFileSystemNameBuffer,    // file system name buffer
\   DWORD nFileSystemNameSize         // length of file system name buffer
\ );

: GetVolID { letter \ name serial maxlen flags -- serial_number }
    AT letter 1 S" %1 esPICKS%:\" EVAL-SUBST 2DUP TYPE CR DROP TO name   \ "
\    0xFF AND 0x005C3A00 OR TO name
    0 0
    AT flags
    AT maxlen
    AT serial
    0 0
    name 
    GetVolumeInformationW
    IF serial ELSE 0 THEN
;

: GET-VOL-ID ( letter -- a u)
    BASE @ >R HEX 
    GetVolID 0 <# #S #> 
    EVAL-SUBST
    R> BASE !
;

: GET-VOL-NAME { letter \ name volume-name-size volume-name serial maxlen flags -- a u}
    33 DUP TO volume-name-size ALLOCATE THROW TO volume-name
    letter 0xFF AND 0x005C3A00 OR TO name
    0 0
    AT flags
    AT maxlen
    AT serial
    volume-name-size volume-name
    AT name 
    GetVolumeInformationW
    IF volume-name ASCIIZ> ELSE S" " THEN
;

