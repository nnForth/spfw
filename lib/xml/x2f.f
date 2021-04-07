\ X2F.F 0.10  Leo Wong  3 May 2001 +
\ Compile and run Forth XML source code
\ Tags as used in example file Hello.xml

S" compat.f" INCLUDED

S" XS.F" INCLUDED      \ String tools
S" AX.F" INCLUDED      \ Application interface for XML
S" XFILES.F" INCLUDED  \ File input in lines

2 k* $allot defpad  \ Max definition size

0 VALUE Forthing
0 VALUE defining 
: >forth  ( a u -- )  2DROP TRUE TO Forthing ;
: forth>  ( a u -- )  2DUP output >bl EVALUATE  FALSE TO Forthing ;
: >colon  ( a u -- )  TRUE TO defining defpad $place ;
: colon>  ( a u -- )
   defpad $+! defpad @+ 2DUP output >bl EVALUATE  FALSE TO defining ;

macro [< " >R 2OVER"
macro >] " S= R> SWAP OF"

: output  ( -- )  skip-white 1 .. output ;

: ?forth  ( a u -- )
   defining IF defpad $+! ELSE
   Forthing IF 2DUP output >bl EVALUATE  ELSE -TRAILING
               DUP IF  S" \ " output output ELSE 2DROP THEN
            THEN THEN ;

: ForthSource  ( <tag> <preceding> id -- )
   DROP TRUE CASE
   \   if tag =         do:
   [< S" <Forth>"    >] >forth  ENDOF
   [< S" </Forth>"   >] forth>  ENDOF
   [< S" <colon>"    >] >colon  ENDOF
   [< S" </colon>"   >] colon>  ENDOF
   \                  else:
                        ROT ROT ?forth
   ENDCASE 2DROP ;

' ForthSource IS tagHandler  

: x2f  ( -- )  \ Usage: x2f <file1> [<file2]
   FALSE TO Forthing  FALSE TO defining  xfiles ?closeout ;
