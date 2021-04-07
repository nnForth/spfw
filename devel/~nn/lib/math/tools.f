: NDS+ ( n % -- n1 )  100 + 100 */ ;

\ count bits http://graphics.stanford.edu/~seander/bithacks.html#CountBitsSetNaive 

\ Counting bits set, Brian Kernighan's way
\ 
\ unsigned int v; // count the number of bits set in v
\ unsigned int c; // c accumulates the total bits set in v
\ for (c = 0; v; c++)
\ {
\   v &= v - 1; // clear the least significant bit set
\ }
\ Brian Kernighan's method goes through as many iterations as there are set bits. So if we have a 32-bit word with only the high bit set, then it will only go once through the loop.
\ Published in 1988, the C Programming Language 2nd Ed. (by Brian W. Kernighan and Dennis M. Ritchie) mentions this in exercise 2-9. On April 19, 2006 Don Knuth pointed out to me that this method "was first published by Peter Wegner in CACM 3 (1960), 322. (Also discovered independently by Derrick Lehmer and published in 1964 in a book edited by Beckenbach.)"
\ хорошо работает для однобитовых чисел - всего один цикл
: 1COUNT-BITS ( u -- n)
    0 >R
    BEGIN ?DUP WHILE 
        DUP 1- AND
        RP@ 1+!
    REPEAT
    R>
;


0 [IF]

: 2COUNT-BITS ( u -- n )
\ этот алгоритм работает с ошибкой
\ v = v - ((v >> 1) & 0x55555555);                    // reuse input as temporary
\ v = (v & 0x33333333) + ((v >> 2) & 0x33333333);     // temp
\ c = ((v + (v >> 4) & 0xF0F0F0F) * 0x1010101) >> 24; // count
    DUP 1 RSHIFT 0x55555555 AND -
    DUP 0x33333333 AND SWAP 2 RSHIFT 0x33333333 AND +
    DUP 4 RSHIFT 0x0F0F0F0F AND + 0x01010101 * 24 RSHIFT
;

: COUNT-BITS ( u -- n )
\ http://stackoverflow.com/questions/3815165/how-to-implement-bitcount-using-only-bitwise-operators
\ c = (v & 0x55555555) + ((v >> 1) & 0x55555555);
    DUP 0x55555555 AND SWAP 1 RSHIFT 0x55555555 AND +
\ c = (c & 0x33333333) + ((c >> 2) & 0x33333333);
    DUP 0x33333333 AND SWAP 2 RSHIFT 0x33333333 AND +
\ c = (c & 0x0F0F0F0F) + ((c >> 4) & 0x0F0F0F0F);
    DUP 0x0F0F0F0F AND SWAP 4 RSHIFT 0x0F0F0F0F AND +
\ c = (c & 0x00FF00FF) + ((c >> 8) & 0x00FF00FF);
    DUP 0x00FF00FF AND SWAP 8 RSHIFT 0x00FF00FF AND +
\ c = (c & 0x0000FFFF) + ((c >> 16)& 0x0000FFFF);
    DUP 0x0000FFFF AND SWAP 16 RSHIFT 0x0000FFFF AND +
;
[THEN]


: COUNT-BITS
\ http://stackoverflow.com/questions/3815165/how-to-implement-bitcount-using-only-bitwise-operators
\ c = v - ((v >> 1) & 0x55555555);
    DUP 1 RSHIFT 0x55555555 AND -
\ c = ((c >> 2) & 0x33333333) + (c & 0x33333333);
    DUP 2 RSHIFT 0x33333333 AND SWAP 0x33333333 AND +
\ c = ((c >> 4) + c) & 0x0F0F0F0F;
    DUP 4 RSHIFT + 0x0F0F0F0F AND
\ c = ((c >> 8) + c) & 0x00FF00FF;
    DUP 8 RSHIFT + 0x00FF00FF AND
\ c = ((c >> 16) + c) & 0x0000FFFF;
    DUP 16 RSHIFT + 0x0000FFFF AND
;

: DCOUNT-BITS ( ud -- n ) COUNT-BITS >R COUNT-BITS R> + ;


\EOF

~nn\lib\timer.f

: test { n cnt -- }
    ." NOOP=" 
    TIMER-RESET
    cnt 0 ?DO LOOP
    .ELAPSED CR
    ." 1COUNT-BITS=" 
    TIMER-RESET
    cnt 0 ?DO n 1COUNT-BITS DROP LOOP
    .ELAPSED CR
    ." COUNT-BITS="
    TIMER-RESET
    cnt 0 ?DO n COUNT-BITS DROP LOOP
    .ELAPSED CR
;

: t1
-1 1000000 test
0x1000000000 1000000 test
;
t1
