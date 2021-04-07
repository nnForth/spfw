\ $Id: json.f,v 1.5 2013/03/22 17:16:54 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-03-21 10:29


REQUIRE [T ~nn/lib/tracer.f
REQUIRE APPEND-NODE ~nn/lib/list2.f

MODULE: HIDDEN

CLASS: JSON-VALUE
    var vValue
    var vVS \ для ToString
    VM: Set vValue ! ;
    VM: Get vValue @ ;
    CONSTR: init Set ;
    DESTR: free vVS VS-FREE ;
    VM: ToString S" " ;
;CLASS

EXPORT

CLASS: JSON-NUMBER <SUPER JSON-VALUE
    VM: ToString Get N>S ;
;CLASS

CLASS: JSON-BOOL <SUPER JSON-VALUE
    VM: ToString Get IF S" true" ELSE S" false" THEN ;
;CLASS

CLASS: JSON-ARRAY <SUPER JSON-VALUE
    var vLength
    VM: Set ( ... n -- ) DUP vLength !
        CELLS ALLOCATE THROW vValue !
        \ вверху лежит самый последний элемент
        vLength @ 0 >
        IF
            vLength @ 0 ?DO vValue @ vLength @ I - 1- CELLS + ! LOOP
        THEN
    ;
    DESTR: free 
        vLength @ 0 ?DO vValue @ I CELLS + @ DELETE LOOP
        vValue @ ?FREE
        free
    ;
    VM: ToString 
        vVS VS-FREE
        vVS 64 VS-ALLOC
        S" [" vVS VS!
        vLength @ 0 
        ?DO vValue @ I CELLS + @ -> ToString vVS VS+!
            I vLength @ 1- < IF S" ," vVS VS+! THEN
        LOOP
        S" ]" vVS VS+!
        vVS VS@
    ;
;CLASS

CLASS: JSON-STRING <SUPER JSON-VALUE
    VM: Get vValue @AZ ;
    VM: Set S>ZALLOC vValue ! ;
    DESTR: free vValue @ ?FREE free ;
    VM: ToString Get F" {q}{s}{q}" ;
;CLASS

CLASS: JSON-MEMBER
    var vName
    JSON-VALUE PTR pValue
    CONSTR: init ( a u -- ) S>ZALLOC vName ! ;
    DESTR: free 
        vName @ ?FREE 
        pValue NULL? 0= IF pValue Delete THEN ;
    M: SetValue TO pValue ;
    M: GetValue pValue Get ;
    M: ToString pValue ToString vName @AZ F" {q}{s}{q}:{s}" ;
;CLASS

CLASS: JSON-OBJECT <SUPER JSON-VALUE
    var vMembers    \ JSON-MEMBER list
    M: GetMember { a u -- member/0 }
        {{ JSON-MEMBER
        vMembers @ ForEach
            DUP -> vName @AZ a u COMPARE 0=
            IF NIP -> GetValue EXIT ELSE DROP THEN
        REPEAT
        }}
        0
    ;
    M: AddMember ( member -- ) vMembers APPEND-NODE ;

    VM: FreeMembers 
        vMembers @ ForEach DELETE REPEAT
        vMembers FREE-LIST
    ;
    CONSTR: init this init ;
    DESTR: free FreeMembers free ;

    VM: ToString
        vVS 128 VS-ALLOC
        S" {" vVS VS!
        vMembers @ ForEach
            ->CLASS JSON-MEMBER ToString 
            vVS VS+!
            DUP IF S" ," vVS VS+! THEN
        REPEAT
        S" }" vVS VS+!
        vVS VS@
    ;
;CLASS

PRIVATE

VECT JSON-PARSE-VALUE

: JSON-PARSE-OBJECT ( a u -- a1 u1 object )
    { \ * JSON-OBJECT object * JSON-MEMBER member -- }
    SSKIP-WS SGET-CHAR 0= SWAP [CHAR] { <> OR IF 2020 THROW THEN \ ожидался {
    JSON-OBJECT NEW TO object
    BEGIN
        SSKIP-WS
        SPICK-CHAR 0<> SWAP [CHAR] " = AND
    WHILE
        sget-string JSON-MEMBER NEW TO member
        SSKIP-WS
        SGET-CHAR 0= SWAP [CHAR] : <> OR IF 2021 THROW THEN \ неверный формат пары имя:значение
        JSON-PARSE-VALUE member SetValue
        member SELF object AddMember
        SSKIP-WS [CHAR] , SSKIP
    REPEAT
    SSKIP-WS SGET-CHAR 0= SWAP [CHAR] } <> OR IF 2023 THROW THEN \ ожидался }
    object SELF
;
: JSON-PARSE-ARRAY ( a u -- a1 u1 array )
    { \ cnt a1 u1 -- }
    SSKIP-WS SGET-CHAR 0= SWAP [CHAR] [ <> OR IF 2024 THROW THEN \ ожидался {
    BEGIN
        SSKIP-WS
        SPICK-CHAR 0<> SWAP [CHAR] ] <> AND
    WHILE
        JSON-PARSE-VALUE ( a u value )
        AT cnt 1+!
        ROT ROT
        SSKIP-WS [CHAR] , SSKIP
    REPEAT
    SSKIP-WS SGET-CHAR 0= SWAP [CHAR] ] <> OR IF 2025 THROW THEN \ ожидался {
    TO u1 TO a1
    cnt JSON-ARRAY NEW 
    a1 u1 ROT
;
: (JSON-PARSE-VALUE) ( a u -- a1 u1 value )
    { \ * JSON-VALUE value -- }
    SSKIP-WS
    SPICK-CHAR 0= IF 2022 THROW THEN
    CASE
        [CHAR] " OF sget-string JSON-STRING NEW TO value ENDOF
        [CHAR] { OF JSON-PARSE-OBJECT TO value ENDOF
        [CHAR] [ OF JSON-PARSE-ARRAY TO value ENDOF
            DROP
            0 0 2SWAP >NUMBER 2SWAP 2DUP OR 
            IF D>S JSON-NUMBER NEW TO value ELSE
            2DROP 2DUP S" true" STR-STARTS?
            IF TRUE JSON-BOOL NEW TO value 4 /STRING ELSE
            2DUP S" false" STR-STARTS?
            IF FALSE JSON-BOOL NEW TO value 5 /STRING ELSE
                2022 THROW \ неверное значение
            THEN THEN THEN
            0
    ENDCASE
    value SELF
;

' (JSON-PARSE-VALUE) TO JSON-PARSE-VALUE 

EXPORT

: JSON-PARSE ( a u -- object ) JSON-PARSE-OBJECT >R 2DROP R> ;

: .JSON { * JSON-OBJECT object -- } object ToString TYPE ;

;MODULE


\EOF

: t ( a u )
    { \ * JSON-OBJECT object -- }
    JSON-PARSE TO object
    object ToString TYPE CR
    object Delete
;

S" C:\home\src\cron2\docs\google\client_secrets.json" UTF8-FILE t


1 OUTPUT-ENCODING !
CP_UTF8 INPUT-ENCODING !

TEXT
{
   "firstName": "Иван",
   "lastName": "Иванов",
   "address": {
       "streetAddress": "Московское ш., 101, кв.101",
       "city": "Ленинград",
       "postalCode": 101101
   },
   "phoneNumbers": [
       "812 123-1234",
       "916 123-4567"
   ]
}
ENTEXT
t


TEXT
{
    "glossary": {
        "title": "example glossary",
		"GlossDiv": {
            "title": "S",
			"GlossList": {
                "GlossEntry": {
                    "ID": "SGML",
					"SortAs": "SGML",
					"GlossTerm": "Standard Generalized Markup Language",
					"Acronym": "SGML",
					"Abbrev": "ISO 8879:1986",
					"GlossDef": {
                        "para": "A meta-markup language, used to create markup languages such as DocBook.",
						"GlossSeeAlso": ["GML", "XML"]
                    },
					"GlossSee": "markup"
                }
            }
        }
    }
}
ENDTEXT
t

TEXT
{"widget": {
    "debug": "on",
    "window": {
        "title": "Sample Konfabulator Widget",
        "name": "main_window",
        "width": 500,
        "height": 500
    },
    "image": { 
        "src": "Images/Sun.png",
        "name": "sun1",
        "hOffset": 250,
        "vOffset": 250,
        "alignment": "center"
    },
    "text": {
        "data": "Click Here",
        "size": 36,
        "style": "bold",
        "name": "text1",
        "hOffset": 250,
        "vOffset": 100,
        "alignment": "center",
        "onMouseUp": "sun1.opacity = (sun1.opacity / 100) * 90;"
    }
}}    
ENDTEXT
t
