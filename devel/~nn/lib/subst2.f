\ $Id: subst2.f,v 1.11 2013/03/01 03:15:53 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-02-13 23:27

\ E" {word} xxx {s} cccc {d} {x}"
\ word - слово форта
\ - не трогает никакие буферы форт системы (кроме стека).
\ - в фигурных скобках можно использовать только имена (под вопросом)
\ - для надёжности, ввести свой стек словарей и искать только в зарегистрированных словарях
\ - 

REQUIRE CLASS: ~nn/lib/class.f
REQUIRE LLOG ~nn/lib/llog.f
REQUIRE GETENV ~nn/lib/win/env.f

MODULE: STR-EVAL-MODULE



USER VOCS   \ список зарегистрированных словарей

CLASS: STR-EVAL-CLASS
    var vOut
    var vAdr
    var vLen
    var vSP \ указатель стека, от которого идёт отсчёт
    var vBraceA  \ адрес фрагмента в фигурных скобках
    var vBraceU  \ длина фрагмента
    var vTmp
    CONSTR: init ( a u -- ) 
        vLen ! vAdr !
        vOut vLen @ 2* VS-ALLOC ;
    DESTR: free vOut VS-FREE ;
    M: Source ( -- a u) vAdr @ vLen @ ;
    M: Error ( a u -- ) Source F" STR-EVAL error ({s}): {s}." LOG-ERROR ;
    M: Out+ ( a u -- ) vOut VS+! ;
    
    VOCABULARY SPECIAL  \ словарь специальных слов: s, x, d ... работают только внутри форматной строки
    ALSO SPECIAL DEFINITIONS
    : s DEPTH 1 > IF 2 CELLS vSP +! THEN ;   \ ничего не делает просто из стека берётся строка
    : d DEPTH 0 > IF CELL vSP +! BASE @ >R DECIMAL N>S R> BASE ! THEN ;
    : x DEPTH 0 > IF CELL vSP +! BASE @ >R HEX 0 DOUBLE>S R> BASE ! THEN ;
    : :s ( a u n -- a1 u1) 
        \ выравнивание по границам заданного поля; отр. число по левой границе, полож. - по правой
        DEPTH 2 >
        IF
            2 CELLS vSP +!
            DUP 0< IF NEGATE ALIGN-LEFT ELSE ALIGN-RIGHT THEN
        THEN
    ;
    : e: PARSE-NAME GETENV ?DUP IF ROT ROT F" get environment variable '{s}' ERRNUM # {d}" Error S" " THEN ;
    HERE CHAR " C,  \ "
    : q LITERAL 1 ;
    HERE CHAR { C,  \ }
    : bra LITERAL 1 ;
    HERE CHAR } C, 
    : ket LITERAL 1 ;
    PREVIOUS DEFINITIONS
    
    M: Process{} ( a u -- )
\        ." Process{}:" 2DUP TYPE CR
        ?DUP
        IF  2DUP vBraceU ! vBraceA !
            ALSO SPECIAL
            ['] EVALUATE CATCH ?DUP
            IF  
                vBraceA @ vBraceU @ F" EVALUATE '{s}' ERRNUM # {d}" Error
                vSP @ SP!
            ELSE
                SP@ vSP @ SWAP - CELL / \ .S
                DUP 1 =
                IF \ число
                    DROP 
                    BASE @ >R DECIMAL N>S R> BASE ! 
                ELSE
                DUP 2 =
                IF \ строка, ничего не делаем, хотя, можно проверить числа 
                    DROP \ .S
                ELSE
                DUP 0=
                IF \ ничего нет, вставляем пустую строку
                    DROP S" "
                ELSE
                DUP 0 > 
                IF \ какой-то мусор, сообщаем об ошибке
                    S" there is garbage in the stack: " ROT 100 MIN 0 DO F" {s} {d}" LOOP Error
                    vSP @ SP!
                    S" ???"
                ELSE
                    \ вот это реальная проблема: стек был разрушен
                    DEPTH F" the stack is destroyed: DEPTH={d} {d}" Error
                    S" !!!"
                    vSP @ SP!
                THEN THEN THEN THEN
                Out+
            THEN
            PREVIOUS
        ELSE DROP THEN
    ;

    M: Subst ( -- a u)
    \ Выполнение задачи подстановки. Возвращается строка во временном буфере, если нужна будет далее,
    \  её надо сохранить в более надёжном месте
        STATE @ >R STATE 0!
        SP@ vSP !
        vAdr @ vLen @ S>SZ OVER vTmp !
        <TIB
            BEGIN
                [CHAR] { PARSE Out+
                [CHAR] } PARSE Process{}
                EndOfChunk
            UNTIL
        TIB>
        vOut VS@ S>TEMP
        vTmp @ ?FREE
        R> STATE !
    ;

;CLASS

EXPORT
: STR-EVAL ( a u -- a u) 
    STR-EVAL-CLASS NEW DUP >R ->CLASS STR-EVAL-CLASS Subst
    R> DELETE
    
;

: E" 
    STATE @
    IF POSTPONE S" POSTPONE STR-EVAL 
    ELSE [CHAR] " PARSE STR-EVAL THEN
; IMMEDIATE
;MODULE

\EOF

: row E" {-10 :s}{-15 :s}{10 :s}" TYPE CR ;
: test
    1024 12345676 S" STR1"
    E" str={s} num={d} hex={x} env={e: COMPUTERNAME}" TYPE CR
    S" Age" S" Last name" S" Name" row
    S" 45" S" Nemtsev" S" Nicholas" row
;

test
