\ File FPC1V1.SEQ from the set of files FOSM1V1.ZIP Nov-96 containing:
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

\ Porting to other Forths
\ -----------------------
\ FoSM is currently ported to ANS and F-PC.  If you port it to another Forth,
\ please send the details to cjakeman@apvpeter.demon.co.uk for inclusion in
\ the next version.


CR .( Loading words specific to F-PC --------------------------------------- )

' " alias S" IMMEDIATE

: EVALUATE ( &String Chars -- i*x )
        dup
        save!> span     save!> #tib
        save!> 'tib   0 save!> >in
        run
        restore> >in    restore> 'tib
        restore> #tib   restore> span ;

\ : Compile  2R@ R> 2+ >R @L X, ;   is the F-PC equivalent of the classical
\ : Compile  R> DUP CELL+ >R @ , ;  used in POSTPONE below.

: POSTPONE ( -- )
        BL WORD ?UPPERCASE FIND
        DUP 0= ABORT" POSTPONE expects word in dictionary"
        -1 =                            \ If word is not immediate
        IF Compile Compile              \ Add Compile to the current definition
        THEN X, ; IMMEDIATE             \ Compile the word, immediate or not

: CELLS  2* ;
: CELL+  2+ ;
: CELL-  [ -1 cells ] literal - ;

: CS-ROLL
        1+ 2* dup roll
        swap 1- roll ;

: CHAR+ ( c-addr -- c-addr+1 )
        S" 1+" evaluate ; immediate
: CHARS ( u1 -- u2 )
        ; immediate
: CHAR ( ++ -- n )
        BL WORD DUP C@
        IF CHAR+ C@
        ELSE CR ." CHAR expects character" ABORT
        THEN ;
: [CHAR] ( ++ -- n )
        CHAR postpone LITERAL ; IMMEDIATE

\ Not all Forth systems use a single cell on the Return Stack to hold a
\ Return Address (eg. F-PC uses 2 cells representing segment and offset).
\ To avoid stack manipulations where the number of stack elements may vary,
\ a temporary variable is used.

VARIABLE RATemp                 \ To hold Return Addresses temporarily.
1 CELLS ALLOT                   \ FPC requires an extra cell.

                                \ Give access to the Return Stack by stashing
                                \ the next Return Address in a temporary
                                \ variable.
: RAStash  ( -- )
        POSTPONE 2R>  POSTPONE RATemp  POSTPONE 2! ; IMMEDIATE

: RAUnstash  ( -- )
        POSTPONE RATemp  POSTPONE 2@  POSTPONE 2>R ; IMMEDIATE

                                \ Get and copy the next RA to the Data Stack
                                \ or put it back from the Data Stack.
: RAGet  ( -- RA )
        POSTPONE 2R> ; IMMEDIATE

: RACopy  ( -- RA )
        POSTPONE 2R@ ; IMMEDIATE

: RAPut  ( -- RA )
        POSTPONE 2>R ; IMMEDIATE

: RADrop  ( -- )
        POSTPONE 2DROP ; IMMEDIATE

: FPCDefined ;                  \ Used in ANS1V0.SEQ to modify : << .. ;


CR .( End of words specific to F-PC ---------------------------------------- )
CR .( Now load file ANS1V0.SEQ )
