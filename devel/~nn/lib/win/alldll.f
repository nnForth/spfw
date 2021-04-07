\ $Id: alldll.f,v 1.1 2007/11/25 19:23:34 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2007-11-24 19:23
REQUIRE [IFNDEF] ~nn/lib/tools.f
[IFNDEF] UseDLL S" ~nn/lib/win/usedll.f" LH-INCLUDED [THEN]
UseDLL KERNEL32.DLL
UseDLL USER32.DLL
UseDLL ADVAPI32.DLL
UseDLL GDI32.DLL

