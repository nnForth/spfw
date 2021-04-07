\ Double words extensions. Written by Nicholas Nemtsev, 1998.

: 2CONSTANT CREATE HERE 2! 2 CELLS ALLOT DOES> 2@ ;

: 2VARIABLE CREATE 0 , 0 , ;

0 CELL+ 2* CONSTANT 2CELL


: M+ S>D D+ ;
: D.R
  >R DUP >R DABS
  <# #S R> SIGN #>
  R> OVER - 0 MAX SPACES TYPE
;

: UD. <# #S #> TYPE SPACE ;

\ REQUIRE CODE lib/ext/spf-asm.f

HEX
HEADER DAND ( d1 d2 -- d3 )
87 B, E5 B, 58 B, 5B  B, 21 B, 04 B, 24 B, 21 B,  5C B, 24 B, 04 B, 87 B,  E5 B, C3 B,

\ CODE DAND ( d1 d2 -- d3 )
\     XCHG ESP, EBP
\     POP EAX
\     POP EBX
\     AND DWORD [ESP], EAX
\     AND DWORD 4 [ESP], EBX
\     XCHG ESP, EBP
\     RET    
\ END-CODE

HEADER D2/
C1 B, 7D B, 00 B, 01 B,  C1 B, 5D B, 04 B, 01 B,  C3 B,
\        SAR DWORD [EBP], # 1
\        RCR DWORD 4 [EBP], # 1
\        RET

\ 87 B, E5 B, 5A B, 58 B,  C1 B, FA B, 01 B, C1 B,
\ D8 B, 01 B, 50 B, 52 B,  87 B, E5 B, C3 B, 

( CODE D2/
        XCHG ESP, EBP
        POP EDX
        POP EAX
        SAR EDX, # 1 
        RCR EAX, # 1
        PUSH EAX
        PUSH EDX
        XCHG ESP, EBP
        RET
END-CODE
)

HEADER D2*
C1 B, 65 B, 04 B, 01 B,  C1 B, 55 B, 00 B, 01 B,  C3 B,
\        SAL DWORD 4 [EBP], # 1
\        RCL DWORD [EBP], # 1
\        RET
\ Это старый код:
\ 87 B, E5 B, 5A B, 58 B,  C1 B, E2 B, 01 B, C1 B,
\ D0 B, 01 B, 50 B, 52 B,  87 B, E5 B, C3 B, 
DECIMAL
( CODE D2* 
        XCHG ESP, EBP
        POP EDX
        POP EAX
        SAL EDX, # 1
        RCL EAX, # 1
        PUSH EAX
        PUSH EDX
        XCHG ESP, EBP
        RET
END-CODE
)


: D= D- OR 0= ;

: D<> D= 0= ;
: D0<> 0 0 D<> ;
: D0< 0 0 D< ;


: DS* ( d n -- d1)
   DUP 0< >R OVER 0< >R 
   ABS >R DABS
   R@ UM* DROP
   SWAP R> UM*
   ROT +      
   R> R> XOR IF DNEGATE THEN
;

: MU/MOD ( ud u -- u1 ud1)
        >R 0 R@ UM/MOD R> SWAP >R UM/MOD R> ;

: MD/MOD ( d n -- u1 d1)
    DUP 0< >R ABS
    OVER 0< >R
    >R DABS R> MU/MOD
    R> R> XOR IF DNEGATE THEN ;

: MD/ ( d n -- d1) MD/MOD ROT DROP ;

: D+! ( d a --) >R R@ 2@ D+ R> 2! ;
: D>XS ( d -- n) 
    DUP 0< >R DABS
    IF DROP 0x7FFFFFFF THEN
    R> IF NEGATE THEN
;
