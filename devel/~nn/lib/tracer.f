\ $Id: tracer.f,v 1.7 2013/03/19 13:26:39 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-02-18 18:33

MODULE: TRACER
USER-VALUE TRACE?
10 VALUE MaxDEPTH
 : .NS ( n -- )
    >R
    ." [" DEPTH 1 .R ." ] " 
    DEPTH 0 MAX R@ MIN ?DUP
    IF
       DUP R@ > IF ." ... " THEN
       0 SWAP 1- DO SP@ I CELLS + @ . -1 +LOOP
    THEN
    RDROP
    CR
 ;
: TRACE-NAME COUNT TYPE SPACE MaxDEPTH .NS ;
: >TRACE ( nfa -- ) ." > " TRACE-NAME ;
: TRACE> ( nfa --)  ." < " TRACE-NAME ;
: >TRACE-LINE ( a u nfa -- )
    DUP >R COUNT TYPE ." : TRACE-LINE:" TYPE CR
    R> COUNT TYPE ." : >" MaxDEPTH .NS
;
: TRACE-LINE> ( nfa ) COUNT TYPE ." : <" MaxDEPTH .NS ;
EXPORT

: TRACE-ON TRUE TO TRACE?  ;
: TRACE-OFF FALSE TO TRACE? ;

: [T ?COMP 
    ['] <PRE> USER-BEHAVIOR 7
    [NONAME
        SOURCE [COMPILE] SLITERAL
        LATEST [COMPILE] LITERAL
        POSTPONE >TRACE-LINE
        SOURCE EVALUATE
        LATEST [COMPILE] LITERAL
        POSTPONE TRACE-LINE>
        1 PARSE 2DROP
    NONAME] TO <PRE>
    ; IMMEDIATE

: T]
    ?COMP
    ['] NOOP TO <PRE>
    7 <> ABORT" TL-OFF without TL-ON!"
    TO <PRE>
    ; IMMEDIATE


\ : T: : 
\     LATEST 
\     ALSO TRACER
\     POSTPONE LITERAL POSTPONE >TRACE 
\ ;
\     
\ : T;
\     PREVIOUS
\     LATEST  \ DUP COUNT TYPE CR 
\     POSTPONE LITERAL
\     POSTPONE TRACE>
\     POSTPONE ; 
\ ; 
\ 
\ PRIVATE
\ WARNING @ WARNING 0!
\ : ; T; ;
\ WARNING !
;MODULE
