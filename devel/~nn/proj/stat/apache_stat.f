\ $Id: apache_stat.f,v 1.1 2010/03/09 15:16:19 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2009-12-25 10:58

REQUIRE SetProp ~nn/lib/lisp.f

VARIABLE input-filename
: -i get-string S>ZALLOC input-filename ! ;

0 VALUE fh
VARIABLE site-list
: sum-sites
    input-filename @AZ R/O OPEN-FILE-SHARED THROW TO fh
    BEGIN PAD 256 fh READ-LINE THROW WHILE
        PAD SWAP 
        <TIB
            get-string
            get-num ?DUP
            IF
                2DUP site-list GetPropS
                ?DUP IF 

            ELSE 2DROP THEN
        TIB>
    REPEAT
    DROP
;


