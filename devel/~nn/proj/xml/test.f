REQUIRE [[ ~yz/lib/automate.f   \ ]]
REQUIRE { ~nn/lib/locals.f


0 VALUE doc
0 VALUE root
0 VALUE item
0 VALUE nodeList

: test

 ComInit DROP

 " MSXML2.DOMDocument" CreateObject
 IF " Не могу запустить объект MSXML2.DOMDocument30" .ansiz CR
    .lerr
    BYE THEN
 TO doc
 doc [[ load ( " E:\\home\\src\\spfw\\devel\\~nn\\proj\\xml\\test.xml" ) ]]
 doc [[ documentElement ]] TO root

 root [[ childNodes item ( 1 ) xml ]] ASCIIZ> TYPE CR
 doc [[ getElementsByTagName ( " Sender" ) ]] TO nodeList
 nodeList [[ length ]] 0 
 DO
    nodeList [[ nextNode xml ]] ASCIIZ> TYPE CR
 LOOP

doc release

ComDestroy ;

test

BYE
