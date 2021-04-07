\ $Id: db.f,v 1.6 2011/03/02 14:07:57 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2006-11-17 09:43

REQUIRE CLASS: ~nn/lib/class.f
REQUIRE SetPropS ~nn/lib/lisp.f

CLASS: DB-CONN-CLASS
    var vH
    var vProperies  \ 
    M: setProp ( a-val u a-name u -- ) vProperies SetPropS ;
    M: getProp ( a-name u -- a-val u) vProperies GetPropS ;
    VM: Open ( -- ior) ;
    VM: Close ( -- ior) ;
    CONSTR: init ;
;CLASS


