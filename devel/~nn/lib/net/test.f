\ $Id: test.f,v 1.1 2013/02/12 03:15:47 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-02-11 18:53

../subst.f

CP_OEM OUTPUT-ENCODING !
CP_UTF8 INPUT-ENCODING !
: test
    S" test.txt" FILE
    
    BEGIN SREAD-LINE WHILE
        2DUP . . 2DUP TYPE CR
        PAD 0 0 UNICODE> . .
    REPEAT
;

test
