\ $Id: time.f,v 1.27 2013/03/28 20:52:07 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2005-02-27 14:42

DECIMAL 
MODULE: TIME-MODULE

WINAPI: GetSystemTimeAsFileTime KERNEL32.DLL
WINAPI: FileTimeToLocalFileTime KERNEL32.DLL
WINAPI: LocalFileTimeToFileTime KERNEL32.DLL
WINAPI: FileTimeToSystemTime KERNEL32.DLL
WINAPI: SystemTimeToFileTime KERNEL32.DLL
WINAPI: QueryPerformanceCounter KERNEL32.DLL
WINAPI: QueryPerformanceFrequency KERNEL32.DLL
WINAPI: CompareFileTime KERNEL32.DLL
WINAPI: GetTimeZoneInformation KERNEL32.DLL

0
2 -- wYear
2 -- wMonth
2 -- wDayOfWeek
2 -- wDay
2 -- wHour
2 -- wMinute
2 -- wSecond
2 -- wMilliseconds
CONSTANT /SYSTEMTIME



EXPORT
: UTC-TIME@ ( -- d) 0 0 SP@ GetSystemTimeAsFileTime DROP SWAP ;
: UTC>LOCAL ( d1 -- d2) 
    SWAP SP@ >R 0 0 SP@ R> FileTimeToLocalFileTime ERR THROW
    2SWAP 2DROP SWAP ;
: LOCAL>UTC ( d1 -- d2)
    SWAP SP@ >R 0 0 SP@ R> LocalFileTimeToFileTime ERR THROW
    2SWAP 2DROP SWAP ;

: TIME@ UTC-TIME@ UTC>LOCAL ;

: TIME>SYSTEMTIME ( d a -- )
    -ROT SWAP 2>R RP@ FileTimeToSystemTime ERR THROW
    2R> 2DROP 
;

: TIME>YMDWhmsz ( d -- Y M D W h m s ms )
    4 RALLOT DUP >R TIME>SYSTEMTIME
    R@ wYear W@
    R@ wMonth W@
    R@ wDay W@
    R@ wDayOfWeek W@
    R@ wHour W@
    R@ wMinute W@
    R@ wSecond W@
    R> wMilliseconds W@
    4 RFREE
;

: YMDhmsz>TIME ( Y M D h m s ms -- d)
    4 RALLOT >R
    R@ wMilliseconds W!
    R@ wSecond W!
    R@ wMinute W!
    R@ wHour W!
    R@ wDay W!
    R@ wMonth W!
    R@ wYear W!
\    0 R@ wDayOfWeek W!
    0 0 SP@ R> SystemTimeToFileTime ERR THROW
    SWAP
    4 RFREE
;

: SECOND+ 10000000 M* D+ ;
: MINUTE+ 60 * SECOND+ ;
: HOUR+ 60 * MINUTE+ ;
: DAY+ 24 * HOUR+ ;
\ : MONTH+ ;
\ : YEAR+  ;

: YEAR ( d -- n ) 4 RALLOT DUP >R TIME>SYSTEMTIME R> wYear W@ 4 RFREE ;
: MONTH 4 RALLOT DUP >R TIME>SYSTEMTIME R> wMonth W@ 4 RFREE ;
: DAY 4 RALLOT DUP >R TIME>SYSTEMTIME R> wDay W@ 4 RFREE ;
: DAY-OF-WEEK 4 RALLOT DUP >R TIME>SYSTEMTIME R> wDayOfWeek W@ ?DUP 0= IF 7 THEN 4 RFREE ;
: HOUR 4 RALLOT DUP >R TIME>SYSTEMTIME R> wHour W@ 4 RFREE ;
: MINUTE 4 RALLOT DUP >R TIME>SYSTEMTIME R> wMinute W@ 4 RFREE ; 
: SECOND 4 RALLOT DUP >R TIME>SYSTEMTIME R> wSecond W@ 4 RFREE ; 


USER-VECT EXPLOTABLE-TIME ( -- d)
' TIME@ TO EXPLOTABLE-TIME
..: AT-THREAD-STARTING ['] TIME@ TO EXPLOTABLE-TIME ;..

: Year@ EXPLOTABLE-TIME YEAR ;
: Mon@  EXPLOTABLE-TIME MONTH ;
: Day@ EXPLOTABLE-TIME DAY ;
: WDay@ EXPLOTABLE-TIME DAY-OF-WEEK ;
: Hour@ EXPLOTABLE-TIME HOUR ;
: Min@ EXPLOTABLE-TIME MINUTE ;
: Sec@ EXPLOTABLE-TIME SECOND ;
\                     123456789123456789123456789123456789123456789123456789123456789  
CREATE WDAY-NAMES  C" Monday   Tuesday  WednesdayThursday Friday   Saturday Sunday   " ",
CREATE MONTH-NAMES C" January  February March    April    May      June     July     August   SeptemberOctober  November December " ", \ "
CREATE MONTH-LENGTHES 31 B, 28 B, 31 B, 30 B, 31 B, 30 B, 31 B, 31 B, 30 B, 31 B, 30 B, 31 B,

: (>W/M>NUM) { a u names names-len len \ num -- a1 u1 num/0 }
\   
    0 TO num
    u len 1- >
    IF
        names names-len  a len SEARCH
        IF
            DROP names - 9 CHARS / 1+ TO num
            a u len /STRING TO u TO a
        ELSE 2DROP  THEN
    THEN
    a u num
;
: >WDAY>NUM ( a u -- a1 u1 num/0 ) WDAY-NAMES COUNT 3 (>W/M>NUM) ;
: >MONTH>NUM ( a u -- a1 u1 num/0 ) MONTH-NAMES COUNT 3 (>W/M>NUM) ;

: MONTH-LENGTH ( year month -- days-of-month )
    DUP 2 =
    IF
        DROP
        100 /MOD OVER 0= IF NIP ELSE DROP THEN
        4 MOD 0= IF 29 ELSE 28 THEN
    ELSE
        NIP 1- MONTH-LENGTHES + B@
    THEN
;

: FT@ 2@ SWAP UTC>LOCAL ;

: DAYS-OLD ( y m d -- days)
\ Количество дней от начала летоисчисления по григорианскому календарю
    SWAP DUP 2 > IF 1+ ELSE 13 + ROT 1- ROT ROT THEN
\    306 * 10 / + SWAP 36525 * 100 / +
    306 * 10 / + SWAP 3652425 10000 */ +
;
\ День недели (не проверял)
\ a = (14 − месяц) / 12
\ y = год − a
\ m = месяц + 12 * a − 2
\ ДеньНедели = (7000 + (день + y + y / 4 − y / 100 + y / 400 + (31 * m) / 12)) ОСТАТОК 7

: FTMILISECONDS 10000 MD/ ;
: FTSECONDS  10000000 MD/ ;
: FTMINUTES 600000000 MD/ DROP ;
: FTHOURS   600000000 MD/ 60 MD/ DROP ;
: FTDAYS    600000000 MD/ [ 60 24 * ] LITERAL MD/ DROP ;

: WITHOUTSECONDS FTMINUTES 600000000 M* ;


: JDAYS { y m d \ yrr arr mrr -- days }
    14 m - 12 / TO arr
    y 4800 + arr - TO yrr
    m 12 arr * + 3 - TO mrr
    d 153 mrr * 2 + 5 / + 365 yrr * + yrr 4 / + yrr 100 / - yrr 400 / + 32045 -
;

: DAYS JDAYS 1721426 - ;

: DAYS-TFT ( y m d -- days )
    0 0 0 0
    YMDhmsz>TIME ( Y M D h m s ms -- d)
    FTDAYS
    [ 1600 3652425 10000 */ ] LITERAL +
;

: ymdDAY-OF-YEAR ( y m d -- n )
    >R
    BEGIN 1- ?DUP WHILE
        2DUP MONTH-LENGTH 
        R> + >R
    REPEAT
    DROP
    R>
;
: ymdDAY-OF-WEEK DAYS 7 MOD ;

: ymdWEEK-OF-YEAR ( y m d -- n ) ymdDAY-OF-YEAR 7 / 1+ ;

: WEEK-NUM ( y m d -- n ) \ номер недели в году
    JDAYS DUP 31741 + SWAP 7 MOD - 146097 MOD 36524 MOD 1461 MOD
    DUP 1460 / ( d4 Lrr )
    TUCK - 365 MOD +
    7 / 1+
;



: YMD>DATE ( y m d -- u)  SWAP 5 LSHIFT + SWAP 9 LSHIFT + ;
: CUR-DATE  ( -- u) Year@ Mon@ Day@ YMD>DATE ;
: DATE>YMD ( u -- y m d)  DUP 9 RSHIFT SWAP DUP 5 RSHIFT 15 AND SWAP 31 AND ;
: DATE- ( u1 u2 -- )  SWAP DATE>YMD DAYS SWAP DATE>YMD DAYS - ;
: TIME>DATE TIME>YMDWhmsz 2DROP 2DROP DROP YMD>DATE ;
: DATE>TIME DATE>YMD 0 0 0 0 YMDhmsz>TIME ;

: #00 ( u -- addr u) BASE @ >R DECIMAL S>D <# # # #> R> BASE ! ;
: mm Min@ #00 ;
: hh Hour@ #00 ;
: ss Sec@ #00 ;
: MM Mon@ #00 ;
: DD Day@ #00 ;
: YY Year@ #00 ;
: YYYY BASE @ >R DECIMAL Year@ S>D <# # # # # #> R> BASE ! ;
: WWWW WDay@ 1- 9 * WDAY-NAMES CHAR+ SWAP EOS 9 -TRAILING ;
: WW WWWW DROP 2 ;
: WWW WWWW DROP 3 ;
: WD WDay@ S>D <# # #> ;
: MMMM Mon@ 1- 9 * MONTH-NAMES CHAR+ SWAP EOS 9 -TRAILING ;
: MMM MMMM DROP 3 ;

: .TIME hh TYPE ." :" mm TYPE ." :" ss TYPE SPACE ;
: .DATE YYYY TYPE ." -" MM TYPE ." -" DD TYPE SPACE ;

WINAPI: GetTickCount KERNEL32.DLL

: UPTIME
    0 0 SP@ QueryPerformanceCounter DROP SWAP
    0 0 SP@ QueryPerformanceFrequency DROP NIP UM/MOD NIP
;

\ : TIME-COMPARE-S ( d1 d2 -- -1/0/1 ) SWAP 2SWAP SWAP SP@ DUP 2 CELLS + SWAP CompareFileTime >R 2DROP 2DROP R> ;
: TIME-COMPARE ( d1 d2 -- -1/0/1 ) D- DUP 0< IF 2DROP -1 ELSE OR IF 1 ELSE 0 THEN THEN ;
: TIME< ( d1 d2 -- ?) TIME-COMPARE 0< ;
: TIME> ( d1 d2 -- ?) TIME-COMPARE 0 > ;
: TIME= ( d1 d2 -- ?) TIME-COMPARE 0= ;

\ : test
\     TIME@ 500 PAUSE TIME@ 2OVER 2OVER TIME-COMPARE . TIME< . CR
\ ;
\ test
 
: S>US ( addr u - u1 addr1 u1) BASE @ >R DECIMAL  0 0 2SWAP >NUMBER 2SWAP D>S ROT ROT R> BASE ! ;

: SHH:MM:SS.Z ( addr u -- hh mm ss z)
    S>US 1 /STRING
    S>US DUP IF OVER C@ [CHAR] : = THEN
    IF 1 /STRING S>US 
        DUP IF OVER C@ [CHAR] . = THEN
        IF 1 /STRING S>US 2DROP 
            DUP 1000 > IF 1000000 / THEN
            ELSE DROP 0 THEN
    ELSE DROP 0 0 THEN
;
: SHH:MM:SS ( addr u -- hh mm ss)
    S>US 1 /STRING
    S>US OVER C@ [CHAR] : =
    IF 1 /STRING S>US 2DROP ELSE 2DROP 0 THEN
;

: SHH:MM ( addr u -- hh mm ) SHH:MM:SS DROP ;

: SH:M>Min SHH:MM SWAP 60 * + ;

: SH:M:S>Sec SHH:MM:SS SWAP 60 * + SWAP 3600 * + ;

: S>MS ( a u -- u)
    2DUP S" :" SEARCH NIP NIP
    IF SH:M:S>Sec 1000 * ELSE S>US 2DROP THEN ;

: S>MIN ( a u -- u)
\ преобразование S" hh:mm" или S" mm" в минуты
    2DUP S" :" SEARCH NIP NIP
    IF SH:M>Min ELSE S>US 2DROP THEN ;

: SH:M|D>MIN
\ преобразование S" hh:mm" или S" days" в минуты
    2DUP S" :" SEARCH NIP NIP
    IF SH:M>Min ELSE S>US 2DROP [ 24 60 * ] LITERAL * THEN ;

: S>DD.MM.YYYYS ( a u -- y m d a u)
    S>US ( d a1 u1 -- ) 1 /STRING
    S>US ( d m a2 u2 -- ) 1 /STRING
    S>US ( d m y a3 u3 -- )
    2>R SWAP ROT 2R> ;
: SDD.MM.YYYY ( addr u -- y m d)  S>DD.MM.YYYYS 2DROP ;
: SDD.MM.YYYY/hh:mm:ss ( a u -- y m d hh mm ss)
    S>DD.MM.YYYYS
    ?DUP IF 1 /STRING SHH:MM:SS ELSE DROP 0 0 0 THEN ;
: SDD/hh:mm ( a u -- d hh mm )
    S>US OVER C@ [CHAR] / <>
    IF 2DROP 0 0
    ELSE
        1 /STRING S>US
        OVER C@ [CHAR] : <>
        IF 2DROP 0 ELSE 1 /STRING S>US 2DROP THEN
    THEN
;

: S>YYYY-MM-DDS ( a u -- y m d a u)
    S>US ( y a1 u1 -- ) 1 /STRING
    S>US ( y m a2 u2 -- ) 1 /STRING
    S>US ( y m d a3 u3 -- ) ;
: SYYYY-MM-DD ( addr u -- y m d)  S>YYYY-MM-DDS 2DROP ;
: SYYYY-MM-DDThh:mm:ss.z ( a u -- y m d hh mm ss z)
    S>YYYY-MM-DDS
    ?DUP IF 1 /STRING SHH:MM:SS.Z ELSE DROP 0 0 0 0 THEN ;
: SYYYY-MM-DDThh:mm:ss ( a u -- y m d hh mm ss) SYYYY-MM-DDThh:mm:ss.z DROP ;

: S>FT ( a u -- ft ) \  a u == YYYY-MM-DDThh:mm:ss 
    SYYYY-MM-DDThh:mm:ss.z YMDhmsz>TIME ;
: S>TIME S>FT ;

: xtYYYY-MM-DDChh:mm:ss ( xt c-- a u)
    ['] EXPLOTABLE-TIME USER-BEHAVIOR >R
    >R
    TO EXPLOTABLE-TIME
    <# Sec@ 0 # # 2DROP [CHAR] : HOLD Min@ 0 # # 2DROP [CHAR] : HOLD Hour@ 0 # # 2DROP R> HOLD 
        Day@ 0 # # 2DROP [CHAR] - HOLD  Mon@ 0 # # 2DROP [CHAR] - HOLD Year@ 0 # # # # #>
    R> TO EXPLOTABLE-TIME  ;

: xtYYYY-MM-DD_hh:mm:ss ( xt -- a u) BL       xtYYYY-MM-DDChh:mm:ss ;
: xtYYYY-MM-DDThh:mm:ss ( xt -- a u) [CHAR] T xtYYYY-MM-DDChh:mm:ss ;
 
USER-CREATE ftBUF 2 CELLS USER-ALLOT
: ftBUF@ ftBUF 2@ ;
: FT>YYYY-MM-DD_hh:mm:ss  ( ft -- a u)     ftBUF 2! ['] ftBUF@ xtYYYY-MM-DD_hh:mm:ss ;
: FT>S ( ft -- a u "YYYY-MM-DDThh:mm:ss")  ftBUF 2! ['] ftBUF@ xtYYYY-MM-DDThh:mm:ss ;
: TIME>S FT>S ;
: STIME ( -- a u) TIME@ TIME>S ;
: FT. ( ft -- ) FT>YYYY-MM-DD_hh:mm:ss TYPE SPACE ;



;MODULE
