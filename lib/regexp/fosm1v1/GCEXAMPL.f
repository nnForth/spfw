\ File: GCEXAMPL.SEQ
\ Date: 14-Dec-96
\  Aim: Sample FoSM code by Gordon Charlton documented in EuroFORML '91 and
\       '92 and ported (where possible) to ANS Forth by Chris Jakeman.

\ To explore FoSM, we need a test word:
        : TRY ( -- )
                '  0 word count rot <<Match>>
                IF ."  -> Match" ELSE ."  -> No match" THEN ;


\ FOSM  --  demonstration, match a pedantic fp number

char - =char NEG
char . =char POINT
char E =char EXP
char 0 =char ZERO
char 0 char 9 =range 0-9
char 1 char 9 =range 1-9

variable OF
<< 0-9S  of @ *{ { 0-9 } }* >>
<< INTEGER  { neg } 1-9  5 of !{ 0-9s }! >>
<< FRACTION  point  0-9  7 of !{ 0-9s }! >>
<< NON-ZERO-NUM  integer { fraction } >>
<< 0.NUM  zero { fraction } >>

<< NON-ZERO-FRAC  &{  {{ 0-9 }} 1-9 {{ 0-9 }}
                  }{  8 *{ { any } }*  }&  >>

<< -0.NUM  neg zero point non-zero-frac >>
<< NUMBER  { non-zero-num | { 0.num | -0.num } }
             <start 15 < ??  >>

<< EXPONENT upc exp  { { neg } 1-9  2 of !{ 0-9s }! | zero } >>

<< FPNUMBER  number { exponent } -trail >>

\ Try TRY FPNumber 1.23


\ FOSM  --  PALINDROME, the improved version

\ Ignores non-alphabetic characters. Case is not significant.
\ Will match proper palindromes, like "Too hot to hoot!"

: A-Z ( ch--flag)  upc [char] A [ char Z 1+ ] literal within ;

<< ALPHA  a-z c? >>

<< -ALPHA  a-z not  c? >>
<< -ALPHAS  {{ -alpha }} >>

variable CH

<< PartPalindrome           ( -- 1stChar )                              \ CMJ
        -alphas dup ch !{ alpha { recurse | -alphas alpha }
                         -alphas ch @ ch= c? }! -alphas >>
<< Palindrome PartPalindrome End >>                                     \ CMJ

\ Try TRY PALINDROME A man, a plan, a canal - Panama!


\ FOSM  --  demonstration, respace a string of Forth
\ Note: This code is not portable, since SWARM traverses the dictionary and
\       .WORDS prints the name of a word.

variable PTR
: D-COUNT  ( addr--addr n) count 31 and ;

<< SWARM  {{ ptr @  name> >link @  dup ptr !  0= not ?? }} >>
<< V-WORD  last @ ptr
           !{ swarm ptr @ d-count $=?  ptr @ note }! >>

<< V-WORDS  0 Notes ! caseoff  {{ v-word }} end >>

: .WORDS Notes @ 0 ?DO  i note@ .id space LOOP ;

: RESPACE  0 word count ['] v-words <<match>>
        BEGIN WHILE cr ."  --> " .words  <<another>> REPEAT
        cr ." No more " ;


\ FOSM  --  demonstration, a simple calculator
\ Note: This code is not portable, as it builds a : .. ; definition in Data
\       Space.  For an alternative approach, building a string which is
\       compiled using EVALUATE, see Rex at the end of the tutorial file,
\       TUTOR1V1.TXT.  For an alternative calculator, see EVAL also in the
\       tutorial file.

variable VALUE  variable TEMP
char 0 char 9 =range DIGIT  char - =char MINUS

: CH>NUM ( ch--n)  [char] 0 - ;

<< +DIGIT  dup ch>num temp !{ digit  value @ 10 * temp @ + value {!} }! >>

: LIT ( -- n )
        R> DUP CELL+ >R @ ;

<< NUMBER  1 temp !{  0 value !{
               { minus -1 temp {!} }
               +digit  {{ +digit }}  /{ digit }/
               ['] lit note  value @ temp @ * note }! }! >>

: ^ ( n n--n)  dup 0< abort" Can't raise to negative power"
               1 swap 0 ?DO  over * LOOP nip ;          ( 76DD )

: // ( n n--n) dup 0= abort" Can't divide by zero" / ;
 char + =char PLUS   char / =char DIVIDE  char * =char TIMES
 char ^ =char POWER  char ( =char LPAREN  char ) =char RPAREN

variable 'expr  << EXPR  'expr @ execute >>

<< PRIMARY { number | lparen expr rparen } >>

<< FACTOR  primary {{ power primary  ['] ^ note }} >>

<< TERM  factor {{ dup temp !{ { times | divide } factor
        temp @  [char] /  =
          IF ['] // note ELSE ['] * note THEN }! }} >>

<< (EXPR) term {{ dup temp !{ { plus | minus } term
        temp @  [char] - =
          IF  ['] - note  ELSE  ['] + note  THEN }! }} >>
' (expr) 'expr !
' ch>num @ constant DOCOL
<< (CALCULATE)  0 Notes !  docol note
                expr -trail  ['] exit note >>

: CALCULATE
        0 word count  ['] (Calculate)  <<match>>
        IF cr ." Valid expression"
                0 note@ execute  cr ." --> " .
        ELSE cr ." Invalid expression "
        THEN ;

\ Try CALCULATE 1+2


