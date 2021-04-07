                  FOSM   A FOrth String Matcher
                  Gordon Charlton
                  31 Pikestone Close
                  Hayes
                  Middlesex
                  UB4 9QT                               ( 716E )
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                

\ FOSM  --  Load Screen

: LOAD" ( s f)  cr ." Do you wish to load " ascii " word count
  type ." ? " BEGIN  key upc dup  ascii N =  IF ." No." cr drop
  2drop exit THEN ascii Y = UNTIL ." Yes." cr 1+ swap DO i load
  cr 5 spaces i block 64 -trailing type LOOP cr ;

warning off  base @  decimal

cls .(            FOsm -- A FOrth String Matcher.) cr
3 17 load" the Pattern Matcher"
19 19 load" the Test Harness"
21 23 load" Perms and Combs"
25 31 load" Demonstrations"
cr .( Loading finished.) cr
base !  warning on quit                                 ( 06E1 )                                                                

\ FOSM  --  utilities  --  STACK  ARRAY

: STACK ( n)  CREATE  here ,  4* allot ;

: EMPTY  ( addr)  dup ! ;
: EMPTY? ( addr--f)  dup @ = ;

: PUSH  ( n addr)  4 over +!  @ ! ;
: 2PUSH ( d addr)  8 over +!  @ 2! ;

: POP  ( addr--n)  dup >r @ @   -4 r> +! ;
: 2POP ( addr--d)  dup >r @ 2@  -8 r> +! ;


: ARRAY ( n) CREATE 4* allot  DOES> ( n--addr) swap 4* + ;
                                                        ( 8E67 )

\ FOSM  --  variables  &  <START  >END  C?  ??
variable THISCHAR
variable FIRSTCHAR
variable LASTCHAR
variable OLDDEPTH

: <START  ( --n) thischar @  firstchar @ - ;
: >END  ( --n)  lastchar @  thischar @ - ;

: C?  ( s flag--s)
      thischar @ lastchar @ <  and
      IF  1 thischar +!  thischar @ c@
      ELSE  execute  THEN ;

: ??  ( s flag--s)  not  IF  drop execute  THEN ;       ( F075 )

\ FOSM  --  <<  >>

: ~<< ( s--s)  r> r> 2drop execute ;
: ~>> ( s--s)  r> drop r> swap >r >r execute ;

: (<<) ( s--s) ['] ~<<  swap ;
: (>>) ( s--s) over ['] ~<< =
               IF  nip
               ELSE  r> r@ swap >r  ['] ~>> rot
               THEN ;

: << ( --)  : DOES>  >r (<<) ;
: >> ( --)  compile (>>)  r> drop  [compile] ; ; immediate
                                                        ( 77E9 )

\ FOSM  --  {  |  }  }}

1024 stack VSTACK   variable '~{
: UNSTACK  ( addr)  vstack @ swap ?DO  vstack 2pop !  8 +LOOP ;
: (~{) ( s--s) r> drop  unstack
               dup thischar !  c@  r> drop swap >r ;
: ~{  ( s--s) r> drop  '~{ @ execute ;
' (~{) '~{ !
: ({) ( s--s) r> dup @ >r  4+ thischar @  rot
              vstack @  ['] ~{ rot ;
: { ( addr) compile ({)  here 0 , ; immediate
: | ( addr--addr) compile branch  here 0 ,  swap here swap ! ;
                                                      immediate
: }  ( --addr) here swap ! ; immediate
: }} ( s--s)  compile branch  dup 4- ,  here swap ! ; immediate
                                                        ( 8489 )
\ FOSM  --  *{  }*

: ~*{ ( s--s)  r> drop  r> r> drop >r  execute ;
: ~}* ( s--s)  r> drop  r> swap >r >r  execute ;

: (*{) ( s n--s)  r> swap >r >r  ['] ~*{  swap ;
: (}*) ( s--s)  over r> r> swap >r swap ['] ~*{ =
                IF  rot drop
                ELSE  tuck  ['] ~}* -rot  THEN
                1- ?dup  IF  r> @
                         ELSE  r> 4+  THEN  >r ;

: *{ ( --addr)  here  compile (*{) ; immediate
: }* ( addr)  compile (}*) , ; immediate                ( 56B2 )

\ FOSM  --  DOES<<  >>DOES

: ~DOES<< ( s--s)  r> drop  r> r> 2drop  execute ;
: ~>>DOES ( s--s)  r> drop r> -rot  >r >r >r  execute ;

: (DOES<<) ( s--s)  r> swap  >r >r ['] ~does<<  swap ;
: (>>DOES) ( s--s)  over ['] ~does<< =
                    IF  nip r> r> drop >r
                    ELSE  r> r> r@ rot >r
                          rot ['] ~>>DOES  swap THEN ;

: DOES<<  [compile] does>  compile (DOES<<) ; immediate
: >>DOES  compile (>>does)  r> drop  [compile] ; ; immediate
                                                        ( C4A7 )

\ FOSM  --  !{   }!
variable HOLE
: HIDEVAR ( n addr) 8+  vstack @ 8+  swap
          ?DO  i @ over = IF  hole i ! THEN  8 +LOOP  drop ;
: ~!{  ( s--s)  r> drop unstack  r>  r> r>  ! >r  execute ;
: ~}!  ( s--s)  r> drop  r> -rot
                dup >r  dup @ >r  ! >r  execute ;

: !{  ( s n addr--s)
    r>  -rot  dup >r  dup @ >r  ! >r  vstack @  ['] ~!{  rot ;
: }!  ( s--s)  over ['] ~!{ =
               IF  nip  r>  r> r@ !  r> swap >r rot hidevar
               ELSE  r>  r> r>  rot >r
                     dup @ over  2swap !
                     rot  ['] ~}! swap  THEN ;          ( 13D1 )

\ FOSM  --  UPC  CH=  CASEON  CASEOFF  $=?

: UPC ( ch--ch)  dup dup 123 <  and  96 >  32 and  xor ;
: CH= ( ch ch--f)  upc swap upc = ;
variable 'CH=
: CASEON  ['] =  'ch= ! ;  caseon
: CASEOFF  ['] ch=  'ch= ! ;
: $=? ( s addr count--s)  dup >end >
      IF  2drop 0
      ELSE  thischar @ -rot  over + swap
            ?DO  dup c@  i c@  'ch= @ execute  not
                 IF  drop 0 LEAVE  THEN  1+  LOOP
      THEN  nip dup thischar ! dup c@  swap 0=
      IF  drop execute  THEN ;


\ FOSM  --  <<MATCH>>

1024 stack SAVED
: ~FAIL ( --0) r> r> 2drop  0 ;

: INITVARS ( $addr count)
        over dup  firstchar !  thischar !  + lastchar !
        depth olddepth !  vstack empty  saved empty ;

: CLEANUP ( s--)  depth olddepth @ DO  saved push  LOOP ;

: <<MATCH>> ( $addr count 'pattern--flag)
             >r initvars  ['] ~fail  thischar @ c@
             r> execute   cleanup -1 ;                  ( F7E4 )

\ FOSM  --  END  =CHAR  SPC  -TRAIL  ANY  =RANGE

<< END  >end 0= ?? >>

: =CHAR  ( ch)  CREATE  c,  DOES<<  r@ c@ = c?  >>DOES

bl =char SPC
<< -TRAIL  { spc }} end >>

<< ANY  drop -1 c? >>

: WITHIN ( w w w--f)  over - -rot  - u> ;
: =RANGE ( ch ch)  CREATE  swap c, 1+ c,
                   DOES<< r@ c@  r@ 1+ c@  within c? >>DOES
                                                        ( EC9C )
\ FOSM  --  &{  }{  }&

variable (HEAD)
variable (TAIL)

: NOTEHEAD ( --addr addr)  thischar @ (head) ;
: NOTETAIL ( --n addr) <start (tail) ;
: RESETTHIS  drop  (head) @  dup c@ swap  thischar ! ;

<< LINEUP  <start (tail) @ = ?? >>

: &{  compile notehead  compile !{ ; immediate

: }{  compile notetail  compile !{  compile resetthis ;
                                                      immediate
: }&  compile lineup  compile }!  compile }! ; immediate
                                                        ( 5D73 )
\ FOSM  --  {!}  ITEMS  NOTE  NOTE@

: {!} ( s n addr--s)  dup @ over  vstack 2push ! ;

1024 array SYNOPSIS
variable ITEMS

: NOTE ( n)  items @  tuck synopsis !  1+ items {!} ;

: NOTE@ ( n--n) synopsis @ ;                            ( 2836 )
                                                                                                                                                                                                                                                                                                                                                                                                                                                                
\ FOSM  --  utilities  --  ", ""

: ", ( -- &String )  ( Adds a counted string to the dictionary )
  34 WORD
  DUP HERE OVER C@ 1+ CMOVE ( move string to HERE )
  DUP C@ 1+
  Even           ( align HERE to an even address )
  ALLOT ;

: "" ( -- )     ( state-smart word to compile a counted string )
  STATE @ IF
    COMPILE Branch  HERE 0 , ", >R  HERE SWAP ! ( resolve jump )
    R> [COMPILE] LITERAL ( jump over string )
  ELSE
    ",
  THEN ; IMMEDIATE                                        ( 49D7 )

\ FOSM  --  utilities  --  EVALUATE  "
( Change behaviour of TIB to return value in TIB0 )
' tib >body constant TIB0
tib tib0 !
here  ] does> @ exit [  4+ ' tib !

( Change <# & #> which can no longer use TIB at run-time )
here tib ] does> drop literal hld ! exit [  4+ ' <# !
here tib ] does> drop 2drop hld @ literal over - exit [         

                                            4+ ' #> !

: EVALUATE  ( addr len )
     #tib @ >r  tib >r  >in @ >r  blk @ >r
     #tib ! tib0 !  0 >in ! 0 blk !
     interpret
     r> blk !  r> >in !  r> tib0 !  r> #tib ! ;

: " ( --addr len)  [compile] ""  compile count ; immediate

\ FOSM  --  FAIL  /{  }/

<< FAIL  0 ?? >>
: ~FALL ( s--s)  r> 2drop  2drop  execute ;
: FALL  ['] ~fall '~{ ! ;
: ~ENDFALL ( s--s)  r> drop  ['] (~{) '~{ !  execute ;
: ENDFALL  ( s--s)  ['] ~endfall  swap ;

variable MTCH
: +MTCH ( -- -1 addr)  -1 mtch ;
<< MTCH?   mtch @ ?? >>
<< -MTCH  fall 0 mtch !  fail >>

: /{  " +mtch !{ { mtch? | endfall" evaluate ; immediate
: }/  " -mtch } }!" evaluate ; immediate                ( 5D76 )

\ FOSM  --  <<ANOTHER>>

: <<ANOTHER>>  saved empty? IF 0
               ELSE depth olddepth !
                    BEGIN  saved pop saved empty? UNTIL
                    fail cleanup -1  THEN ;             ( C701 )
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                

\ FOSM  --  test harness  --  TRY

: TRY  '  0 word count  rot  <<match>>
       not IF  ." No "  THEN  ." Match"  ;

: ALPHABET  ascii Z 1+  ascii A  DO  i =char LOOP ;

alphabet  _A  _B  _C  _D  _E  _F  _G  _H  _I  _J  _K  _L  _M
          _N  _O  _P  _Q  _R  _S  _T  _U  _V  _W  _X  _Y  _Z

HERE Even HERE - ALLOT ( ensure dictionary ends at even address)
                                                        ( 9BF3 )

\ FOSM  --  C{  }C{  }C
variable FROM
variable CNT

: 0CNT ( --0 addr)  0 cnt ;
: INC  cnt @ 1+  cnt {!} ;

<< OK?  cnt @  from  @  < ??  >>
<< DONE?  cnt @ from  @ = ?? >>

: C{   " from !{ 0cnt !{ { | ok?"  evaluate ;  immediate
: }C{  " inc } { | ok?"  evaluate ;  immediate
: }C   " inc } done? }! }!"  evaluate ; immediate       ( 734D )

\ FOSM  --  preamble to P{  }P{  }P

variable FLAGS
: USED ( s--s)  flags @ or  flags {!} ;

: USED? ( n--F) flags @ and 0= ;

variable CLAUSES
: >BIT  ( n--n)  1 swap 1- 0 ?DO 2* LOOP ;              ( FF3D )                                                                                                                                                                                                                                                                                                                                

\ FOSM  --  P{  }P{  }P

: P{  clauses @  1 clauses !
      " from !{ 0 flags !{  from @ *{ { 1 used? ??" evaluate ;
                                                      immediate
: }P{  clauses @ >bit  " literal  used  |  {" evaluate
       1 clauses +!
       clauses @ >bit  " literal used? ??" evaluate ; immediate

: }P  clauses @ >bit  " literal used | fail" evaluate
      clauses @ 0 DO [compile] } LOOP
      " }* }! }!" evaluate
      clauses ! ;                                     immediate
                                                        ( 511B )

\ FOSM  --  demonstration, match a pedantic fp number

ascii - =char NEG
ascii . =char POINT
ascii E =char EXP
ascii 0 =char ZERO
ascii 0 ascii 9 =range 0-9
ascii 1 ascii 9 =range 1-9

variable OF
<< 0-9S  of @ *{ { 0-9 } }* >>
<< INTEGER  { neg } 1-9  5 of !{ 0-9s }! >>
<< FRACTION  point  0-9  7 of !{ 0-9s }! >>
<< NON-ZERO-NUM  integer { fraction } >>
<< 0.NUM  zero { fraction } >>                          ( 3DA4 )

\ FOSM  --  demonstration, continued

<< NON-ZERO-FRAC  &{  { 0-9 }} 1-9 { 0-9 }}
                  }{  8 *{ { any } }*  }&  >>

<< -0.NUM  neg zero point non-zero-frac >>
<< NUMBER  { non-zero-num | { 0.num | -0.num } }
             <start 15 < ??  >>

<< EXPONENT upc exp  { { neg } 1-9  2 of !{ 0-9s }! | zero } >>

<< FPNUMBER  number { exponent } -trail >>

cr .( Eg TRY FPNUMBER 1.23 )                            ( 3F81 )

\ FOSM  --  PALINDROME, the improved version

\ Ignores non-alphabetic characters. Case is not significant.
\ Will match proper palindromes, like "Too hot to hoot!"

: A-Z ( ch--flag)  upc ascii A [ ascii Z 1+ ] literal within ;

<< ALPHA  a-z c? >>

<< -ALPHA  a-z not  c? >>
<< -ALPHAS  { -alpha }} >>

variable CH
<< PALINDROME  -alphas
               dup ch !{ alpha { recurse | { -alphas alpha } }
                         -alphas ch @ ch= c? }! -alphas >>
cr .( Eg TRY PALINDROME A Man A Plan A Canal Panama )   ( 90EC )

\ FOSM  --  demonstration, respace a string of Forth
variable PTR
: D-COUNT  ( addr--addr n) count 31 and ;

<< SWARM  { ptr @  name> >link @  dup ptr !  0= not ?? }} >>
<< V-WORD  latest ptr
           !{ swarm ptr @ d-count $=?  ptr @ note }! >>

<< V-WORDS  0 items ! caseoff  { v-word }} end >>

: .WORDS items @ 0 ?DO  i note@ .name space LOOP ;

: RESPACE  0 word count ['] v-words <<match>>
           BEGIN WHILE cr ."  --> " .words  <<another>> REPEAT
           cr ." No more " ;                            ( A7E5 )

\ FOSM  --  demonstration, a simple calculator
variable VALUE  variable TEMP
ascii 0 ascii 9 =range DIGIT  ascii - =char  MINUS

: CH>NUM ( ch--n)  ascii 0 - ;

<< +DIGIT  dup ch>num temp !{
                digit  value @ 10 * temp @ + value {!} }! >>

<< NUMBER  1 temp !{  0 value !{
               { minus -1 temp {!} }
               +digit  { +digit }}  /{ digit }/
               ['] lit note  value @ temp @ * note }! }! >>

: ^ ( n n--n)  dup 0< abort" Can't raise to negative power"
               1 swap 0 ?DO  over * LOOP nip ;          ( 76DD )

\ FOSM  --  demonstration, a simple calculator

: // ( n n--n) dup 0= abort" Can't divide by zero" / ;
 ascii + =char PLUS   ascii / =char DIVIDE  ascii * =char TIMES
 ascii ^ =char POWER  ascii ( =char LPAREN  ascii ) =char RPAREN

variable 'expr  << EXPR  'expr @ execute >>

<< PRIMARY { number | lparen expr rparen } >>

<< FACTOR  primary { power primary  ['] ^ note }} >>

<< TERM  factor { dup temp !{ { times | divide } factor
                  temp @ ascii / = IF ['] // note
                                 ELSE ['] * note THEN } ( 9440 )

\ FOSM  --  demonstration, a simple calculator

<< (EXPR) term { dup temp !{ { plus | minus } term
                 temp @ ascii - = IF ['] - note
                                ELSE ['] + note THEN }! }} >>
' (expr) 'expr !
' ch>num @ constant DOCOL
<< (CALCULATE)  0 items !  docol note
                expr -trail  ['] exit note >>
 
