\ $Id: crontime.f,v 1.16 2013/03/05 19:40:19 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-02-19 23:15

REQUIRE LLOG ~nn/lib/llog.f
REQUIRE Stack ~nn/lib/stack.f
REQUIRE [T ~nn/lib/tracer.f

CLASS: CRON-TIME-CLASS
\ или "m h D M W" или "['D'[[YYYY-]MM-]DD]'T'[[[hh:]mm:]ss]"
\ m[.s] h D M[.Y] W[.WoM[.WoY]]
\ 10.30 12 * * *.*.33   - выполнить в 12:10:30 каждый день на 33-й неделе года
\ 10.30 12 * * 5.-1,-2  - выполнить в 12:10:30 в предпоследнюю и последнюю пятницу месяца
    \ строковые представления полей
    var vSec    \ 0-59, секунды, если не заполнено, то считаем, что '0' (нулевая секунда)
    dvar mSec
    var vMin    \ 0-59
    dvar mMin
    var vHour   \ 0-23
    dvar mHour
    var vDay    \ 1-31
    dvar mDay
    dvar lDay
    var vMonth  \ 1-12
    dvar mMonth
    var vDayOfWeek      \ 0-7, день недели, 0 и 7 - это воскресенье
    dvar mDayOfWeek
    var vYear           \ 1900-3000, если не заполнен, то считаем, что '*' (каждый год)
    dvar mYear
    var vWeekOfYear     \ 1-53, номер недели года, если не заполнен, то '*' (любая неделя годя)
    dvar mWeekOfYear
    var vWeekOfMonth    \ 1-5, номер недели месяца, по умолчанию '*'
    dvar mWeekOfMonth
    dvar lWeekOfMonth

    M: ToString 
        vWeekOfYear @AZ 
        vWeekOfMonth @AZ 
        vDayOfWeek @AZ
        vYear @AZ 
        vMonth @AZ
        vDay @AZ
        vHour @AZ
        vSec @AZ 
        vMin @AZ
        F" {s}.{s} {s} {s} {s}.{s} {s}.{s}.{s}" ;

    dvar vInput

    Stack PTR pStack
    Stack PTR pStackOp

    var vERROR  \ 1 - не выполнен парсинг (это значение уст. при создании объекта, Parse может её сбросить
                \ 2 - неверное количество полей (должно быть пять) или первый символ не цифра, не *, не -
                \ ошибки в полях:
                \ 0x0010 - в сек
                \ 0x0020 - в минутах
                \ 0x0040 - в часах
                \ 0x0080 - в днях
                \ 0x0100 - в месяцах
                \ 0x0200 - в днях недели
                \ 0x0400 - в неделях месяца
                \ 0x0800 - в неделях года
                \ 0x1000 - в годе
    HERE S" years" S", 
    HERE S" weeks of year" S",
    HERE S" weeks of month" S",
    HERE S" days of week" S",
    HERE S" months" S",
    HERE S" days" S",
    HERE S" hours" S",
    HERE S" minutes" S",
    HERE S" seconds" S",
    CREATE nfields , , , , , , , , ,

    M: ErrorDescr ( -- a u)
        { \ vs -- }
        vERROR @ 0xF AND 1 = IF S" Time does not specified" EXIT THEN    
        vERROR @ 0xF AND 2 = IF S" Wrong number of fields (must be 5)" EXIT THEN
        vERROR @ 0xFFF0 AND 
        ?DUP
        IF
            AT vs 100 VS-ALLOC
            S" Invalid " AT vs VS!
            4 RSHIFT
            9 0 DO 
                    DUP 1 AND IF nfields I CELLS + @ COUNT AT vs VS+! S" , " AT vs VS+! THEN
                    1 RSHIFT
            LOOP DROP
            AT vs VS@ 2- S>TEMP
            AT vs VS-FREE
        ELSE S" no error"  THEN
    ;
    CONSTR: init 1 vERROR ! ;
    DESTR: free 
        pStack NULL? 0= IF pStack Delete THEN 
        pStackOp NULL? 0= IF pStackOp Delete THEN 
        vSec @ ?FREE        vMin @ ?FREE
        vHour @ ?FREE       vDay @ ?FREE
        vMonth @ ?FREE      vDayOfWeek @ ?FREE
        vWeekOfMonth @ ?FREE  vWeekOfYear @ ?FREE
        vYear @ ?FREE
    ;
    MACRO ?next-field " BL SPARSE ?DUP 0= IF DROP 2DROP vInput 2@ FALSE EXIT THEN "
    MACRO ?dot-field " [CHAR] . SPARSE "
    MACRO ?dot-default " 2SWAP ?DUP 0= IF DROP ELSE 2SWAP 2DROP THEN "

    : s! ( a u v -- ) >R S>ZALLOC R> ! ;
    M: Parse ( a u -- a1 u1 true | a u false)
    \ Заполняет поля
        2 vERROR !
        2DUP vInput 2!
        SPICK-CHAR 0= IF DROP FALSE EXIT THEN
        SP@ 1 S" *0123456789-" 2SWAP SEARCH NIP NIP NIP 0= IF FALSE EXIT THEN
        \ должно быть пять полей
        ?next-field ?dot-field  vMin s!          S" 0" ?dot-default vSec s!
        ?next-field             vHour s!
        ?next-field             vDay s!
        ?next-field ?dot-field  vMonth s!        S" *" ?dot-default vYear s!
        ?next-field ?dot-field  vDayOfWeek s!    
                                 [CHAR] . SPARSE S" *" ?dot-default vWeekOfMonth s! 
                                                 S" *" ?dot-default vWeekOfYear s!
        0 vERROR !
        TRUE
    ;

    M: Set ( a u -- ?) Parse NIP NIP ;

    M: ?INIT-STACKs
        pStack NULL? IF Stack NEW TO pStack ELSE pStack Clear THEN 
        pStackOp NULL? IF Stack NEW TO pStackOp ELSE pStackOp Clear THEN 
    ;
    
    var vLo
    var vHi
    dvar dTMASK
    dvar dLMASK \ "last" mask   для дней месяца, недели месяца

    : >TMASK ( n -- dmask )
        32 /MOD >R 1 SWAP LSHIFT 0 R> IF SWAP THEN 
    ;
    : +TMASK ( n --)
        DUP 0< DUP >R IF NEGATE THEN
        vHi @ 3000 = IF 50 MOD ELSE vLo @ - THEN                     \  DUP .
        32 /MOD                       \      DUP .
        >R 1 SWAP LSHIFT 0             \     OVER .
        R> IF SWAP THEN 
        
        R>
        IF \ last
            dLMASK 2@ ROT OR >R OR R> dLMASK 2!
        ELSE
            dTMASK 2@ ROT OR >R OR R> dTMASK 2!
        THEN
    ;

    : PROCESS-VALID-RANGE ( step beg end -- )
        1+ SWAP ?DO I +TMASK DUP +LOOP DROP
    ;
    : PROCESS-RANGE ( step beg end -- )
        2DUP > ( начальное значение диапазона больше конечного)
        IF
            ( step beg end) 2 PICK ROT vHi @ PROCESS-VALID-RANGE
            ( step end) vLo @ SWAP PROCESS-VALID-RANGE
        ELSE
            PROCESS-VALID-RANGE
        THEN
    ;

    : OP-   1 pStack Pop ( end) pStack Pop ( beg) SWAP PROCESS-RANGE ;
    : OP/   pStackOp Drop ( OP-)
            pStack Pop ( step) pStack Pop ( end) pStack Pop ( start) SWAP PROCESS-RANGE ;
    : OP,   \ проверяем, а не диапазон ли следующий в стеке операций и, если да, то ничего не делаем
        pStackOp Empty? 
        0= IF pStackOp Top DUP ['] OP/ = SWAP ['] OP- = OR
                IF EXIT THEN THEN
        pStack Pop 
        +TMASK
        ;

    M: SNAME>DTNUM ( a u -- a1 u1 num ? )
        vHi @ 7 = 
        IF >WDAY>NUM ELSE
        vHi @ 12 =
        IF >MONTH>NUM ELSE
            0
        THEN THEN
        DUP 0<>
    ;
    M: S>DTNUM { a u \ base sign -- a1 u1 num ? }
    \ может быть и отрицательным, что означает "последний"
        BASE @ TO base DECIMAL
        a u
        DUP
        IF
            0 TO sign
            OVER C@ [CHAR] - = DUP TO sign IF 1 /STRING THEN 
            OVER C@ 10 DIGIT
            IF  DROP
                0 0 2SWAP >NUMBER 2SWAP DROP
                DUP vLo @ vHi @ 1+ WITHIN  
            ELSE
                SNAME>DTNUM 
            THEN
            OVER 0= vHi @ 7 = AND IF >R DROP 7 R> THEN \ проверка на воскресенье : 0 - это тоже воскресенье, как и 7
            sign IF SWAP NEGATE SWAP THEN
        ELSE
            0 FALSE 
        THEN
        DUP 0= IF 2DROP 2DROP a u 0 0 THEN
        base BASE !
    ;
    
    M: S>DTNUM2 ( a u -- a1 u1 n ? )
    \ только не меньше 0
        S>DTNUM DUP
        IF 
            DROP DUP 0 < 0= 
        THEN
    ;
    M: S>DTNUM3 ( a u -- a1 u1 n ? ) 
    \ только положительное и не больше половины диапазона vLo vHi
        S>DTNUM DUP
        IF DROP
            DUP 0 > OVER vHi @ vLo @ - 1+ 2/ > 0= AND
        THEN
    ;
    var vIsError

    : is-error ( a u -- ) TRUE vIsError ! ;
    : is-end DUP 0= IF RDROP THEN ;

    VECT is-first-num
    VECT is-second-num
    : after, is-first-num is-end is-error ;
    : is-,
        DUP IF GET-CHAR [CHAR] , =
        IF
            ['] OP, pStackOp Push
            after,
            RDROP
        ELSE
            -1 /STRING
        THEN THEN
    ;
    : after-step is-, is-end is-error ;
    : is-step 
        S>DTNUM3
        IF pStack Push
           after-step
           RDROP
        ELSE DROP THEN
    ;
    : after/ is-step is-error ;
    : is-/ ( a u -- a1 u1 )
        DUP IF
        GET-CHAR [CHAR] / =
        IF
            ['] OP/ pStackOp Push
            after/
            RDROP
        ELSE -1 /STRING THEN THEN
    ;
    : after* is-/ is-end is-error ; 
    
    : is-* ( a u -- a1 u1 )
        DUP  IF
        GET-CHAR [CHAR] * = 
        IF vLo @ pStack Push vHi @ pStack Push 
            ['] OP- pStackOp Push
            after* 
            RDROP
        ELSE -1 /STRING  THEN THEN ;
   
    : after- is-second-num is-error ;
    : is-- DUP IF GET-CHAR [CHAR] - =
        IF ['] OP- pStackOp Push
            after-
            RDROP
        ELSE -1 /STRING THEN THEN
    ;
    : after-first-num    is-,  is--  is-end is-error  ;
    : after-second-num is-/ is-, is-end is-error ;
    :NONAME
        S>DTNUM2 IF
            pStack Push
            after-second-num
            RDROP
        ELSE DROP THEN
    ; TO is-second-num
    :NONAME ( a u -- a1 u1 )
        S>DTNUM IF
            pStack Push
            after-first-num
            RDROP
        ELSE DROP THEN
    ; TO is-first-num
    
    : start is-* is-first-num is-error ; 

    : INTERPRET-FIELD
        BEGIN pStackOp Empty? 0= WHILE
            pStackOp Pop EXECUTE
        REPEAT
        pStack Empty? 0=
        IF \ когда одно число без всяких ,-/
            OP,
        THEN
    ;

    M: PrepareField { #error low high afld \ amask -- ? }
    \ если FALSE, cмотри ошибку в vERROR
\        [T
        0. dTMASK 2! 0. dLMASK 2!
        low vLo ! high vHi !
        ?INIT-STACKs
        vIsError 0!
        afld @AZ start 2DROP
        vIsError @ DUP IF #error vERROR @ OR vERROR ! THEN
        0= DUP 
        IF  INTERPRET-FIELD 
            dTMASK 2@ afld CELL+ 2!
            high 31 = high 5 = OR 
            IF dLMASK 2@ afld CELL+ 2 CELLS + 2! THEN
        THEN
\        T]
    ;

    M: Prepare ( -- ?)
    \ Проверяет текстовые поля и создаёт внутренние структуры для дальнейших вычислений
    \ возвращает FALSE, если были найдены какие-нибудь ошибки
        vERROR @ IF FALSE EXIT THEN
        0x0010 0 59 vSec            PrepareField
        0x0020 0 59 vMin            PrepareField AND
        0x0040 0 23 vHour           PrepareField AND
        0x0080 1 31 vDay            PrepareField AND
        0x0100 1 12 vMonth          PrepareField AND
        0x0200 1 7  vDayOfWeek      PrepareField AND
        0x0400 1 5  vWeekOfMonth    PrepareField AND
        0x0800 1 53 vWeekOfYear     PrepareField AND
        0x1000 2000 3000 vYear      PrepareField AND

        pStack NULL? 0= IF pStack Delete 0 TO pStack THEN
        pStackOp NULL? 0= IF pStackOp Delete 0 TO pStackOp THEN
    ;

    M: ?p { afld -- }
        afld @ ?DUP 
        IF ASCIIZ> TYPE SPACE 
            afld CELL+ 2@ BASE @ >R 2 BASE ! D. R> BASE !
        ELSE ." ?" THEN CR ;

    M: Print
        ." Year=" vYear ?p
        ." Month=" vMonth ?p
        ." Day=" vDay ?p
        ." DayOfWeek=" vDayOfWeek ?p
        ." WeekOfMonth=" vWeekOfMonth ?p
        ." WeekOfYear=" vWeekOfYear ?p
        ." Hour=" vHour ?p
        ." Minute=" vMin ?p
        ." Sec=" vSec ?p
    ;
    var curSec    \ 0-59, секунды, если не заполнено, то считаем, что '0' (нулевая секунда)
    var curMin    \ 0-59
    var curHour   \ 0-23
    var curDay    \ 1-31
    var curMonth  \ 1-12
    var curYear   \ 2000-2049, если не заполнен, то считаем, что '*' (каждый год)
    
    var curDayOfWeek      \ 0-6, день недели, 6 - это воскресенье
    var curWeekOfYear     \ 0-52, номер недели года, если не заполнен, то '*' (любая неделя годя)
    var curWeekOfMonth    \ 0-4, номер недели месяца, по умолчанию '*'

    var curYearOrig
    var curMonthOrig
    var cur
    
    M: setWeeks
        curYear @ curMonth @ curDay @ ymdWEEK-OF-YEAR 1- curWeekOfYear !
        curDay @ 1- 7 / curWeekOfMonth !
    ;
    
    M: setDOW  curYear @ curMonth @ curDay @ ymdDAY-OF-WEEK curDayOfWeek ! ;
    
    M: curTime! ( dt -- )
        TIME>YMDWhmsz DROP ( y m d dow h m s -- )
        curSec ! curMin ! curHour ! 
        DUP 0= IF DROP 7 THEN 1- curDayOfWeek !
        curDay ! curMonth ! curYear !
        setWeeks
    ;

    M: curTime@ ( -- dt )
        curYear @ curMonth @ curDay @ curHour @ curMin @ curSec @ 0
        YMDhmsz>TIME
    ;


    M: TestField ( mA cur -- ? ) >TMASK ROT 2@ DAND OR 0<> ;

    MACRO ?exit " 0= IF FALSE EXIT THEN "

    M: YEAR? mYear  curYear @ 50 MOD    TestField ;
    M: MON?  mMonth curMonth @ 1-       TestField ;
    M: WDAY? 
        mDayOfWeek curDayOfWeek @  
        TestField ?exit 
        mWeekOfMonth curWeekOfMonth  @  TestField
        lWeekOfMonth 2@ OR IF lWeekOfMonth curYear @ curMonth @ MONTH-LENGTH curDay @ - 7 / 
                                        TestField OR THEN ?exit
        mWeekOfYear  curWeekOfYear @    TestField 
        ;
    M: DAY?  
        mDay curDay @ 1- TestField 
        lDay 2@ OR  \ есть ли значения в маске "последние"?
        IF lDay curYear @ curMonth @ MONTH-LENGTH curDay @ - 
        TestField OR THEN
        ;
    M: HOUR? mHour curHour @            TestField ;
    M: MIN?  mMin  curMin  @            TestField ;
    M: SEC?  mSec  curSec  @            TestField ;

    M: TestTime ( dt -- ?)
    \ проверка, подходит ли указанное время
        curTime!
        SEC?  ?exit
        MIN?  ?exit
        HOUR? ?exit
        DAY?  ?exit
        MON?  ?exit
        WDAY? ?exit
        YEAR?
    ;
    
    M: NextXValue 
        { curA mA xtUpNext startNum \ cur -- ? }
        curA @ startNum 0= IF 1+ THEN TO cur
        -1. cur DLSHIFT mA 2@ DAND OR  \ есть ли возможные значения "впереди" (от текущего значения до макс)
        0= IF xtUpNext EXECUTE ( ? ) 0= IF FALSE EXIT THEN
                0 TO cur THEN
        mA 2@ cur DRSHIFT
        BEGIN OVER 1 AND 0= WHILE 1 DRSHIFT AT cur 1+! REPEAT 2DROP
        cur startNum + curA !
        TRUE
    ;
    M: set00:00:00 curHour 0! curMin 0! curSec 0! ;

    M: NextYear  ( -- ? ) 
        { \ cur turn yy }
        FALSE TO turn
        curYear @ 50 MOD 1+ TO cur
        -1. cur DLSHIFT mYear 2@ DAND OR  \ есть ли возможные значения "впереди" (от текущего значения до макс)
        0= IF cur 50 <> IF FALSE EXIT THEN
                TRUE TO turn 0 TO cur 
        THEN
        mYear 2@ cur DRSHIFT
        BEGIN OVER 1 AND 0= WHILE 1 DRSHIFT AT cur 1+! REPEAT 2DROP
        cur curYear @ 100 /MOD SWAP TO yy 100 * +   turn yy 49 > OR IF 50 + THEN curYear !
        1 curMonth ! 1 curDay ! set00:00:00
        setWeeks setDOW
        TRUE
    ;

    M: NextMonth ( -- ? ) 
        curMonth mMonth ['] NextYear  1 NextXValue 
        DUP IF 1 curDay ! setWeeks setDOW set00:00:00 THEN
    ;
    M: NextDay   ( -- ? ) 
\        curDay  mDay    ['] NextMonth 1 NextXValue 
        { \ res cur -- ? }
        curDay @ TO cur
        -1. cur DLSHIFT mDay 2@ DAND OR  \ есть ли возможные значения "впереди" (от текущего значения до макс)
        0= IF NextMonth ( ? ) 0= IF FALSE EXIT THEN
                0 TO cur 
        THEN
        mDay 2@ cur DRSHIFT
        BEGIN OVER 1 AND 0= WHILE 1 DRSHIFT AT cur 1+! REPEAT 2DROP
        cur 1+ curDay !
        setWeeks setDOW
        set00:00:00
        TRUE
    ;

    M: NextHour  ( -- ? ) curHour mHour   ['] NextDay   0 NextXValue ;
    M: NextMin   ( -- ? ) curMin  mMin    ['] NextHour  0 NextXValue ;
    M: NextSec   ( -- ? ) curSec  mSec    ['] NextMin   0 NextXValue ;
    
    M: NextTime ( dt -- dt1 ? )
        1 SECOND+ curTime! 
        BEGIN
            YEAR?
\            curTime@ FT. CR
            IF
                MON?
                IF
                    DAY? WDAY? AND
                    IF
                        HOUR?
                        IF
                            MIN?
                            IF
                                SEC?
                                IF
                                    curTime@ TRUE EXIT
                                ELSE
                                    NextSec
                                THEN
                            ELSE
                                NextMin
                            THEN
                        ELSE
                            NextHour
                        THEN
                    ELSE
                        NextDay
                    THEN
                ELSE
                    NextMonth
                THEN
            ELSE
                NextYear
            THEN
            0=
        UNTIL
        0. FALSE
    ;
   
   M: ?LogError ( a u -- ) 
        vERROR @  
        IF ErrorDescr vERROR @ F" >CRON-TIME ERROR # 0x{x}: {s}, Input: '{s}'" LOG-ERROR 
        ELSE 2DROP THEN ;
;CLASS

{{ CRON-TIME-CLASS

: >CRON-TIME { a u \ obj -- a1 u1 obj | a u 0 }
    CRON-TIME-CLASS NEW TO obj
    a u obj -> Parse 
    IF
        obj -> Prepare 0= 
        IF a u obj -> ?LogError
            obj -> Delete FALSE
        ELSE obj THEN
    ELSE 
        a u obj -> ?LogError
        obj -> Delete FALSE 
    THEN
    ?DUP 0= IF 2DROP a u FALSE THEN
;
}}

\EOF

REQUIRE .ELAPSED ~nn/lib/timer.f

CRON-TIME-CLASS POINTER ct
: t 1 PARSE ." input: [" 2DUP TYPE ." ]" CR >CRON-TIME ?DUP
    IF TO ct ." rest=<" TYPE ." >" CR
        ct Print ct ToString TYPE CR
        TIME@ ct NextTime IF ." NextTime=" FT. ELSE ." No NextTime" 2DROP THEN CR
\         TIMER-RESET
\         TIME@ 1000000 0 DO 2DUP ct NextTime DROP 2DROP LOOP 2DROP
\         TIME@ 40000 0 DO 2DUP ct NextTime IF ( 2DUP FT. CR) I 1000 MOD 0= IF ." ." THEN ELSE LEAVE THEN LOOP 
\             CR FT. CR
\         .ELAPSED
    ELSE 2DROP THEN CR ;
\ t 7.0 8 12 1.* 1-5.*.* cmd
\ t 10 12 13 * Fri rest of string
\ t 17 11 4 3.2013 * rest of string
\ t 17 11 4 2013 * rest of string

\ t 10.45 12 28 2.2013 *.3.41
\ t 10.45 12 28 2.2013 *.1-3.41
\ t 10.45 12 28 2.2013 *.1-3.41-50
: t2 ( a u )
    >CRON-TIME ?DUP
    IF TO ct
        \ TIME@ ct NextTime DROP 2DROP
        ct Delete
    THEN
    2DROP
;
: t3
S" 18 17 5 1 1-5 cfs.exe" t2
S" 18 17 5 1 1 cfs.exe " t2
S" 18 17 5 1 2 cfs.exe " t2
S" 18 17 5 1 3 cfs.exe " t2
S" 18 17 5 1 4 cfs.exe " t2
S" 18 17 5 1 5 cfs.exe " t2
S" 18 17 5 1 6 cfs.exe " t2
S" 18 17 5 1 7 cfs.exe " t2
\ S" 18 17 5 1 8 cfs.exe " t2
;
t3

: t4 0 ?DO t3 I 100 MOD 0= IF ." ." THEN LOOP ;

10000 t4

