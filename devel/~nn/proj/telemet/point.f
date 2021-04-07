\ $Id: point.f,v 1.4 2008/11/10 15:55:02 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2008-04-21 10:26

VARIABLE POINT-LIST 

CLASS: PICKUP-CLASS <SUPER GRANIT-CLASS
    CONSTR: init init ;
    DESTR: free free ;
;CLASS

CLASS: POINT-CLASS
    var vName
    var vPickupList
    var vLastRec
    var vCurPickup
    var vCurPickupObj
    var vPickups
    var vHash
    dvar vTime

    : GET-PAR [CHAR] , PARSE [CHAR] , SKIP ( 2DUP TYPE CR) ;
    CONSTR: init ( -- )
        vPickupList 0!
        128 CELLS ALLOCATE THROW vPickups !
        vPickups @ 128 CELLS ERASE
        get-string S>ZALLOC vName !
        BEGIN get-string ?DUP WHILE
           <TIB
               GET-PAR  \ pickup-name
               GET-PAR S>NUM DUP vCurPickup !
               GET-PAR S>NUM
               GET-PAR S>NUM
               PICKUP-CLASS NEW DUP vPickupList AppendNode 
\                                DUP GRANIT-LIST AppendNode
                                DUP vPickups @ vCurPickup @ CELLS + !
                this           SWAP ->CLASS PICKUP-CLASS vPoint !                                                                    
           TIB>
        REPEAT
        DROP
    ;
    M: WriteState (  -- )
        vLastRec @ N>S vName @ ASCIIZ> S" point-state: %1 esPICKS% %3 esPICKS%" EVAL-SUBST
        hSTA @ WRITE-LINE THROW
        [NONAME
            NodeValue ->CLASS PICKUP-CLASS WriteState
        NONAME] vPickupList DoList
    ;
    M: FileName vName @ ASCIIZ> S" %TelePath @ ASCIIZ>%\%YYYY%\%MM%\%1 esPICKS%.dat" EVAL-SUBST ;
    : ProcessRecord
\         DEPTH .
        1 dbf GetField W@ DUP 127 > IF DROP 0 THEN vCurPickup ! 
        vPickups @ vCurPickup @ CELLS + @ ?DUP
        IF
            vCurPickupObj !
        FDOUBLE 
        4 dbf GetField F@ DateTime2TIME 2DUP vTime 2! \ TIME>YMDWhmsz . . . . . . . .   \ F>DS . CR
        5 dbf GetField F@ ( FDUP F. CR) vCurPickupObj @ ->CLASS PICKUP-CLASS SetValue
        7 dbf GetField @ vHash !
        THEN
\         DEPTH . CR
    ;
    : (Process)
        [NONAME
        FileName dbf Open 
        vLastRec @ ?DUP IF 10 - 1 MAX DUP vLastRec ! dbf Seek ELSE dbf First 1 vLastRec ! THEN
        BEGIN dbf Eof? 0= WHILE
            dbf NextRecord
            ProcessRecord
            vLastRec 1+!
        REPEAT
        dbf Close
        NONAME] CATCH
        vName @ ASCIIZ> 
        vTime 2@ OR IF vTime 2@ FT>YYYY-MM-DD_hh:mm:ss ELSE S" 0" THEN 
        S" point %3 esPICKS% %1 esPICKS% %4 esPICK%" EVAL-SUBST 2 bkTYPE
    ;
    M: Process 
        ['] (Process) CATCH DROP 
    ;

;CLASS

PICKUP-CLASS REOPEN
    VM: PointText    vPoint @ ->CLASS POINT-CLASS vName @ ASCIIZ> ;
;CLASS

VARIABLE FOUND-POINT
2VARIABLE POINT-NAME
: GET-POINT-BY-NAME ( a u -- obj )
    POINT-NAME 2!
    FOUND-POINT 0!
    [NONAME
        NodeValue DUP ->CLASS POINT-CLASS vName @AZ POINT-NAME 2@ COMPARE 0=
        IF FOUND-POINT ! DoListEXIT ELSE DROP THEN
    NONAME]
    POINT-LIST DoList
    FOUND-POINT @ 
;
