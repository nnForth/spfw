\ $Id: test.f,v 1.1 2013/02/22 15:30:49 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-02-22 17:36

REQUIRE UseDLL ~nn/lib/win/usedll.f

UseDLL USER32.DLL
UseDLL KERNEL32.DLL
UseDLL GDI32.DLL
UseDLL COMCTL32.DLL

~nn/lib/win/ui/framewindow.f
~nn/lib/win/ui/control.f

CLASS: MyWindow <SUPER FrameWindow
    Button OBJ button
    M: Create
        50 50 pos 300 200 size
        S" test window" text
        Create
       S" click me" 10 10 20 20 this button Install        
    ;
;CLASS

MyWindow POINTER w
: test
    MyWindow NEW TO w
    0 w Create
    w Show
    w Run 
    w Delete
    BYE
;

test
