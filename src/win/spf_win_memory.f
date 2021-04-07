( Управление памятью.
  Windows-зависимые слова.
  Copyright [C] 1992-1999 A.Cherezov ac@forth.org
  Ревизия - сентябрь 1999
)
\ 94 MEMORY

USER THREAD-HEAP    \ хэндл хипа текущего потока
USER CUR-HEAP       \ хип, который исп. в memory словах

VARIABLE USER-OFFS \ смещение в области данных потока, 
                   \ где создаются новые переменные

: ERR
  IF 0 ELSE GetLastError THEN
;
: USER-ALLOT ( n -- )
  USER-OFFS +!
;
: USER-HERE ( -- n )
  USER-OFFS @
;

HEX
VARIABLE EXTRA-MEM
4000 ' EXTRA-MEM EXECUTE !

\ 0x00040000 CONSTANT HEAP_CREATE_ENABLE_EXECUTE
: CREATE-HEAP ( -- )
\ Создать хип текущего потока.
  0 8000 WinXP>= IF 40000 ELSE 0 THEN HeapCreate >R
  USER-OFFS @ EXTRA-MEM @ CELL+ + 8 R@ HeapAlloc CELL+ TlsIndex!
  R> DUP THREAD-HEAP ! CUR-HEAP !
  R> R@ TlsIndex@ CELL- ! >R
;
DECIMAL

: GLOBAL  GetProcessHeap CUR-HEAP ! ;
: LOCAL   THREAD-HEAP @ CUR-HEAP ! ;

: DESTROY-HEAP ( -- )
\ Уничтожить хип текущего потока.
  THREAD-HEAP @ HeapDestroy DROP
;
WINAPI: VirtualQuery   KERNEL32.DLL
WINAPI: VirtualProtect KERNEL32.DLL
\ 64 CONSTANT PAGE_EXECUTE_READWRITE
\ USER MEMORY_BASIC_INFORMATION
: ALLOCATE ( u -- a-addr ior ) \ 94 MEMORY
\ Распределить u байт непрерывного пространства данных. Указатель пространства 
\ данных не изменяется этой операцией. Первоначальное содержимое выделенного 
\ участка памяти неопределено.
\ Если распределение успешно, a-addr - выровненный адрес начала распределенной 
\ области и ior ноль.
\ Если операция не прошла, a-addr не представляет правильный адрес и ior - 
\ зависящий от реализации код ввода-вывода.

\ SPF: ALLOCATE выделяет одну лишнюю ячейку перед областью данных
\ для "служебных целей" (например, хранения класса созданного объекта)
\ по умолчанию заполняется адресом тела процедуры, вызвавшей ALLOCATE

  CELL+ 8 ( HEAP_ZERO_MEMORY) CUR-HEAP @ HeapAlloc
  DUP 
  IF 
\     WinXP?
\     IF
\      MEMORY_BASIC_INFORMATION @ 0= IF 28 8 CUR-HEAP @ HeapAlloc MEMORY_BASIC_INFORMATION ! THEN
\      >R 28 MEMORY_BASIC_INFORMATION @ R@ VirtualQuery 
\      IF MEMORY_BASIC_INFORMATION @ CELL+ @ PAGE_EXECUTE_READWRITE AND 
\         0= IF 0 SP@ PAGE_EXECUTE_READWRITE MEMORY_BASIC_INFORMATION @ 3 CELLS + @ 
\               MEMORY_BASIC_INFORMATION @ CELL+ @ VirtualProtect 2DROP
\            THEN
\      THEN
\      R>
\     THEN
    R@ OVER ! CELL+ 0 
  ELSE -300 THEN
;

: FREE ( a-addr -- ior ) \ 94 MEMORY
\ Вернуть непрерывную область пространства данных, индицируемую a-addr, системе 
\ для дальнейшего распределения. a-addr должен индицировать область 
\ пространства данных, которая ранее была получена по ALLOCATE или RESIZE.
\ Указатель пространства данных не изменяется данной операцией.
\ Если операция успешна, ior ноль. Если операция не прошла, ior - зависящий от 
\ реализации код ввода-вывода.
  CELL- 0 CUR-HEAP @ HeapFree ERR
;
: RESIZE ( a-addr1 u -- a-addr2 ior ) \ 94 MEMORY
\ Изменить распределение непрерывного пространства данных, начинающегося с 
\ адреса a-addr1, ранее распределенного по ALLOCATE или RESIZE, на u байт.
\ u может быть больше или меньше, чем текущий размер области.
\ Указатель пространства данных не изменяется данной операцией.
\ Если операция успешна, a-addr2 - выровненный адрес начала u байт 
\ распределенной памяти и ior ноль. a-addr2 может, но не должен, быть тем же 
\ самым, что и a-addr1. Если они неодинаковы, значения, содержащиеся в области 
\ a-addr1, копируются в a-addr2 в количестве минимального из размеров этих 
\ двух областей. Если они одинаковы, значения, содержащиеся в области, 
\ сохраняются до минимального из u или первоначального размера. Если a-addr2 не 
\ тот же, что и a-addr1, область памяти по a-addr1 возвращается системе 
\ согласно операции FREE.
\ Если операция не прошла, a-addr2 равен a-addr1, область памяти a-addr1 не 
\ изменяется, и ior - зависящий от реализации код ввода-вывода.

\  SWAP CELL- 8 ( HEAP_ZERO_MEMORY) THREAD-HEAP @ HeapReAlloc
\  DUP IF CELL+ 0 ELSE -300 THEN
  CELL+ SWAP CELL- 9 ( HEAP_ZERO_MEMORY) CUR-HEAP @ HeapReAlloc
  DUP IF CELL+ 0 ELSE -300 THEN

;

VARIABLE BAD-ADDR

: VMEM-ALLOCATE ( a-of-var size -- ior )
    DUP CELL+ ALLOCATE ?DUP IF >R DROP 2DROP R> EXIT THEN
    2DUP ! NIP CELL+ SWAP ! 0
;
: VMEM-FREE ( a-of-var -- ior ) DUP @ DUP ( DUP BAD-ADDR !) IF CELL- FREE THEN SWAP 0! ;

: VMEM-RESIZE ( a-of-var size -- ior )
    OVER @ CELL- OVER CELL+ RESIZE ( a-of-var size a ior ) >R
    2DUP ! NIP CELL+ SWAP !
    R>
;
: ?VMEM-RESIZE ( a-of-var size -- ior )
    OVER @ 0= 
    IF  VMEM-ALLOCATE
    ELSE
        OVER @ CELL- @ OVER <
        IF
            VMEM-RESIZE
        ELSE
            2DROP 0
        THEN
    THEN
;

