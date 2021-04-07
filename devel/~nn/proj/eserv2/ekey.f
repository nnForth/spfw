\ $Id: ekey.f,v 1.2 2008/12/22 15:55:26 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2008-03-26 16:26

REQUIRE debase64 ~nn/lib/encrypt/base64.f
REQUIRE FILE ~nn/lib/subst.f
REQUIRE FWRITE ~nn/lib/win/io/file.f

: ekey-path     S" E:\tmp\eserv2\e.key" ;
: ekey-path-txt S" e:\tmp\eserv2\e.key.txt" ;
: ekey-path-out S" e:\tmp\eserv2\e.key.out" ;

VARIABLE mypad
: MYPAD  mypad @ ?DUP 0= IF 10240 ALLOCATE THROW DUP mypad ! THEN ;
VARIABLE mypad2
: MYPAD2  mypad2 @ ?DUP 0= IF 10240 ALLOCATE THROW DUP mypad2 ! THEN ;

: 1decode  ekey-path FILE MYPAD debase64 ;

: .1decode
    64offset . CR
    1decode DROP 20 DUMP CR
;

: ndecode
    64 0 DO
        I TO 64offset
        .1decode
        KEY 27 = IF UNLOOP EXIT THEN
    LOOP
;

: ekey-decode
    32 TO 64offset
    1decode
    ekey-path-txt FWRITE
;

: ekey-encode
    32 TO 64offset
    MYPAD2 1024 ekey-path-txt FREAD MYPAD base64
\   DUMP
    >ANSITEMP 
    ekey-path-out FWRITE
;

\ ekey-encode
ekey-decode
BYE
