\ $Id: granit.f,v 1.3 2008/09/19 14:54:55 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2008-04-14 16:17

VARIABLE GranitPath
VARIABLE GRANIT-LIST
VARIABLE hSTA
1440 CONSTANT LEN-DAY
1440 31 * CONSTANT LEN-MON
VARIABLE PickupTimeout
      60 PickupTimeout !


: granit_path: get-string EVAL-SUBST    S>ZALLOC GranitPath ! ;
: pickup_timeout: get-number PickupTimeout ! ;

CLASS: GRANIT-CLASS
    var vName
    var vFile
    var vLowerBound
    var vUpperBound
    var vRange
    var vNumber
    var vLastValue
    var vPoint
    dvar vLastTime
    32 FIELD vLastFloatValue
    CONSTR: init ( a-name u-name number low up -- )
        vUpperBound ! vLowerBound ! vNumber !
        S>ZALLOC vName !
        vUpperBound @ vLowerBound @ - vRange !
        0. vLastFloatValue 2!
        this GRANIT-LIST AppendNode
    ;
    DESTR: free ;
    VM: PointText S" " ;
    M: SetValue ( dtime F: n -- )
        vLastTime 2@ 2DUP OR 
        IF
            2OVER D<
        ELSE 2DROP TRUE 
        THEN
        IF
            vLastTime 2!
            FDUP vLastFloatValue F! \ vLastFloatValue 8 DUMP CR
            100 DS>F F* FROUND F>DS
            255 vRange @ 100 * */ DUP 0< IF DROP 0 THEN vLastValue !
        ELSE
            FDROP 2DROP
        THEN
\        TIME@ vLastTime 2!
\        vName @ ASCIIZ> TYPE SPACE vLastValue @ . CR
    ;
    M: WriteState ( -- )
        vLastTime 2@ DOUBLE>S vLastValue @ N>S vName @ ASCIIZ> S" pickup-state: %1 esPICKS% %3 esPICKS% %5 esPICKS%" EVAL-SUBST
        hSTA @ WRITE-LINE THROW
    ;

    M: FileName vName @ ASCIIZ> S" %GranitPath @ ASCIIZ>%\%YYYY%\%MM%\%1 esPICKS%" EVAL-SUBST ;
    
    M: Write
        FileName 2DUP FILE-EXIST? >R
        R/W OPEN/CREATE-FILE THROW vFile !
        R> 0= IF LEN-MON ALLOCATE THROW >R
                R@ LEN-MON ERASE
                R@ LEN-MON vFile @ WRITE-FILE THROW 
                R> FREE DROP THEN
        Day@ 1- LEN-DAY * Hour@ 60 * + Min@ + S>D vFile @ REPOSITION-FILE THROW
        vLastValue 1 vFile @ WRITE-FILE THROW

\ log      
        vLastTime 2@ FT>hh:mm:ss
        PointText
        FDOUBLE vLastFloatValue 2@ OR 
            IF vLastFloatValue DF@  1000 DS>F F* FROUND F>DS
                S>D <# # # # [CHAR] . HOLD #S #> 
            ELSE S" -" THEN  
        vLastValue @ vName @ ASCIIZ> S" %6 esPICKS% %1 esPICKS% %2 esPICK% %4 esPICKS% %8 esPICKS%" EVAL-SUBST 1 bkTYPE
    ;

;CLASS

2VARIABLE pickup-name
: GET-PICKUP-BY-NAME ( a u -- obj)
    pickup-name 2!
    GRANIT-LIST
    BEGIN @ ?DUP WHILE
       DUP NodeValue ->CLASS GRANIT-CLASS vName @AZ pickup-name 2@ COMPARE 0=
       IF
            NodeValue EXIT
       THEN
    REPEAT
    0
;

: WRITE-PICKUPS
    [NONAME
        NodeValue ->CLASS GRANIT-CLASS Write
    NONAME] GRANIT-LIST DoList
;

VARIABLE last-value
2VARIABLE last-time

: pickup-state:
    get-string get-string S>NUM last-value ! get-string S>DOUBLE last-time 2!
    2DUP GET-PICKUP-BY-NAME 
    ?DUP
    IF >R
        TIME@ last-time 2@ DNEGATE D+ FTMINUTES PickupTimeout @ >
        IF S" timeout" ELSE S" " THEN
        last-time 2@ FT>YYYY-MM-DD_hh:mm:ss
        last-value @
        S" pickup state %6 esPICKS% LastTime='%2 esPICKS%' LastValue=%0 esPICK% %4 esPICKS%" EVAL-SUBST 2 bkTYPE
        TIME@ last-time 2@ DNEGATE D+ FTMINUTES PickupTimeout @ >
        IF 0 ELSE last-value @ THEN 
        R@ ->CLASS GRANIT-CLASS vLastValue ! 
        last-time 2@ R>  ->CLASS GRANIT-CLASS vLastTime 2!
    ELSE 2DROP THEN 
;


: pickup-state1:
    get-string get-string S>NUM last-value ! get-string S>DOUBLE last-time 2!
    GRANIT-LIST 
    BEGIN @ ?DUP WHILE
        DUP >R NodeValue ->CLASS GRANIT-CLASS vName @AZ 2OVER COMPARE 0=
        IF 
            TIME@ last-time 2@ DNEGATE D+ FTMINUTES PickupTimeout @ >
            IF S" timeout" ELSE S" " THEN
            last-time 2@ FT>YYYY-MM-DD_hh:mm:ss
            last-value @
            S" pickup state %6 esPICKS% LastTime='%2 esPICKS%' LastValue=%0 esPICK% %4 esPICKS%" EVAL-SUBST 2 bkTYPE
            TIME@ last-time 2@ DNEGATE D+ FTMINUTES PickupTimeout @ >
            IF 0 ELSE last-value @ THEN 
            R@ NodeValue ->CLASS GRANIT-CLASS vLastValue ! 
            last-time 2@ R> NodeValue ->CLASS GRANIT-CLASS vLastTime 2!
            EXIT 
        ELSE R> THEN
    REPEAT
    2DROP DROP
;


