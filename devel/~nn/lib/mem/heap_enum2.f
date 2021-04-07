REQUIRE .RSTACK-TRACE ~nn/lib/mem/allocate.f
WINAPI: GetProcessHeaps KERNEL32.DLL
WINAPI: HeapWalk        KERNEL32.DLL

: GetHeaps ( -- addr n )
\ addr - адрес массива с хэндлами хипов
\ n - к-во хэндлов в массиве
  PAD 250 GetProcessHeaps PAD SWAP
;


0
CELL -- lpData
CELL -- cbData
   1 -- cbOverhead
   1 -- iRegionIndex
   2 -- wFlags
\    union {
\        struct {
\            HANDLE hMem;
\            DWORD dwReserved[ 3 ];
\        } Block;
\        struct {
\            DWORD dwCommittedSize;
\            DWORD dwUnCommittedSize;
\            LPVOID lpFirstBlock;
\            LPVOID lpLastBlock;
\        } Region;
\    };
5 CELLS -- xOtherInfo
CONSTANT /PROCESS_HEAP_ENTRY

USER MEM-TOTAL
USER MEM-SPF
USER MEM-BUSY
USER MEM-PSIZE

CREATE PHE /PROCESS_HEAP_ENTRY ALLOT
: HeapEnum ( xt h -- )
  /PROCESS_HEAP_ENTRY ALLOCATE THROW ( PHE) ( xt h entry ) SWAP 2>R
  BEGIN
    2R@ HeapWalk
  WHILE
    2R@ DROP OVER ['] EXECUTE CATCH ?DUP IF ( ." EXC:" U.) DROP 2DROP THEN
  REPEAT DROP
  2R> DROP  FREE THROW ( DROP )
;
VARIABLE nMemDump1

:NONAME @ 8 .0 ;
:NONAME C@ 4 .0 ;
DUP
:NONAME B@ 2 .0 ;
CREATE MEM-P , , , ,
: LINE-DUMP ( addr u -- ) \ 94 TOOLS
    DUP 0= IF 2DROP EXIT THEN
    MEM-PSIZE @ 0= IF 1 MEM-PSIZE ! THEN
    BASE @ >R HEX
    40 MIN
    2DUP OVER + SWAP 
    DO I
        MEM-P MEM-PSIZE @ 1- CELLS + @ EXECUTE SPACE
        MEM-PSIZE @
    +LOOP SPACE PTYPE
    R> BASE !
;

: MemDump1 ( entry -- )
  SPACE SPACE
  DUP @ 8 .0
  CELL+ @ DUP MEM-TOTAL +!
  DECIMAL 0 <# #S #> 8 OVER - 0 MAX SPACES TYPE HEX
  nMemDump1 1+! nMemDump1 @ 4 MOD 0= IF CR THEN
;
: MemDump ( entry -- )
  nMemDump1 0!
  DUP DUP MemDump1 SPACE SPACE  
  @ @ ['] .RSTACK-TRACE CATCH IF DROP ." <nii>" THEN  CR
  DROP
\  WordByAddr OVER >R TYPE CR
\  R> 2 S" <n" COMPARE 0= IF DROP ELSE CELL+ @ MEM-SPF +! THEN
;
: MemDump2 MemDump ;

: MEM-DUMP ( entry -- )
  DUP @  DUP 8 .0 
  OVER CELL+ @ DUP DECIMAL SPACE 4 .R HEX SPACE
  ROT 10 + W@ 4 ( PROCESS_HEAP_ENTRY_BUSY) AND IF DUP MEM-BUSY +! 1 ELSE 0 THEN .
  DUP MEM-TOTAL +!
  64 MIN LINE-DUMP CR
;

USER (MEM-DUMP)

: (MEM)
  nMemDump1 0!
  MEM-TOTAL 0! MEM-SPF 0! MEM-BUSY 0!
  BASE @ HEX
  ['] DROP TO <EXC-DUMP>
  GetHeaps 0 ?DO CR
    DUP @ DUP 4 .0 GetProcessHeap = 
    IF ."  - Process heap" CR (MEM-DUMP) @
    ELSE CR (MEM-DUMP) @ THEN 
    OVER @ HeapEnum CELL+
  LOOP DROP
  BASE !
  CR ." Total: " MEM-TOTAL @ U. ."  Busy: " MEM-BUSY @ U.
;

: MEMW ['] MemDump (MEM-DUMP) ! (MEM) ;
: MEM ['] MEM-DUMP (MEM-DUMP) ! (MEM) ;

: MEM-PROC
  MEM-TOTAL 0! MEM-SPF 0!
  BASE @ HEX
  ['] DROP TO <EXC-DUMP>
  GetHeaps 0 
  ?DO CR
    DUP @ GetProcessHeap = 
    IF CR 
       ['] MEM-DUMP OVER @ HeapEnum
    THEN 
    CELL+
  LOOP DROP
  BASE !
  CR ." Total: " MEM-TOTAL @ U. 
;
