\ $Id: msxml.f,v 1.4 2013/03/07 13:26:02 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2006-11-15 15:32

REQUIRE [[ ~yz/lib/automate.f   \ ]]
REQUIRE [NONAME ~nn/lib/tools.f

 
: XSLT-FILE { a1 u1 a2 u2 \ xml xsl root -- a3 u3 ior }
  ?ComInit 
  Z" MSXML2.DOMDocument" CreateObject ?DUP IF S" " EXIT THEN TO xml
  Z" MSXML2.DOMDocument" CreateObject ?DUP IF S" " EXIT THEN TO xsl
  [NONAME
  xml [[ load ( a1 u1 S>ZTEMP _str ) ]] 
  xsl [[ load ( a2 u2 S>ZTEMP _str ) ]]
  xsl [[ documentElement ]] TO root
  xml [[ transformNode ( root OBJECT ) ]] 
  NONAME] CATCH ?DUP
  IF S" " ROT 
  ELSE ASCIIZ> S>TEMP 0 THEN
;

: test
S" E:/home/src/spfw/devel/~nn/proj/xml/test.xml" 
S" E:/home/src/spfw/devel/~nn/proj/xml/test.xsl" XSLT-FILE . TYPE
;
test
