\ $Id $
\ tools for reading XML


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

: VS0! ( v -- ) S" " ROT VS! ;

\ macro by Wil Baden
: macro  \ Usage: macro <name> <char> <words> <char>
   : CHAR PARSE  POSTPONE SLITERAL  POSTPONE EVALUATE  POSTPONE ;
   IMMEDIATE ;

: k*  ( n -- n' )  1024 * ;

USER Xbuff
USER Xpad
: set-Xbuff  ( n -- ) Xbuff OVER VS-ALLOC Xpad SWAP VS-ALLOC ;
: free-Xbuff  ( n -- ) 
    Xbuff VS-FREE 
    Xpad VS-FREE ;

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
   2DUP S" &lt;"    S= IF 2DROP [CHAR] < R> VSC+! EXIT THEN
   2DUP S" &gt;"    S= IF 2DROP [CHAR] > R> VSC+! EXIT THEN
   2DUP S" &apos;"  S= IF 2DROP [CHAR] ' R> VSC+! EXIT THEN
   2DUP S" &quot;"  S= IF 2DROP [CHAR] " R> VSC+! EXIT THEN
   2DUP S" &amp;"   S= IF 2DROP [CHAR] & R> VSC+! EXIT THEN
   OVER 2 S" &#"    S= IF #>c            R> VSC+! EXIT THEN
   \ Put "other entities" handler here?
   CR TYPE ." is an unknown entity. " R> DROP ABORT ;

\ Return decoded version of ca u 
: dents  ( ca u  -- ca1 u1 )
   Xpad DUP VS0!  >R
   BEGIN &entity WHILE R@ VS+! R@ dent REPEAT R@ VS+! 2DROP 2DROP
   R> VS@ ;
: Xtext  ( -- ca u )  Xbuff VS@ dents ;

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
