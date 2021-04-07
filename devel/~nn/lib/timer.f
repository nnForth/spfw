VARIABLE timer0
VARIABLE diff0

WINAPI: GetTickCount KERNEL32.DLL

: ?MS GetTickCount ;

: TIMER-RESET  ?MS timer0 ! ;             \ <> --- <>

: .ELAPSED ?MS timer0 @ - DUP diff0 !      \ <> --- <>
        BASE @ >R DECIMAL U. R> BASE !
        ." ms elapsed" ;

\ mksec
: UCOUNTER GetTickCount ;
: UTIMER  GetTickCount SWAP - 1000 * . ;
