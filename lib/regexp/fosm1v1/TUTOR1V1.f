\ File: TUTOR1V1.TXT Introduction To FoSM - Forth String Matcher
\ 15-Dec-96
\ This tutorial contains text which can be interpreted.

\ FoSM is an extension to Forth which matches strings with pre-defined patterns.
\ It was developed by Gordon Charlton and ported to ANS Forth by Chris Jakeman,
\ both members of FIG UK.  Gordon has presented two papers on the design and
\ use of FoSM to EuroFORML in 1991 and '92, but this introduction includes
\ some unpublished material.

\ A pattern-matcher is a valuable tool which belongs in every Forth user's
\ toolbox.  It has multiple uses.  Gordon was inspired to develop FoSM after
\ early attempts in Pascal to validate user's input.  For example, FoSM can be
\ programmed to match user's input against a floating-point number, a filename,
\ a date or even an e-mail address.

\ Patterns may contain optional parts, loops and alternatives, so matching
\ cannot always proceed in a strict sequence.  When a mis-match is
\ encountered, FoSM undoes its work, back-tracking as far as the most recent
\ untried choice and then tries to match the next possibility.  FoSM does this
\ automatically and, because its patterns are compiled Forth code, it does
\ this efficiently too.

\ But FoSM is not limited to matching patterns.  It can be combined with
\ regular Forth to do more; for example to report why and where the input is
\ incorrect.  In the process of matching a number or a date, FoSM can also be
\ working out the value of that number or date.

\ FoSM can be used, like Unix's "grep", to search for patterns in text.  But
\ as well as linear text, FoSM can also search a data structure such as the
\ Forth dictionary.  With a few optional words, FoSM can match combinations of
\ patterns (eg. any 2 of A, B or C) or permutations (eg any 2 of A, B or C in
\ any order).

\ Best of all, it can be used to parse and compile little languages.  You can
\ build an infix calculator with FoSM or a convenient language for searching
\ and replacing text (see below).

\       CONTENTS
\       FoSM components
\       Tutorial 1 - Using FoSM on its own
\                  - FoSM Debug
\       Tutorial 2 - Using Forth with FoSM
\                  - Validation
\                  - Parsing
\                  - Scoped Assignment
\                  - Evaluating
\                  - Translating (builds a little language for text searching)


\ FoSM Components -----------------------------------------------------------

\ FosM provides several ways to create a pattern:
\        << <P> .. >>    creates a pattern <P>
\      c =Char <C>       creates a pattern <C> to match character c
\    a b =Range <R>      creates a pattern <R> to match any char. from a to b
# \                             inclusive
# \  a l =AnyOf <A>      creates a pattern <A> to match any char in string
# \                             address a, length l
\ (Anonymous patterns can also be built, see $ and $- below).
\
\ Some patterns are pre-defined:
\        Any             matches any single character
\        End             matches the end of text
\        -Trail          matches trailing spaces
\        Spc             matches a single space
\        Fail            never matches and starts back-tracking
\        Abandon         stops all matching
\
\ FoSM's structure words are used in pairs around a sub-pattern (SP):
\        { .. }          an optional SP
\        { .. | .. }     alternative SPs
\       {{ .. }}         an SP matched 0 or more times
\     n *{ .. }*         an SP matched n times (where n > 0)
\       &{ .. }{ .. }&   two SPs which must both match
\       /{ .. }/         an SP which must not match
\   n v !{ .. }!         v is set equal to n before and after the SP
\     Cut{ .. }Cut       an SP which is skipped during back-tracking
\
\ FoSM's patterns are 'greedy', matching as many characters as possible.  For
\ 'lazy' alteratives, use:
\       {L .. }
\      {{L .. }
\
\ Use the following words to build custom patterns:
\      f C?              if f is true, advances to the next character of text
\      f ??              if f is false, starts back-tracking to match again
\    a l $=?             matches text to a string at address a, length l
# \    a l $Any            matches a char. to any in string address a, length l
# \    a l $None           matches a char. to any not in string address a,
\                               length l
\        <Start          no. of characters matched so far
\        >End            no. of characters still unmatched
\        {!}             same as ! but undone by back-tracking
\
\ FoSM maintains a stack of notes (synopsis) which is undone by back-tracking
\      n Note            push integer n to the synopsis stack
\      i Note@           fetch integer at entry i from the synopsis stack
\      n >N              abbreviation for Note
\        N@ n            fetch latest note
\        N> n            pop latest note from synopsis stack
\
\ The remaining words are:
\  a l p <<Match>>       matches text at address a, length l to pattern p
\        <<Another>>     finds the next match


\ TUTORIAL PART 1 - Using FoSM on its own ------------------------------------

\ To explore FoSM, we need a test word:

        : TRY ( -- )
                '  0 word count rot <<Match>>
                IF ."  -> Match" ELSE ."  -> No match" THEN ;


\ Note: Since the input line won't contain ASCII 0, 0 WORD will read the whole
\ line.
\ Let us start with a pattern for a 3 digit decimal integer:

        char 0 char 9 =Range 0-9
        << 3DIGIT-A  0-9 0-9 0-9 >>                     \ Match "123xxx"

\ The following command will report "-> Match".

        TRY 3Digit-a 999

\ Notice that the pattern 3DIGIT-A contains 3 patterns.  Patterns can be
\ nested to any depth just like : .. ; words.

\ 3DIGIT-A will not match "99A" nor "99".  It will match "999ABC" because
\ <<MATCH>> stops and reports success as soon as a match is found and skips
\ any remaining characters.  To force a match of all the characters, add the
\ END pattern as in:

        << 3DIGIT-B  0-9 0-9 0-9 End >>                 \ Match "123"

\ but to allow trailing spaces, use -TRAIL instead:

        << 3DIGIT-C  0-9 0-9 0-9 -Trail >>              \ Match "123   "

\ To repeat a pattern 0 or more times, use {{ .. }}.  So to ignore leading
\ spaces, use the pattern SPC as in:

        << 3DIGIT-D  {{ Spc }} 0-9 0-9 0-9 End >>       \ Match "  123"

\ and to ignore any leading characters, use the pattern ANY as in:

        << 3DIGIT-E  {{ Any }} 0-9 0-9 0-9 End >>       \ Match "abc123"

\ The construct {{ .. }} is "greedy". It matches as many occurences of the
\ sub-pattern as possible before moving on to the rest of the pattern.  The
\ alternative construct {{L .. }} is "lazy" and matches zero or as few as
\ possible.

\ As a shorthand for "0-9 0-9 0-9", use N *{ .. }* as in:

        << 3DIGIT-F  3 *{ 0-9 }* End >>                 \ Match "123"

\ Note that *{ .. }* only takes positve numbers as parameters, not 0.
\ We can extend our pattern to include negative integers with { .. }:

        char - =Char MINUS
        << 3DIGIT-G  { Minus } 3 *{ 0-9 }* End >>       \ Match "123" & "-123"

\ In this pattern, the MINUS is optional.  FoSM will try to match it, but if
\ this leads to a mis-match now or later, then FoSM back-tracks and tries
\ again skipping the MINUS.  FoSM will try every alternative in turn until
\ they are exhausted or a match is found.  An alternative to { .. } is
\ {L .. } which, like {{L .. }}, is "lazy" and initially skips the
\ sub-pattern.

\ We can choose between 2 alternatives with { .. | .. } as in:

       char + =Char PLUS
       << 3DIGIT-H  { Plus | Minus } 3 *{ 0-9 }* End >> \ Match "+123" & "-123"

\ which matches "+123" and "-001" but not "666".

\ So far we have considered exactly 3 digits.  If we want to match one or more
\ digits then we could use:

        << NDIGIT-I  0-9 {{ 0-9 }} End >>

\ as FoSM does not provide a construct for one or more (known as positive
\ closure).  To suppress leading zeroes, we might use:

                char 0 =char ZERO
        char 1 char 9 =range 1-9
        << NDIGIT-I  { Zero | 1-9 {{ 0-9 }} } > End >>

\ which matches "0" or any length of integer which begins "1-9".  Another way
\ to do this is to use the "not .. and" construct, /{ .. }/.  For example:

        << 1-9  /{ Zero }/ 0-9 >>
        << NDIGIT-J  { Zero | 1-9 {{ 0-9 }} } End >>

\ The pattern 1-9 will match anything which is not "0" and which also matches
\ the pattern 0-9.  Note that /{ .. }/ does not advance the text pointer at
\ all.

\ How do we match an integer with up to 3 digits?  One way is to use
\ *{ { .. } }* as in:

        << 3DIGIT-K  3 *{ { 0-9 } }* End >>

\ which matches "999", "99", "9" but also "", which is undesirable.
\ To match 1 to 3 digits we might write

        << 3DIGIT-L  0-9  2 *{ { 0-9 } }* End >>

\ One more construct is the "and", &{ .. }{ .. }& which matches a string
\ against two patterns at once.  For example:

        << ZEROES  &{ 3digit-l }{ 1-9 {{ Zero }} }& >>

\ will match "1", "20" and "600".

\ The pattern << 3DIGIT-K  3 *{ { 0-9 } }* End >> has a sting in the tail.  If
\ we try to match the string "123X" then "123" will match to "3 *{ { 0-9 } }*"
\ but "X" will not match to "End".  FoSM will then back-track and try other
\ ways to match "123X".

\ The other 7 possibilities it will find also fail.  These are:
\        {0-9} {0-9} {} end
\        {0-9} {} {0-9} end
\        {0-9} {} {} end
\        {} {0-9} {0-9} end
\        {} {0-9} {} end
\        {} {} {0-9} end
\        {} {} {} end

\ In this case, the back-tracking is wasted effort and slows matching
\ unnecessarily.  For an 8-digit integer, there will be 256 possibilities
\ which leads to a very slow result.

\ One solution is to use the pattern ABANDON:

        << 3DIGIT-M  3 *{ { 0-9 } }* { End | Abandon } >>

\ If END fails then FoSM will next try the alternative ABANDON.  ABANDON is a
\ special pattern which stops all matching at once.

\ A more selective way to control unwanted back-tracking is to use
\ CUT{ .. }CUT which skips just a part of the pattern during back-tracking.
\ For example:

        << 3DIGIT-N  cut{ 3 *{ { 0-9 } }* }cut end >>

\ CUT{ .. }CUT structures can be nested.

\ The remaining FoSM words: C?, ??, $=?, <START, >END, {!}, NOTE and NOTE@ are
\ covered in the next part of the tutorial.


\ FoSM Debug
\ ==========
\ FoSM is supplied with FOSMDEBUG set TRUE to compile in extra debug code.
\ The debug prints the progress of each match.  For example, using TEST and
\ PASSED? defined in ANS1V1.SEQ, entering:
\
\     << P { B } A >>
\     Test P A# Passed?
\
\ will print:
\
\   << P { B } A >>       - The pattern is echoed when it is compiled
\   Test P A# Passed?
\   "A"                                 - text to match
\    <<                                 - start of pattern
\    {                                  - option
\    B - backtrack to {                 - mismatch
\    }                                  - option end
\    A -> Match, chars matched = 1      - matching complete

\ The number of character matches made is a useful check on the performance
\ of a pattern.  Is it doing more work than you expected?


\ TUTORIAL PART 2 - Using Forth With FoSM ------------------------------------

\ FoSM provides five test words which control matching:
\       C?, ??, $=?, $Any and $None.
\ Any mis-match leads to these words invoking back-tracking.  Note that
\ matching is started by the FoSM word <<MATCH>> which places the first text
\ character on top of the Data Stack and then executes the pattern.  However,
\ it is the pattern which tries to match the text.

\ Use C? ( Matched? -- NextChar ) within a pattern after matching a single
\ character, passing it a flag.  After a successful match, C? advances the
\ text pointer - otherwise it back-tracks.  For example, the space pattern can
\ be defined as:

        << SPC  bl = C? >>

\ Use ?? ( Continue? -- ) within a pattern to test a flag and continue or
\ back-track.  For example, the end pattern can be defined as:

        << END  >End 1 < ?? >>

\ where >END gives the number of characters remaining to be matched in the
\ text.  Similarly, <START gives the number of characters already matched in
\ the text.

\ Use $Any ( TextChar StringAddr Length - NextTextChar ) to match the text
\ character against any of the those in a string.  $None is the complement to
\ $Any but does not advance the text pointer.  For example, use:

        << Bracket  s" ()" $Any >>

\ to match either "(" or ")".

\ Finally, use $=? ( TextChar StringAddr Length -- NextTextChar ) to match
\ text against a string.

\ Note that if back-tracking is to work correctly, the words C?, ??, $Any,
\ $None and $=? must only be used within << .. >> patterns, never within
\ : .. ; words.  Also patterns themselves must only be used within patterns.

\ FoSM words such as C? may alter the Data Stack, the Return Stack and the
\ flow of control.  Take care that any Forth words used within a FoSM pattern
\ do not permanently change the Data Stack, Return Stack or flow of control.

\ For example, the pattern 3DIGIT-K above which matched 0 to 3 digits:

        << 3DIGIT-K  3 *{ { 0-9 } }* End >>

\ could be re-written to match any number of digits followed by a test that
\ the length was less than 4 digits:

        << 3DIGIT-O  {{ 0-9 }} End  <Start 4 < ?? >>


\ Validation
\ ==========
\ As well as checking that input is correct, we can find the location and
\ type of the error with:

        variable ErrorOffset
        variable ErrorFound

        : E! ( Code -- )                \ Save the location of the error
                <Start ErrorOffset !    \ within the text and its code.
                ErrorFound ! ;

        : " ( ++ -- &String )           \ Saves a counted string in Data Space
                here  [char] " word
                2dup c@ 1+              \ Allow for the Count char.
                chars dup allot         \ Reserve space.
                move ;

        : ErrorCode ( &String -- )      \ Creates an error which prints
          CREATE ,                      \ itself.  The execution token is
          DOES>     ( -- )              \ used as the error code.
                cr ErrorOffset @ spaces ." ^"
                cr ." ERROR: " @ count type ;

        : ShowError ( -- )
                ErrorFound @ execute ;

        " Invalid character"  ErrorCode InvalidChar
        " Number too long"    ErrorCode NumberTooLong

        << 3DIGIT-P  3 *{ { 0-9 } }*    \ 0 - 3 digits
                { End                   \ Match is OK
                |                       \ Error found
                  { 0-9  ['] NumberTooLong E!   \ If it's a digit
                  | ['] InvalidChar E! }        \ Else
                  Abandon } >>

\ As soon as an error is found, we use ABANDON to stop matching.  This avoids
\ any inefficient back-tracking.  Then we can use ShowError to indicate the
\ location of the error and its type.


\ Parsing
\ =======
\ We can use FoSM to carry out some analysis during matching.  In file
\ GCEXAMPL.SEQ Gordon has provided an example of a 5 function integer
\ calculator.  Using ! within a pattern is unsafe, since FoSM does not execute
\ in a linear fashion but undoes and re-does sub-patterns as needed to achieve
\ a match.

\ FoSM provides {!} as a safe version of ! and undoes each {!} when
\ back-tracking past it.  We can use {!} to validate an integer and calculate
\ its value in a single pattern:

        variable Integer
        : Char>Num ( char -- 0-9 )      \ Suitable only for 0-9
                [char] 0 - ;
        : AddDecimal ( Char -- NewTotal )
                Char>Num
                Integer @ base @ *  + ;

        << NDIGIT-Q  0 Integer !  {{ dup AddDecimal Integer {!} 0-9 }}  End >>

\ Note that it is convenient to use AddDecimal while the current character is
\ available and before the pattern 0-9 is reached.  It doesn't matter that the
\ character may not be a valid digit, because 0-9 will then back-track and
\ undo the {!}.

\ In the previous section on validation, we didn't use {!} to save the error
\ information as we wanted the values to persist even after back-tracking.


\ Scoped Assignment
\ =================
\ FoSM also provides the construct "N V !{ .. }!", which sets the variable V
\ to the value N at the start of the sub-pattern but also sets the variable V
\ back again at the end of the sub-pattern.  This ensures that it is safe to
\ change V within the sub-pattern, because V will be restored at the end of
\ the sub-pattern.

\ For an example of its use, see combinations and permutations in GCEXAMPL.SEQ


\ Time Of Day - A Sample Application
\ ==================================
\ This example shows how a complex set of rules can be implemented in just a
\ few lines of FoSM patterns.

\ FoSM pattern TimeOfDay to validate and evaluate time of day, eg:
\          1:20  01:20  :80  all evaluate to 80 minutes
\ 3:  03:  3:00  03:0  :120  all evaluate to 120 minutes
\  1:00pm  1PM  13:00  :780  all evaluate to 780 minutes
\ -1:00   80  3  :  1:60  13pm  14am  are all invalid.
\ Spaces are not allowed either.

\ Test this with
\       Try TimeOfDay 1:20
\       N@ .

\ TimeOfDay saves and restores values on the Note Stack using >N N@ and N>.
\ Any mismatch will back-tack and undo changes to this Note Stack.

                                        \ Used by Digit to accumulate decimals
: AddDecimal    ( Char Total -- NewTotal )
                10 * swap Char>Num + ;

\ FoSM patterns use << <name> .. >> as a shorthand for : <name> (<<) .. (>>) ;
\ FoSM saves integers on its NOTE stack using >N N@ and N>.

<< Digit        dup N> AddDecimal >N    \ Accumulate decimal digit.
                0-9 >>                  \ Pattern matching "0" to "9".  If
                                        \ it fails, then N stack is restored.
<< Digits       0 >N                    \ Initial value saved on N stack.
                {{ Digit }} >>          \ {{ .. }} for 0 or more digits.
<< Hours        Digits >>               \ An alias.
<< AM           s" AM" $=? >>           \ Pattern to match "AM" or "am".
<< PM           s" PM" $=? >>
                                        \ For AM/PM reject hours outside 1-12.
<< CheckHours   N> N@ swap >N           \ Get hours from N stack. Minutes are
                                        \ on top.
                1 12 1+ within ?? >>    \ ?? back-tracks on fail flag.

: AdjustHours   ( hhAM/PM -- hhSinceMidnight/Noon )
                12 mod ;                \ Allow for sequence 11am, 12pm, 1pm

<< Meridian     { AM  CheckHours        \ { .. | .. } for AM or PM
                  N> N> AdjustHours >N >N
                | PM  CheckHours
                  N> N> AdjustHours
                  12 + >N >N } >>       \ Convert to 24 hour notation

<< CheckMinutes N> N@ swap >N           \ Get hours from N stack.
                0 > IF                  \ If hour <> 0,
                  N@ 0 60 within ?? THEN >>     \ reject mins outside 0-59.

<< Minutes      Digits  CheckMinutes >>

<< TimeOfDay    Hours
                { $ :  Minutes          \ $ : matches ":"
                  { Meridian }          \ { .. } for optional pattern
                | 0 >N  Meridian }      \ If ":" missing, add 0 for minutes
                End                     \ End ensures all chars are matched
                <Start 1 > ??           \ Length > 1 rejects ":" and "0"
                N> N> 60 * + >N >>      \ Convert Hrs & Mins to minutes
CaseOff                                 \ Allow pm and am as well as AM and PM


\ Evaluating
\ ==========
\ No pattern-matcher can be complete without a calculator to evalulate an
\ expression.  This one is called EVAL and, while Forth evaluates expressions
\ in Reverse Polish notation, EVAL will calculate "infix" expressions like:
\
\       EVAL 1 + ( 2 * 3 - -4 + (99/4) ) -> 35
\
\ Spaces are not significant.  The operators + - * / have equal priorities.
\ It would be easy to give * / priority over + - by adding another pattern,
\ but I prefer to use () to specify priorities.
\
\ EVAL calculates the result after each operator and leaves it on the Note
\ Stack.  The result of sub-expressions using () are nested on the Note Stack
\ also.  EVAL uses >N, N@ and N> to save and recover these values.  It also
\ uses a recursive pattern to nest sub-expressions.
\
\ EVAL uses AddDecimal and 0-9 from above.

<< _s           {{ spc }} >>            \ 0 or more spaces

<< Digit        dup N> AddDecimal >N  0-9 >>    \ Accumulate decimal digit.

<< Number       { $ -  true >N | false >N }     \ Save negation flag
                0 >N  Digit  {{ Digit }}        \ 1 or more digits
                N> N> IF negate THEN >N >>      \ Negate -ve number

variable 'Expression                            \ Forward reference
<< Term         _s
                { Number
                | $ ( 'Expression @ execute     \ Recursive definition
                  _s  $ )  } >>

<< Operator     _s
                { $ +  ['] + >N                 \ Save xt of operator
                | { $ -  ['] - >N
                  | { $ *  ['] * >N
                    | $ /  ['] / >N } } } >>

<< Expression   Term
                {{ Operator Term                \ 0 or more operators
                   N> N> N> rot rot execute >N  \ Calc expression and save it
                }} >>
  ' Expression 'Expression !                    \ Complete forward reference

<< Calculator   Expression -Trail >>

: Eval          ( -- )
                0 word count ['] Calculator <<Match>>
                IF ."  --> " N@ .                       \ Print result
                ELSE ."  invalid expression" THEN ;     \ or error message


\ Translating
\ ===========
\ This last example is a substantial one, providing a complete utility called
\ Rex for searching text.  The text to be searched could be the Forth
\ Dictionary, a string or a complete text read from a file.  For simplicity,
\ the version given here is configured to search the Forth Data Space from
\ address 0 to HERE.

\ Introduction To Rex -------------------------------------------------------
\ To search the Forth Data Space for the pattern "A.C", where "." means any
\ character, you could use FoSM to enter:

\        << Search  {{L Any }}  $ A  Any  $ C >>
\        0 here ' Search <<Match>>
\        forget Search

\ where "$ A" creates an anonymous pattern that matches "A".  This is a bit
\ long-winded, so Rex reduces this simply to:

\        SDS A.C

\ where SDS stands for "search data space" and makes use of REXTRANSLATE.
\ REXTRANSLATE is built to translate patterns in a string-searching language
\ into patterns which FoSM can compile and execute.  The string-searching
\ language, called Rex for regular expression language, is quite powerful
\ and deliberately similar to the Unix tool "grep".

\ Some characters in Rex have special meanings:
\   Character   Rex Meaning             FoSM equivalent
\   =========   ===========             ===============
\       .       any character           Any
\       A       "A"                     $ A
\       A-Z     char. in range "A-Z"    $- A-Z
\      ~A       not "A"                 /{ $ A }/
\       A*      zero or more "A"s       {{ $ A }}
\       A?      "A" or ""               { $ A }
\     (ABC)?    "ABC" or ""             { $ A  $ B  $ C }
\     (A|BC)     "A" or "BC"            { $ A  |  $ B  $ C }
\     ^A        "A" at start of text    $ A
\      Z$       "Z" at end of text      $ Z End

\ "\" is the 'escape' character - a character following "\" loses any special
\ meaning.  For example: "\." is translated as just ".".

\ Some points to note:
\   - Use CASEON and CASEOFF to control case-sensitive matching as with FoSM.
\   - The groups marked by ( .. ) can be nested.
\   - The special characters ".*?~" can be applied to groups as well as single
\     characters.
\   - Rex allows multiple "or"s as in (A|B|C), which FoSM doesn't.
\   - FoSM anchors its pattern to the start of the text and Rex does not, so
\     Rex adds the prefix {{L Any }} to each FoSM pattern unless it finds "^"
\     at the start.

\ Operation Of Rex ----------------------------------------------------------
\ Rex operates in two stages, first translating "A.C" into
\
\       << RexSearch  {{L Any }}  $ A  Any  $ C >>
\
\ and then using EVALUATE to interpret text equivalent to:
\
\       ' RexSearch  0 here <<Match>>  forget RexSearch


\ Code begin here ...
decimal

\ Synopsis ------------------------------------------------------------------
\ Translation is achieved by copying individual characters to FoSM's
\ synopsis array.  NOTE is used to do this and FoSM undoes the synopsis if
\ necessary during back-tracking.  Each entry in the synopsis is one cell
\ wide, so once translation is complete, the synopsis is copied back to a
\ string which can be passed to EVALUATE.

here                                    \ Create a buffer to hold translated
MaxNotes chars allot                    \ text - same size as Synopsis array.
constant RexBuffer

                                        \ Copies a string to the Synopsis.
                                        \ Assumes Count > 0 and
                                        \ Notes + Count < MaxNotes
: String>Note   ( &String Count -- )
                over + swap
                DO  i c@ note  1 chars  +LOOP ;

                                        \ Copies Synopsis to a string.
: Note>String   ( &String MaxSize -- )
                Notes @ < ABORT" ABORT: String buffer too small"
                Notes @ 0>
                IF Notes @ 0
                  DO  i Note@ over c!  char+  LOOP
                THEN drop ;

: .Notes        ( -- )                  \ Print the synopsis (for debugging)
                HERE MaxNotes Note>String
                HERE Notes @ type ;
                                        \ Copies a string to the Synopsis
                                        \ prefaced by a space.
: $Note         ( &String Count -- )
                dup 0= ABORT" $Note expects a string"
                bl Note  String>Note ;

                                        \ Pulls a string from the
                                        \ input stream and copies it to the
                                        \ Synopsis array.
: N" ( -- )
        postpone s"  postpone $Note ; immediate


\ Error Detection -----------------------------------------------------------
\ (This requires ERRORCODE from the section Validation.)

\ All errors fall into 2 classes:
" unexpected character"  ErrorCode InvalidChar
" ) expected"            ErrorCode )Missing


\ Patterns Which Translate -------------------------------------------------
\ grep uses \^$*-.?(|) also [] [: :] \{ \}
\ Rex  uses \^$*-.?(|) also ~
\ Rex achieves more with ~() than grep does with ()[^] and does it with a more
\ regular syntax.

                                        \ The results from the search end up
                                        \ in these variables.
variable FoundAt                        \ Address where match begins.
variable FoundChars                     \ Length of match in chars.

AnyOf$ SpecialChar ()*-.?^$\|~  \ Build a table of special chars.

<< OtherChar    dup >N Any >>           \ Match any char but note it also.

                                        \ Translate spaces to "Spc" but
                                        \ prefix other characters with "$ ".
<< SpaceChar    { N" Spc" Spc           \ $ won't work with " " as it's the
                                        \ delimiter, so test for " " first.
                | N" $ "  OtherChar } >>     \ Space before " is important.

                                        \ Note and test for single chars "A"
                                        \ or 'escaped' chars, eg "\*".
<< LiteralChar  ['] InvalidChar E!      \ Note the error code in case the
                                        \ next match fails.
\               { /{ SpecialChar c? }/  \ Slower alternative to next line.
                { dup SpecialChar not ??      \ Accept non-special char or
                | $ \ }                 \ special char with \ prefix
                SpaceChar >>            \ and note it.

                                        \ Note and test for "A-Z" etc.
                                        \ translating to "$- A-Z"
<< RangeChar    N" $- "                 \ Space before " is important.
                dup >N  Any
                dup >N  $ -
                dup >N  Any >>

<< AnyChar      $ .  N" Any" >>         \ Translate "." to "Any"

<< SingleChar   { { LiteralChar         \ LiteralChar first for efficiency
                  | RangeChar }         \ as it's more likely.
                | AnyChar } >>


\ Patterns Which Build Groups --------------------------------------------
variable 'Sequence                      \ Needed for a forward definition

\ Design note:  The next word is implemented as a macro for
\               efficiency.  It must be either a macro or a pattern as FoSM
\               words cannot be used within : .. ; definitions.
: (Sequence) ( -- )
        s" 'Sequence @ execute" evaluate ; immediate


\ Design note: Rex provides the following translations for "|"s using Group
\              and OrSequence:
\               (A|B)  ->  { $ A | { $ B | fail } }
\             (A|B|C)  ->  { $ A | { $ B | { $ C | fail } } }

<< OrSequence   {  $ |  N" | {" (Sequence) recurse N" }"
                |  N" | fail" } >>

                                        \ Note that E! is set before the test
                                        \ for ")", in case ")" is missing.
<< Group        $ (
                { (Sequence)  |  N" {" (Sequence) OrSequence N" }" }
                ['] )Missing E!  $ ) >>

<< Element      { SingleChar | Group } >>


\ Patterns Which Add Operators ----------------------------------------------
<< NotElement   { Element  |  N" /{" $ ~  Element  N" }/" } >>

<< MaybeElement { NotElement  |  N" {" NotElement  $ ?  N" }" } >>

<< ManyElements { MaybeElement  |  N" {{L" MaybeElement  $ *  N" }}" } >>
                                      \ Lazy evaluation gives correct result.


\ Matching -----------------------------------------------------------------
<< Sequence     {{ ManyElements }} >>
' Sequence  'Sequence !                 \ Complete forward definition

                                        \ Build the pattern which does the
                                        \ translation.
<< RexTranslate
        N" << RexSearch"
        { $ ^ | N" {{L Any }}" }        \ Find "^" or note "{{L Any }}".
        N" ThisChar @ FoundAt !"        \ Match begins here,
        Sequence
        N" ThisChar @ FoundAt @ - Chars/ FoundChars !"  \ and ends here.
        { $ $  N" End" }                \ Find "$" and note "End".
        End  N" >>" >>

\ <<Rex>> operates in 2 stages.  The first stage applies the REXTRANSLATE
\ pattern to translate the rest of the command line collected with "0 word".
\ The second stage applies the translated pattern to the text using the
\ word vectored by 'RexTarget.

variable 'RexTarget                     \ For vectored definition

: <<Rex>>    ( 'TranslatingPattern -- )
             0 Notes !
             ['] abort ErrorFound !             \ Set to safe value
             >in @ >r
             >r 0 word count r> <<Match>>       \ Translate command line.
             IF Notes @ 0>
               IF \ cr .Notes continue          \ Uncomment for debugging
                 RexBuffer MaxNotes Note>String
                 RexBuffer Notes @ evaluate     \ Compile translated pattern
                 s" ' RexSearch  'RexTarget @ execute  forget RexSearch"
                 evaluate                       \ Search the text
               THEN
             ELSE cr r@ spaces                  \ Provide correct indentation
               ShowError
             THEN r> drop ;


\ Searching Data Space ------------------------------------------------------
\ <<Rex>> is built flexibly so that it can be used to search different texts
\ in different ways.  SDS sets up the vector 'REXTARGET to execute
\ <<DataSpace>>.  This searches the whole Data Space from address 0 to HERE
\ and reports one match after another.

: ReportMatch   ( Flag -- )
                cr
                IF ." Match found at " FoundAt @ u.
                  FoundAt @  FoundChars @ [char] " emit  type  [char] " emit
                ELSE ." No match found" THEN ;

: <<DataSpace>> ( 'SearchPattern -- )
                >r  0 here  r> <<Match>> cr
                dup ReportMatch
                IF
                  BEGIN cr ." For another match, press ENTER" KEY 13 =
                    IF <<Another>> dup ReportMatch
                    ELSE false                          \ exit loop
                    THEN
                  WHILE REPEAT THEN ;

: SDS           ( -- ) \ "Search Data Space"
                ['] <<DataSpace>> 'RexTarget !
                ['] RexTranslate <<Rex>> ;

CR .( FoSm Tutorial loaded )

