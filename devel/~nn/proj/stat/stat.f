REQUIRE EVAL-SUBST ~nn/lib/subst.f 
REQUIRE S>ZTEMP ~nn/lib/string.f
REQUIRE [NONAME ~nn/lib/tools.f     \ ]
REQUIRE DoList  ~nn/lib/list.f
REQUIRE CLASS: ~nn/lib/class.f
REQUIRE EXIST? ~nn/lib/win/io/find.f
REQUIRE TIME@ ~nn/lib/win/sys/time.f
REQUIRE 2ROT lib/ext/double-ext.f
REQUIRE RE-MATCH ~nn/lib/regexp.f
REQUIRE avlTree ~nn/lib/avltree.f
~nn/lib/avlprint.f

CLASS: SITE-DATA
    var vSITE
    dvar vSIZE
    CONSTR: init ( a u ) 
        S>ZALLOC vSITE !
        0 0 vSIZE 2!
    ;
    M: Add ( d -- )
        vSIZE 2@ D+ vSIZE 2!
    ;
;CLASS

CLASS: siteNode <SUPER avlNode
    var vSite
CONSTR: init vSite ! init ;
DESTR: free ( vSite @ DELETE) ;

VM: toString vSite @ ->CLASS SITE-DATA vSITE @ ASCIIZ> 
             vSite @ ->CLASS SITE-DATA vSIZE 2@ D>0,000 
             S" %3 esPICKS% %1 esPICKS%" EVAL-SUBST ;
VM: Compare ( n1 -- n2 )  
    ->CLASS SITE-DATA vSIZE 2@ 
    vSite @ ->CLASS SITE-DATA vSIZE 2@ D- 0< IF DROP 1 ELSE 0<> IF -1 ELSE 0 THEN THEN
    ;
;CLASS

CLASS: siteAVL <SUPER avlTree
    CONSTR: init siteNode init ;
\     M: Insert ( site-data-object -- ) Insert ;
;CLASS

CHAR ; CONSTANT DELIM2

: stat.log S" %MM%%DD%stat.log" EVAL-SUBST ;
VARIABLE log-path
CREATE l-time 320 ALLOT
VARIABLE USER-LIST
VARIABLE PROTO-LIST
CREATE PROTO-DAY-LIST 32 CELLS ALLOT PROTO-DAY-LIST 32 CELLS ERASE
CREATE PROTO-HOUR-LIST 24 CELLS HERE OVER ERASE ALLOT
CREATE DAY-TOTAL 32 2* CELLS HERE OVER ERASE ALLOT
CREATE HOUR-TOTAL 24 2* CELLS HERE OVER ERASE ALLOT
VARIABLE EXCLUDE-USER-LIST
VARIABLE INCLUDE-USER-LIST
2VARIABLE TOTAL \ общая сумма по всем протоколам
VARIABLE day
VARIABLE day1
VARIABLE day2
VARIABLE month
VARIABLE userTableFlag
VARIABLE userTableFlag2
VARIABLE dayTableFlag
VARIABLE hourTableFlag
VARIABLE totalTableFlag
VARIABLE userListFlag 
VARIABLE sitesTableFlag
VARIABLE quietFlag
VARIABLE hour
VARIABLE nSites

CLASS: PROTO-DATA
    var vNAME
    dvar vSIZE
;CLASS

CLASS: USER-DATA
    var vNAME
    dvar vSIZE
    var vPROTO-LIST
    var vSITE-LIST
    CONSTR: init ;
;CLASS


0 VALUE ud
0 VALUE pd
0 VALUE sd

WITH USER-DATA

CREATE proto    320 ALLOT
CREATE ip       320 ALLOT
2VARIABLE size 
CREATE user     640 ALLOT
CREATE user2    640 ALLOT
CREATE site     1024 ALLOT

0 VALUE found

: ADD-PROTO ( a -- )
    FALSE TO found 
    WITH PROTO-DATA
    [NONAME
        NodeValue TO pd
        pd => vNAME @ ASCIIZ> proto ASCIIZ> COMPARE 0=
        IF TRUE TO found DoListEXIT THEN
    NONAME] OVER DoList
    found 0= 
    IF PROTO-DATA NEW DUP TO pd
        OVER AddNode
        proto ASCIIZ> S>ZALLOC pd => vNAME !
        0. pd => vSIZE 2!
    THEN
    DROP
    size 2@ pd => vSIZE 2@ D+ pd => vSIZE 2!
    ENDWITH
;

VARIABLE site-found
: ADD-SITE { vlist -- }
    site-found OFF
    [NONAME
        NodeValue DUP ->CLASS SITE-DATA vSITE @AZ site ASCIIZ> COMPARE 0=
        IF site-found ! DoListEXIT 
        ELSE DROP THEN
    NONAME] vlist DoList
\    site ASCIIZ> TYPE 
    site-found @ 0=
    IF site ASCIIZ> SITE-DATA NEW DUP site-found ! 
                                             vlist AddNode
    ELSE THEN
    size 2@ site-found @ ->CLASS SITE-DATA Add
;

VARIABLE exclude 
VARIABLE include
: ADD-DATA 
    INCLUDE-USER-LIST @
    IF
        include OFF
        [NONAME
            NodeValue ASCIIZ> user ASCIIZ> 2SWAP WC-COMPARE IF include ON DoListEXIT THEN
        NONAME] INCLUDE-USER-LIST DoList
        include @ 0= IF EXIT THEN
    THEN
    
    exclude OFF
    [NONAME
        NodeValue ASCIIZ> user ASCIIZ> 2SWAP WC-COMPARE IF exclude ON DoListEXIT THEN
    NONAME] EXCLUDE-USER-LIST DoList
    exclude @ IF EXIT THEN
    FALSE TO found 
    [NONAME
        NodeValue TO ud
        ud => vNAME @ ASCIIZ> user ASCIIZ> COMPARE 0=
        IF TRUE TO found DoListEXIT THEN
    NONAME] USER-LIST DoList
    found 0= 
    IF USER-DATA NEW DUP TO ud
        USER-LIST AddNode
        user ASCIIZ> S>ZALLOC ud => vNAME !
        0. ud => vSIZE 2!
    THEN
    size 2@ ud => vSIZE 2@ D+ ud => vSIZE 2!
    ud => vPROTO-LIST ADD-PROTO
    ud => vSITE-LIST ADD-SITE
    PROTO-LIST ADD-PROTO
    PROTO-DAY-LIST day @ CELLS + ADD-PROTO
    PROTO-HOUR-LIST hour @ CELLS + ADD-PROTO
    size 2@ TOTAL 2@ D+ TOTAL 2!
    size 2@ DAY-TOTAL day @ 2* CELLS + >R R@ 2@ D+ R> 2!
    size 2@ HOUR-TOTAL hour @ 2* CELLS + >R R@ 2@ D+ R> 2!
;

CREATE tmp-site 256 ALLOT
: NSNode NNode NodeValue ASCIIZ> ;
: uri-parse ( a u -- )
    { \ list num -- }
    S" /GET (http[s]*\:\/\/)?(([^\/]*)@)?([^\/:]*)(\:\d*)?(\/.*)?/i" RE-MATCH
    IF
\         ." $1=" $1 TYPE CR
\         ." $2=" $2 TYPE CR
\         ." $3=" $3 TYPE CR
\         ." $4=" $4 TYPE CR
        $4 ( 2DUP TYPE CR) tmp-site ZPLACE \ TYPE CR
        site 0!
        tmp-site ASCIIZ> S" /\d*\.\d*\.\d*\.\d*/" RE-MATCH
        IF tmp-site ASCIIZ> site ZPLACE 
        ELSE
        tmp-site ASCIIZ> S" ." SPLIT TO list
        AT list NumNodes TO num \ DUP . CR
        num 1- AT list NSNode 2DUP S" /(co)|(com)|(net)|(edu)/" RE-MATCH
        num 2 > AND
        IF 
            num 2- AT list NSNode site ZPLACE
            S" ." site +ZPLACE
        THEN
        site +ZPLACE
        S" ." site +ZPLACE
        num AT list NSNode ( 2DUP TYPE CR) site +ZPLACE
        THEN
\        AT list FreeListOfStrings
    THEN
;
: parse-line
\     SOURCE TYPE CR
    [CHAR] : PARSE S>NUM hour !
    NextWord l-time ZPLACE
    NextWord 2DROP ( thread)
    BL SKIP
    DELIM2 PARSE ( proto) proto ZPLACE
    DELIM2 PARSE ( ip)    ip ZPLACE
    DELIM2 PARSE ( user)  user ZPLACE
    DELIM2 PARSE ( GET URI) uri-parse \ user2 ZPLACE 
    DELIM2 PARSE 2DROP
    DELIM2 PARSE 2DROP
    0. 0. 0.
    BEGIN EndOfChunk 0= WHILE
        2ROT 2DROP
        DELIM2 PARSE ( 2DUP TYPE SPACE)
        S>DOUBLE
    REPEAT
    2DROP 2DROP
\    2DUP D. CR
    \ DELIM2 PARSE ( size) S>DOUBLE 
        \ 2DUP D. ."  -- " SOURCE TYPE CR 
      size 2!
    1 PARSE 2DROP
    ADD-DATA
\    TYPE SPACE TYPE SPACE TYPE SPACE TYPE SPACE CR
;

2VARIABLE proto-SIZE
2VARIABLE proto-NAME
VARIABLE proto-LIST

: (GET-PROTO-TOTAL) ( proto u list -- dsum)
    proto-LIST ! proto-NAME 2!
    0. proto-SIZE 2!
    WITH PROTO-DATA
    [NONAME
        NodeValue TO pd
        pd => vNAME @ ASCIIZ> proto-NAME 2@ COMPARE 0=
        IF  pd => vSIZE 2@ proto-SIZE 2! DoListEXIT THEN
    NONAME] proto-LIST @ DoList
    ENDWITH
    proto-SIZE 2@
;

: GET-PROTO-TOTAL ( proto u -- dsum)  PROTO-LIST (GET-PROTO-TOTAL) ;
: GET-PROTO-DAY-TOTAL ( proto u day -- dsum) CELLS PROTO-DAY-LIST + (GET-PROTO-TOTAL) ;
: GET-PROTO-HOUR-TOTAL ( proto u hour -- dsum) CELLS PROTO-HOUR-LIST + (GET-PROTO-TOTAL) ;
: GET-TOTAL TOTAL 2@ ;
: GET-DAY-TOTAL ( day -- dsum) 2* CELLS DAY-TOTAL + 2@ ;
: GET-HOUR-TOTAL ( hour -- dsum) 2* CELLS HOUR-TOTAL + 2@ ;

: SHOW-PROTO-DATA
    WITH PROTO-DATA
    [NONAME
        NodeValue TO pd
        pd => vNAME @ ASCIIZ> TYPE ." =" pd => vSIZE 2@ D>0,000 TYPE
    NONAME] SWAP DoList
    ENDWITH
    CR
;

12 CONSTANT CWIDTH
32 CONSTANT SWIDTH
: line1 [CHAR] - 93    CHAR-STRING TYPE CR ;
: lineN [CHAR] - SWAP  CHAR-STRING TYPE CR ;
: userTOTAL ud => vSIZE 2@ D>0,000 ;
: userNAME ud => vNAME @ ASCIIZ>  ;
: userHTTP S" HTTP" ud => vPROTO-LIST (GET-PROTO-TOTAL) D>0,000 ;
: userHTTPP S" HTTPP" ud => vPROTO-LIST (GET-PROTO-TOTAL) D>0,000 ;
: userPOP3 S" POP3" ud => vPROTO-LIST (GET-PROTO-TOTAL) D>0,000 ;
: userFTPP S" FTPP" ud => vPROTO-LIST (GET-PROTO-TOTAL) D>0,000 ;
: siteNAME sd ->CLASS SITE-DATA vSITE @AZ ;
: siteSIZE sd ->CLASS SITE-DATA vSIZE 2@ D>0,000 ;
VECT col1
VECT col2
VECT col3
VECT col4
VECT col5
VECT col6
VECT obj-name
: TABLE-HEADER
    line1
    S" | %1 esPICKS CWIDTH ALIGN-LEFT% | HTTP         | HTTPP        | POP3         | FTPP         | TOTAL          |" 
    EVAL-SUBST TYPE CR 
    line1
;
: TABLE-ROW
    S" | %col1 CWIDTH ALIGN-LEFT% | %col2 CWIDTH ALIGN-RIGHT% | %col3 CWIDTH ALIGN-RIGHT% | %col4 CWIDTH ALIGN-RIGHT% | %col5 CWIDTH ALIGN-RIGHT% | %col6 14 ALIGN-RIGHT% |" 
    EVAL-SUBST TYPE CR
;
: SHOW-USER-TABLE
    ['] userNAME TO col1 ['] userHTTP TO col2 ['] userHTTPP TO col3 
                         ['] userPOP3 TO col4 ['] userFTPP TO col5
                         ['] userTOTAL TO col6
    S" User name" TABLE-HEADER
    [NONAME
        NodeValue TO ud
        TABLE-ROW
    NONAME] USER-LIST DoList
    line1
;

: userTOTAL2 ud => vSIZE 2@ DOUBLE>S ;
: userHTTP2 S" HTTP" ud => vPROTO-LIST (GET-PROTO-TOTAL) DOUBLE>S ;
: userHTTPP2 S" HTTPP" ud => vPROTO-LIST (GET-PROTO-TOTAL) DOUBLE>S ;
: userPOP32 S" POP3" ud => vPROTO-LIST (GET-PROTO-TOTAL) DOUBLE>S ;
: userFTPP2 S" FTPP" ud => vPROTO-LIST (GET-PROTO-TOTAL) DOUBLE>S ;

: TABLE-ROW2 S" %col1% %col2% %col3% %col4% %col5% %col6%" EVAL-SUBST TYPE CR ;
: TABLE-ROW3 
    S" %col1% %col2% %col3% %col4% %col5% %col6%" EVAL-SUBST TYPE CR
;

: TABLE-ROW4  
    S" | %col1 SWIDTH ALIGN-LEFT% | %col2 CWIDTH ALIGN-RIGHT% | " 
    EVAL-SUBST TYPE CR
;

: SHOW-USER-TABLE2
    ['] userNAME TO col1 ['] userHTTP2 TO col2 ['] userHTTPP2 TO col3 
                         ['] userPOP32 TO col4 ['] userFTPP2 TO col5
                         ['] userTOTAL2 TO col6
    [NONAME
        NodeValue TO ud
        TABLE-ROW2
    NONAME] USER-LIST DoList
;

: SHOW-USER-LIST
    ['] userNAME TO col1 ['] userHTTP2 TO col2 ['] userHTTPP2 TO col3 
                         ['] userPOP32 TO col4 ['] userFTPP2 TO col5
                         ['] userTOTAL2 TO col6
    [NONAME
        NodeValue TO ud
        TABLE-ROW3
    NONAME] USER-LIST DoList
;


: dayTOTAL day @ GET-DAY-TOTAL D>0,000  ;
: dayNAME day @ N>S  ;
: dayHTTP S" HTTP" day @ GET-PROTO-DAY-TOTAL D>0,000  ;
: dayHTTPP S" HTTPP" day @ GET-PROTO-DAY-TOTAL D>0,000  ;
: dayPOP3 S" POP3" day @ GET-PROTO-DAY-TOTAL D>0,000  ;
: dayFTPP S" FTPP" day @ GET-PROTO-DAY-TOTAL D>0,000  ;

: SHOW-DAY-TABLE 
    ['] dayNAME TO col1 ['] dayHTTP TO col2 ['] dayHTTPP TO col3 
                        ['] dayPOP3 TO col4 ['] dayFTPP TO col5
                        ['] dayTOTAL TO col6
    S" Day" TABLE-HEADER
    32 1 DO I day !
        day @ GET-DAY-TOTAL D0<>
        IF
            TABLE-ROW
        THEN
    LOOP
    line1
;

: hourTOTAL hour @ GET-HOUR-TOTAL D>0,000  ;
: hourNAME hour @ N>S  ;
: hourHTTP S" HTTP" hour @ GET-PROTO-HOUR-TOTAL D>0,000  ;
: hourHTTPP S" HTTPP" hour @ GET-PROTO-HOUR-TOTAL D>0,000  ;
: hourPOP3 S" POP3" hour @ GET-PROTO-HOUR-TOTAL D>0,000  ;
: hourFTPP S" FTPP" hour @ GET-PROTO-HOUR-TOTAL D>0,000  ;

: SHOW-HOUR-TABLE
    ['] hourNAME TO col1 ['] hourHTTP TO col2 ['] hourHTTPP TO col3 
                         ['] hourPOP3 TO col4 ['] hourFTPP TO col5
                         ['] hourTOTAL TO col6
    S" Hour" TABLE-HEADER
    24 0 DO I hour !
        hour @ GET-HOUR-TOTAL D0<>
        IF
            TABLE-ROW
        THEN
    LOOP
    line1
;

: totalTOTAL GET-TOTAL D>0,000  ;
: totalNAME S" "  ;
: totalHTTP S" HTTP" GET-PROTO-TOTAL D>0,000  ;
: totalHTTPP S" HTTPP" GET-PROTO-TOTAL D>0,000  ;
: totalPOP3 S" POP3" GET-PROTO-TOTAL D>0,000  ;
: totalFTPP S" FTPP" GET-PROTO-TOTAL D>0,000  ;

: SHOW-TOTAL-TABLE
    ['] totalNAME TO col1 ['] totalHTTP TO col2 ['] totalHTTPP TO col3 
                          ['] totalPOP3 TO col4 ['] totalFTPP TO col5
                          ['] totalTOTAL TO col6
    S" Total" TABLE-HEADER
    TABLE-ROW
    line1
;

siteAVL POINTER sitesTree
VARIABLE sortedLIST
VARIABLE sitesInList
2VARIABLE userTotal

: TABLE-ROW5
    S" | %userNAME SWIDTH ALIGN-LEFT% | %userTOTAL CWIDTH ALIGN-RIGHT% | " 
    EVAL-SUBST TYPE CR
;
: numShowSites sitesInList @ 20 100 */  DUP 0= IF DROP 1 sitesInList @ MIN THEN ;
: userSitesText S" Total for %numShowSites% sites (20%%)" EVAL-SUBST ;
: TABLE-ROW6
    S" | %userSitesText SWIDTH ALIGN-LEFT% | %userTotal 2@ D>0,000 CWIDTH ALIGN-RIGHT% | " 
    EVAL-SUBST TYPE CR
;
: siteLine SWIDTH CWIDTH + 7 + lineN ;
: SHOW-SITES
    DECIMAL
    [NONAME
       NodeValue TO ud
\       userNAME TYPE CR
       siteLine
       TABLE-ROW5
       siteLine
       siteAVL NEW TO sitesTree 
       [NONAME
            NodeValue TO sd
            sd ->CLASS SITE-DATA vSIZE 2@ OR 0<>
            IF
               sd sitesTree Insert
\                 sd ->CLASS SITE-DATA vSITE @AZ TYPE SPACE
\                 sd ->CLASS SITE-DATA vSIZE 2@ D>0,000 TYPE CR 
            THEN
       NONAME]
       ud -> vSITE-LIST DoList
       sortedLIST OFF sitesInList OFF 
       [NONAME 
           ->CLASS siteNode vSite @ sortedLIST AppendNode 
           sitesInList 1+!
       NONAME]
       sitesTree endOrder 
\        sitesTree print1
       \ sitesTree preOrder
       0. userTotal 2!
       numShowSites 1+
       1 ?DO I sortedLIST NNode NodeValue TO sd
                ['] siteNAME TO col1
                ['] siteSIZE TO col2
                TABLE-ROW4  
                userTotal 2@ sd ->CLASS SITE-DATA vSIZE 2@ D+ userTotal 2!
       LOOP
        siteLine
        TABLE-ROW6
        siteLine
    NONAME] USER-LIST DoList
;

ENDWITH

: SHOW-DATA
\     [NONAME
\         NodeValue TO ud
\         ud => vNAME @ ASCIIZ> TYPE SPACE
\         ud => vSIZE 2@ D0,000. SPACE
\         ud => vPROTO-LIST SHOW-PROTO-DATA
\     NONAME] USER-LIST DoList
\    PROTO-LIST SHOW-PROTO-DATA 
    userTableFlag @ IF SHOW-USER-TABLE THEN
    userTableFlag2 @ IF SHOW-USER-TABLE2 THEN
    userListFlag @ IF SHOW-USER-LIST THEN
    dayTableFlag @ IF SHOW-DAY-TABLE THEN
    hourTableFlag @ IF SHOW-HOUR-TABLE THEN
    totalTableFlag @ IF SHOW-TOTAL-TABLE THEN
    sitesTableFlag @ IF SHOW-SITES THEN

;

: -user-table userTableFlag ON ;
: -day-table dayTableFlag ON ;
: -hour-table hourTableFlag ON ;
: -total-table totalTableFlag ON ;
: -user-table2 userTableFlag2 ON ;
: -user-list userListFlag ON ;
: -q quietFlag ON ;


: -log-path get-string S>ZALLOC log-path ! ;
: -month get-string ( month ) ?DUP IF S>NUM month ! ELSE DROP THEN ;
: -from get-string ( day-from ) ?DUP IF S>NUM day1 ! ELSE DROP THEN ;
: -to get-string ( day-from ) ?DUP IF S>NUM day2 ! ELSE DROP THEN ;
: -xu get-string S>ZALLOC EXCLUDE-USER-LIST AddNode ;
: -iu get-string S>ZALLOC INCLUDE-USER-LIST AddNode ;
: -sites-table sitesTableFlag ON ;
: -nsites get-number nSites ! ;

: S00 S>D <# # # #> ;
: HELP
    ." Usage: stat.exe -log-path <path-of-eserv-log> [options]" CR
    ." Options" CR
    ."    -month <month-num> (by default current month)" CR
    ."    -from <from-day> (default value - 1)" CR
    ."    -to <to-day> (default value - 31)" CR
    ."    -iu <include-user-name> (with wildcards)" CR
    ."    -xu <exclude-user-name> (with wildcards)" CR
    ."    -user-table - show data by user" CR
    ."    -user-list - show data by user" CR
    ."    -day-table - show data by day" CR
    ."    -hour-table - show data by hour" CR
    ."    -total-table - show total data" CR
    ."    -sites-table - show most popular sites by user" CR
    ."    -nsites <N> - number of sites for -sites-table" CR
    ."    -q - don't show service messages" CR
;

: main
\    ['] <PRE> BEHAVIOR >R
\    S" \\ms\e$\win\eserv2\log" S>ZALLOC log-path !
    log-path @ 0= IF ." Log path not defined (see -log-path option)" CR HELP BYE THEN
    month @ 0= IF Mon@ month ! THEN
    day1 @ 0= IF 1 day1 ! THEN
    day2 @ 0= IF 31 day2 ! THEN

\    get-string ( day-to ) ?DUP IF S>NUM day2 ! ELSE DROP THEN
    ['] parse-line TO <PRE>
    day2 @ 1+ day1 @ DO I day !
            S" %log-path @ ASCIIZ>%\%month @ S00%%day @ S00%stat.log" EVAL-SUBST
            2DUP EXIST? 
            IF
                quietFlag @ 0= IF 2DUP TYPE CR THEN
                ['] INCLUDED CATCH ?DUP IF ." Error #" . 2DROP CR THEN
            ELSE 2DROP THEN
    LOOP
\    R> TO <PRE> 
    ['] NOOP TO <PRE> 
    SHOW-DATA
;


' main TO <MAIN>
0 MAINX !

CR .( End of building.) CR

S" stat.exe" SAVE

BYE

