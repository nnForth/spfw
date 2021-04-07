\ $Id: io.f,v 1.3 2007/07/11 13:35:01 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2007-07-09 21:28

REQUIRE RAPI-INIT ~nn/lib/ce/rapi.f

WINAPI: CeCopyFile      RAPI.DLL
WINAPI: CeCreateFile    RAPI.DLL
WINAPI: CeCloseHandle   RAPI.DLL
WINAPI: CeDeleteFile    RAPI.DLL
WINAPI: CeSetFilePointer RAPI.DLL
WINAPI: CeGetFileSize   RAPI.DLL
WINAPI: CeReadFile      RAPI.DLL
WINAPI: CeWriteFile     RAPI.DLL
WINAPI: CeSetEndOfFile  RAPI.DLL
WINAPI: CeGetFileAttributes  RAPI.DLL


: CE-CLOSE-FILE ( fileid -- ior ) \ 94 FILE
  ?RAPI-INIT ?DUP IF NIP EXIT THEN
\ Закрыть файл, заданный fileid.
\ ior - определенный реализацией код результата ввода/вывода.
  CeCloseHandle RAPI-ERR
;

: CE-CREATE-FILE ( c-addr u fam -- fileid ior ) \ 94 FILE
\ Создать файл с именем, заданным c-addr u, и открыть его в соответствии
\ с методом доступа fam. Смысл значения fam определен реализацией.
\ Если файл с таким именем уже существует, создать его заново как
\ пустой файл.
\ Если файл был успешно создан и открыт, ior нуль, fileid его идентификатор,
\ и указатель чтения/записи установлен на начало файла.
\ Иначе ior - определенный реализацией код результата ввода/вывода,
\ и fileid неопределен.
  ?RAPI-INIT ?DUP IF NIP NIP NIP 0 SWAP EXIT THEN

  SWAP DROP SWAP >R >R
  0 FILE_ATTRIBUTE_ARCHIVE ( template attrs )
  CREATE_ALWAYS
  0 ( secur )
  0 ( share )  
  R> ( access=fam )
  R> ( filename )
  CeCreateFile DUP -1 = IF CeGetLastError ELSE 0 THEN
;

: CE-CREATE-FILE-SHARED ( c-addr u fam -- fileid ior )
  ?RAPI-INIT ?DUP IF NIP NIP NIP 0 SWAP EXIT THEN

  SWAP DROP SWAP >R >R
  0 FILE_ATTRIBUTE_ARCHIVE ( template attrs )
  CREATE_ALWAYS
  0 ( secur )
  3 ( share )  
  R> ( access=fam )
  R> ( filename )
  CeCreateFile DUP -1 = IF CeGetLastError ELSE 0 THEN
;

: CE-OPEN-FILE-SHARED ( c-addr u fam -- fileid ior )
  ?RAPI-INIT ?DUP IF NIP NIP NIP 0 SWAP EXIT THEN
  SWAP DROP SWAP >R >R
  0 FILE_ATTRIBUTE_ARCHIVE ( template attrs )
  OPEN_EXISTING
  0 ( secur )
  3 ( share )  
  R> ( access=fam )
  R> ( filename )
  CeCreateFile DUP -1 = IF CeGetLastError ELSE 0 THEN
;

: CE-DELETE-FILE ( c-addr u -- ior ) \ 94 FILE
\ Удалить файл с именем, заданным строкой c-addr u.
\ ior - определенный реализацией код результата ввода/вывода.
  ?RAPI-INIT ?DUP IF NIP NIP EXIT THEN
  DROP CeDeleteFile RAPI-ERR
;

: CE-FILE-POSITION ( fileid -- ud ior ) \ 94 FILE
\ ud - текущая позиция в файле, идентифицируемом fileid.
\ ior - определенный реализацией код результата ввода/вывода.
\ ud неопределен, если ior не ноль.
  ?RAPI-INIT ?DUP IF NIP 0 0 ROT EXIT THEN
  >R FILE_CURRENT lpDistanceToMoveHigh DUP 0! 0 R>
  CeSetFilePointer
  DUP -1 = IF CeGetLastError ELSE 0 THEN
  lpDistanceToMoveHigh @ SWAP
;

: CE-FILE-SIZE ( fileid -- ud ior ) \ 94 FILE
\ ud - размер в символах файла, идентифицируемом fileid.
\ ior - определенный реализацией код результата ввода/вывода.
\ Эта операция не влияет на значение, возвращаемое FILE-POSITION.
\ ud неопределен, если ior не ноль.
  ?RAPI-INIT ?DUP IF NIP 0 0 ROT EXIT THEN
  lpDistanceToMoveHigh SWAP
  CeGetFileSize
  DUP -1 = IF CeGetLastError ELSE 0 THEN
  lpDistanceToMoveHigh @ SWAP
;

: CE-OPEN-FILE ( c-addr u fam -- fileid ior ) \ 94 FILE
\ Открыть файл с именем, заданным строкой c-addr u, с методом доступа fam.
\ Смысл значения fam определен реализацией.
\ Если файл успешно открыт, ior ноль, fileid его идентификатор, и файл
\ позиционирован на начало.
\ Иначе ior - определенный реализацией код результата ввода/вывода,
\ и fileid неопределен.
  ?RAPI-INIT ?DUP IF NIP NIP NIP 0 SWAP EXIT THEN
  SWAP DROP SWAP >R >R
  0 FILE_ATTRIBUTE_ARCHIVE ( template attrs )
  OPEN_EXISTING
  0 ( secur )
  0 ( share )  
  R> ( access=fam )
  R> ( filename )
  CeCreateFile DUP -1 = IF CeGetLastError ELSE 0 THEN
;

: CE-READ-FILE ( c-addr u1 fileid -- u2 ior ) \ 94 FILE
\ Прочесть u1 символов в c-addr из текущей позиции файла,
\ идентифицируемого fileid.
\ Если u1 символов прочитано без исключений, ior ноль и u2 равен u1.
\ Если конец файла достигнут до прочтения u1 символов, ior ноль
\ и u2 - количество реально прочитанных символов.
\ Если операция производится когда значение, возвращаемое
\ FILE-POSITION равно значению, возвращаемому FILE-SIZE для файла
\ идентифицируемого fileid, ior и u2 нули.
\ Если возникла исключительная ситуация, то ior - определенный реализацией
\ код результата ввода/вывода, и u2 - количество нормально переданных в
\ c-addr символов.
\ Неопределенная ситуация возникает, если операция выполняется, когда
\ значение, возвращаемое FILE-POSITION больше чем значение, возвращаемое
\ FILE-SIZE для файла, идентифицируемого fileid, или требуемая операция
\ пытается прочесть незаписанную часть файла.
\ После завершения операции FILE-POSITION возвратит следующую позицию
\ в файле после последнего прочитанного символа.
  ?RAPI-INIT ?DUP IF NIP NIP NIP 0 SWAP EXIT THEN
  >R >R >R
  0 lpNumberOfBytesRead R> R> SWAP R>
  CeReadFile RAPI-ERR
  lpNumberOfBytesRead @ SWAP
;

: CE-REPOSITION-FILE ( ud fileid -- ior ) \ 94 FILE
\ Перепозиционировать файл, идентифицируемый fileid, на ud.
\ ior - определенный реализацией код результата ввода-вывода.
\ Неопределенная ситуация возникает, если позиционируется вне
\ его границ.
\ После завершения операции FILE-POSITION возвращает значение ud.
  ?RAPI-INIT ?DUP IF NIP NIP EXIT THEN
  >R lpDistanceToMoveHigh ! FILE_BEGIN lpDistanceToMoveHigh ROT R>
  CeSetFilePointer
  -1 = IF CeGetLastError ELSE 0 THEN
;

: CE-WRITE-FILE ( c-addr u fileid -- ior ) \ 94 FILE
\ Записать u символов из c-addr в файл, идентифицируемый fileid,
\ в текущую позицию.
\ ior - определенный реализацией код результата ввода-вывода.
\ После завершения операции FILE-POSITION возвращает следующую
\ позицию в файле за последним записанным в файл символом, и
\ FILE-SIZE возвращает значение большее или равное значению,
\ возвращаемому FILE-POSITION.
  ?RAPI-INIT ?DUP IF NIP NIP NIP EXIT THEN
  OVER >R
  >R >R >R
  0 lpNumberOfBytesWritten R> R> SWAP R>
  CeWriteFile RAPI-ERR ( ior )
  ?DUP IF RDROP EXIT THEN
  lpNumberOfBytesWritten @ R> <>
  ( если записалось не столько, сколько требовалось, то тоже ошибка )
;

: CE-RESIZE-FILE ( ud fileid -- ior ) \ 94 FILE
\ Установить размер файла, идентифицируемого fileid, равным ud.
\ ior - определенный реализацией код результата ввода-вывода.
\ Если результирующий файл становится больше, чем до операции,
\ часть файла, добавляемая в результате операции, может быть
\ не записана.
\ После завершения операции FILE-SIZE возвращает значение ud
\ и FILE-POSITION возвращает неопределенное значение.
  ?RAPI-INIT ?DUP IF NIP NIP EXIT THEN
  DUP >R CE-REPOSITION-FILE  ?DUP IF R> DROP EXIT THEN
  R> CeSetEndOfFile RAPI-ERR
;

: CE-GET-FILE-ATTRIBUTES ( a u -- attrs ior)
    ?RAPI-INIT ?DUP IF NIP NIP 0 SWAP EXIT THEN
    DROP CeGetFileAttributes DUP 0xFFFFFFFF <> RAPI-ERR
;


DECIMAL

: CE-FILE-EXIST ( a u -- ? ior )
    CE-GET-FILE-ATTRIBUTES NIP DUP 0= SWAP
;

: CE-FILE-EXIST? CE-FILE-EXIST DROP ;

: CE->EOF ( h --)  >R  R@ CE-FILE-SIZE THROW  R> CE-REPOSITION-FILE THROW ;

