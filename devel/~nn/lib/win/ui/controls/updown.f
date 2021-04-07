REQUIRE Control ~nn/lib/win/ui/control.f

CLASS: UpDownControl <SUPER Control
WINAPI: CreateUpDownControl comctl32.dll

CONSTR: init ;

M: Create
    CreateUpDownControl
;

;CLASS