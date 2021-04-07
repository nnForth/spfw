USER <MODULE-PATH>
USER CURFILE

: PATH-SEPARATOR? ( c -- flag )
  DUP [CHAR] \ = SWAP [CHAR] / = OR
;

: CUT-NAME-FROM-PATH ( a u -- a u1 )
\ из строки "path\name" выделить строку "path\"
  OVER SWAP EOS
  BEGIN 2DUP <> WHILE DUP C@ PATH-SEPARATOR? 0= WHILE CHAR- REPEAT CHAR+ THEN
  DUP 0!
  OVER - CHAR/
;

: ModuleName ( -- addr u )
  <MODULE-PATH> @ 0= IF 1024 ALLOCATE THROW <MODULE-PATH> ! THEN
  1024 <MODULE-PATH> @ 0 GetModuleFileNameW
  <MODULE-PATH> @ SWAP
;

: ModuleDirName ( -- addr u )
  ModuleName CUT-NAME-FROM-PATH
;

: +ModuleDirName ( addr u -- addr2 u2 )
  2>R
  ModuleDirName 2DUP EOS
  2R> DUP >R ROT SWAP 1+ CMOVE 
  R> +
;

: +LibraryDirName ( addr u -- addr2 u2 )
\ Добавить addr u к полный_путь_приложения+devel\
  2>R
  ModuleDirName 2DUP EOS
  S" devel\" ROT SWAP CMOVE          \ "
  6 + 2DUP EOS
  2R> DUP >R ROT SWAP 1+ CMOVE 
  R> +
;
: SOURCE-NAME ( -- a u )
  CURFILE @ DUP IF ASCIIZ> ELSE 0 THEN
;

