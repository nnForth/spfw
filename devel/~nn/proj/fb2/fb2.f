\ $Id: fb2.f,v 1.3 2013/05/29 09:38:57 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-05-18 20:48
\ REQUIRE [TL ~nn/lib/tracer.f

REQUIRE JenXPARSE ~nn/lib/xml/jenx.f
REQUIRE CL-PARSE  ~nn/lib/options-cl.f
REQUIRE CREATE-DIRS ~nn/lib/win/io/file.f
REQUIRE StartApp ~nn/lib/win/process.f
REQUIRE FILES ~nn/lib/win/io/files.f

SPAR: InputFile -if
SPAR: InputDir -id
SPAR: OutputDir -od

: HELP
    ." fb2.exe -if file.fb2 -od out\dir" CR
;

VARIABLE FirstName
VARIABLE LastName
VARIABLE AuthorFirstName
VARIABLE AuthorLastName
VARIABLE BookTitle 
XMLPARSER: fb2XML
: FictionBook FirstName 0! LastName 0! ;
: /FictionBook ;
: first-name -cBuff ;
: /first-name cBuff@ S>ZALLOC FirstName ! ;
: last-name -cBuff ;
: /last-name cBuff@ S>ZALLOC LastName ! ;
: /author FirstName @ AuthorFirstName ! 
            LastName @ AuthorLastName ! ;

: book-title -cBuff ;
: /book-title cBuff@ S>ZALLOC BookTitle ! ;
;XMLPARSER

VARIABLE fb2-file

: move-fb2-file { a u \ buf f blen buf2 utf8 -- }
    2048 TO blen 
    a u R/O OPEN-FILE-SHARED THROW TO f
    blen ALLOCATE THROW TO buf
    buf blen f READ-LINE THROW DROP buf SWAP 2DUP UPPER \ 2DUP CHARS DUMP CR
    S" UTF-8" SEARCH NIP NIP TO utf8
    buf blen f READ-FILE THROW 
    utf8
    IF 
        buf SWAP CP_UTF8 >UNICODETEMP
    ELSE
        buf
    THEN
    ['] fb2XML JenXPARSE
    f CLOSE-FILE DROP
    LastName @AZ TYPE SPACE FirstName @AZ TYPE SPACE BookTitle @AZ TYPE CR
    FirstName @AZ LastName @AZ OutputDir F" {s}\{s}_{s}" 2DUP TYPE CR
    2DUP FILE-EXIST? 0= IF 2DUP CREATE-DIRS THROW THEN
    BookTitle @AZ 2SWAP F" {s}\{s}.fb2" 2DUP S>ZALLOC fb2-file !
    a u 2SWAP MOVE-FILE THROW
;
: main
    { \ buf f -- }
    CL-PARSE
    InputDir NIP 0= OutputDir NIP 0= OR
    IF 
        HELP BYE
    THEN
    InputDir FILE-EXIST? 0= IF InputDir TYPE ."  - dir not found." CR BYE THEN
    OutputDir FILE-EXIST? 0= IF OutputDir CREATE-DIRS THROW THEN
    CP_OEM OUTPUT-ENCODING !
    CP_ANSI INPUT-ENCODING !
\    0 fb2-file @AZ F" zip {q}{s}.zip{q} {q}{s}{q}" StartAppWait DROP
    FILESONLY RECURSIVE InputDir F" {s}\*.fb2" 2DUP TYPE  CR FILES 
    FOR-EACH
        ASCIIZ> 2DUP TYPE CR
        move-fb2-file
    REPEAT
;

' main TO <MAIN>
MAINX 0!
' NOOP ' SPF-INI JMP


S" fb2.exe" SAVE
BYE
