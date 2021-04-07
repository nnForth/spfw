lib/ext/tools.f
: ML-PARSE ( char "ccc<char>" -- c-addr u )
  >R
  ML-TIB VS-FREE
  BEGIN
    R@ PARSE 2DUP EOS C@ DUP . R@ DUP . <> DUP . CR DUP
    IF DROP 2DUP 2DUP TYPE CR ML-TIB VS+! REFILL ." REFILL=" DUP . CR THEN 
  WHILE
    .S
    2DROP
  UNTIL
  ML-TIB @ IF 2DROP ML-TIB VS@ THEN
  RDROP
;

: test" [CHAR] " ML-PARSE 2DUP TYPE CR ;

test" line1
line2
line3
line4"
