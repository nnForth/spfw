\ XTAG.F 0.04  Leo Wong  1 May 2001 +
\ Parses an XML tag
\ DEFERs: doName doAttr doValue doDTD doProcessor doComment doCDS
\ Uses: XS.F

DEFER doName  ( a u -- )
DEFER doAttr  ( a u -- )
DEFER doValue ( a u -- )
DEFER doDTD   ( a u -- )
DEFER doProcessor  ( a u -- )
DEFER doComment  ( a u -- )
DEFER doCDS

: scan-black  ( ca u -- ca1 u1 )
   BEGIN DUP WHILE OVER C@ BL 1+ U< WHILE 1 /STRING REPEAT THEN ;
: scan-quote  ( ca u -- ca1 u1 )
   BEGIN DUP WHILE OVER C@ DUP [CHAR] ' <> SWAP [CHAR] " <> AND
   WHILE 1 /STRING REPEAT THEN ;
: get-tag-name  ( a u -- a1 u1 a2 u2 )
   scan-black 2DUP 2>R scan-white DUP 2R> ROT -
   scan-black 2DUP 1- CHARS + C@ [CHAR] > = IF 1- THEN ;
: get-attribute-name ( a u -- a1 u1 a2 u2 )
   scan-black 2DUP 2>R  [CHAR] = scan DUP 2R> ROT - ;
: get-attribute-value  ( a u -- a1 u1 a2 u2 )
   scan-black scan-quote
   OVER C@ >R 1 /STRING scan-black 2DUP R@ scan 1 /STRING R> DROP
   2SWAP 2 PICK - 1- -trailing-white dents ;
: get-attribute  ( a u -- a1 u1 )
   get-attribute-name  doAttr  get-attribute-value doValue ;

: doTag  ( a u -- )
   1 /STRING get-tag-name doName
\      OVER C@ [CHAR] / = IF ." endtag" else ." starttag" then
   DUP IF
   BEGIN skip-white DUP
   WHILE OVER C@ DUP  [CHAR] > <> SWAP [CHAR] / <> AND
   WHILE get-attribute REPEAT THEN THEN 2DROP ;

: doMarkup  ( tag u id -- ) 
   CASE
      tag     OF doTag       ENDOF
      comment OF doComment   ENDOF
      pi      OF doProcessor ENDOF
      dtd     OF doDTD       ENDOF
      cds     OF doCDS       ENDOF
                 CR ." unknown tag"
   ENDCASE ;
