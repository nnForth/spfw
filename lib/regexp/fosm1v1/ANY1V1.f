\ File ANY1V1.SEQ from the set of files FOSM1V1.ZIP Nov-96 containing:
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


\ A set of words to manipulate Return Addresses.  For a detailed review of
\ this word set, see the paper FORML96.TXT.

\ This word set assumes that the Return Address of the next Forth word
\ occupies a single cell and will be found on top of the Return Stack.
\ Not all Forth systems use a single cell on the Return Stack to hold a
\ Return Address.  For example, F-PC uses 2 cells representing segment and
\ offset.  See file FPCxVy.SEQ for a suitable set of words.

\ To avoid stack manipulations where the number of stack elements may vary,
\ a temporary variable is used.

CR .( Loading RA words.)

VARIABLE RATemp                 \ To hold Return Addresses temporarily.

                                \ Give access to the Return Stack by stashing
                                \ the next Return Address in a temporary
                                \ variable.
: RAStash  ( -- )
        POSTPONE R>  POSTPONE RATemp  POSTPONE ! ; IMMEDIATE

: RAUnstash  ( -- )
        POSTPONE RATemp  POSTPONE @  POSTPONE >R ; IMMEDIATE

                                \ Get and copy the next RA to the Data Stack
                                \ or put it back from the Data Stack.
: RAGet  ( -- RA )
        POSTPONE R> ; IMMEDIATE

: RACopy  ( -- RA )
        POSTPONE R@ ; IMMEDIATE

: RAPut  ( -- RA )
        POSTPONE >R ; IMMEDIATE

: RADrop  ( -- )
        POSTPONE DROP ; IMMEDIATE

CR .( RA words loaded.  Now load ANS1V1.SEQ.)

