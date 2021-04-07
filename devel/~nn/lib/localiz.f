\ $Id: localiz.f,v 1.4 2013/02/18 10:00:45 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2011-02-19 09:48

REQUIRE SPAR: ~nn/lib/options.f
REQUIRE LLOG ~nn/lib/llog.f

\ Поименованные строки 
\ строка файла выглядит так:
\ MSG_NAME=любой текст до конца строки
\ Файл всегда в кодировке UTF-8
\ 
\ Операции:
\ S" file_path\file_name" INCLUDE-LOCALIZ \ во время компиляции
\ В словарь LOCALIZ компилируются слова
\ S" file_path\file_name" INCLUDE-LOCALIZ  \ загрузка во время выполнения
\ ALSO LOCALIZ MSG_NAME \ использование во время выполнения
\ Из соображений безопасности не стоит включать в строки какие либо макроподстановки
\ Для подстановок параметров сделать что-то вроде %s, но не стоит, безопасность
\ всё равно будет под угрозой

VOCABULARY LOCALIZ


: SCREATE-LOCALIZ ( a u -- )
    SCREATE HERE 0 , HERE SWAP ! 1 PARSE S", 0 C, 
    DOES>
        @ COUNT
;
: CREATE-LOCALIZ
\ определение слова, первое слово - ссылка на текущую адресную строку (может быть
\ выделено и по ALLOCATE, далее дефолтная строка
\ если слово уже найдено, строка не компилируется, а размещается по ALLOCATE
    ALSO LOCALIZ DEFINITIONS
    [CHAR] = PARSE -TRAILING -LEADING SFIND
    IF ( xt)
        1 PARSE 
        DUP 1+ CHARS ALLOCATE THROW ( xt a u buf --) 
        DUP >R PLACE0 R> 
        SWAP >BODY !
    ELSE 
        SCREATE-LOCALIZ
    THEN
    PREVIOUS DEFINITIONS
;

: LANG
    ALSO LOCALIZ
    PARSE-NAME EVALUATE
    PREVIOUS
;
: [LANG] LANG ; IMMEDIATE

: INCLUDE-LOCALIZ ( a u --)
    ['] <PRE> USER-BEHAVIOR >R
    [NONAME
        BL SKIP
        EndOfChunk 0=
        IF
            PeekChar DUP [CHAR] # = OVER [CHAR] ; = OR SWAP [CHAR] \ = OR
            IF 1 PARSE 2DROP
            ELSE CREATE-LOCALIZ THEN
        THEN
    NONAME] TO <PRE>
    ['] INCLUDED CATCH
    R> TO <PRE>
    THROW
;
WARNING @ WARNING 0!
: SAVE
    \ сброс в дефолтное значение всех строк
    ALSO LOCALIZ
    CONTEXT @ @
    BEGIN
        ?DUP
    WHILE
        DUP \ DUP COUNT TYPE
        NAME> >BODY
        DUP CELL+ SWAP !
        CDR
    REPEAT
    PREVIOUS
    SAVE
;
WARNING !

SPAR: Language -lang "English"

: LOAD-LANG ( -- )
    Language ?DUP 0= IF DROP S" English" THEN
    ModuleDirName F" {s}lang\{s}.txt" 2DUP F" Loading language file '{s}'" LOG-VERBOSE
    ['] INCLUDE-LOCALIZ CATCH ?DUP 
    IF F" LOAD-LANG ERROR # {d}" LOG-ERROR 2DROP THEN
;

