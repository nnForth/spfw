REQUIRE [[ ~yz/lib/automate.f   \ ]]
REQUIRE { ~nn/lib/locals.f
REQUIRE FILE ~nn/lib/subst.f


0 VALUE sc
0 VALUE printer
0 VALUE error
0 VALUE nodeList

: test

 ComInit DROP

 " MSScriptControl.ScriptControl" CreateObject
 IF " Не могу запустить объект MSScriptControl.ScriptControl" .ansiz CR
    .lerr
    BYE THEN
 TO sc
[NONAME
 sc [[ Language = " VBScript" ]]
 sc [[ AddCode ( S" getdefprinter.vbs" FILE S>ZTEMP _str ) ]]
 sc [[ Eval ( " GetDefaultPrinter" ) ]] TO printer
NONAME] CATCH IF ." Column=" sc [[ Error ]] TO error 
			     error [[ Column ]] . CR 
		." Line="    error [[ Line ]] . CR 
		." Description=" error [[ Description ]] . CR 
		." Number=" error [[ Number ]] . CR 
THEN

 printer . CR

sc release

ComDestroy ;

test

BYE
