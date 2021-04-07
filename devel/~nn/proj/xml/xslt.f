REQUIRE get-string ~nn/lib/string.f
REQUIRE [[ ~yz/lib/automate.f   \ ]]
REQUIRE { ~nn/lib/locals.f


0 VALUE root
0 VALUE xml
0 VALUE xsl

VARIABLE filename.xml
VARIABLE filename.xsl
VARIABLE filename.res

: SET-CL
  GetCommandLineW ASCIIZ> S>TEMP SOURCE!
  get-string 2DROP
; 

: main
 SET-CL
 get-string S>ZALLOC filename.xml !
 get-string S>ZALLOC filename.xsl !
 S" " SOURCE!
\ get-string S>ZALLOC filename.res !
 ComInit DROP

 Z" MSXML2.DOMDocument" CreateObject ?AUERROR TO xml
 Z" MSXML2.DOMDocument" CreateObject ?AUERROR TO xsl

 xml [[ load ( filename.xml @ _str ) ]]
 xsl [[ load ( filename.xsl @ _str ) ]]
 xsl [[ documentElement ]] TO root
 xml [[ transformNode ( root OBJECT ) ]] ASCIIZ> TYPE CR
xml release
xsl release

ComDestroy 
BYE
;

' main TO <MAIN>
0 MAINX !
FALSE TO SPF-INIT?
' NOOP ' OPTIONS JMP ( for SPF4)

CR .( End of building.) CR

S" xslt.exe" SAVE
BYE
