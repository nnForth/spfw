\ $Id: ini.f,v 1.7 2013/02/20 11:04:50 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2009-11-19 20:13

\ 1. определение имени ини-файла
\ 2. порядок поиска ини-файла
\ 3. средства для сохранения в теле программы дефолтного ини-файла
\ 4. средства для обновления ини-файла

REQUIRE CFG-PAR: ~nn/lib/options-cfg.f
REQUIRE HOME-DIR ~nn/lib/win/home.f
REQUIRE EVAL-SUBST ~nn/lib/subst.f
REQUIRE FWRITE     ~nn/lib/win/io/file.f
REQUIRE RE-MATCH ~nn/lib/regexp.f
~nn/lib/progname.f
REQUIRE LOG-INFO ~nn/lib/llog.f

S" SPAR: IniFile -ini '%PROGNAME%.ini'" EVAL-SUBST EVALUATE

MODULE: INI-MODULE
:NONAME   S" .;%HOME-DIR%;%ModuleDirName%" EVAL-SUBST ;
VECT INI-SEARCH-ORDER   TO INI-SEARCH-ORDER

CREATE def-ini S" conf/%IniFile%" EVAL-SUBST 2DUP TYPE CR FILE S", 0 C,

\ .( def-ini:) def-ini COUNT TYPE CR

: DEF-INI-FILENAME
    {{ CL-OPTIONS ['] -ini OPT-INVOKED? }}
    IF
        IniFile
    ELSE
        S" %HOME-DIR%\%IniFile%" EVAL-SUBST
    THEN
;

: WRITE-DEF-INI ( a u -- )
    2DUP E" WRITW-DEF-INI:{s}" LOG-VERBOSE
    def-ini COUNT EVAL-SUBST 
    INPUT-ENCODING @ UNICODE>TEMP 
\    2DUP .S CR DUMP CR
    2SWAP
    FWRITE
;

VARIABLE ini-txt
VARIABLE ini-chg
VARIABLE ini-actual
EXPORT

: ACTUAL-INI-FILENAME ( -- a u )
    {{ CL-OPTIONS  ['] -ini OPT-INVOKED?  }}
    IF
        IniFile 2DUP FILE-EXIST?
    ELSE
        IniFile INI-SEARCH-ORDER WHICH-FILENAME?
    THEN
    0= IF 2DROP DEF-INI-FILENAME 2DUP WRITE-DEF-INI THEN 
;

: LOAD-INI
\ надо вернуть параметрам дефолтное значение
   ACTUAL-INI-FILENAME
   2DUP E" LOAD-INI:{s}" LOG-VERBOSE
   FILE CFG-PARSE
;

: UPDATE-INI
\ имеем def-ini и старый ини-файл
\ нужно обновить файл
\ в комментарии после значения файла специальным значком надо обозначать,
\ что необходимо изменить значение переменной
\ ищем /^\s*name_par\s*=\s
    DEF-INI-FILENAME FILE DUP 10240 + CHARS ALLOCATE THROW ini-txt !
    ini-txt @ ZPLACE
    ini-txt @AZ 2- CHARS + 2 CRLF COMPARE
    IF CRLF ini-txt @ +ZPLACE THEN
    def-ini COUNT EVAL-SUBST S>ZALLOC ASCIIZ>
    BEGIN SREAD-LINE WHILE
         2DUP CFG-COMMENT? 0= >R 2DUP S" =" SEARCH NIP NIP R> AND
         IF
            <TIB
               [CHAR] = PARSE -TRAILING -LEADING
               S" /^\s*%1 esPICKS%\s*=(.*)/" EVAL-SUBST
               ini-txt @AZ 2SWAP RE-MATCH 0=
               IF
                   SOURCE ini-txt @ +ZPLACE
                   CRLF ini-txt +ZPLACE
                   ini-chg ON
               THEN
            TIB>
         ELSE
            2DROP
         THEN
    REPEAT
    2DROP
;

;MODULE
