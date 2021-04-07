\ Double words extensions. Written by Nicholas Nemtsev, 1998.

: 2CONSTANT CREATE HERE 2! DOES> 2@ ;

: 2VARIABLE CREATE 0 , 0 , ;

0 CELL+ 2* CONSTANT 2CELL

: D- DNEGATE D+ ;
: M+ S>D D+ ;
: D.R
  >R DUP >R DABS
  <# #S R> SIGN #>
  R> OVER - 0 MAX SPACES TYPE
;

CODE D2/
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

CODE D2* 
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

: D+! ( d a --) >R R@ 2@ D+ R> 2! ;