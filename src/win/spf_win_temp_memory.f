128 VALUE #TEMP
USER TEMP-BUFS
\ 0 cell - size in cells
\ 1 cell - pos
\ 2 size-cells - loop buffer
: TEMP-INIT
    #TEMP DUP 2+ CELLS ALLOCATE THROW DUP TEMP-BUFS ! !
;

\ Структура выделяемого буфера
\ 0 cell - размер буфера + cell для адреса в кольцевом буфере (для VMEM-*)
\ 1 cell - адрес ячейки, которая ссылается на этот буфер (обратная ссылка для изм. разм.)
\ 2 <разм.буфера>-cells 
\ по TEMP-ALLOC возвращается 2 CELLS +
: TEMP-ALLOC-ERR-SHOW DROP ;
: TEMP-ALLOC0-ERR-SHOW ;

: TEMP-NEXT ( -- a )
    TEMP-BUFS @ DUP CELL+ @ 2+ CELLS + 
    DUP VMEM-FREE DROP  \ DUP IF DUP TEMP-ALLOC-ERR-SHOW THEN \ THROW
                        \ для того, чтобы выделенная память не имела склонности только к росту
    ( a )
    TEMP-BUFS @ CELL+ DUP @ 1+ TEMP-BUFS @ @ MOD SWAP !
;

: TEMP-ALLOC ( u -- a)
\     TEMP-BUFS @ DUP CELL+ @ 2+ CELLS + 
\         DUP VMEM-FREE \ DUP IF DUP TEMP-ALLOC-ERR-SHOW THEN \ THROW
\         DROP  \ для того, чтобы выделенная память не имела склонности только к росту
    TEMP-NEXT
    DUP ROT CELL+ VMEM-ALLOCATE THROW
    DUP DUP @ ! @ CELL+
\    TEMP-BUFS @ CELL+ DUP @ 1+ TEMP-BUFS @ @ MOD SWAP !
;

: TEMP-SIZE ( a -- u) CELL- CELL- @ CELL- ;
: TEMP-RESIZE ( a u -- a) SWAP CELL- @ DUP ROT CELL+ ?VMEM-RESIZE THROW @ CELL+ ;

: ?TEMP-RESIZE ( a u -- a) 
    2DUP SWAP TEMP-SIZE >
    IF TEMP-RESIZE ELSE DROP THEN 
;


