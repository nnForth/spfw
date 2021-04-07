\ $Id: httpmon.f,v 1.1 2013/03/19 18:50:36 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-03-19 20:43


VARIABLE HTTP-LIST  \ list of URL with corresponding Last-Modified
VARIABLE HTTP-SEM
: htime.txt S" etc\htime.txt" ;

: ?load-htime { \ len buf1 buf2 f -- }
    HTTP-SEM GET
    HTTP-LIST @ 0=
    IF
      htime.txt R/O OPEN-FILE-SHARED DUP 2 <>
      IF
         THROW TO f
         1024 TO len
         len CELL+ ALLOCATE THROW TO buf1
         len CELL+ ALLOCATE THROW TO buf2
         BEGIN buf1 len f READ-LINE THROW WHILE
           buf1 SWAP
           buf2 len f READ-LINE THROW DROP
           buf2 SWAP 2SWAP HTTP-LIST GLOBAL SetPropS LOCAL
         REPEAT
         DROP
         f CLOSE-FILE DROP
         buf1 ?FREE 
         buf2 ?FREE
      ELSE 2DROP THEN
    THEN
    HTTP-SEM RELEASE
;
: htime-line htime.txt FAPPEND CRLF htime.txt FAPPEND ;
: write-htime
    HTTP-SEM GET
    HTTP-LIST @ 
    IF
        htime.txt R/W CREATE-FILE-WITH-DIRS THROW CLOSE-FILE DROP
        [NONAME
            NodeValue DUP @AZ htime-line 
            CELL+ @AZ htime-line
        NONAME] HTTP-LIST DoList
    THEN
    HTTP-SEM RELEASE
;

: HTTP-CHANGED { a u -- ? }
    ?load-htime
    a u HTTP-LM 0=
    IF
        2DUP a u HTTP-LIST GetPropS COMPARE 
        IF
            HTTP-SEM GET
            2DUP a u HTTP-LIST GLOBAL SetPropS LOCAL DROP ?FREE
            HTTP-SEM RELEASE
            write-htime
            TRUE
        ELSE
            2DROP FALSE
        THEN
    ELSE 2DROP FALSE THEN
;
