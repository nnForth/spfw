\ $Id: tools.f,v 1.40 2013/10/07 16:53:29 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2005-02-28 21:06

REQUIRE { lib/ext/locals.f
REQUIRE [IF] lib/ext/tools.f
REQUIRE .TIME ~nn/lib/win/sys/time.f
REQUIRE 2VARIABLE lib/ext/double.f
REQUIRE .R /lib/ext/core-ext.f 

: OFF 0! ;
: ON TRUE SWAP ! ;

: [NONAME
    ?COMP HERE BRANCH, >MARK 1
    HERE
; IMMEDIATE

: NONAME]
    ?COMP RET,
    >R >RESOLVE
    R> POSTPONE LITERAL
; IMMEDIATE

DECIMAL
{{ vocLocalsSupport
    WARNING @ WARNING OFF
    : [NONAME-C    POSTPONE [NONAME  [  11 CELLS ] LITERAL  uAddDepth +! ;; IMMEDIATE
    : C-NONAME]    POSTPONE NONAME]  [ -11 CELLS ] LITERAL  uAddDepth +! ;; IMMEDIATE
    : [NONAME-E    POSTPONE [NONAME  [  1 CELLS ] LITERAL  uAddDepth +! ;; IMMEDIATE
    : E-NONAME]    POSTPONE NONAME]  [ -1 CELLS ] LITERAL  uAddDepth +! ;; IMMEDIATE
    : [NONAME    POSTPONE [NONAME  [  11 CELLS ] LITERAL  uAddDepth +! ;; IMMEDIATE
    : NONAME]    POSTPONE NONAME]  [ -11 CELLS ] LITERAL  uAddDepth +! ;; IMMEDIATE
    
    WARNING !
}}

: \EOF  ( -- )
  POSTPONE \
  BEGIN REFILL 0= UNTIL
  POSTPONE \
;

: <EOF> \EOF ;

: >EOF ( h --)  >R  R@ FILE-SIZE THROW  R> REPOSITION-FILE THROW ;

: ENUM ( n -- n+1) DUP CONSTANT 1+ ;


WINAPI: CharUpperBuffW USER32.DLL
WINAPI: CharUpperW USER32.DLL
WINAPI: CharLowerBuffW USER32.DLL
WINAPI: CharLowerW USER32.DLL

: apiUPPER-CHAR ( c1 -- c2 ) CharUpperW ;
: apiUPPER ( a u --) SWAP CharUpperBuffW DROP ;

VECT UPPER-CHAR ' apiUPPER-CHAR TO UPPER-CHAR
VECT UPPER      ' apiUPPER TO UPPER

: apiLOWER-CHAR ( c1 -- c2 ) CharLowerW ;
: apiLOWER ( a u --) SWAP CharLowerBuffW DROP ;

VECT LOWER-CHAR ' apiLOWER-CHAR TO LOWER-CHAR
VECT LOWER      ' apiLOWER      TO LOWER

: CHAR-DIFF ( c1 c2 --) UPPER-CHAR SWAP UPPER-CHAR SWAP - ;
: CHAR= CHAR-DIFF 0= ;


S" SPForthProject" ENVIRONMENT?
[IF]
    2DUP UPPER S" DEBUG" COMPARE 0=  
[ELSE]
    FALSE
[THEN]

S" CONFIG" ENVIRONMENT?
[IF]
    2DUP UPPER S" DEBUG" COMPARE 0=  
[ELSE]
    FALSE
[THEN]
OR VALUE DEBUG?


: BUILD-CONFIG DEBUG? IF S" Debug" ELSE S" Release" THEN ;
: .DEBUG BUILD-CONFIG TYPE CR ;

DEBUG?
[IF]
    : DBG( POSTPONE .DATE POSTPONE .TIME [CHAR] ) WORD COUNT >R PAD R@ CMOVE PAD R> EVALUATE POSTPONE CR ; IMMEDIATE
[ELSE]
    : DBG( [CHAR] ) WORD DROP ; IMMEDIATE
[THEN]

\ DEBUG?
TRUE
[IF]
: (?ERR") ( ? a u -- )
    ROT ERR >R R@ IF ." ERROR # " R@ . TYPE CR ELSE 2DROP THEN R> THROW
;

: (?THROW") ( ? a u -- )
    ROT >R R@ IF ." ERROR # " R@ . TYPE CR ELSE 2DROP THEN R> THROW ;

: ?ERR"                 
    [CHAR] " PARSE      \  "
    POSTPONE SLITERAL
    POSTPONE (?ERR")    
; IMMEDIATE
: ?THROW"               
    [CHAR] " PARSE      \ "
    POSTPONE SLITERAL
    POSTPONE (?THROW")  
; IMMEDIATE
[ELSE]
: ?ERR"
    POSTPONE ERR
    POSTPONE THROW
    [CHAR] " PARSE 2DROP    \ "
; IMMEDIATE
: ?THROW"
    POSTPONE THROW
    [CHAR] " PARSE 2DROP    \ "
; IMMEDIATE

[THEN]

: #define
  BASE @ >R
  CREATE 0 0
  BL WORD COUNT 2DUP 2 MIN
  S" 0x" COMPARE 0=
  IF 2 /STRING HEX ELSE DECIMAL THEN
  >NUMBER 2DROP D>S ,
  R> BASE !
  DOES> @
;

: [DEFINED] ( -- f ) \ "name"
  NextWord  SFIND  IF DROP TRUE ELSE 2DROP FALSE THEN
; IMMEDIATE

: [UNDEFINED]  ( -- f ) \ "name"
  POSTPONE [DEFINED] 0=
; IMMEDIATE

: [IFDEF]
    POSTPONE [DEFINED]
    0= IF POSTPONE [ELSE] THEN
; IMMEDIATE

: [IFNDEF]
    POSTPONE [UNDEFINED]
    0= IF POSTPONE [ELSE] THEN
; IMMEDIATE


: ?FREE ?DUP IF FREE DROP THEN ;
: InDict? ( a -- ? ) DUP IMAGE-BASE > SWAP HERE < AND ;
: ?FREE2 ?DUP 
    IF DUP InDict? 0= 
        IF FREE DROP ELSE DROP THEN 
    THEN ;

BASE @ HEX
: JMP ( addr-to addr-from -- )
  >R
  0E9 R@ B!
  R@ 1+ CELL+ - R> 1+ !
;
BASE !


: ?UM/MOD ( ud1 u1 -- u2 u3 ?) 2DUP < IF UM/MOD TRUE ELSE DROP FALSE THEN ;

: INCLUDE-WITH ( xt a u -- )
    ['] <PRE> USER-BEHAVIOR >R    
    ROT TO <PRE>
    INCLUDED
    R> TO <PRE>
;

: >NAME  4 - DUP BEGIN 1- 2DUP COUNT + U< 0= UNTIL NIP ;

: GLOBAL-ALLOCATE
    CUR-HEAP @ >R
    GLOBAL
    ALLOCATE
    R> CUR-HEAP !
;
: GLOBAL-FREE
    CUR-HEAP @ >R
    GLOBAL
    FREE
    R> CUR-HEAP !
;

: AT-GLOBAL ( xt -- )
    CUR-HEAP @ >R
    GLOBAL
    EXECUTE
    R> CUR-HEAP !
;

: ?WINAPI: 
    >IN @ >R
    NextWord SFIND NIP 
    IF 
        RDROP NextWord 2DROP \ уже есть
    ELSE
        DROP R> >IN ! WINAPI:
    THEN
;

\ : FIND-FULLNAME1 ( a1 u1 -- a u )
\   2DUP FILE-EXIST? IF EXIT THEN
\   2DUP +LibraryDirName 2DUP FILE-EXIST? IF 2SWAP 2DROP EXIT THEN 2DROP
\   2DUP +ModuleDirName  2DUP FILE-EXIST? IF 2SWAP 2DROP EXIT THEN 2DROP
\   2 ( ERROR_FILE_NOT_FOUND ) THROW
\ ;


: VOC? ( CFA -- ?) >NAME ?VOC ;
WARNING @ WARNING 0!
\ : INCLUDED 2DUP TYPE SPACE ." WARNIG=" WARNING @ . CR INCLUDED ;

: NOTFOUND ( a u --)
\ обработка слов вида VOC.NAME
    2DUP S" ." SEARCH 
    IF
        1 /STRING   \ пропускаем точку
\        ." 1:" 2DUP TYPE CR 
        ( a u a1 u1 --)
        2OVER 2OVER ( a u a1 u1 a u a1 u1)
        NIP - 1-    ( a u a1 u1 a u-u1-1)            \ ." 2:" 2DUP TYPE CR
        SFIND
        ( a u a1 u1 [a u2|xt] ?)
        IF
            DUP VOC?
            IF ( a u a1 u1 xt)
                >BODY @ ( a u a1 u1 wid --)
                SEARCH-WORDLIST ?DUP
                IF ( a u xt ? ) 2SWAP 2DROP
                    STATE @ = 
                    IF COMPILE, ELSE EXECUTE THEN
                ELSE
                    NOTFOUND
                THEN
            ELSE
                DROP 2DROP NOTFOUND
            THEN
        ELSE
            ( a u a1 u1 a u2 )
            2DROP 2DROP NOTFOUND
        THEN
    ELSE
        2DROP NOTFOUND
    THEN

;

WARNING !

\ macro by Wil Baden
: MACRO  \ Usage: macro <name> <char> <words> <char>
   : CHAR PARSE  POSTPONE SLITERAL  POSTPONE EVALUATE  POSTPONE ;
   IMMEDIATE ;

\ : STRUCT:
\     CREATE
\     , \ wid
\     0 , \ size
\ ;
\ : ;STRUCT ;

MODULE: HIDDEN
;MODULE

USER STDOUT-SAVE
: >FILE ( a u -- )
    H-STDOUT STDOUT-SAVE !
    2DUP FILE-EXIST? 
    IF R/W OPEN-FILE-SHARED THROW TO H-STDOUT
        H-STDOUT FILE-SIZE THROW
        H-STDOUT REPOSITION-FILE THROW
    ELSE
        R/W CREATE-FILE-SHARED THROW TO H-STDOUT
    THEN
;
: FILE> ( -- ) 
    STDOUT-SAVE @ ?DUP 
    IF H-STDOUT CLOSE-FILE DROP TO H-STDOUT THEN ;

\EOF

MODULE: TM
101 CONSTANT c101
102 CONSTANT c102
103 CONSTANT c103
;MODULE

: test ." test:" TM.c101 . TM.c102 . CR ;
TM.c101 . CR
TM.TM . CR
test
