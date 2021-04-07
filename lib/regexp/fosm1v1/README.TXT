File README.TXT from the set of files FOSM1V1.ZIP Dec-96 containing:

     README.TXT Summary of FOSM1V1.ZIP
   TUTOR1V1.SEQ Introduction and tutorial to FoSM v1.1.  Read this first.
    INSTALL.TXT Instructions for loading and running FoSM.
     ANS1V1.SEQ FoSM v1.1 in ANS Forth (this file) including test cases.
     ANY1V1.SEQ FoSM needs a small set of words for manipulating Return
                Addresses.  The ones in this file are suitable for most
                Forths.  Check them and load the file before ANS1V1.SEQ.
     FPC1V1.SEQ ANS Forth words written in F-PC for DOS.  If using F-PC,
                then load this file instead of ANY1V1.SEQ.
   INNER1V1.TXT The inner workings of FoSM v1.1.
    FORML96.TXT Published paper on FoSM and a portable word set for
                manipulating Return Addresses.
     GEMFST.SEQ Gordon Charlton's FoSM for MPE's GEMForth/ST (Atari) with
                examples as published in EuroFORML '91 and '92 (25 pages)
   GCEXAMPL.SEQ Examples from GEMFST.SEQ ported to ANS Forth where possible.


WHAT FOSM DOES
FoSM is an extension to Forth which matches a string with pre-defined patterns.
A pattern-matcher is a valuable tool which belongs in every Forth user's
toolbox.  It has multiple uses.  The author was inspired to develop FoSM after
early attempts in Pascal to validate user's input.  For example, FoSM can be
programmed to match user's input against a floating-point number, a filename,
a date or even an e-mail address.

Patterns may contain optional parts, alternatives and loops, so matching
cannot always proceed in a strict sequence.  When a mis-match is encountered,
FoSM undoes its work, back-tracking as far as the most recent untried choice
and then tries to match the next possibility.  FoSM does this automatically
and, because its patterns are compiled Forth code, it does this efficiently
too.

But FoSM is not limited to matching patterns.  It can be combined with
regular Forth to do more; for example to report why and where the input is
incorrect.  Whilst matching a number or a date, FoSM can also be working out
the value of that number or date.

Best of all, it can be used to parse and compile little languages.  You can
build an infix calculator with FoSM or a convenient language for searching
and replacing text (see file TUTOR1V1.SEQ).

WAHT FOSM DOESN'T DO
FoSM matches patterns against a single string.  Don't use FoSM for parsing an
input stream which is too large to hold in a single string.  Instead, use
Anton Ertl's Gray (distributed with GForth and available from taygeta.com).

VERSION 1.1
If you have comments and suggestions on this material, please send them to
Chris Jakeman (cjakeman@apvpeter.demon.co.uk) for inclusion in the next
version.


