\ $Id: options-cfg.f,v 1.10 2013/02/21 11:11:20 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2007-12-06 11:57

REQUIRE OPTIONS-MODULE ~nn/lib/options.f
REQUIRE LLOG ~nn/lib/llog.f

VOCABULARY CFG-OPTIONS

MODULE: OPTIONS-MODULE

VARIABLE CFG-OPTIONS-ONLY   \ управляет поиском опций.
                            \ если установлен, то искать только в CFG-OPTIONS
VARIABLE CFG-PAR-LIST   \ список имён параметров, прочитанных из конфиг файла

TRUE CFG-OPTIONS-ONLY !

: (CFG-WRITE-PAR) ( nfa offset h -- )
    OUTPUT-ENCODING @ >R CP_UTF8 OUTPUT-ENCODING !
    >R >R
    DUP NAME> >BODY @ ( cfa of -option)
    >BODY @ ( xtto) R> + EXECUTE ( nfa nfa a u)
    ROT COUNT
    F" {s}={q}{s}{q}" R> WRITE-LINE THROW
    R> OUTPUT-ENCODING !
;
: (CFG-SAVE) { a u offset-from-xtto \ f -- }
    a u FILE-EXIST? IF a u DELETE-FILE THROW THEN
    a u R/W CREATE-FILE THROW TO f
    ALSO CFG-OPTIONS
    0 CONTEXT @ @ BEGIN ?DUP WHILE DUP CDR REPEAT
    PREVIOUS
    BEGIN ?DUP WHILE
        ( NFA )
        offset-from-xtto f (CFG-WRITE-PAR)
    REPEAT
    f CLOSE-FILE DROP
;



EXPORT
: CFG-PAR:
    GET-CURRENT ALSO CFG-OPTIONS DEFINITIONS 
    CREATE ALSO CL-OPTIONS ' PREVIOUS , \ CFA of -option
    PREVIOUS SET-CURRENT
    DOES> @ DUP OPT-INVOKED? >R DUP >R  \ делаем вид, что это не -параметр вызван 
        EXECUTE
        R> R> SWAP >OPT-INVOKED !
;

: CFG-COMMENT? ( a u -- ? )
    IF C@ DUP [CHAR] ; = OVER [CHAR] # = OR SWAP [CHAR] \ = OR 
    ELSE DROP TRUE THEN
;

: CFG-TO-DEFAULT
    ALSO CFG-OPTIONS
    CONTEXT @ @
    BEGIN
        ?DUP  
    WHILE
    ( NFA)
       DUP NAME> >BODY @ ( CFA of -par )
       >BODY @ ( TOXT)
       DUP CFL + @ SWAP CELL - !
       CDR
    REPEAT 
    PREVIOUS
;

: CFG-PARSE ( a u -- )
    CFG-PAR-LIST @ IF CFG-PAR-LIST FreeList THEN
    2>R
    CFG-OPTIONS-ONLY @ IF GET-ORDER ONLY ELSE ALSO THEN CFG-OPTIONS
    2R>
    BEGIN SREAD-LINE WHILE
        2DUP CFG-COMMENT?
        IF 2DROP \ comment 
        ELSE
        <TIB
            SOURCE S" =" SEARCH NIP NIP
            IF
                [CHAR] = PARSE -TRAILING -LEADING
                BL SKIP
                SFIND
                IF 
                    DUP >NAME CFG-PAR-LIST AddNode
                    EXECUTE
                ELSE
                    ALSO FORTH
                    F" Config parameter not found: {s}" LOG-ERROR 
                    PREVIOUS
                THEN
            THEN
            1 PARSE 2DROP
        TIB>
        THEN
    REPEAT
    2DROP 2DROP
    CFG-OPTIONS-ONLY @ IF SET-ORDER ELSE PREVIOUS THEN
;

: CFG-SAVE-DEFAULT ( a u -- ) [ CFL CELL+ ] LITERAL (CFG-SAVE) ;
: CFG-SAVE-CURRENT ( a u -- ) [ CFL 2* CELL+ ] LITERAL (CFG-SAVE) ; 

: CFG-ADD-NEW  { a u \ f -- }  \ a u - имя cfg-файла
\ сохранить новые параметры, если есть новые
\    [NONAME NodeValue COUNT F" param=<{s}>" LOG-INFO NONAME] CFG-PAR-LIST DoList
    a u FILE-EXIST? 0= IF EXIT THEN
    a u R/W OPEN-FILE-SHARED THROW TO f  
    f >EOF 
    ALSO CFG-OPTIONS
    CONTEXT @ @
    BEGIN ?DUP WHILE
        DUP COUNT CFG-PAR-LIST CStrInList? 0=
            IF  
                DUP DUP COUNT F" New config parameter {q}{s}{q}" LOG-INFO
                [ CFL CELL+ ] LITERAL f (CFG-WRITE-PAR) 
            THEN
        CDR
    REPEAT
    PREVIOUS
    f CLOSE-FILE DROP
;

WARNING @ WARNING 0!
: SAVE
    CFG-PAR-LIST 0!
    CFG-TO-DEFAULT
    SAVE
;
WARNING !
;MODULE

\EOF

SPAR: LogFile -log "default.log"
SPAR: LogTime -logtime
CFG-PAR: log.filename -log
CFG-PAR: log.timeformat -logtime
{{ OPTIONS-MODULE
' NOOP TO get-par
}}
ALSO CFG-OPTIONS
S" xxxxxxxxxxxxxx" log.filename
S" yyyyyyyyyyyyyy" log.timeformat
PREVIOUS
{{ OPTIONS-MODULE
    CFG-OPTIONS-ONLY ON
}}
LogFile TYPE CR
LogTime TYPE CR
: just-print ." just-print=" TYPE CR ;
S" log.filename='filename.xyz'%CRLF%log.timeformat='this is a time format'%CRLF%not.foundname='xxx'   ; zzzzz%CRLF%just-print= 'only print me' " EVAL-SUBST CONFIG-PARSE
LogFile TYPE CR
LogTime TYPE CR


