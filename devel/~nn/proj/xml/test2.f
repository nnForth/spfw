REQUIRE [[ ~yz/lib/automate.f   \ ]]
REQUIRE { ~nn/lib/locals.f


0 VALUE doc
0 VALUE root
0 VALUE item
0 VALUE nodeList
0 VALUE xml
0 VALUE xsl

: test2

 ComInit DROP

 " MSXML2.DOMDocument" CreateObject  IF ." Не могу запустить объект MSXML2.DOMDocument" CR BYE THEN TO xml
 " MSXML2.DOMDocument" CreateObject  IF ." Не могу запустить объект MSXML2.DOMDocument" CR BYE THEN TO xsl

 xml [[ load ( " E:\\home\\src\\spfw\\devel\\~nn\\proj\\xml\\test.xml" ) ]]
 xsl [[ load ( " E:\\home\\src\\spfw\\devel\\~nn\\proj\\xml\\test.xsl" ) ]]
 xsl [[ documentElement ]] TO root
 xml [[ transformNode ( root OBJECT ) ]] ASCIIZ> TYPE CR
xml release
xsl release

ComDestroy ;


CREATE xml-file Z" E:/home/src/spfw/devel/~nn/proj/xml/test.xml" Z",
CREATE xsl-file Z" E:/home/src/spfw/devel/~nn/proj/xml/test.xsl" Z",

: test

 ComInit DROP

 " MSXML2.DOMDocument" CreateObject  IF ." Не могу запустить объект MSXML2.DOMDocument" CR BYE THEN TO xml
 " MSXML2.DOMDocument" CreateObject  IF ." Не могу запустить объект MSXML2.DOMDocument" CR BYE THEN TO xsl

 xml [[ load ( Z" E:/home/src/spfw/devel/~nn/proj/xml/test.xml" _str ) ]]
 xsl [[ load ( xsl-file _str ) ]]
 xsl [[ documentElement ]] TO root
 xml [[ transformNode ( root OBJECT ) ]] ASCIIZ> TYPE CR
xml release
xsl release

ComDestroy ;


test

BYE


