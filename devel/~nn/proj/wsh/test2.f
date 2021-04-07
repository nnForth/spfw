REQUIRE [[ ~yz/lib/automate.f   \ ]]
REQUIRE { ~nn/lib/locals.f
REQUIRE FILE ~nn/lib/subst.f


0 VALUE sc
0 VALUE printer
0 VALUE item
0 VALUE nodeList

: test

 ComInit DROP

 " MSScriptControl.ScriptControl" CreateObject
 IF " Не могу запустить объект MSScriptControl.ScriptControl" .ansiz CR
    .lerr
    BYE THEN
 TO sc
 sc [[ Language = " VBScript" ]]
 sc [[ AllowUI = TRUE ]]
 sc [[ ExecuteStatement ( S" MsgBox %QUOTE%hello%QUOTE%" EVAL-SUBST DROP _str ) ]] TO printer

printer . CR
sc release

ComDestroy ;

test

BYE
