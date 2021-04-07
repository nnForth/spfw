REQUIRE XMLPARSER: ~nn/lib/xml/jenx.f
\ REQUIRE FILE ~nn/lib/string.f

XMLPARSER: mailXML
: first  -cBuff ;
: /first  cBuff@ CR TYPE SPACE  -cBuff ;
: /last   cBuff@ TYPE SPACE  -cBuff ;
: email   S" addr" tAtt TYPE ;
: name -cBuff ;
: /name cBuff@ ?DUP IF CR ." name=" TYPE CR ELSE DROP THEN -cBuff ;
;XMLPARSER

: test
    \ S" ../../../../lib/xml/les.xml" 
    S" les.xml"
    ['] FILE CATCH ?DUP IF ." file not found" 2DROP EXIT THEN
    \ 2DUP TYPE CR
    ['] mailXML JenXPARSE
;

test

\EOF

USER v1 v1 100 VS-ALLOC
S" hello, friend!" v1 VS!
: v1? v1 @ 3 CELLS DUMP CR v1 VS@ TYPE CR ;
v1?
S" and we are fools" v1 VS+!
v1?
S" and we are fools" v1 VS+!
S" and we are fools" v1 VS+!
S" and we are fools" v1 VS+!
S" and we are fools" v1 VS+!
S" and we are fools" v1 VS+!
v1?
