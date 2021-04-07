\ XS.F 0.12  Leo Wong  28 May 2001 +
\ String words and other tools for reading XML

MARKER XS

\ Markup types
0 CONSTANT tag
1 CONSTANT etag
2 CONSTANT eetag
3 CONSTANT attribute
4 CONSTANT comment
5 CONSTANT cds
6 CONSTANT dtd
7 CONSTANT pi
8 CONSTANT content

\ macro by Wil Baden
: macro  \ Usage: macro <name> <char> <words> <char>
   : CHAR PARSE  POSTPONE SLITERAL  POSTPONE EVALUATE  POSTPONE ;
   IMMEDIATE ;

1 CELLS CONSTANT cell

: k*  ( n -- n' )  1024 * ;

\ $-words have cell-sized counts
0 VALUE Xbuff  \ Address of buffer, including scratch area Xpad
: set-Xbuff  ( n -- )  ALIGN HERE TO Xbuff  0 , CHARS ALLOT ;
: @+  ( a -- a' u )  DUP CELL+ SWAP @ ;
: $>  ( $ -- a )  @+ CHARS + ;
: neXt  ( -- a )  Xbuff $> ;
: Xpad  ( -- a )  neXt ALIGNED ;

: $allot  ( u -- )  CREATE  0 , CHARS ALLOT ;
: $place  ( ca u $ -- )  2DUP 2>R CELL+ SWAP CHARS MOVE 2R> ! ;
: $,  ( ca u -- )  ALIGN HERE OVER CHARS CELL+ ALLOT $place ;
: $+!  ( ca u $ -- )  2DUP  2>R $> SWAP CHARS MOVE  2R> +! ;
: c$+!  ( c $ -- )  DUP >R $> C! 1 R> +! ;

: scan  ( ca u c -- ca' u' )
   >R 
   BEGIN DUP WHILE OVER C@ R@ <> WHILE 1 /STRING REPEAT THEN
   R> DROP ;
: skip  ( ca u c -- ca' u' )
   >R
   BEGIN DUP WHILE OVER C@ R@ = WHILE 1 /STRING REPEAT THEN
   R> DROP ;

\ White space
: white?  ( c -- ? )  DUP 9 = OVER 13 = OR SWAP BL = OR ;
: skip-white  ( ca u -- ca1 u1 )
   BEGIN DUP WHILE OVER C@ white? WHILE 1 /STRING REPEAT THEN ;
: scan-white  ( ca u -- ca1 u1 )
   BEGIN DUP WHILE OVER C@ white? 0= WHILE 1 /STRING REPEAT THEN ;
: -trailing-white ( ca u1 -- ca u2 )
   BEGIN  DUP WHILE 1- 2DUP CHARS + C@ white? 0= UNTIL 1+ THEN ;
: >bl  ( a u -- a u )  \ Convert control characters to spaces
   2DUP 0 ?DO DUP C@ BL MAX OVER C! CHAR+ LOOP DROP ;

: S=  ( ca1 u1 ca2 u2 -- ? )  COMPARE 0= ;

\ Convert hex or decimal digits to char
: #>c  ( a u -- c )  \ Assume &#ddd; or &#xhhh;
   BASE @ >R
   2 /STRING 1-  OVER C@ [CHAR] x =
      IF 1 /STRING HEX  ELSE DECIMAL THEN  EVALUATE
   R> BASE ! ;

: 2FLIP  ( d1 d2 d3 -- d3 d2 d1 ) 2SWAP 2ROT ;
\ this will be changed to <prec> <tag> < type> <rem> <flag> | a u 0
: rtp?  ( <all> <tag+end> <end> -- <rem> <tag> <prec> ? )
   DUP >R 2>R TUCK  2>R - 2R> R@ - 2R> 2FLIP R> 0< 0= ;
: snip  ( a u c1 c2 -- <rem> <tag> <prec> )
   >R >R 2DUP R> scan 2DUP R> scan 1 /STRING rtp? ;

\ Words to decode standard XML entities: <>'"&
\ Return: remaining ca1 u1, entity ca2 u2, preceding ca u3, flag
: &entity  ( ca u -- ca1 u1 ca2 u2 ca u3 ? )
   [CHAR] & [CHAR] ; snip ;

\ Decode an entity
: dent  ( a u $ -- )
   >R
   2DUP S" &lt;"    S= IF 2DROP [CHAR] < R> c$+! EXIT THEN
   2DUP S" &gt;"    S= IF 2DROP [CHAR] > R> c$+! EXIT THEN
   2DUP S" &apos;"  S= IF 2DROP [CHAR] ' R> c$+! EXIT THEN
   2DUP S" &quot;"  S= IF 2DROP [CHAR] " R> c$+! EXIT THEN
   2DUP S" &amp;"   S= IF 2DROP [CHAR] & R> c$+! EXIT THEN
   OVER 2 S" &#"    S= IF #>c            R> c$+! EXIT THEN
   \ Put "other entities" handler here?
   CR TYPE ." is an unknown entity. " R> DROP ABORT ;

\ Return decoded version of ca u 
: dents  ( ca u  -- ca1 u1 )
   Xpad 0 OVER !  >R
   BEGIN &entity WHILE R@ $+! R@ dent REPEAT R@ $+! 2DROP 2DROP
   R> @+ ;
: Xtext  ( -- ca u )  Xbuff @+ dents ;

: ?tag  ( a u -- <r> <t> <p> id t | a u f )
   2DUP [CHAR] < scan DUP
   IF 
     OVER S" <!DOCTYPE" TUCK S= IF dtd >R
        2DUP [CHAR] [ scan DUP IF [CHAR] ] scan ELSE 2DROP 2DUP THEN 
        S" >" ELSE
     OVER S" <!--" TUCK S= IF comment >R 2DUP S" -->" ELSE
     OVER S" <?" TUCK S= IF pi >R 2DUP S" ?>" ELSE
     OVER S" <![CDATA[" TUCK S= IF cds >R 2DUP S" ]]>" ELSE
          tag >R  2DUP S" >"
     THEN THEN THEN THEN DUP >R SEARCH
         IF R> /STRING rtp? R> SWAP
         ELSE 2R> 2DROP 2DROP 2DROP FALSE THEN
   ELSE 2DROP FALSE THEN ;
