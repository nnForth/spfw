\ $Id: ethicq.f,v 1.1 2006/01/23 18:04:01 nncron38 Exp $
REQUIRE get-string ~nn/lib/string.f
REQUIRE FILE ~nn/lib/subst.f 

CREATE from-filename 256 ALLOT
CREATE to-filename 256 ALLOT

CREATE buf 2048 ALLOT
VARIABLE len-frame
VARIABLE pos
VARIABLE uins
CREATE time-buf 32 ALLOT
: buf-rest len-frame @ pos @ - ;
CREATE <beg-msg> 5 B, 0 B, 0 B, 0 B, 0 B, 2 B,
: beg-msg-len <beg-msg> B@ ;
: beg-msg <beg-msg> 1+ beg-msg-len ;

CREATE <beg-msg2> 9 B, 0 B, 0 B, 0 B, 0 B, 0 B, 0 B, 0 B, 0 B, 1 B,
: beg-msg2-len <beg-msg2> B@ ;
: beg-msg2 <beg-msg2> 1+ beg-msg2-len ;


CREATE <pre-text> 6 B, 1 B, 0 B, 0 B, 0 B, 0 B, 1 B,
: pre-text-len <pre-text> B@ ;
: pre-text <pre-text> 1+ pre-text-len ;

CREATE <pre-text2> 4 B, 1 B, 1 B, 1 B, 1 B,
: pre-text2-len <pre-text2> B@ ;
: pre-text2 <pre-text2> 1+ pre-text2-len ;

: pos-b@ buf pos @ + B@ ;
: pos+! pos +! ;
: pos+1 1 pos+! ;

136 CONSTANT in-skip1
123 CONSTANT in-skip2
 66 CONSTANT in-skip3
 89 CONSTANT out-skip

CREATE UIN 11 CHARS ALLOT
: get-nick ( a u -- a1 u1)
    uins @AZ 2OVER SEARCH
    IF ROT 1+ /STRING ROT DROP
       OVER SWAP
       0 DO
          DUP C@ 13 =
          IF DROP I LEAVE ELSE 1 CHARS + THEN
       LOOP
    ELSE 2DROP THEN
;
: search-beg-msg ( -- ? )
    buf buf-rest beg-msg BSEARCH
    IF
        DROP buf - beg-msg-len + pos !
        pos-b@ DUP 8 = SWAP 9 = OR
        IF
            pos-b@ DUP UIN C!
            pos+1
            0 DO
                pos-b@ DUP 10 DIGIT 0= IF DROP UNLOOP FALSE EXIT THEN
                DROP
                UIN I 1+ CHARS + C!
                pos+1
            LOOP
            TRUE
        ELSE
            FALSE
        THEN
    ELSE 2DROP FALSE THEN
;

: search-beg-msg2 ( -- ? )
    buf buf-rest beg-msg2 BSEARCH
    IF
        DROP buf - beg-msg2-len + pos !
        pos-b@ DUP 8 = SWAP 9 = OR
        IF
            pos-b@ DUP UIN C!
            pos+1
            0 DO
                pos-b@ DUP 10 DIGIT 0= IF DROP UNLOOP FALSE EXIT THEN
                DROP
                UIN I 1+ CHARS + C!
                pos+1
            LOOP
            TRUE
        ELSE
            FALSE
        THEN
    ELSE 2DROP FALSE THEN
;


: pre-text? { n -- ? }
    buf n pos @ + + pre-text-len pre-text BCOMPARE 0= 
        IF n pre-text-len + pos+! TRUE ELSE FALSE THEN ;

: pre-text2? { n -- ? }
    buf n pos @ + + \ DUP 100 DUMP CR
    pre-text2-len pre-text2 BCOMPARE 0= 
        IF n pre-text2-len + pos+! TRUE ELSE FALSE THEN ;

VARIABLE is7

: in-out? ( -- 0/1/2)
    is7 0!
    in-skip1 pre-text? 
    IF 1
    ELSE    
    in-skip2 pre-text?
    IF 1
    ELSE
    in-skip3 pre-text2?
    IF 1 TRUE is7 !
    ELSE
    out-skip pre-text?
    IF 2
    ELSE 0 THEN THEN THEN THEN
;

0 VALUE hto

: get-time ( -- a u)
    time-buf @ 
    <# 60 /MOD NIP 60 /MOD SWAP S>D # # 2DROP [CHAR] : HOLD
       24 MOD 3 + S>D # #  
    #>
;
: parse-buf
    pos 0!
    search-beg-msg ?DUP 0= IF search-beg-msg2 THEN
    IF in-out? ?DUP
        IF get-time >ANSITEMP hto WRITE-FILE THROW
            1 = IF S"  <- "  ELSE S"  -> " THEN >ANSITEMP hto WRITE-FILE THROW
           UIN COUNT 2DUP TYPE SPACE get-nick 2DUP TYPE CR >ANSITEMP hto WRITE-FILE THROW 
            S" : " >ANSITEMP hto WRITE-FILE THROW
           is7 @ 0= 
           IF buf pos @ + C@ 2 pos+! 1-
           ELSE buf pos @ + C@ 256 /MOD SWAP 256 * + 4 -
              6 pos+! THEN
           buf pos @ + SWAP hto WRITE-FILE THROW
           S" " hto WRITE-LINE THROW
        THEN
    THEN
;

CREATE S00 0 C, 0 C,
: -i get-string from-filename ZPLACE ;
: -o get-string to-filename ZPLACE ;
: -uins 
    uins 0!
    get-string ?DUP 
        IF FILE ?DUP 
            IF S>ZALLOC uins ! ELSE DROP THEN ELSE DROP THEN ;
: HELP
    ." Usage: ether.exe -i infile -o outfile [-uin uinfile]" CR
;
: MY-TITLE
    ." ethicq - ethereal icq analizer" CR
;

: SET-CL
  GetCommandLineW ASCIIZ> S>TEMP SOURCE!
  get-string 2DROP
; 

: ethOPTIONS ( -> ) \ 
  SAVE-SOURCE
  SET-CL
  >IN @ NextWord NIP 0= IF MY-TITLE HELP ELSE >IN ! THEN
  INTERPRET
  RESTORE-SOURCE
;

: MAIN { \ hfrom -- }
    ethOPTIONS
    from-filename ASCIIZ> R/O OPEN-FILE-SHARED THROW TO hfrom
    to-filename ASCIIZ> R/W CREATE-FILE-SHARED THROW TO hto
    24. hfrom REPOSITION-FILE THROW
    BEGIN
        hfrom FILE-POSITION THROW  hfrom FILE-SIZE THROW  D<
    WHILE
        time-buf 12 hfrom READ-FILE THROW DROP
        len-frame 4 hfrom READ-FILE THROW DROP
        buf 2048 0 BFILL
        buf len-frame @ hfrom READ-FILE THROW DROP
        parse-buf
\        buf 74 + len-frame @ 74 - hto WRITE-FILE THROW
    REPEAT
    hto CLOSE-FILE THROW
    BYE
;

' MAIN TO <MAIN>
0 MAINX !
FALSE TO SPF-INIT?
' NOOP ' OPTIONS JMP ( for SPF4)

CR .( End of building.) CR
512 1024 * TO IMAGE-SIZE
\ HEX 4C8821 100 - 200 DUMP

S" ethicq.exe" SAVE

BYE

