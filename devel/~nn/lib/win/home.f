\ $Id: home.f,v 1.6 2009/11/20 14:53:33 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2007-11-30 00:56
\ 1. Если HomeDir установлен, то HomeDir
\ 2. Если установлена переменная окружения <PROGNAME>_HOME, то значение этой переменной
\ 3. Если USERNAME=SYSTEM, то каталог программы
\ 3. Если установлена переменная окружения HOME, то %HOME%\<PROGNAME>
\ 4. Иначе %FOLDER-APP-DATA%\<PROGNAME>

REQUIRE USERNAME ~nn/lib/win/sec/user.f
REQUIRE USER-HOME-DIR ~nn/lib/win/folders.f
REQUIRE SPAR: ~nn/lib/options.f
~nn/lib/progname.f

SPAR: HomeDir -home

: HOME-DIR
    HomeDir ?DUP 0=
    IF DROP
       S" %PROGNAME%_HOME" GETENV 
       IF 2DROP
        USERNAME 
        S" SYSTEM" COMPARE 0= 
        IF 
            ModuleDirName 1- 
        ELSE    
           S" HOME" GETENV IF 2DROP FOLDER-APP-DATA  THEN
           S" %1 esPICKS%\%PROGNAME%" EVAL-SUBST
        THEN
       THEN
       TO HomeDir
       HomeDir
    THEN
;

WARNING @ WARNING 0!
: SAVE
    AT HomeDir 0!
    SAVE
;
WARNING !
