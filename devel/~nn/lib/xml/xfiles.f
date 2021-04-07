\ XFILES.F 0.03  Leo Wong  1 May 2001 +
\ Line input of XML files
\ Output to display or <file2>
\ Uses: XS.f AX.f

\ S" XS.f" INCLUDED
\ S" AX.f" INCLUDED

 1 k* VALUE Xin  \ Max length of input line
10 k* set-Xbuff

10 CONSTANT eol
: eol!  ( -- )  eol Xbuff c$+! ;

\ From string ca u return first word ca2 u2 and remaining string ca1 u1
: word>  ( ca u -- ca1 u1 ca2 u2 )
   BL skip 2DUP 2>R BL scan DUP 2R> ROT - ;

\ Return space delimited arguments
: args  ( ca u -- ca1 u1 ... can un n )
   DUP 0< >R -TRAILING DUP 0= R> OR
   IF ." Usage: XFILES <file1> [file2]"  2DROP ABORT THEN
   0 >R BEGIN DUP WHILE word> 2SWAP R> 1+ >R REPEAT 2DROP R> ;
 
0 VALUE outfile

DEFER >output
: >file  ( a u -- )  outfile WRITE-FILE THROW ;

DEFER eol>output
: "cr"  CR ;
: "wl"  Xbuff 0 outfile WRITE-LINE THROW ;

: line>  ( ca u -- ca2 u2 ca u' )  2DUP 2>R eol scan DUP 2R> ROT - ;
: output ( ca u -- )
   BEGIN DUP WHILE line> >output
      DUP IF OVER C@ eol = IF eol>output 1 /STRING THEN THEN
   REPEAT 2DROP ;

: ..  ( n -- )  2* 0 ?DO S"  " output LOOP ;
5 k* set-Xbuff
 
: ?closeout  ( -- )  outfile ?DUP IF CLOSE-FILE THROW THEN ;

: S>S0 ( a u -- a u ) 2DUP + 0 SWAP C! ;
: xfiles  ( -- )  \ Usage: xfiles <file1> [<file2>]
   0 TO outfile
   0 PARSE args 2 = IF
      S>S0 R/W CREATE-FILE THROW TO outfile
        ['] >file IS >output ['] "wl" IS eol>output
   ELSE ['] TYPE IS >output  ['] "cr" IS eol>output
   THEN
   S>S0 R/O OPEN-FILE THROW >R
   0 Xbuff !
   BEGIN neXt Xin R@ READ-LINE THROW
   WHILE Xbuff +!  eol! Xbuff @+ handleXML Xbuff $place
   REPEAT DROP  R> CLOSE-FILE THROW ;
