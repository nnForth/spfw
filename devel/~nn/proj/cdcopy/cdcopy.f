\ $Id: cdcopy.f,v 1.1 2012/11/09 08:31:13 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2007-10-15 12:36

REQUIRE EXIST? ~nn/lib/win/io/find.f
REQUIRE EVAL-SUBST ~nn/lib/subst.f
REQUIRE YYYY ~nn/lib/win/sys/time.f
REQUIRE COPY-FILE ~nn/lib/win/io/file.f
REQUIRE WC-COMPARE ~nn/lib/string.f
REQUIRE PARSE-MASKS ~nn/lib/masks.f
VARIABLE inpPATH
VARIABLE outPATH
VARIABLE masks
VARIABLE xmasks  
VARIABLE vDelete
VARIABLE vByYear
: -i get-string S>ZALLOC inpPATH ! ;
: -o get-string S>ZALLOC outPATH ! ;
: -m get-string masks PARSE-MASKS ;
: -x get-string xmasks PARSE-MASKS ;
: -d vDelete ON ;
: -y vByYear ON ;
VARIABLE saveET
: <FTIME ['] EXPLOTABLE-TIME BEHAVIOR saveET ! ['] FOUND-WRITE-TIME TO EXPLOTABLE-TIME ;
: FTIME> saveET @ TO EXPLOTABLE-TIME ;
: fYYYY <FTIME YYYY FTIME> ;
: fMM  <FTIME MM FTIME> ;
: fDD  <FTIME DD FTIME> ;

: ?DNG\
    FOUND-FILENAME S" *.dng" WC-COMPARE
    FOUND-FILENAME S" *.pef" WC-COMPARE OR
    IF S" dng-%fYYYY%-%fMM%-%fDD%\"  EVAL-SUBST  \ "
    ELSE S" " THEN
;

: ?YEAR\ vByYear @ IF S" %fYYYY%\" EVAL-SUBST ELSE S" " THEN ; \ "

: outFULLPATH  S" %outPATH @ ASCIIZ>%\%?YEAR\%%fYYYY%-%fMM%-%fDD%\%?DNG\%%FOUND-FILENAME%" EVAL-SUBST ;


: COPY-FILE-00 ( a u a u -- )
    { \ fin fout buf -- }
    W/O CREATE-FILE THROW TO fout
    R/O OPEN-FILE-SHARED THROW TO fin
    1024 ALLOCATE THROW TO buf
    BEGIN buf 1024 fin READ-FILE DUP ERROR_HANDLE_EOF <> WHILE
      0 <> IF buf 1024 ERASE ." *" DROP 1024 ELSE ." ." THEN
      buf SWAP fout WRITE-FILE THROW     
    REPEAT
    fout CLOSE-FILE DROP
    fin CLOSE-FILE DROP 
    
;

: main 
    inpPATH @ 0= IF ." input path?" EXIT THEN
    outPATH @ 0= IF ." output path?" EXIT THEN
    inpPATH @AZ outPATH @AZ COPY-FILE-00
;

' main TO <MAIN>
0 MAINX !
\ FALSE TO SPF-INIT?

S" cdcopy.exe" SAVE BYE
