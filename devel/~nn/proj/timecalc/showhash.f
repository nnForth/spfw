: SHOW-HASH-ID ( ht id -- )
    CELLS + @ ?DUP
    IF
       BEGIN ?DUP WHILE
         DUP . DUP COUNT TYPE SPACE
         NAME>H @
       REPEAT
    THEN
;

: SHOW-HASH { \ wid ht -- }
    CONTEXT @ TO wid
    wid HASHTABLE@ TO ht
    wid /HASHTABLE 0
\    HEX
    DO
        I . ht I SHOW-HASH-ID CR
    LOOP
;


