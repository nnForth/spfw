\ $Id: dcim.f,v 1.15 2019/03/26 09:44:54 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2007-10-15 12:36

REQUIRE EXIST? ~nn/lib/win/io/find.f
REQUIRE EVAL-SUBST ~nn/lib/subst.f
REQUIRE YYYY ~nn/lib/win/sys/time.f
REQUIRE COPY-FILE ~nn/lib/win/io/file.f
REQUIRE WC-COMPARE ~nn/lib/string.f
REQUIRE PARSE-MASKS ~nn/lib/masks.f
REQUIRE FILES ~nn/lib/win/io/files.f
REQUIRE avlTree ~nn/lib/avltree.f
S" ~nn/lib/avlprint.f" INCLUDED
REQUIRE ?FREE ~nn/lib/tools.f

VARIABLE inpPATH
VARIABLE outPATH
VARIABLE outPATH2
VARIABLE outRPATH \ ���� ��� RAW ������
VARIABLE masks
VARIABLE xmasks  
VARIABLE vDelete
VARIABLE vByYear
VARIABLE vDeleteEmpty
VARIABLE vTest
VARIABLE vIsOutVars
VARIABLE vMove
VARIABLE vNoDate
VARIABLE vOutName
VARIABLE vContinueOnError 

: -i get-string S>ZALLOC inpPATH ! ;
: -o get-string S>ZALLOC outPATH ! ;
: -o2 get-string S>ZALLOC outPATH2 ! ;
: -or get-string S>ZALLOC outRPATH ! ;
: -on get-string S>ZALLOC vOutName ! ;
: -m get-string masks PARSE-MASKS ;
: -x get-string xmasks PARSE-MASKS ;
: -d vDelete ON ;
: -de vDeleteEmpty ON ;
: -y vByYear ON ;
: -t vTest ON ;
: -move vMove ON ;
: -nd vNoDate ON ;
: -c vContinueOnError ON ;

: ?THROW ?DUP 
    IF 
        vContinueOnError @ 0= IF THROW ELSE ." Error # " . CR THEN 
    THEN
;

VARIABLE saveET
: <FTIME ['] EXPLOTABLE-TIME BEHAVIOR saveET ! ['] FOUND-WRITE-TIME TO EXPLOTABLE-TIME ;
: FTIME> saveET @ TO EXPLOTABLE-TIME ;
: fYYYY <FTIME YYYY FTIME> ;
: fYY <FTIME YY FTIME> ;
: fMM  <FTIME MM FTIME> ;
: fDD  <FTIME DD FTIME> ;
: fhh  <FTIME hh FTIME> ;
: fmm  <FTIME mm FTIME> ;
: fss  <FTIME ss FTIME> ;

: fEXT FOUND-FILENAME FILENAME-SPLIT 2SWAP 2DROP ;

: ?RAW
    FOUND-FILENAME S" *.dng" WC-COMPARE
    FOUND-FILENAME S" *.pef" WC-COMPARE OR
    FOUND-FILENAME S" *.raf" WC-COMPARE OR 
    FOUND-FILENAME S" *.cr3" WC-COMPARE OR 
    FOUND-FILENAME S" *.nef" WC-COMPARE OR 
  
    ;

: ?RAW\
    ?RAW
    IF S" RAW-%fYYYY%-%fMM%-%fDD%\"  EVAL-SUBST  \ "
    ELSE S" " THEN
;

: ?YEAR\ vByYear @ IF S" %fYYYY%\" EVAL-SUBST ELSE S" " THEN ; \ "


VARIABLE <outDIR>

: ?FDATE 
    vNoDate @
    IF S" "
    ELSE
        S" %fYYYY%-%fMM%-%fDD%" EVAL-SUBST
    THEN
;

: outDIR
    <outDIR> @ ?DUP IF ASCIIZ> EXIT THEN
    vIsOutVars @ 0=
    IF
        ?RAW outRPATH @ 0<> AND 
        IF
            S" %outRPATH @AZ%\%?YEAR\%%?FDATE%"
        ELSE
            S" %outPATH @AZ%\%?YEAR\%%?FDATE%\%?RAW\%"
        THEN
        EVAL-SUBST 
    ELSE
        ?RAW outRPATH @ 0<> AND IF outRPATH ELSE outPATH THEN 
        @AZ EVAL-SUBST 
    THEN
    2DUP S>ZALLOC <outDIR> !
;

: outDIR0!
    <outDIR> @ ?DUP IF FREE DROP THEN
    <outDIR> 0! ;

: OUT-NAME vOutName @AZ EVAL-SUBST ;

: outFULLPATH 
    vOutName @
    IF
      S" %outDIR%\%OUT-NAME%" EVAL-SUBST 
    ELSE
      S" %outDIR%\%FOUND-FILENAME%" EVAL-SUBST 
    THEN
;

\ AVL дерево папок отсортированное так, что вначале идут самые глубокие

CLASS: dirNode <SUPER avlNode
    var vLen
    var vString
CONSTR: init ASCIIZ> vLen ! vString ! init ;
DESTR: free vString @ ?FREE ;

VM: toString vString @ vLen @ ;
VM: Compare ( n1 -- n2 )  ASCIIZ> 2DUP NIP vLen @ SWAP - 
    ?DUP 0= IF toString ICOMPARE ELSE NIP NIP THEN
;
;CLASS

CLASS: dirAVL <SUPER avlTree
    CONSTR: init dirNode init ;
    M: Insert ( a u -- ) S>ZALLOC Insert ;
;CLASS

dirAVL OBJECT: d

VARIABLE (FILE-COUNT)
: IS-EMPTY-DIR? ( a u -- ?)
    (FILE-COUNT) 0!    
    S" %1 esPICKS%\*" EVAL-SUBST FILES FOR-EACH DROP (FILE-COUNT) 1+! REPEAT
    (FILE-COUNT) @ 0=
;

: IS-DCIM? ( a u -- ? ) 
    DUP 4 < IF 2DROP 0 EXIT THEN
    4 - CHARS + 4 S" DCIM" COMPARE 0=
;

avlTree REOPEN
  WITH avlNode
    : (DelDirs) 
        ?DUP 0= IF EXIT THEN
        DUP => vLeft @ RECURSE
        DUP => toString 
        2DUP IS-EMPTY-DIR? >R 2DUP IS-DCIM? 0= R> AND
        IF ." delete " 2DUP TYPE vTest @ 0= IF DELETE-DIR ELSE 2DROP 0 THEN SPACE . CR ELSE 2DROP THEN
        => vRight @ RECURSE
         ;
    M: DelDirs vRoot @ (DelDirs) CR ;
  ENDWITH
;CLASS

: DELETE-EMPTY-DIRS
    ." Delete empty dirs..." CR
    RECURSIVE S" %inpPATH @AZ%\*.*" EVAL-SUBST FILES
    FOR-EACH
        IS-DIR? IF ASCIIZ> d Insert ELSE DROP THEN
    REPEAT
    d DelDirs
;

VARIABLE isOkCopied


: main 
    1 OUTPUT-ENCODING !
    inpPATH @ 0= IF ." input path?" EXIT THEN
    outPATH @ 0= IF ." output path?" EXIT THEN
    
    outPATH @AZ S" %" SEARCH vIsOutVars ! 2DROP
    
    RECURSIVE
    S" %inpPATH @AZ%\*.*" EVAL-SUBST FOR-FILES
        outDIR0!
        IS-DIR? 0=
        IF \ FOUND-FULLPATH TYPE CR 
            outFULLPATH EXIST? 0= FOUND-FULLPATH masks xmasks FIT-MASK? AND
            IF
               isOkCopied 0!
               GetTickCount
               vTest @ 0= IF FOUND-FULLPATH outFULLPATH 
                        vMove @ 
                        IF
                           outDIR FILE-EXIST? 0= IF outDIR 2DUP TYPE CREATE-DIRS . CR THEN
                           MOVE-FILE 
                        ELSE 0 COPY-FILE  DUP 0= isOkCopied ! THEN
                    ELSE 0 THEN
               outFULLPATH TYPE SPACE . SPACE 
               GetTickCount SWAP - FOUND-SIZE DROP SWAP DUP 0= IF DROP 1 THEN / 1000 * 1024 1024 * / . ."  Mb/sec" CR
               vTest @ 0= vMove @ 0= AND IF 
                    vDelete @ isOkCopied @ AND IF FOUND-FULLPATH DELETE-FILE ?THROW THEN 
                THEN
            
            THEN
        THEN
    ;FOR-FILES
    vDeleteEmpty @ IF DELETE-EMPTY-DIRS THEN
;

' main TO <MAIN>
0 MAINX !
\ FALSE TO SPF-INIT?

S" dcim.exe" SAVE BYE
