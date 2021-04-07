\ $Id: guid.f,v 1.1 2013/02/01 11:00:54 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-02-01 09:07

REQUIRE clsid, ~yz/lib/automate.f

: l, NextWord S>NUM , ;
: w, NextWord S>NUM W, ;
: b, NextWord S>NUM B, ;

: lwb-guid, l, w, w, b, b, b, b, b, b, b, b, ;

: (GUID) R> DUP clsid-len + >R ;

\ Usage: [GUID] {6848f6f2-3155-4f86-b6f5-263eeeab3143} 
: [GUID]
    POSTPONE (GUID)
    NextWord S>ZTEMP clsid,
; IMMEDIATE

\ Для упрощения портирования С++ исходников
\ DEFINE_GUID(  WPD_CONTACT_OBJECT_PROPERTIES_V1 , 0xFBD4FDAB, 0x987D, 0x4777, 0xB3, 0xF9, 0x72, 0x61, 0x85, 0xA9, 0x31, 0x2B );
: DEFINE_GUID( 
    CREATE
    NextWord 2DROP
    lwb-guid,
    0 PARSE 2DROP
;

\EOF

: test [GUID] {6848f6f2-3155-4f86-b6f5-263eeeab3143} .guid ;
test
