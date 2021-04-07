\ Работа с вариантами
\ Ю. Жиловец, 27.03.2002

0
2 -- :var-type
6 -- :var-reserved
8 -- :var-value
CONSTANT variant-len

( значения позаимствованы из wintypes.h)
 0 CONSTANT _empty
 1 CONSTANT _null
17 CONSTANT _char     _char   CONSTANT _ui1
 2 CONSTANT _word     _word   CONSTANT _i2
 3 CONSTANT _cell     _cell   CONSTANT _int
 4 CONSTANT _float    _float  CONSTANT _r4
 5 CONSTANT _double   _double CONSTANT _r8
11 CONSTANT _bool
 6 CONSTANT _currency
 7 CONSTANT _date
 8 CONSTANT _str
 9 CONSTANT _obj
10 CONSTANT _err
13 CONSTANT _unk

: byref  0x4000 OR ;

WINAPI: VariantInit       OLEAUT32.DLL
WINAPI: VariantClear      OLEAUT32.DLL
WINAPI: VariantChangeType OLEAUT32.DLL
WINAPI: VariantCopy       OLEAUT32.DLL
WINAPI: SysAllocString    OLEAUT32.DLL
WINAPI: SysFreeString     OLEAUT32.DLL

: init-variant ( var -- ) VariantInit DROP ;
: clear-variant ( var -- ) VariantClear DROP ;

: variant@ ( var -- value/dvalue type) 
  DUP >R :var-value R@ :var-type W@ 0xFF AND 
  CASE
  _char   OF C@ ENDOF
  _word   OF W@ ENDOF
  _bool   OF W@ 0= 0= ENDOF
  _double OF 2@ ENDOF
  _currency OF 2@ ENDOF
  _date     OF 2@ ENDOF
  _str OF @ ( unicode>buf) ENDOF
  _obj OF @ DUP IF DUP ::AddRef DROP THEN ENDOF
  _unk OF @ DUP ::AddRef DROP ENDOF
    DROP @
  END-CASE
  R> :var-type W@ 0xFF AND 
;

: >bstr ( z -- bstr) ( >unicodebuf) SysAllocString ;
: bstr-free ( bstr -- ) SysFreeString DROP ;

: variant! ( value/dvalue type var -- ) 
  DUP VariantInit DROP
  2DUP :var-type W!
  :var-value SWAP 
    CASE
        _char OF C! ENDOF
        _word OF W! ENDOF
        _bool OF W! ENDOF
        _double OF 2! ENDOF
        _currency OF 2! ENDOF
        _date OF 2! ENDOF
        _str OF >R ( >unicodebuf DUP) >bstr ( SWAP FREEMEM) R> ! ENDOF
        DROP !
    END-CASE 
;


: variant>SP ( var -- n1 n2 n4 n5 )
    >R 0 0 0 0 SP@ R> SWAP variant-len BMOVE
;

: >variant ( val type -- ) 
\ создание варианта прямо в стеке
    DUP _double = OVER _currency = OR OVER _date = OR 
    IF >R >R >R 0 0 0 0 SP@ R> R> ROT R> SWAP 
    ELSE >R >R 0 0 0 0 SP@ R> R> ROT THEN
    variant!
;

: drop-valtype ( value type --)
  CASE
  _double OF 2DROP ENDOF
  _currency OF 2DROP ENDOF
  _date OF 2DROP ENDOF
  2DROP
  END-CASE ;

: coerce-variant ( var newtype -- ?)
  SWAP 0 SWAP DUP VariantChangeType ;

: copy-variant ( var1 var2 -- )
  VariantCopy DROP ;


