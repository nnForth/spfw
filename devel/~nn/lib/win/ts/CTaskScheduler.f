\ $Id: CTaskScheduler.f,v 1.5 2013/03/29 15:43:16 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-01-25 10:46

REQUIRE [[ ~yz/lib/automate.f
REQUIRE CLASS: ~nn/lib/class.f
REQUIRE WIN-ERROR ~nn/lib/win/message.f
REQUIRE LOG-ERROR ~nn/lib/llog.f

CLASS: CTaskScheduler
    var comObj
    var lastError
    var vBSTR   \ для удаления
    CONSTR: init
        comObj 0!
        lastError 0!
    ;

    VM: IID_Interface IID_NULL ;

    CREATE CLSID_TaskScheduler  Z" {0F87369F-A4E5-4CFC-BD3E-73E6154572DD}" clsid, 

    M: err! ( n -- )
        lastError !
        lastError @ ?DUP 
        IF WIN-ERROR-ENG LOG-WARNING THEN ;

    M: merr! ( n nfa -- ) 
        >R DUP lastError !
        ?DUP IF WIN-ERROR-ENG R@ COUNT F" TaskScheduler: Method: {s}: {s}" LOG-WARNING THEN
        RDROP
    ;
    M: [err!] LATEST POSTPONE LITERAL POSTPONE merr! ; IMMEDIATE

    VM: Release
        comObj @ ?DUP IF ::Release [err!] THEN
    ;
    DESTR: free Release ;

    M: Create 
        ?ComInit
        0 err!
        comObj
        IID_Interface clsctx_inproc_server 0 CLSID_TaskScheduler
        CoCreateInstance [err!]
    ;

    M: GetObject ( Class Method -- obj/0)
        SWAP >R >R
        0 SP@ comObj @ R> EXECUTE [err!]
        DUP IF R> NEW ELSE RDROP THEN
    ;
    
    M: GetParObject ( parameter Class Method -- obj/0)
        SWAP >R >R 
        >R
        0 SP@ R> comObj @ R> EXECUTE [err!]
        DUP IF R> NEW ELSE RDROP THEN
    ;
    M: GetParSObject ( a u Class Method -- obj/0)
        SWAP >R >R
        S>ZALLOC DUP R> R> ROT >R >R >R >bstr DUP vBSTR !
        >R 0 SP@ R> comObj @ R> EXECUTE [err!]
        DUP IF R> NEW ELSE RDROP THEN
        R> FREEMEM
        vBSTR @ bstr-free
    ;
    M: SetObject ( obj Method -- )
        >R
        -> comObj @
        comObj @ R> EXECUTE [err!]
    ;

    M: GetString ( Method -- a u ) 
        >R 0 SP@ comObj @ R> EXECUTE [err!] ASCIIZ> ;
    M: SetString ( a u Method -- )
        >R S>ZALLOC DUP >bstr DUP vBSTR ! comObj @ R> EXECUTE [err!]
        FREEMEM 
        vBSTR @ bstr-free
        ;

    M: GetValue ( Method -- n ) >R 0 SP@ comObj @ R> EXECUTE [err!]  ;
    M: SetValue ( n Method -- ) >R comObj @ R> EXECUTE [err!]  ;

    M: GetBoolValue ( Method -- n ) GetValue 0<> ;
    M: SetBoolValue ( n Method -- ) SWAP 0xFF AND SWAP SetValue ;

    M: GetCollectionItem ( i Class method -- obj/0)
        SWAP >R >R
        >R 0 SP@ R> 
        _int >variant 
        comObj @ R> 
        EXECUTE [err!]
        DUP IF R> NEW ELSE RDROP THEN
    ;
    
    M: GetCollectionItemNoVariant ( i Class method -- obj/0)
        SWAP >R >R
        >R 0 SP@ R> 
        comObj @ R> 
        EXECUTE [err!]
        DUP IF R> NEW ELSE RDROP THEN
    ;

    M: ?Create comObj @ 0= IF Create THEN ;
;CLASS

CLASS: CTaskSchedulerInit <SUPER CTaskScheduler
    CONSTR: init ( h -- )
        init
        comObj !
    ;
    DESTR: free free ;
;CLASS
