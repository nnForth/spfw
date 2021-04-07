\ Ю. Жиловец, http://www.forth.org.ru/~yz
\ Пример использования библиотеке Automate: цикл FOREACH ... NEXT

REQUIRE [[ ~yz/lib/automate.f   \ ]]
REQUIRE { lib/ext/locals.f
REQUIRE EVAL-SUBST ~nn/lib/subst.f
CREATE wiaFormatBMP Z" {B96B3CAB-0728-11D3-9D7B-0000F81EF32E}" clsid, 0 ,
\ FormatID for the Microsoft Windows bitmap (BMP) format.
\ 
\ wiaFormatPNG ({B96B3CAF-0728-11D3-9D7B-0000F81EF32E})
\ FormatID for the Portable Network Graphics (PNG) format.

\ wiaFormatGIF ({B96B3CB0-0728-11D3-9D7B-0000F81EF32E})
\ FormatID for the Graphics Interchange Format (GIF) format.
\ 
CREATE wiaFormatJPEG Z" {B96B3CAE-0728-11D3-9D7B-0000F81EF32E}" clsid, 0 ,
\ FormatID for the JPEG format.
\ 
\ wiaFormatTIFF ({B96B3CB1-0728-11D3-9D7B-0000F81EF32E})
\ FormatID for the Tagged Image File Format (TIFF) format.

0 VALUE wia
0 VALUE item
0 VALUE item1
0 VALUE item2
0 VALUE item3
0 VALUE dev_id
0 VALUE devs
0 VALUE dev
0 VALUE wia-devmgr

: gd S" getDetailsOf" ;

: Z.R ( z n -- )
  OVER .ansiz SWAP ZLEN - 0 MAX SPACES ;

VARIABLE img-name
\ CREATE CLSID_WiaDevMgr Z" {5EB2502A-8CF1-11D1-BF92-0060081ED811}" clsid, 0 ,
CREATE CLSID_WiaDevMgr Z" {a1f4e726-8cf1-11d1-bf92-0060081ed811}" clsid, 0 ,

: wia-copy-BMP

 ComInit DROP

 " Wia.Script" CreateObject
 IF " Не могу запустить объект Wia.Script" .ansiz BYE THEN
 TO wia

\ shell [[ NameSpace ( 0x1A ) ]] TO folder
    wia [[ Devices ]] FOREACH
        OBJ-I TO item
        item [[ GetPropById ( 7 ) ]] 20 Z.R
        item [[ GetPropById ( 4 ) ]] 40 Z.R
        CR
        item [[ Type ]] .ansiz CR
        item [[ Port ]] .ansiz CR
        item [[ Id ]]  TO dev_id
        wia [[ Create ( item OBJECT ) ]]  TO item1
         item1 [[ Children ]] FOREACH
              OBJ-I TO item2 
              item2 [[ Name ]] DUP ASCIIZ> S" %TMP%\wia\%1 esPICKS%" EVAL-SUBST S>ZALLOC img-name ! .ansiz ." -"
              item2 [[ ItemType ]] .ansiz ." -"
              item2 [[ FullName ]] .ansiz ." -"
              item2 [[ ItemType ]] ASCIIZ> S" file;image" COMPARE 0=
              IF
                item2 [[ Transfer ( img-name @ _str , 0 _bool ) ]] 
              THEN
              CR

\ 
          NEXT
        item release
    NEXT
wia release

ComDestroy ;

: show-wia

 ComInit DROP

    AT wia-devmgr IID_IUnknown ( IID_IDispatch) clsctx_server 0 
    CLSID_WiaDevMgr CoCreateInstance ?AUERROR
 
    wia [[ Devices ]] FOREACH
        OBJ-I TO item
        item [[ GetPropById ( 7 ) ]] 20 Z.R
        item [[ GetPropById ( 4 ) ]] 40 Z.R
        CR
        item [[ Type ]] .ansiz CR
        item [[ Port ]] .ansiz CR
        item [[ Id ]]  TO dev_id
        wia [[ Create ( item OBJECT ) ]]  TO item1
         item1 [[ Children ]] FOREACH
              OBJ-I TO item2 
              item2 [[ Name ]] DUP ASCIIZ> S" %TMP%\wia\%1 esPICKS%" EVAL-SUBST S>ZALLOC img-name ! .ansiz ." -"
              item2 [[ ItemType ]] .ansiz ." -"
              item2 [[ FullName ]] .ansiz ." -"
              item2 [[ ItemType ]] ASCIIZ> S" file;image" COMPARE 0=
              IF
                item2 [[ Transfer ( img-name @ _str , 0 _bool ) ]] 
              THEN
              CR

\ 
          NEXT
        item release
    NEXT
wia release

ComDestroy ;

\ show-wia
wia-copy-BMP

\ BYE
