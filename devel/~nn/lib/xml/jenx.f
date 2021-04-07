\ $Id: jenx.f,v 1.4 2013/05/18 18:55:13 nncron38 Exp $
\ JenX.f  Leo Wong  24 May 2001 +
\ Jenny Brien's code for treating an XML file like source
\ Nicholas Nemtsev has adapted for SPF and multithreading

MODULE: JENX-MODULE
REQUIRE set-Xbuff ~nn/lib/xml/xs.f

USER tBuff
USER cBuff

EXPORT
: JenXINIT
    2 k* set-Xbuff
    tBuff 1 k* VS-ALLOC
    cBuff 2 k* VS-ALLOC
;
: JenXFREE
    free-Xbuff
    tBuff VS-FREE
    cBuff VS-FREE
;
: -tBuff  tBuff VS0! ;
: -cBuff  cBuff VS0! ;
: tBuff@ tBuff VS@ ;
: cBuff@ cBuff VS@ ;

PRIVATE

VECT doTag
VECT doContent

\ Parse string delimited by c
: till  ( c -- flag ca u )
   SOURCE NIP >IN @ - >R PARSE DUP R> = ROT ROT ;

macro NEXTLINE " WHILE REFILL 0= IF  EXIT THEN REPEAT "

\ INCLUDEing an xml file will execute this word


: get-element-name  ( <tag> -- <name> )
   skip-white 2DUP scan-white NIP - ;

\ Execute if tag is defined.
: Xtag  ( -- )
   tBuff VS@ get-element-name \ 2DUP TYPE 
   ( GET-CURRENT) CONTEXT @ SEARCH-WORDLIST IF  EXECUTE ELSE  THEN ;

' Xtag TO doTag 
' NOOP TO doContent

: scan-quote  ( ca u -- ca' u' )
   BEGIN DUP WHILE OVER C@ DUP [CHAR] ' <> SWAP [CHAR] " <> AND     \ "
   WHILE 1 /STRING REPEAT THEN ;

: AttValue  ( <tag> <AttName> -- <value> )
   2>R skip-white scan-white 2R> SEARCH 
   IF scan-quote OVER C@ >R 1 /STRING
      skip-white 2DUP R> scan
      1 /STRING
      NIP 1+ -
\      -trailing-white
        S>TEMP
      ELSE DROP 0 THEN ;

EXPORT

USER xml-version
USER xml-encoding

: tAtt ( a1 u1 -- a2 u2 ) tBuff@ 2SWAP AttValue ;

: <?xml  ( -- )
   -cBuff
   xml-version @ ?FREE
   xml-encoding @ ?FREE
   S" version"  tAtt S>ZALLOC xml-version !
   S" encoding" tAtt S>ZALLOC xml-encoding !
   BEGIN
      -tBuff BEGIN  [CHAR] > till tBuff VS+! NEXTLINE doTag
             BEGIN  [CHAR] < till cBuff VS+! NEXTLINE doContent
   AGAIN ;

: tContent cBuff@ ;
: tAttYes? ( def a u  -- ?)
    tAtt ?DUP 
    IF 2DUP UPPER
        S" YES,ON,ENABLE,TRUE" 2OVER SEARCH NIP NIP 
        IF 2DROP DROP TRUE ELSE
        S" NO,OFF,DISABLE,FALSE" 2SWAP SEARCH NIP NIP
        IF DROP FALSE THEN THEN
    ELSE DROP  THEN ;


\ Make a new wordlist the compilation wordlist and 1st in search order
\ : JenX  ( -- )
\    WORDLIST DUP SET-CURRENT >R GET-ORDER R> SWAP 1+ SET-ORDER ;
\ 
\ JenX
: XMLPARSER: MODULE: ;
: ;XMLPARSER ;MODULE ;

: JenXPARSE ( a u xt -- )
    >R
    S" <?xml" SEARCH 
    IF
        JenXINIT
        ALSO R@ EXECUTE 
        EVALUATE
        PREVIOUS
        JenXFREE
    ELSE
        2DROP
    THEN
    RDROP
;

;MODULE

