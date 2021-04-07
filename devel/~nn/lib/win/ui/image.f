
WINAPI: LoadImageA    USER32.DLL
WINAPI: LoadIconA     USER32.DLL
WINAPI: DestroyIcon   USER32.DLL
WINAPI: DeleteObject  GDI32.DLL  \ для bitmap
WINAPI: DestroyCursor USER32.DLL

BASE @ HEX
0010 CONSTANT LR_LOADFROMFILE
BASE !

0 CONSTANT IMAGE_BITMAP
1 CONSTANT IMAGE_ICON
2 CONSTANT IMAGE_CURSOR

: LoadIcon ( addr u -- h )
  DROP >R LR_LOADFROMFILE 16 16 IMAGE_ICON R> 0 LoadImageA
;
: LoadIconResource16 ( id -- h )
\ id - идентификатор ресурса GROUP_ICON, а не ICON
  >R
  0 16 16 IMAGE_ICON R> IMAGE-BASE LoadImageA
;
: LoadIconResource32 ( id -- h )
\ id - идентификатор ресурса GROUP_ICON
  >R
  0 32 32 IMAGE_ICON R> IMAGE-BASE LoadImageA
;

\ S" ico\mail10.ico" LoadIcon .
