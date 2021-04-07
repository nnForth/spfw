\ File ANS1V1.SEQ from the set of files FOSM1V1.ZIP Nov-96 containing:
\      README.TXT Summary of FOSM1V1.ZIP
\     INSTALL.TXT Instructions for loading and running FoSM
\    TUTOR1V1.SEQ Introduction and tutorial to FoSM v1.1
\      ANS1V1.SEQ FoSM v1.1 in ANS Forth (this file) including test cases
\      ANY1V1.SEQ FoSM needs a small set of words for manipulating Return
\                 Addresses.  The ones in this file are suitable for most
\                 Forths.  Check them and load the file before ANS1V1.SEQ.
\      FPC1V1.SEQ ANS Forth words written in F-PC for DOS.  If using F-PC,
\                 then load this file instead of ANY1V1.SEQ.
\    INNER1V1.TXT The inner workings of FoSM v1.1.
\     FORML96.TXT Published paper on FoSM and a portable word set for
\                 manipulating Return Addresses.
\      GEMFST.SEQ Gordon Charlton's FoSM for MPE's GEMForth/ST (Atari) with
\                 examples as published in EuroFORML '91 and '92 (25 pages)
\    GCEXAMPL.SEQ Examples from GEMFST.SEQ ported to ANS Forth.
\
\ Copyright: FoSM, A Forth String Matcher, was written by Gordon Charlton
\ in '91 and ported to ANS Forth by Chris Jakeman in '96.  Both are members of
\ FIG UK.  Permission is given for the code to be freely used provided its
\ origin is acknowledged.

\ Acknowledgements: Thanks to contributors to comp.lang.forth for advice on
\ porting to ANS.

: # ; IMMEDIATE                         \ # is just a marker and does nothing


\ CONTENTS
# \       Changes Since Previous Version
\       Portability
\       Porting To Non-ANS Forths
\       FoSM Code
\       Optional FoSM Code
\       Test Cases
\       Appendix
\         - Changes From EuroFORML Version
\         - Suggestions For Next Version

# \ CHANGES SINCE PREVIOUS VERSION
# \ Changes since version 1.0 are marked with "#".  These include:
# \     - re-working $=? to avoid  0 C@  which some OSes don't like
# \     - adding >N, N@, N> to promote variable-free coding
# \     - adding $Any and $None
# \     - adding AnyOf$

\ PORTABILITY
\ FoSM is an ANS Forth Program with Environmental Dependencies:
# \ - requiring NIP TUCK WITHIN ?DO \ from the Core Extensions
\    word set.
\ - requiring CS-ROLL from the Control Flow word set.
\ - using lower case for standard definition names.
\ - requiring the non-standard words below which manipulate Return
\   Addresses.
\   RA-sys below indicates an implementation-defined return address
\   which may be more than 1 cell wide:
\   - RAStash   ( -- ) Allow access to Return Stack by removing RA-sys
\                      if kept on Return Stack.  Only one RA-sys is
\                      stashed at any time.
\   - RAUnstash ( -- ) Undo RAStash.
\   - RAGet     ( -- RA-sys ) Move RA-sys to Data Stack.
\   - RACopy    ( -- RA-sys ) Copy RA-sys to Data Stack.
\   - RAPut     ( RA-sys -- ) Move RA-sys back from Data Stack.
\   - RADrop    ( RA-sys -- ) Drop RA-sys from the Data Stac

\ Porting was checked by testing on a system with : CHARS 2* ;


\ PORTING TO NON-ANS FORTHS
\ If you are using F-PC, then load file FPC1V0.SEQ, which will load some
\ ANS words and then this file.  It will also set FPC: (defined below) to
\ change the definition of << below.
\
\ To port the difficult words << .. >> and EVALUATE, see GEMFST.SEQ
\ above for an implementation which uses indirect-threading and an outer
\ interpreter with co-routines.


\ CODE
\ This comes in 3 parts:
\       1. Basic FoSM
\       2. Optional extensions for
\          a Anonymous patterns
\          b Combinations
\          c Permutations
\       3. Test words to validate FoSM

\ --------------------------------------------------------------------------

# cr .( Compiling essential FoSM )

decimal

\ FoSM uses NOT in the sense of 0=.
: NOT ( x -- flag ) 0= ;

        \ The following 2 words allow conditional compilation for FPC if
        \ file FPC1V0.SEQ has been loaded to provide FPCDEFINED.
: Defined? ( ++ -- flag )                                               \ CMJ
        bl word find nip ;

: FPC: ( -- )                                                           \ CMJ
        [ Defined? FPCDEFINED ] LITERAL not IF POSTPONE \ THEN ; immediate


                                        \ Set TRUE to compile test cases and
                                        \ print progress of each match.
                                        \ Set FALSE to ignore from FD: to the
                                        \ end of a line.
true CONSTANT FoSMDebug                                                 \ CMJ
                                        \ FD: compiles in extra debug code
                                        \ when FoSMDebug is set TRUE.  The
                                        \ debug prints the progress of the
                                        \ match.  For example:
                                        \     << Pattern { B } A >>
                                        \     Test P A# Passed?
                                        \ prints:
                                        \   << Pattern { B } A >> - pattern
                                        \   "A"                   - text
                                        \    <<
                                        \    {                    - option
                                        \    B - backtrack to {   - mismatch
                                        \    }                    - option end
                                        \    A -> Match           - match ends

: FD: ( -- )                                                            \ CMJ
        FoSMDebug not IF POSTPONE \ THEN ; IMMEDIATE

                                \ Skip the word which called this one by
                                \ removing its Return Address.
: SkipCaller ( -- )
        POSTPONE RAGet  POSTPONE RADrop ; IMMEDIATE

: CHARS/ ( #AddressUnits -- #Chars )    \ Reciprocal of CHARS
        1 CHARS  1 =
        IF ( ie "1 /" so do nothing )
        ELSE S" [ 1 CHARS ] LITERAL /" evaluate
        THEN ; immediate


\ FOSM  --  utilities  --  STACK  ARRAY --------------------------------------
                                        \ Creates a named stack.
                                        \ 1st cell holds &StackTop
                                        \ Note that PUSH and POP do not
                                        \ include any error detection.
: STACK ( SizeInCells -- )
  CREATE  here ,                        \ Set to indicate empty
          cells allot ;

: EMPTY  ( &Stack -- )  dup ! ;
: EMPTY? ( &Stack -- Truth )  dup @ = ;

: PUSH  ( n &Stack -- )  1 cells over +!  @ ! ;
: 2PUSH ( d &Stack -- )  2 cells over +!  @ 2! ;

: POP  ( &Stack -- n )  dup >r @ @   -1 cells r> +! ;
: 2POP ( &Stack -- d )  dup >r @ 2@  -2 cells r> +! ;

                                        \ Creates a named array.
: ARRAY ( SizeInCells -- )
        CREATE cells allot
        DOES> ( u -- &Element ) swap cells + ;


\ FOSM  --  variables  &  <START  >END  C?  ?? -----------------------------

variable Temp                           \ To hold single cells temporarily.
variable THISCHAR
variable FIRSTCHAR
variable LASTCHAR
variable OLDDEPTH
variable CATCH#
variable THROW#

: <START  ( -- CharsMatched )
        thischar @  firstchar @ - chars/ ;
: >END  ( -- CharsUnmatched )
        lastchar @  thischar @ - chars/ ;


\ C?, ??, $=?, $Any and $None are the 5 test words.  If the test fails then
\ the next word on the Data Stack is executed.  This will be ~FAIL if
\ backtracking is exhausted, which drops Return Addresses to force an exit
\ from <<Match>> with just 0 left.
\ These words must never be used within : .. ; only within << .. >>.

\ If the test succeeds, then the string pointer is incremented and the next
\ character found.  A successful test of the last character will find the
\ character beyond the string, which is harmless.
: C?  ( xt truth -- i*x )
        IF thischar @ lastchar @ u<     \ If text not exhausted...                                \ CMJ
          IF 1 chars thischar +!
            thischar @ c@ EXIT          \ Continue with next character
        THEN THEN
        execute ;                       \ Backtrack

: ??  ( xt Char Continue=false -- i*x )
               ( Continue=true -- )
        IF EXIT THEN                    \ Continue matching
        drop execute ;                  \ Backtrack

\ FOSM -- UPC  CH=  CASEON  CASEOFF  $=? -----------------------------------

: =?  postpone = ; immediate            \ Used to compare characters

                                        \ Re-define =? to add debug
                                FD: variable =?s
                                FD: : =?  1 =?s +!  dup emit = ;
                                FD: : .Next  cr <start 1+ spaces ;

                                        \ Convert an ASCII char. to uppercase.
                                        \ Note: If you have an Assembly Code
                                        \ version of UPC, then use it instead
                                        \ for greater speed.
: UPC ( Char -- UpperCaseChar )
          dup dup 123 <  and  96 >  32 and  xor ;
: (CH=) ( ch ch--f)
        upc swap upc =? ;

variable 'CH=
: CH= ( -- )                            \ Macro as affects performance
        S" 'ch= @ execute" evaluate ; immediate
: CASEON ( -- )
        ['] =?  'ch= ! ;
: CASEOFF ( -- )
        ['] (ch=)  'ch= ! ;
caseon                                  \ Default is case sensitive

\ FOSM -- $ANY $NONE $=? ---------------------------------------------------

# : =AnyOf ( Char &String Count -- Flag )
#       >r 2>r 0 2r> r>                 \ Bury flag
#       0
#       DO  2dup c@ =?
#         IF  2>r not 2r>  LEAVE        \ Set buried flag
#         THEN char+
#       LOOP 2drop ;

                                \ Use as << Bracket    s" ()" $Any >>
                                \ and    << NotBracket s" ()" $None >>
# : $Any ( -- postpones c a l -- )      \ Match char against any in string
#       s" =AnyOf c?"                   \ and advance pointer.
#       evaluate ; immediate

# : $None ( -- postpones c a l -- )     \ Match char against any not in string
#       s" 2>r dup 2r> =AnyOf not ??"   \ and do not advance pointer.
#       evaluate ; immediate

: $=? ( xt Char &String Count -- xt CharBeyond )
#       2>r drop                        \ Char is redundant
#       -1  thischar @ 2r>              \ Bury Continue flag under ThisChar
        dup >end >                      \ If string is exhausted...
#       IF  2drop  swap 0= swap         \ Cancel Continue flag
        ELSE  chars over + swap
          ?DO  dup c@ i c@ ch= not      \ If mismatch...
#           IF  swap 0= swap LEAVE THEN \ Cancel Continue flag
          char+
          1 chars +LOOP
#       THEN swap
#       IF dup thischar !  c@ EXIT THEN \ Continue
#       drop execute ;                  \ Backtrack

\ FOSM -- =CHAR =RANGE ------------------------------------------------------

: =CHAR ( Char -- )
        CREATE immediate  c,
        DOES> c@ s" literal =? c?" evaluate ;

: =RANGE ( FromChar ToChar -- )
        CREATE immediate  1+ c,  c,            \ Store ToChar, then FromChar
        DOES> dup c@  swap char+ c@
              S" literal literal" evaluate
              FD: S" over emit [char] - emit dup 1- emit  1 =?s +!" evaluate
              S" within c?" evaluate ;

\ FOSM -- <<  >> -----------------------------------------------------------

: ~<< ( xt -- j*x )
        SkipCaller
        SkipCaller                      \ Un-nest the pattern
        execute ;                       \ Then backtrack

: ~>> ( xt RA -- j*x )
        SkipCaller
        RAStash RAPut RAUnstash         \ Re-nest the pattern again
        execute ;                       \ Then backtrack

: (<<) ( ~Fail 1stChar -- ~Fail ~<< 1stChar )
                                FD: ." <<" .Next
        ['] ~<<  swap ;

: (>>) ( ~Fail ~<< AnyChar -- ~Fail AnyChar )
       (       i*x AnyChar -- RA ~>> AnyChar )
        over ['] ~<< =                  \ If all options taken
        IF nip
        ELSE Temp !                     \ Save AnyChar
          RAStash RACopy RAUnstash      \ Save Return Address for re-nesting
          ['] ~>>  Temp @               \ Restore AnyChar
        THEN ;

\ << and >> create a pattern word with the following structure:
\       (:) (<<) ... (>>) (;)
\ Note: If back-tracking is to work correctly, patterns can be used within
\       patterns, but not within : .. ; words.

: << ( -- )
        :  postpone (<<) ;
: >> ( -- )
        postpone (>>)  postpone ; ; immediate

\ Next 2 lines are for F-PC, where : calls ] to interpret the rest of the
\ definition, so we have to use F-PC's (:) instead.
FPC: : << ( -- )
FPC:        (:)  postpone (<<) ] ;


\ For debug, redefine << to echo the pattern at compile time.
#                               \ Since the input line won't contain ASCII 0,
#                               \ 0 WORD consumes the whole line.
FD: : <<
FD:      >IN @ >R CR CR ." << " 0 WORD COUNT TYPE R> >IN !
FD:      << ;

\ FOSM -- {  |  } {{ }} -----------------------------------------------------

512 2* stack VSTACK                     \ A stack to store 512 pairs of
                                        \ variable addresses and values.

: UNSTACK  ( &vstack -- )               \ Removes all variables stored on the
  vstack @ swap ?DO                     \ VStack and sets them.
    vstack 2pop !
  2 cells +LOOP ;

variable '~{                            \ Vector for ~{.  ~{ is temporarily
                                        \ re-vectored by FALL below.

: (~{) ( RA ThisChar VStack -- Char OptionFlag )
        SkipCaller
        unstack
        thischar !
#       RAGet RADrop RAPut               \ Jump back to optional path
                                FD: ."  - backtrack to {" .Next
        thischar @ c@
        false ;                          \ On re-try, match alternate.  \ CMJ

: ~{  ( s--s)
        SkipCaller  '~{ @ execute ;     \ Resume after backtracking

' (~{) '~{ !

: ({) ( Char -- RA ThisChar VStack ~{ Char OptionFlag )
        Temp !
        RACopy
        thischar @  vstack @  ['] ~{  Temp @
        true ;                          \ Initially match the option.   \ CMJ

\ When implemented using ANS Forth control flow words, the original structure
\ { .. }} is not compatible with { .. } so it has been replaced by
\ {{ .. }}.

                                FD: : .{  ." {"  .Next ;  : .}  ." }"  .Next ;
                                FD: : .|  ." |"  .Next ;
                                FD: : .{{ ." {{" .Next ;  : .}} ." }}" .Next ;

: { ( addr -- )                 FD: postpone .{
        postpone ({)  postpone IF ; immediate

: | ( addr -- addr )
        postpone ELSE           FD: postpone .|
        ; immediate

: }  ( -- addr )
        postpone THEN           FD: postpone .}
        ; immediate

: {{ ( addr -- )                FD: postpone .{{
        postpone BEGIN  postpone {  1 CS-ROLL ; immediate

: }} ( addr -- addr )           FD: postpone .}}
        postpone AGAIN  postpone } ; immediate

\ Lazy versions
                                FD: : .{L  ." {L"  .Next ;
                                FD: : .{{L ." {{L" .Next ;

: {L ( addr -- )                FD: postpone .{L
        postpone ({)  postpone 0= postpone IF ; immediate

: {{L ( addr -- )                FD: postpone .{{L
        postpone BEGIN  postpone {L  1 CS-ROLL ; immediate

\ FOSM -- *{  }* ------------------------------------------------------------

\ *{ .. }* loops until the count decrements to zero.  The loop count is kept
\ on the Return Stack because alternative paths within *{ .. }* may be left
\ on the Data Stack by { or {{.

: ~*{  ( xt  -- i*x )
        SkipCaller
        RAStash  r> drop  RAUnstash     \ Drop count from under Return Stack
        execute ;                       \ Backtrack

: ~}*  ( xt Count -- i*x )
        SkipCaller
        RAStash  >r  RAUnstash          \ Bury count under Return Stack
        execute ;                       \ Backtrack

: (*{)  ( Char Count -- ~*{ Char )
        RAStash  >r  RAUnstash          \ Bury count under Return Stack
        ['] ~*{  swap ;

: (}*)  ( ~*{ Char -- Count=0 Char false )               \ Continue processing
        (          -- Count>0 Char Count-1 true )        \ Branch back to *{
        (  xt Char -- xt Count=0 ~}* Char false )        \ Continue processing
        (          -- xt Count>0 ~}* Char Count-1 true ) \ Branch back to *{
        RAStash  r> Temp !  RAUnstash   \ Restore count from Return Stack
        over ['] ~*{ =
        IF nip                          ( -- Char )
        ELSE Temp @  ['] ~}*  rot       ( -- xt Count ~}* Char )
        THEN
        Temp @ 1- ?dup 0= ;

                                FD: : .*{ ." *{" .Next ;  : .}* ." }*" .Next ;

: *{  ( -- addr )               FD: postpone .*{
        postpone BEGIN  postpone (*{) ; immediate
: }*  ( addr -- )               FD: postpone .}*
        postpone (}*)  postpone UNTIL ; immediate

\ FOSM -- !{   }! ----------------------------------------------------------

variable HOLE
                                        \ Replaces the &Variable saved on
                                        \ the VStack with &Hole.  This stops
                                        \ the variable being changed by Unstack
: HIDEVAR ( &Variable &Stack -- )
  cell+ cell+  vstack @ cell+ cell+  swap
  ?DO
    i @ over = IF
      hole i !
    THEN
  2 cells +LOOP  drop ;

: ~!{  ( xt -- i*x )
        SkipCaller  unstack  RAStash
        r> r>  !                        \ Restore variable from Return Stack
        RAUnstash  execute ;            \ Backtrack

: ~}!  ( xt Char -- n &Variable i*x )
        SkipCaller  RAStash
        dup >r  dup @ >r  !             \ Save the variable to Return Stack
        RAUnstash  execute ;            \ Backtrack

: !{  ( Char n &Variable -- &TopOfVStack ~!{ Char )
        RAStash
        dup >r  dup @ >r                \ Save &Variable and default value
        !                               \ Set variable to n
        RAUnstash
        vstack @  ['] ~!{  rot ;

: }!  ( &TopOfVStack ~!{ Char -- Char )
      ( xt Char -- n &Variable )
        RAStash
        over ['] ~!{ =
        IF  nip
          r> r@ !  r>                   \ Restore &Variable and initial value
          rot hidevar
        ELSE  r> r>
          dup @ over  2swap !
          rot  ['] ~}! swap
        THEN RAUnstash ;

\ FOSM -- <<MATCH>> --------------------------------------------------------

1024 stack SAVED
variable Notes                                                          \ CMJ

: ~FAIL ( -- 0 )
        SkipCaller SkipCaller  0 ;

: INITVARS  ( $addr count -- )
        over dup  firstchar !  thischar !  chars
        + lastchar !
        depth olddepth !  vstack empty  saved empty
        0 catch# !
#       0 Notes !                                                       \ CMJ
        ['] (~{) '~{ ! ;                                                \ CMJ

: CLEANUP  ( s -- )
        depth olddepth @ DO  saved push  LOOP ;

: <<MATCH>>  ( $addr count 'pattern -- MatchFound? )
        >r  initvars  ['] ~fail  thischar @ c@  r>
        execute                         \ Execute the pattern.
        cleanup -1 ;                    \ ~fail will skip this.

\ FOSM -- END  ANY  SPC  -TRAIL  --------------------------------------------
                                FD: : .End ." end" .Next ;
: END  ( -- )                   FD: postpone .end
        s" >end 1 < ?? " evaluate ; immediate   \ More efficient than just
                                                \ << END >end 1 < ?? >>

                                FD: : .Any ." any" .Next ;
: ANY  ( -- )                   FD: postpone .any
        s" drop true c?" evaluate ; immediate   \ More efficient than just
                                                \ << ANY drop true c? >>
bl =char SPC
<< -TRAIL  {{ spc }} end >>

\ FOSM -- &{  }{  }& ------------------------------------------------------

variable (HEAD)
variable (TAIL)

: NOTEHEAD  ( --addr addr)
        thischar @ (head) ;
: NOTETAIL  ( --n addr)
        <start (tail) ;
: RESETTHIS  ( -- )
        drop  (head) @  dup c@ swap  thischar ! ;

<< LINEUP  ( -- )               FD: ." lineup" .Next
        <start (tail) @ = ?? >>


                                FD: : .&{ ." &{" .Next ;  : .}{ ." }{" .Next ;
                                FD: : .}& ." }&" .Next ;

: &{  ( -- )
        postpone notehead  postpone !{
                                FD: postpone .&{
        ; immediate
: }{  ( -- )
        postpone notetail  postpone !{  postpone resetthis
                                FD: postpone .}{
        ; immediate
: }&  ( -- )                    FD: postpone .}&
        postpone lineup  postpone }!  postpone }!
        ; immediate

\ FOSM  --  {!}  Notes  NOTE  NOTE@  SYNOPSIS  >N N@ N> ---------------------

: {!}  ( s n addr -- s )
        dup @ over  vstack 2push ! ;

1024 CONSTANT MaxNotes
MaxNotes array SYNOPSIS

: NOTE  ( Note -- )                             \ Save a note in SYNOPSIS
        Notes @  tuck synopsis !  1+ Notes {!} ;

: NOTE@  ( Index -- Note )                      \ Extract a note from SYNOPSIS
        synopsis @ ;

# : >N    ( Note -- )                             \ Alias for NOTE
#         POSTPONE note ; IMMEDIATE

# : N@    ( -- Note )                             \ Get latest note
#         Notes @ 1-  synopsis @ ;

# : N>    ( -- Note )                             \ Complement of >N
#         N@  Notes @ 1- Notes {!} ;

\ FOSM  --  FAIL ABANDON CUT{ }CUT <<ANOTHER>> -----------------------------

: FAIL  ( -- )                                                          \ CMJ
        S" 0 ??" evaluate ; immediate
: CATCH{  ( -- )
        S" catch#  !{" evaluate ; immediate
: }CATCH  ( -- )
        S" }!" evaluate ; immediate
: ~FALL ( RA ThisChar VStack -- )
        SkipCaller
        catch# @  throw# @ =
        IF  ['] (~{) dup '~{ !          \ restore normal backtracking
                                        FD: ." cancel falling through" .Next
        ELSE unstack drop RADrop        FD: ." fall through" .Next ." {" .Next
        THEN
        execute ;                       \ backtrack

: FALL  ( label -- )                    FD: ." set backtrack to fall through" .Next
        throw# !  ['] ~fall '~{ ! ;     \ set to fall through alternatives
: <THROW  ( -- )
        S" fall fail" evaluate ; immediate

variable LABEL#  0 label# !

: LABEL  ( -- )
        1 label# +!  label# @ CONSTANT ;

label ABANDONLABEL
: ABANDON  ( -- )                                                        \ CMJ
        S" abandonlabel <throw" evaluate ; immediate

: LOCAL  ( -- label )
        label# @ ;
: LABEL+  ( -- label &label )
        local 1+  label# ;
: LOCAL{  ( -- )
        S" label+ !{" evaluate ; immediate
: }LOCAL  ( -- )
        S" }!" evaluate ; immediate

: {CATCH}  ( -- )
        S" catch{ { | fail } }catch" evaluate ; immediate              \ CMJ

variable TMP
: THROWTMP  ( -- )
     S" { | tmp @ <throw }" evaluate ; immediate                       \ CMJ
: {THROW}  ( label -- )
        S" tmp !{ throwtmp }!" evaluate ; immediate

: CUT{  ( -- )
        S" local{ local {catch}" evaluate ; immediate
: }CUT  ( -- )
        S" local {throw} }local" evaluate ; immediate

: EXCISE (  i*x Char -- Char )          FD: ." excise" .Next
       >r 4 0 DO 2drop LOOP RADrop r> ;

: /{    ( -- )
     S" cut{ { " evaluate ; immediate
: }/    ( -- )
     S" local <throw | excise } }local" evaluate ; immediate

label -MTCH
: //{   ( -- )
        S" -mtch {catch} { cut{ -mtch {throw}" evaluate ; immediate
: }//   ( -- )
        S" }cut fail | excise }" evaluate ; immediate


: <<ANOTHER>> ( -- MatchFound? )
        saved empty?
        IF 0
        ELSE depth olddepth !
          ['] (~{) '~{ !                                                \ CMJ
          BEGIN  saved pop saved empty? UNTIL
          fail cleanup -1  THEN ;

# cr .( Essential FoSM compiled )

\ Optional FoSM  --  $ $- --------------------------------------------- \ CMJ
# cr .( Compiling optional FoSM )

\ Note: The following 2 words are generally useful within FoSM as they avoid
\       creating named constants using =CHAR and =RANGE.

                                        \ Macro to pull a character from the
                                        \ input stream and output text to
                                        \ compile a match with it, similar to
                                        \ =CHAR.  Eg "$ A".
                                        \ Use only within a pattern.
: $  ( -- )
        bl word count 0= ABORT" $ expects a character"
        c@  S" literal ch= c?" evaluate ; immediate

                                        \ Macro to pull 3 characters from the
                                        \ input stream and output text to
                                        \ compile a match with them, similar to
                                        \ to =RANGE. Eg "$- 0-9".
                                        \ Use only within a pattern.
: $-  ( -- )
        bl word count
        3 = not ABORT" $- expects 3 characters"
        dup c@  swap char+ char+ c@ 1+  swap
              S" literal literal" evaluate
        FD: S" over emit [char] - emit dup 1- emit  1 =?s +!" evaluate
              S" within c?" evaluate ; immediate

                                \ Faster than using $Any and $None as look up
                                \ is more efficient.  Use as:
                                \   : ()String  s" ()" ;
                                \   ()String AnyOf Any()
                                \ to create a table Any() matching any of "("
                                \ or ")" for use as:
                                \   << Bracket  Any() c? >>
                                \   << NotBracket  dup Any() not ?? >>
variable TempTable

: CreateTable (  -- )
        create here TempTable !
        128 chars allot
        TempTable @ 128 0 fill ;

: FillTable ( &String Count -- )
        0
        DO true over c@                 \ Get char from String
          chars TempTable @ + c!        \ Set matching entry in table to true
          char+
        LOOP drop ;

: AnyOf ( C: &String Count -- )
        ( R: Char -- IsMember )
        CreateTable
        FillTable
  DOES> swap chars + C@ ;               \ Look up char in table

                                \ More convenient than AnyOf is AnyOf$:
                                \   AnyOf$ Any() ()
                                \ to create a table Any() matching any of
                                \ "(" or ")" for use as:
                                \   << Bracket  Any() c? >>
                                \   << NotBracket  dup Any() not ?? >>
: AnyOf$ ( R: Char -- IsMember )
        CreateTable
        bl word count
        FillTable
  DOES> swap chars + C@ ;

\ Optional FoSM  --  C{  }C{  }C ---------------------------------------------

variable FROM
variable CNT

: 0CNT  ( -- 0 addr)
        0 cnt ;
: INC  ( -- )
        cnt @ 1+  cnt {!} ;

<< OK?  cnt @  from  @  < ?? >>
<< DONE?  cnt @ from  @ = ?? >>

: C{  ( -- )
        S" from !{ 0cnt !{ { ok?"  evaluate ;  immediate         \ CMJ
: }C{  ( -- )
        S" inc } { ok?"  evaluate ;  immediate                   \ CMJ
: }C  ( -- )
        S" inc } done? }! }!"  evaluate ; immediate

\ Optional FOSM  --  P{  }P{  }P --------------------------------------------

variable FLAGS
: USED  ( s -- s )
       flags @ or  flags {!} ;

: USED?  ( n -- F )
       flags @ and 0= ;

variable CLAUSES
: >BIT  ( n--n)
       1 swap 1- 0 ?DO 2* LOOP ;
                                                                                                                                 
: P{  ( -- )
      clauses @  1 clauses !
      s" from !{ 0 flags !{  from @ *{ { 1 used? ??" evaluate ; immediate
: }P{  ( -- )
        clauses @ >bit  S" literal  used  |  {" evaluate
        1 clauses +!
        clauses @ >bit  S" literal used? ??" evaluate ;                                                                 immediate

: }P  ( -- )
        clauses @ >bit  S" literal used | fail" evaluate
        clauses @ 0 DO [compile] } LOOP
        s" }* }! }!" evaluate
        clauses ! ; immediate

# cr .( Optional FoSM compiled )

\ FOSM Tests ---------------------------------------------------------------

cr .( Executing FoSM tests )

\ The tests are designed to pass through when results match expectations, but
\ report and stop at any that are incorrect.
FD: : Return  ( -- )
FD:     ."  Return" key 13 = IF ( do nothing ) ELSE ABORT THEN ;
FD: : Continue  ( -- )
FD:     cr ." To continue, press" Return ;
FD: : Check  ( ResultFlag ExpectedFlag -- )
FD:      = IF ."  OK" ELSE ."  ERROR" Continue THEN ;
FD: : Passed?  ( ResultFlag  -- )
FD:        TRUE Check ;
FD: : Failed?  ( ResultFlag -- )
FD:        FALSE Check ;
FD: : Test ( -- MatchFlag )
FD:        0 =?s !
FD:        ' [char] # word count
FD:        cr [char] " emit 2dup type [char] " emit cr space rot <<match>>
FD:        dup not ."  -> " IF ." No match," ELSE ." Match," THEN
FD:        ."  chars matched = " =?s @ . ;

\ Character Test Patterns
FD: char A =char A  char B =char B  char C =char C  char D =char D
FD: char E =char E

# \ Range Test Patterns
# FD: char A char B =range A-B

\ FoSM Tests begin here -----------------------------------------------------

FD: << TChar  A >>
FD: Test TChar A# Passed?               Test TChar B# Failed?

# FD: << TRange  A-B >>
# FD: Test TRange A# Passed?              Test TRange C# Failed?

# FD: << TAnyOf  s" {}" $Any >>
# FD: Test TAnyOf {# Passed?              Test TAnyOf A# Failed?

# FD: << TNoneOf  s" {}" $None >>
# FD: Test TNoneOf A# Passed?              Test TNoneOf {# Failed?

FD: << TString  s" ABC" $=? >>
FD: Test TString ABC# Passed?           Test TString ABA# Failed?
# FD: Test TString AB# Failed?

FD: << TOptional  { A } B >>
FD: Test TOptional B# Passed?           Test TOptional AB# Passed?
FD: Test TOptional A# Failed?

FD: << TLazyOptional  {L A } B >>
FD: Test TLazyOptional B# Passed?       Test TLazyOptional AB# Passed?
FD: Test TLazyOptional A# Failed?

FD: << TAlternate  { A | B } >>
FD: Test TAlternate A# Passed?          Test TAlternate B# Passed?

FD: << TNest  TOptional TChar >>
FD: Test TNest ABA# Passed?             Test TNest A# Failed?

FD: << TMany  A {{ B }} C >>
FD: Test TMany ABBC# Passed?            Test TMany AC# Passed?

FD: << TLazyMany  A {{L B }} C >>
FD: Test TLazyMany ABBC# Passed?        Test TLazyMany AC# Passed?

FD: << TMultiple  3 *{ A }* >>
FD: Test TMultiple AAA# Passed?         Test TMultiple AA# Failed?

FD: variable N
FD: << TVariable 65 N !{ N @ =? C? }! >>
FD: Test TVariable A# Passed?

FD: << TEnd  { A B } End >>
FD: Test TEnd AB# Passed?               Test TEnd BA# Failed?

FD: << TAnd  &{ A B A }{ 3 *{ { Any } }* }& >>
FD: Test TAnd ABA# Passed?              Test TAnd ABC# Failed?

FD: << TNot  /{ { B } end }/ B B end >>
FD: Test TNot BBB# Failed?              Test TNot BB# Passed?

FD: << TAbandon  A { End | Abandon } >>
FD: Test TAbandon A# Passed?            Test TAbandon AB# Failed?

FD: << TCut  { A B | A } cut{ { B | B } }cut C >>
FD: Test TCut ABC# Passed?              Test TCut ABBC# Passed?

FD: : {}String s" {}" ;  {}String AnyOf {}
FD: << TAnyOf2  {} c? >>
FD: Test TAnyOf2 {# Passed?             Test TAnyOf2 A# Failed?

FD: << TNoneOf2  dup {} not ?? >>
FD: Test TNoneOf2 A# Passed?             Test TNoneOf2 {# Failed?

FD: << TCombs  3 C{ A }C{ B }C{ C }C{ D }C{ E }C >>
FD: Test TCombs ACD# Passed?            Test TCombs AAA# Failed?

FD: << TPerms  3 P{ A }P{ B }P{ C }P{ D }P{ E }P >>
FD: Test TPerms CBAD# Passed?           Test TPerms BA# Failed?

FD: cr .( FoSM tests completed )

\ APPENDIX ------------------------------------------------------------------

\ CHANGES FROM EUROFORML VERSION
\ ==============================
\ Where the code given here differs from EuroFORML, some changes were made
\ for ANS compatibility.  Other changes are marked with the comment \ CMJ.
\ These are:
\ 1. The syntax { .. | .. } and { .. | .. }} cannot be achieved portably and
\    has been replaced by { .. | .. } and {{ .. }}.
\ 2. Greedy evaluation is now the default.
\    Lazy evaluation (signified by L) is also available.
\    The option { .. } is matched first, skipped on re-try.
\    {L .. } reverses this.
\    {{ .. }} matches as many times as possible.
\    {{L .. }} matches as few times.
\ 3. DOES<< .. >>DOES has been dropped in favour of macros which are more
\    efficient.
\ 4. ABANDON is now a pattern, not a label.
\ 5. Optional debug facilities (see FoSMDebug) print the progress of
\    matching.
\ 6. Optional words $ $- provide anonymous patterns.
\ 7. Optional test words (see end of file) check the correct operation of
\    FoSM.


\ SUGGESTIONS FOR THE NEXT VERSION
\ ================================
\ Add a 'positive closure' construct:
\ {{ .. }} is known as a '*' Kleene closure, matching 0 or more occurences.
\ X {{ X }} is known as a '+' positive closure, matching 1 or more.
\
\ Provide a macro for the common construction:
\       Cut{ N *{ { .. } }* }Cut
\
\ Add compiler security to match the pairs: << { {{ !{ /{ &{ Cut{
\ Add compiler security for use outside patterns.
\ Add run-time checks for stack over/underflow.
\
\ Consider moving 0 NOTES ! into INITVARS to simplify setting up.
\
\ Consider a faster version of UPC.
\
\ Comments from Barrie Stott:
\ Remove duplicate code in tutorial
\ Extend FD: to turn off messages, to turn off tests
\ Matching against input stream, including REFILL
\ An overview including 'useful for' and 'not useful for'

