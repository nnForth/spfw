\ x2fj.f  XML to Forth using JenX  Leo Wong  24 May 2001 +
S" JENX.F" INCLUDED

\ defpad holds the definition being built

\  Handlers for four element names in the file hello.xml are
\  defined here:       
: colon  ( -- )  -cBuff ;
: /colon  ( -- )  cBuff @+ 2DUP TYPE CR dents 2DUP TYPE CR EVALUATE ;
: run  ( -- )  -cBuff ;
: /run  ( -- )  /colon ;
   
\ Example:
S" hello.xml" INCLUDED
