REQUIRE CRITICAL-SECTION ~nn/lib/win/sync/critsect.f

WINAPI: CreateMutexW        KERNEL32.DLL
WINAPI: ReleaseMutex        KERNEL32.DLL
WINAPI: WaitForSingleObject KERNEL32.DLL

( CreateMutex
  LPSECURITY_ATTRIBUTES lpMutexAttributes,
                        // pointer to security attributes 
  BOOL bInitialOwner,   // flag for initial ownership 
  LPCTSTR lpName    // pointer to mutex-object name  
)
( BOOL ReleaseMutex
  HANDLE hMutex     // handle of mutex object  
)
( DWORD WaitForSingleObject
  HANDLE hHandle,   // handle of object to wait for 
  DWORD dwMilliseconds  // time-out interval in milliseconds  
)
\  HEX
\    0 CONSTANT WAIT_OBJECT_0
\   -1 CONSTANT WAIT_FAILED
\  102 CONSTANT WAIT_TIMEOUT
\   80 CONSTANT WAIT_ABANDONED
\  DECIMAL

: CREATE-MUTEX ( addr u flag -- handle ior )
\ создает объект взаимного исключения
\ addr u - имя
\ flag=TRUE, если создаваемый объект нужно сразу занять
  NIP 0 CreateMutexW DUP
  0= IF GetLastError ELSE 0 THEN
;
: RELEASE-MUTEX ( handle -- ior )
\ освобождает объект
  ReleaseMutex 0= IF GetLastError ELSE 0 THEN
;
: WAIT ( time handle -- flag ior )
\ возвращает истину, если объект освобожден другим потоком
\ (либо он освободился сам собой при завершении др.потока)
\ и после этого занят текущим
  WaitForSingleObject DUP WAIT_FAILED =
  IF GetLastError ELSE DUP WAIT_OBJECT_0 = SWAP WAIT_ABANDONED = OR 0 THEN
;

( 
: TEST
  S" MUTEX-TEST" FALSE CREATE-MUTEX THROW
  BEGIN
   -1 OVER WAIT THROW
   IF DUP . DUP RELEASE-MUTEX THROW THEN
  AGAIN
  CLOSE-FILE THROW
;
 )

CRITICAL-SECTION <CS-GET>

: GET ( a -- )
    <CS-GET> CRIT-ENTER
    DUP @ 0=
    IF
        0 0 FALSE CREATE-MUTEX DUP IF <CS-GET> CRIT-LEAVE THEN THROW OVER !
    THEN
    INFINITE SWAP @ 
    <CS-GET> CRIT-LEAVE
    WAIT THROW DROP
;

: TGET ( timeout a -- ? )
    <CS-GET> CRIT-ENTER
    DUP @ 0=
    IF
        0 0 FALSE CREATE-MUTEX DUP IF <CS-GET> CRIT-LEAVE THEN THROW OVER !
    THEN
    @ 
    <CS-GET> CRIT-LEAVE
    WAIT DROP
;


: RELEASE ( a -- )
    @ ?DUP IF RELEASE-MUTEX THROW THEN
;

WINAPI: CreateSemaphoreW    KERNEL32.DLL
WINAPI: ReleaseSemaphore    KERNEL32.DLL

: exSEMAPHORE ( init max sa -- h ior )
    >R 0 SWAP ROT R> CreateSemaphoreW DUP ERR ;

: SEMAPHORE ( init max -- h ior ) 0 exSEMAPHORE ;


: SGET GET ;
: SnRELEASE ( n a -- n1)
    @ >R >R 0 SP@ R> R> ReleaseSemaphore DROP  ;
: SRELEASE 1 SWAP SnRELEASE DROP ;
\ : SEM-VALUE 0 SWAP SnRELEASE ;
: SEM-FREE? { a -- ? } 0 a @ WAIT IF DROP FALSE THEN 
    DUP IF a SRELEASE THEN
;


REQUIRE \EOF ~nn/lib/tools.f
\EOF

REQUIRE RANDOM ~nn/lib/ran4.f

VARIABLE sin
VARIABLE sout
VARIABLE sbuf
:NONAME
    BEGIN
        sin SGET
        sbuf GET
\        ." p"
        sout SRELEASE
        ." ."
        sbuf RELEASE
        190 RANDOM PAUSE
    AGAIN
; TASK: task-put

:NONAME
    BEGIN
        sout SGET
        sbuf GET
\        ." g"
        sin SRELEASE
        ." *"
        sbuf RELEASE
        200 RANDOM PAUSE
    AGAIN
; TASK: task-get


: test
    50 50 SEMAPHORE .S THROW sin !
    0 50  SEMAPHORE .S THROW sout !
    0 task-get START DROP
    0 task-put START DROP
;
test

