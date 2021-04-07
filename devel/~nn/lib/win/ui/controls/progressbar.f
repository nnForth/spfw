REQUIRE Control ~nn/lib/win/ui/control.f

\ typedef struct tagNMHDR {
\    HWND hwndFrom; 
\    UINT idFrom; 
\    UINT code; 
\ } NMHDR; 

CLASS: ProgressBar <SUPER Control
VM: Type S" msctls_progress32" ;

M: SetRange ( min max -- )
    0xFFFF AND SWAP 0xFFFF AND SWAP
    0x10000 * + 0 PBM_SETRANGE SendMessage DROP ;

M: SetStep ( step -- )    0 SWAP PBM_SETSTEP SendMessage DROP ;

M: StepIt 0 0 PBM_STEPIT SendMessage DROP ;

M: SetPos ( pos -- ) 0 SWAP PBM_SETPOS SendMessage DROP ;

M: DeltaPos ( step -- ) 0 SWAP PBM_DELTAPOS SendMessage DROP ;

;CLASS
