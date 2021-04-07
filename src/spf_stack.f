\ $Id: spf_stack.f,v 1.3 2013/03/12 03:17:04 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2005-02-28 15:32

\ stack - адрес переменной, которая указывает на след. структуру:
\ 0 cell - размер стека в словах
\ 1 cell - текущая позиция
\ 2 cell - сам стек, растёт в сторону больших адресов

: STACK-INIT ( size stack -- ) 
    SWAP
    DUP 2+ CELLS ALLOCATE THROW >R
    R@ ! R> SWAP !
;

: STACK-FREE @ FREE THROW ;

: STACK-DEPTH ( stack -- n ) @ CELL+ @ ;
: STACK-SIZE ( stack -- n ) @ @ ;

: ?STACK-FULL ( stack -- ) DUP STACK-SIZE SWAP STACK-DEPTH > 0= IF -2011 THROW THEN ;
: ?STACK-EMPTY ( stack -- ) STACK-DEPTH 0= IF -2012 THROW THEN  ;

: PUSH ( n stack -- )
    DUP ?STACK-FULL
    @ CELL+ DUP @ 1+ CELLS OVER + ROT SWAP !
    1+!
;

: POP ( stack - n)
    DUP ?STACK-EMPTY
    @ CELL+ DUP @ 2DUP CELLS + @ >R
    1- SWAP ! R>
;

: STACK-PEEK ( stack -- n ) DUP POP DUP ROT PUSH ;
