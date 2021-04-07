\ USER abase
\ USER lbase
USER nbase
USER-VALUE 64offset

CREATE ALP64 C" ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/" ",    \ "

: AL64 ( n -- char )
  64offset + 64 MOD 1+ CHARS ALP64 + C@
;
: -AL64 ( char -- n flag )
  ALP64 COUNT 0
  DO OVER OVER I CHARS + C@ =
    IF 2DROP I  64offset - DUP 0< IF 64 + THEN   UNLOOP TRUE EXIT THEN
  LOOP DROP FALSE
;
: AL@
  DUP nbase @ < 0=
  IF DROP 0 ELSE B@ THEN
;
: base64 ( addr u dest -- addr1 u1 )
    { abase \ lbase -- }
  DUP 0= IF 2DROP  abase 0 EXIT THEN
  2DUP + nbase !
  0 TO lbase 
  DUP 3 /MOD SWAP DUP >R IF 1+ THEN 4 *  >R
  0 ?DO
   DUP I + AL@ 65536 *
   OVER I + 1+ AL@ 256 * +
   OVER I + 2+ AL@ +
   64 /MOD abase  lbase  CHARS + 3 CHARS + ROT AL64 SWAP C!
   64 /MOD abase  lbase  CHARS + 2 CHARS + ROT AL64 SWAP C!
   64 /MOD abase  lbase  CHARS +     CHAR+ ROT AL64 SWAP C!
   AL64 abase  lbase CHARS + C!
   lbase 4 + TO lbase 
  3 +LOOP
  DROP
  abase  R>
  R@ 1 = IF 2DUP CHARS + 2 CHARS - 2 [CHAR] = FILL THEN
  R> 2 = IF 2DUP CHARS + 1 CHARS - [CHAR] = SWAP C! THEN
;
: debase64 ( addr u dest -- addr1 u1 )
    { abase \ lbase -- }
  DUP 0= IF 2DROP abase 0 EXIT THEN
  0 TO lbase nbase 0!
  0 SWAP 
  0 ?DO
    OVER I CHARS + C@ DUP [CHAR] = =
    IF DROP 0 nbase @ 1+ nbase !  ELSE -AL64 DROP THEN 
    3 I 4 MOD - 0 ?DO 64 * LOOP +
    I 4 MOD 3 = 
        IF abase lbase + DUP >R !
            R@ B@ R@ 2 + B@ R@ B! 
            R> 2 + B!
            3 AT lbase +! 0 
        THEN
  LOOP 2DROP abase lbase nbase @ - 0 MAX
;
