\ $Id: dev-wpd.f,v 1.1 2013/10/07 16:53:29 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-07-05 10:17


REQUIRE DEVICE-CLASS ~nn/lib/win/io/dev.f

CLASS: DEVICE-WPD <SUPER DEVICE-CLASS
    VM: Files ( a u -- iterator ) ;
;CLASS
