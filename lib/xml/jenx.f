\ JenX.f  Leo Wong  24 May 2001 +
\ Jenny Brien's code for treating an XML file like source

S" lib/xml/compat.f" INCLUDED

S" lib/xml/XS.F" INCLUDED

2 k* set-Xbuff
CREATE tBuff cell 1 k* CHARS + ALLOT
CREATE cBuff cell 2 k* CHARS + ALLOT

: -tBuff  0 tBuff ! ;
: -cBuff  0 cBuff ! ;

DEFER doTag
DEFER doContent

\ Parse string delimited by c
: till  ( c -- flag ca u )
   SOURCE NIP >IN @ - >R PARSE DUP R> = ROT ROT ;

macro NEXTLINE " WHILE REFILL 0= IF  EXIT THEN REPEAT "

\ INCLUDEing an xml file will execute this word
: <?xml  ( -- )
   -cBuff
   BEGIN
      -tBuff BEGIN  [CHAR] > till tBuff $+! NEXTLINE doTag
             BEGIN  [CHAR] < till cBuff $+! NEXTLINE doContent
   AGAIN ;

: get-element-name  ( <tag> -- <name> )
   skip-white 2DUP scan-white NIP - ;

\ Execute if tag is defined.
: Xtag  ( -- )
   tBuff @+ get-element-name
   GET-CURRENT SEARCH-WORDLIST IF EXECUTE THEN ;

: scan-quote  ( ca u -- ca' u' )
   BEGIN DUP WHILE OVER C@ DUP [CHAR] ' <> SWAP [CHAR] " <> AND
   WHILE 1 /STRING REPEAT THEN ;

: AttValue  ( <tag> <AttName> -- <value> )
   2>R skip-white scan-white 2R> SEARCH 
   IF scan-quote OVER C@ >R 1 /STRING
      skip-white 2DUP R> scan 1 /STRING NIP 1+ - -trailing-white  
      ELSE DROP 0 THEN ;


' Xtag IS doTag 
' NOOP IS doContent

\ Make a new wordlist the compilation wordlist and 1st in search order
: JenX  ( -- )
   WORDLIST DUP SET-CURRENT >R GET-ORDER R> SWAP 1+ SET-ORDER ;

JenX
