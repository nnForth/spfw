\ AX.F 0.06  Leo Wong 1 May 2001 +
\ Application interface for XML
\ DEFERs: tagHandler
\ Uses: XS.f 

\ <tag> and <data> both have the form: a u
DEFER tagHandler  ( <tag> <data> id -- )

\ S" XS.f" INCLUDED
: handleXML  ( a u -- a' u' )
   BEGIN ?tag WHILE >R dents R> tagHandler REPEAT ;
