\ XL.F 0.07  Leo Wong  3 May 2001 +
\ Give a list-view of an XML file
\ Check nesting of tags; abort on failure
\ Uses cell-sized count for level, id, data

S" ~nn/lib/xml/XS.F" INCLUDED      \ String tools
S" ~nn/lib/xml/AX.F" INCLUDED      \ Application interface for XML
S" ~nn/lib/xml/XFILES.F" INCLUDED  \ File i/o
S" ~nn/lib/xml/XTAG.F" INCLUDED    \ Application interface for XML tags

\ A linked list holds the document; a stack keeps track of nesting
: link  ( -- )  0 , ;
: list  ( -- )  \ Usage: list <name>
   CREATE HERE link , ;
USER penult
: attach  ( list -- )  CELL+ ALIGN HERE SWAP 2DUP @ DUP penult ! ! ! ;
: detach  ( list -- )  CELL+ penult @ TUCK 0 SWAP ! ! ;
: add-link  ( -- )  attach link ;

VECT .data
: .list  ( list -- )  @ DUP 0= IF DROP EXIT THEN  DUP .data RECURSE ;
: -list  ( list -- )
   DUP CELL+ @ OVER <> IF DUP
   @ HERE - 0 MIN ALLOT  0 OVER ! DUP CELL+ ! ELSE DROP THEN ;
list Xlist

: stack  ( n -- )  \ Usage; n stack <name>
   CREATE  HERE ,  CELLS ALLOT ;
: push  ( x stack -- ) CELL OVER +! @ ! ;
: pop  ( stack -- x )
   DUP DUP @ = IF DROP EXIT THEN DUP @ @ cell NEGATE ROT +! ;
: -stack  ( stack -- )  DUP ! ;
1 k* stack tstack

\ Nesting
USER level  \ Controls display indentation
VECT ?etag,  \ Remember or not remember endtags
: etag,  ( a u -- )  level @ , etag , $, ;
: -etag,  ( a u -- )  2DROP Xlist detach ;

: tagName ( a u -- )
   OVER C@ [CHAR] / =
      IF 2DUP 1 /STRING tstack pop DUP >R @+ COMPARE
         IF CR Xbuff @+ TYPE
            CR R@ @+ TYPE ."  and " TYPE ."  don't match. "
         ABORT THEN R> DROP  -1 level +! ?etag,
      ELSE  level @ ,  tag , HERE tstack push $, 1 level +! THEN  ;
' tagName IS doName

: attr  ( a u -- )  Xlist add-link level @ , attribute , $, ;
' attr TO doAttr

: val  ( a u -- )  $, ;
' val TO doValue

: comm  ( a u -- )  level @ , comment , $, ;
' comm TO doComment

: pinst  ( a u -- )  level @ , pi , $, ;
' pinst TO doProcessor

: cdsinst  ( a u -- )  level @ , cds , $, ;
' cdsinst TO doCDS

: dtdinst  ( a u -- )  level @ , dtd , $, ;
' dtdinst TO doDTD

: ?content  ( a u -- )
   OVER C@ 10 = 1 AND /STRING -TRAILING 0 MAX DUP 
   IF Xlist add-link level @ , content , $, ELSE 2DROP THEN ;

\ Adjustments for empty tag
: ?tag/  ( a u -- )
   2 - CHARS + C@ [CHAR] / = 
   \ or: DUP 2 - /STRING S" />" COMPARE 0=
   IF -1 level +!  tstack pop DROP THEN ;

: ?markup  ( a u id -- ) >R Xlist add-link 2DUP R> doMarkup ?tag/  ;

: memory  ( a1 u1 a2 u2 id -- )  >R ?content  R> ?markup ;

FALSE VALUE -top
: ?ELEMENT  ( -- a u )
   -top IF S" ELEMENT" ELSE S" DOCUMENT" TRUE TO -top THEN ;

: output  ( a u -- )  >bl output ;

: ?Xtype  ( type -- )
   DUP attribute = IF 1 .. THEN
   CASE
      tag       OF    ?ELEMENT    ENDOF
      attribute OF S" ATTRIBUTE"  ENDOF
      content   OF S" CONTENT"    ENDOF
      cds       OF S" CDSECT"     ENDOF
      pi        OF S" PI"         ENDOF
      comment   OF S" COMMENT"    ENDOF
      dtd       OF S" DOCTYPE"    ENDOF
      etag      OF S" ENDTAG"     ENDOF
                >R S" **UNKNOWN**" R>
   ENDCASE output S"  = " output ;

: ?val ( xtype -- )
   @+ attribute =
      IF 1 .. S" VALUE=" output @+ CHARS + ALIGNED @+ output
      ELSE DROP THEN ;   

: .stuff  ( node -- )
   DUP 3 CELLS + @+ scan-black NIP IF
   CELL+ @+ ..  DUP >R  @+ ?Xtype  @+ output  R> ?val  eol>output
   ELSE DROP THEN ;
: .stuff-  ( node -- )  \ Don't show endtags
   DUP 2 CELLS + @ etag <> IF .stuff ELSE DROP THEN ;

: XL-defaults
   ['] etag, IS ?etag,  \ Don't remember endtags  
   ['] .stuff IS .data   \ Show entire list
; XL-defaults

' memory IS tagHandler  
: XL  ( -- )  \ Usage: XL <filename>
   Xlist -list  tstack -stack  0 level !  FALSE TO -top
   xfiles Xlist  CR .list  ?closeout ;
