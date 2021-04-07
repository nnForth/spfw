\ Realization of BLOCK EXT by Nicholas Nemtsev, 30.10.1998.

: BREAK  KEY? IF KEY DROP KEY BL <> IF QUIT THEN THEN ;

BASE @ DECIMAL

3               CONSTANT #BUFFERS
1024            CONSTANT B/BUF
B/BUF 2 CELLS + CONSTANT SZBLK   \ <B/BUF> + <# of block> + <last 0>

\ VARIABLE BLK

VARIABLE SCR
VARIABLE PREV
VARIABLE USE
VARIABLE BLK-HANDLER
CREATE BLK-FILE-NAME 256 ALLOT

: (RD/WR)    ( Adr, Block, 0 - Write / 1 - Read ->.)
     >R B/BUF UM* BLK-HANDLER @ REPOSITION-FILE THROW
     DUP B/BUF BLK-HANDLER @ R>
     IF READ-FILE THROW
        B/BUF OVER - ?DUP       \ Is not whole block?
        IF >R + R> BLANK        \ Blank rest bytes
        ELSE 2DROP THEN
     ELSE WRITE-FILE THROW DROP ( <- Buffer address)
     THEN ;

VECT RD/WR
' (RD/WR) TO RD/WR


CREATE FIRST  SZBLK #BUFFERS * ALLOT
HERE CONSTANT LIMIT


: +BUF     SZBLK + DUP LIMIT = IF DROP FIRST THEN
           DUP PREV @ - ;

HEX

: EMPTY-BUFFERS
        FIRST LIMIT OVER - ERASE
        LIMIT FIRST DO 07FFFFFFF I ! SZBLK +LOOP ;

: SAVE-BUFFERS
        LIMIT FIRST
        DO I @ 0<
           IF I @ 07FFFFFFF AND DUP I !
              I CELL+ SWAP 0 RD/WR
           THEN
        SZBLK +LOOP ;


: FLUSH    SAVE-BUFFERS EMPTY-BUFFERS ;

: BUFFER
        USE @ DUP >R BEGIN +BUF OVER R@ = OR UNTIL
        USE ! R@ @ 0<
        IF R@ CELL+ R@ @ 07FFFFFFF AND 0 RD/WR THEN
        R@ ! R@ PREV ! R> CELL+ ;

: UPDATE   PREV @ @ 080000000 OR PREV @ ! ;

: BLOCK
        >R PREV @ DUP @ R@ - 2*
        IF BEGIN +BUF 0=
             IF DROP R@ BUFFER DUP R@
                1 RD/WR -1 CELLS +
             THEN
             DUP @ R@ - 2* 0=
           UNTIL
           DUP PREV !
        THEN
        RDROP CELL+ ;

: INIT-BLOCKS FIRST DUP PREV ! USE !
              BLK-HANDLER 0!
              EMPTY-BUFFERS ;

INIT-BLOCKS


: (LINE)   >R 40 B/BUF */MOD R> + BLOCK + 40 ;
: .LINE    (LINE) -TRAILING TYPE ;

: LIST     DUP SCR !  CR ." Screen # " .
            10 0 DO CR I 2 .R SPACE SPACE I SCR @ .LINE
                BREAK LOOP  CR ;

: INDEX
        1+ SWAP DO CR I 3 .R SPACE SPACE 0 I .LINE
                   BREAK
                LOOP  CR ;
DECIMAL
VECT BLK-ERR-SHOW
: BLK-ERR-SHOW1 ( Errcode --)
    CR ." Loading ERROR. Block: " BLK @ .
       ." Line: " >IN @ 64 / .
    BLK @ BLOCK >IN @ -64 AND + TO TIB
    >IN @ 63 AND >IN !
    64 #TIB !
    THROW ;

' BLK-ERR-SHOW1 TO BLK-ERR-SHOW    

: LOAD
    DUP 0= -35 ?ERROR
    BLK @ >R DUP BLK !
    BLOCK B/BUF ['] EVALUATE CATCH
    ?DUP IF THROW BLK-ERR-SHOW THEN
    R> DUP BLK !
    ?DUP IF BLOCK TO TIB THEN
;

: -->
    BLK @ ?DUP 0= -35 ?ERROR
    1+ DUP BLK ! BLOCK TO TIB
    B/BUF #TIB !
    >IN 0! ;  IMMEDIATE
: THRU 1+ SWAP DO I LOAD LOOP ;


: (USING) ( Adr u -- )
    BLK-HANDLER @
    IF FLUSH BLK-HANDLER @ CLOSE-FILE THROW
       BLK-HANDLER 0!
    THEN
    2DUP R/W OPEN-FILE THROW BLK-HANDLER !
    BLK-FILE-NAME PLACE ;

: USING BL WORD COUNT (USING) ;

HEX
WARNING @ WARNING 0!
: \ BLK @ IF >IN @ 3F + -40 AND >IN !
          ELSE [COMPILE] \ THEN ; IMMEDIATE
: BYE BLK-HANDLER @ ?DUP
        IF FLUSH CLOSE-FILE BLK-HANDLER 0! THROW THEN
        BYE ;
WARNING !

BASE !

