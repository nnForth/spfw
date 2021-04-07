( Основные низкоуровневые слова "форт-процессора"
  Copyright [C] 1992-1999 A.Cherezov ac@forth.org
  Преобразование из 16-разрядного в 32-разрядный код - 1995-96гг
  Ревизия - сентябрь 1999
)

( Реализация для подпрограммного шитого кода.
  ESP - указатель стека возвратов
  EBP - указатель стека данных
  EDI - сохраняемый регистр [указатель данных потока в SPF]
)

HEX

\ ================================================================
\ Стековые манипуляции

CODE DUP ( x -- x x ) \ 94
\ Продублировать x.
     MOV EAX, [EBP]
     SUB EBP, # 4
     MOV [EBP], EAX
     RET
END-CODE

CODE 2DUP ( x1 x2 -- x1 x2 x1 x2 ) \ 94
\ Продублировать пару ячеек x1 x2.
       XCHG EBP, ESP
       POP EAX
       POP ECX
       PUSH ECX
       PUSH EAX
       PUSH ECX
       PUSH EAX
       XCHG EBP, ESP
       RET
END-CODE

CODE ?DUP ( x -- 0 | x x ) \ 94
\ Продублировать x, если не ноль.
     MOV EAX, [EBP]
     OR  EAX, EAX
     JZ  @@1
     SUB EBP, # 4
     MOV [EBP], EAX
@@1: RET
END-CODE

CODE DROP ( x -- ) \ 94
\ Убрать x со стека.
     ADD EBP, # 4
     RET
END-CODE

CODE 2DROP ( x1 x2 -- ) \ 94
\ Убрать со стека пару ячеек x1 x2.
     ADD EBP, # 8
     RET
END-CODE

CODE SWAP ( x1 x2 -- x2 x1 ) \ 94
\ поменять местами два верхних элемента стека
     MOV EAX, [EBP]
     MOV EBX, 4 [EBP]
     MOV [EBP], EBX
     MOV 4 [EBP], EAX
     RET
END-CODE

CODE 2SWAP ( x1 x2 x3 x4 -- x3 x4 x1 x2 ) \ 94
\ Поменять местами две верхние пары ячеек.
     XCHG EBP, ESP
     POP EAX
     POP EBX
     POP ECX
     POP EDX
     PUSH EBX
     PUSH EAX
     PUSH EDX
     PUSH ECX
     XCHG EBP, ESP
     RET
END-CODE

CODE OVER ( x1 x2 -- x1 x2 x1 ) \ 94
\ Положить копию x1 на вершину стека.
     MOV EAX, 4 [EBP]
     SUB EBP, # 4
     MOV [EBP], EAX
     RET
END-CODE

CODE 2OVER ( x1 x2 x3 x4 -- x1 x2 x3 x4 x1 x2 ) \ 94
\ Копировать пару ячеек x1 x2 на вершину стека.
     MOV EAX, 0C [EBP]
     MOV EBX, 8 [EBP]
     XCHG EBP, ESP
     PUSH EAX
     PUSH EBX
     XCHG EBP, ESP
     RET
END-CODE

CODE NIP ( x1 x2 -- x2 ) \ 94 CORE EXT
\ Убрать первый элемент под вершиной стека.
     MOV EAX, [EBP]
     ADD EBP, # 4
     MOV [EBP], EAX
     RET
END-CODE

CODE ROT ( x1 x2 x3 -- x2 x3 x1 ) \ 94
\ Прокрутить три верхних элемента стека.
     XCHG EBP, ESP
     POP ECX
     POP EBX
     POP EAX
     PUSH EBX
     PUSH ECX
     PUSH EAX
     XCHG EBP, ESP
     RET
END-CODE

CODE -ROT ( x1 x2 x3 -- x3 x1 x2 ) \ 94
\ Прокрутить три верхних элемента стека.
     XCHG EBP, ESP
     POP ECX
     POP EBX
     POP EAX
     PUSH ECX
     PUSH EAX
     PUSH EBX
     XCHG EBP, ESP
     RET
END-CODE


CODE PICK ( xu ... x1 x0 u -- xu ... x1 x0 xu ) \ 94 CORE EXT
\ Убрать u. Копировать xu на вершину стека. Неопределенная ситуация
\ возникает, если перед выполнением PICK на стеке меньше,
\ чем u+2 элементов.
    MOV  ECX, [EBP]
    PUSH EBP
    ADD  EBP, ECX
    ADD  EBP, ECX
    ADD  EBP, ECX
    ADD  EBP, ECX
    MOV  EAX, 4 [EBP]
    POP  EBP
    MOV  [EBP], EAX
    RET
END-CODE


CODE ROLL ( xu xu-1 ... x0 u -- xu-1 ... x0 xu ) \ 94 CORE EXT
\ Убрать u. Повернуть u+1 элемент на вершине стека.
\ Неопределенная ситуация возникает, если перед выполнением ROLL
\ на стеке меньше чем u+2 элементов.
    MOV ECX, [EBP]
    ADD EBP, # 4
    JECXZ @@1
    PUSH EBP
    ADD EBP, ECX
    ADD EBP, ECX
    ADD EBP, ECX
    ADD EBP, ECX
    MOV EBX, [EBP]
@@2: SUB EBP, # 4
    MOV EAX, [EBP]
    MOV 4 [EBP], EAX
    LOOP @@2
    POP EBP
    MOV [EBP], EBX
@@1: RET
END-CODE

CODE TUCK ( x1 x2 -- x2 x1 x2 ) \ 94 CORE EXT
\ Копировать первый элемент стека (вершину) под второй элемент стека.
\  SWAP OVER
     MOV EAX, [EBP]
     MOV EBX, 4 [EBP]
     MOV [EBP], EBX
     MOV 4 [EBP], EAX
     SUB EBP, # 4
     MOV [EBP], EAX
     RET
END-CODE

\ ================================================================
\ Стек возвратов

\ CODE >R    \ 94
\ Исполнение: ( x -- ) ( R: -- x )
\ Перенести x на стек возвратов.
\ Интерпретация: семантика в режиме интерпретации не определена.
\     MOV EAX, [EBP]
\     ADD EBP, # 4
\     POP EBX
\     PUSH EAX
\     PUSH EBX
\     RET
\ END-CODE

( заменено более быстрой реализацией [C] Dmitry Yakimov [ftech@tula.net] )
( 18.04.2000 )

CODE >R    \ 94
\ Исполнение: ( x -- ) ( R: -- x )
\ Перенести x на стек возвратов.
\ Интерпретация: семантика в режиме интерпретации не определена.
     MOV EAX, [EBP]
     ADD EBP, # 4
     POP EBX
     PUSH EAX
     JMP EBX
END-CODE

\ CODE R>    \ 94
\ Исполнение: ( -- x ) ( R: x -- )
\ Перенести x со стека возвратов на стек данных.
\ Интерпретация: семантика в режиме интерпретации не определена.
\     POP EBX
\     POP EAX
\     PUSH EBX
\     SUB EBP, # 4
\     MOV [EBP], EAX
\     RET
\ END-CODE

( заменено более быстрой реализацией [C] Dmitry Yakimov [ftech@tula.net] )
( 18.04.2000 )

CODE R>    \ 94
\ Исполнение: ( -- x ) ( R: x -- )
\ Перенести x со стека возвратов на стек данных.
\ Интерпретация: семантика в режиме интерпретации не определена.
     POP EBX
     POP EAX
     SUB EBP, # 4
     MOV [EBP], EAX
     JMP EBX
END-CODE

CODE 2>R   \ 94 CORE EXT
\ Интерпретация: семантика неопределена.
\ Выполнение: ( x1 x2 -- ) ( R: -- x1 x2 )
\ Перенести пару ячеек x1 x2 на стек возвратов. Семантически
\ эквивалентно SWAP >R >R.
     MOV   ECX, [EBP]
     MOV   EBX, 4 [EBP]
     ADD   EBP, # 8
     POP   EAX
     PUSH  EBX
     PUSH  ECX
     PUSH  EAX
     RET
END-CODE

CODE 2R>  \ 94 CORE EXT
\ Интерпретация: семантика неопределена.
\ Выполнение: ( -- x1 x2 ) ( R: x1 x2 -- )
\ Перенести пару ячеек x1 x2 со стека возвратов. Семантически
\ эквивалентно R> R> SWAP.
     POP EAX
     POP ECX
     POP EBX
     PUSH EAX
     SUB EBP, # 8
     MOV [EBP], ECX
     MOV 4 [EBP], EBX
     RET
END-CODE

\ CODE R@    \ 94
\ Исполнение: ( -- x ) ( R: x -- x )
\ Интерпретация: семантика в режиме интерпретации неопределена.
\     SUB EBP, # 4
\     POP EBX
\     POP EAX
\     PUSH EAX
\     PUSH EBX
\     MOV [EBP], EAX
\     RET
\ END-CODE

( заменено более быстрой реализацией [C] Dmitry Yakimov [ftech@tula.net] )
( 17.04.2000 )

CODE R@ \ 94
\ Исполнение: ( -- x ) ( R: x -- x )
\ Интерпретация: семантика в режиме интерпретации неопределена.
   SUB EBP, # 4
   MOV EAX, DWORD 4 [ESP]
   MOV DWORD [EBP], EAX
   RET
END-CODE


CODE 2R@  \ 94 CORE EXT
\ Интерпретация: семантика неопределена.
\ Выполнение: ( -- x1 x2 ) ( R: x1 x2 -- x1 x2 )
\ Копировать пару ячеек x1 x2 со стека возвратов. Семантически
\ эквивалентно R> R> 2DUP >R >R SWAP.
     POP EAX
     POP ECX
     POP EBX
     PUSH EBX
     PUSH ECX
     PUSH EAX
     SUB EBP, # 8
     MOV [EBP], ECX
     MOV 4 [EBP], EBX
     RET
END-CODE

\ CODE RDROP ( -> )
\     POP EBX
\     POP EAX
\     PUSH EBX
\     RET
\ END-CODE

( заменено более быстрой реализацией [C] Dmitry Yakimov [ftech@tula.net] )
( 18.04.2000 )

CODE RDROP ( -> )
     POP EAX
     POP EBX
     JMP EAX
END-CODE

' RDROP TO TC-RDROP

\ ================================================================
\ Операции с памятью

CODE @ ( a-addr -- x ) \ 94
\ x - значение по адресу a-addr.
     MOV EBX, [EBP]
     MOV EAX, [EBX]
     MOV [EBP], EAX
     RET
END-CODE

CODE ! ( x a-addr -- ) \ 94
\ Записать x по адресу a-addr.
     MOV EBX, [EBP]
     MOV EAX, 4 [EBP]
     MOV [EBX], EAX
     ADD EBP, # 8
     RET
END-CODE

CODE C@ ( c-addr -- char ) \ 94
\ Получить символ по адресу c-addr. Незначащие старшие биты ячейки нулевые.
     MOV EBX, [EBP]
     XOR EAX, EAX
     MOV AX,  [EBX]
     MOV [EBP], EAX
     RET
END-CODE

CODE C! ( char c-addr -- ) \ 94
\ Записать char по адресу a-addr.
     MOV EBX, [EBP]
     MOV EAX, 4 [EBP]
     MOV [EBX], AX
     ADD EBP, # 8
     RET
END-CODE

CODE B@ ( c-addr -- byte ) \ 94
\ Получить символ по адресу c-addr. Незначащие старшие биты ячейки нулевые.
     MOV EBX, [EBP]
     XOR EAX, EAX
     MOV AL,  [EBX]
     MOV [EBP], EAX
     RET
END-CODE

CODE B! ( byte c-addr -- ) \ 94
\ Записать char по адресу a-addr.
     MOV EBX, [EBP]
     MOV EAX, 4 [EBP]
     MOV [EBX], AL
     ADD EBP, # 8
     RET
END-CODE

CODE W@ ( c-addr -- word )
\ Получить word по адресу c-addr. Незначащие старшие биты ячейки нулевые.
     MOV EBX, [EBP]
     XOR EAX, EAX
     MOV AX,  [EBX]
     MOV [EBP], EAX
     RET
END-CODE

CODE W! ( word c-addr -- )
\ Записать word по адресу a-addr.
     MOV EBX, [EBP]
     MOV EAX, 4 [EBP]
     MOV [EBX], AX
     ADD EBP, # 8
     RET
END-CODE

CODE 2@ ( a-addr -- x1 x2 ) \ 94
\ Получить пару ячеек x1 x2, записанную по адресу a-addr.
\ x2 по адресу a-addr, x1 в следующей ячейке.
\ Равносильно DUP CELL+ @ SWAP @
     XCHG EBP, ESP
     POP EBX
     MOV EAX, 4 [EBX]
     PUSH EAX
     MOV EAX, [EBX]
     PUSH EAX
     XCHG EBP, ESP
     RET
END-CODE

CODE 2! ( x1 x2 a-addr -- ) \ 94
\ Записать пару ячеек x1 x2 по адресу a-addr,
\ x2 по адресу a-addr, x1 в следующую ячейку.
\ Равносильно SWAP OVER ! CELL+ !
     XCHG EBP, ESP
     POP EBX
     POP EAX
     MOV [EBX], EAX
     POP EAX
     MOV 4 [EBX], EAX
     XCHG EBP, ESP
     RET
END-CODE

\ ================================================================
\ Вычисления

CODE 1+ ( n1|u1 -- n2|u2 ) \ 94
\ Прибавить 1 к n1|u1 и получить сумму u2|n2.
     INC DWORD [EBP]
     RET
END-CODE

CODE 1- ( n1|u1 -- n2|u2 ) \ 94
\ Вычесть 1 из n1|u1 и получить разность n2|u2.
     DEC DWORD [EBP]
     RET
END-CODE

CODE 2+ ( W -> W+2 )
     ADD DWORD [EBP], # 2
     RET
END-CODE

CODE 2- ( W -> W-2 )
     SUB DWORD [EBP], # 2
     RET
END-CODE

CODE + ( n1|u1 n2|u2 -- n3|u3 ) \ 94
\ Сложить n1|u1 и n2|u2 и получить сумму n3|u3.
     MOV EAX, [EBP]
     ADD EBP, # 4
     ADD [EBP], EAX
     RET
END-CODE

CODE D+ ( d1|ud1 d2|ud2 -- d3|ud3 ) \ 94 DOUBLE
\ Сложить d1|ud1 и d2|ud2 и дать сумму d3|ud3.
       XCHG EBP, ESP
       POP ECX
       POP EAX
       MOV EBX, ESP
       ADD 4 [EBX], EAX
       ADC [EBX], ECX
       XCHG EBP, ESP
       RET
END-CODE

CODE - ( n1|u1 n2|u2 -- n3|u3 ) \ 94
\ Вычесть n2|u2 из n1|u1 и получить разность n3|u3.
     MOV EAX, [EBP]
     ADD EBP, # 4
     SUB [EBP], EAX
     RET
END-CODE

CODE 1+! ( A -> )
     MOV EBX, [EBP]
     ADD EBP, # 4
     INC DWORD [EBX]
     RET
END-CODE

CODE 0! ( A -> )
     MOV EBX, [EBP]
     ADD EBP, # 4
     MOV DWORD [EBX], # 0
     RET
END-CODE

CODE COUNT ( c-addr1 -- c-addr2 u ) \ 94
\ Получить строку символов из строки со счетчиком c-addr1.
\ c-addr2 - адрес первого символа за c-addr1.
\ u - содержимое двухбайтной ячейки c-addr1, являющееся длиной строки символов,
\ начинающейся с адреса c-addr2.
     MOV EBX, [EBP]
\     XOR EAX, EAX
     MOVZX EAX, WORD [EBX]
     ADD EBX, # 2
     MOV [EBP], EBX
     SUB EBP, # 4
     MOV [EBP], EAX
     RET
END-CODE

CODE * ( n1|u1 n2|u2 -- n3|u3 ) \ 94
\ Перемножить n1|u1 и n2|u2 и получить произведение n3|u3.
       XCHG EBP, ESP
       POP  EAX
       POP  ECX
       IMUL ECX
       PUSH EAX
       XCHG EBP, ESP
       RET
END-CODE

CODE AND ( x1 x2 -- x3 ) \ 94
\ x3 - побитовое "И" x1 и x2.
     MOV EAX, [EBP]
     ADD EBP, # 4
     AND [EBP], EAX
     RET
END-CODE

CODE OR ( x1 x2 -- x3 ) \ 94
\ x3 - побитовое "ИЛИ" x1 и x2.
     MOV EAX, [EBP]
     ADD EBP, # 4
     OR  [EBP], EAX
     RET
END-CODE

CODE XOR ( x1 x2 -- x3 ) \ 94
\ x3 - побитовое "исключающее ИЛИ" x1 и x2.
     MOV EAX, [EBP]
     ADD EBP, # 4
     XOR [EBP], EAX
     RET
END-CODE

CODE INVERT ( x1 -- x2 ) \ 94
( заменено более быстрой реализацией [C] Dmitry Yakimov [ftech@tula.net] )
( 06.09.2000 )

\ Инвертировать все биты x1 и получить логическую инверсию x2.
\     MOV EAX, [EBP]
\     NOT EAX
\     MOV [EBP], EAX
     NOT DWORD [EBP]
     RET
END-CODE

\ CODE NEGATE ( n1 -- n2 ) \ 94
\ n2 - арифметическая инверсия n1.
\      MOV EAX, [EBP]
\      NEG EAX
\      MOV [EBP], EAX
\      RET
\ END-CODE

( заменено более быстрой реализацией [C] Dmitry Yakimov [ftech@tula.net] )
( 07.03.2000 )

CODE NEGATE
       NEG DWORD [EBP]
       RET
END-CODE

CODE DNEGATE ( d1 -- d2 ) \ 94 DOUBLE
\ d2 результат вычитания d1 из нуля.
       XCHG EBP, ESP
       POP  EBX
       POP  ECX
       XOR  EAX, EAX
       SUB  EAX, ECX
       MOV  EDX, # 0
       SBB  EDX, EBX
       PUSH EAX
       PUSH EDX
       XCHG EBP, ESP
       RET
END-CODE

CODE ABS ( n -- u ) \ 94
\ u - абсолютная величина n.
       MOV EAX, [EBP]
       OR  EAX, EAX
       JNS @@1
       NEG EAX
@@1:   MOV [EBP], EAX
       RET
END-CODE

CODE NOOP ( -> )
     RET
END-CODE

CODE S>D ( n -- d ) \ 94
\ Преобразовать число n в двойное число d с тем же числовым значением.
       XCHG EBP, ESP
       POP EAX
       CDQ
       PUSH EAX
       PUSH EDX
       XCHG EBP, ESP
       RET
END-CODE

CODE D>S ( d -- n ) \ 94 DOUBLE
\ n - эквивалент d.
\ Исключительная ситуация возникает, если d находится вне диапазона
\ знаковых одинарных чисел.
     ADD EBP, # 4
     RET
END-CODE

CODE U>D ( U -> D ) \ расширить число до двойной точности нулем
     XCHG EBP, ESP
     XOR  EBX, EBX
     PUSH EBX
     XCHG EBP, ESP
     RET
END-CODE


CODE UM* ( u1 u2 -- ud ) \ 94
\ ud - произведение u1 и u2. Все значения и арифметика беззнаковые.
       XCHG EBP, ESP
       POP  ECX
       POP  EAX
       MUL  ECX
       PUSH EAX
       PUSH EDX
       XCHG EBP, ESP
       RET
END-CODE

CODE / ( n1 n2 -- n3 ) \ 94
\ Делить n1 на n2, получить частное n3.
\ Исключительная ситуация возникает, если n2 равен нулю.
\ Если n1 и n2 различаются по знаку - возвращаемый результат зависит от
\ реализации.
       XCHG EBP, ESP
       POP  ECX
       POP  EAX
       CDQ
       IDIV ECX
       PUSH EAX
       XCHG EBP, ESP
       RET
END-CODE

CODE U/ ( W1, W2 -> W3 ) \ беззнаковое деление W1 на W2
       XCHG EBP, ESP
       POP  ECX
       POP  EAX
       XOR  EDX, EDX
       DIV  ECX
       PUSH EAX
       XCHG EBP, ESP
       RET
END-CODE

CODE +! ( n|u a-addr -- ) \ 94
\ Прибавить n|u к одинарному числу по адресу a-addr.
     XCHG EBP, ESP
     POP  EBX
     POP  EAX
     ADD  [EBX], EAX
     XCHG EBP, ESP
     RET
END-CODE

CODE MOD ( n1 n2 -- n3 ) \ 94
\ Делить n1 на n2, получить остаток n3.
\ Исключительная ситуация возникает, если n2 равен нулю.
\ Если n1 и n2 различаются по знаку - возвращаемый результат зависит от
\ реализации.
       XCHG EBP, ESP
       POP ECX
       POP EAX
       CDQ
       IDIV ECX
       PUSH EDX
       XCHG EBP, ESP
       RET
END-CODE

CODE UMOD ( W1, W2 -> W3 ) \ остаток от деления W1 на W2
       XCHG EBP, ESP
       POP  ECX
       POP  EAX
       XOR  EDX, EDX
       DIV  ECX
       PUSH EDX
       XCHG EBP, ESP
       RET
END-CODE

CODE UM/MOD ( ud u1 -- u2 u3 ) \ 94
\ Делить ud на u1, получить частное u3 и остаток u2.
\ Все значения и арифметика беззнаковые.
\ Исключительная ситуация возникает, если u1 ноль или частное
\ находится вне диапазона одинарных беззнаковых чисел.
       XCHG EBP, ESP
       POP ECX
       POP EDX
       POP EAX
       DIV ECX
       PUSH EDX
       PUSH EAX
       XCHG EBP, ESP
       RET
END-CODE

CODE MAX ( n1 n2 -- n3 ) \ 94
\ n3 - большее из n1 и n2.
       XCHG EBP, ESP
       POP EAX
       POP ECX
       CMP EAX, ECX
       JG  @@1
       PUSH ECX
       JMP @@2
@@1:   PUSH EAX
@@2:   XCHG EBP, ESP
       RET
END-CODE

CODE MIN ( n1 n2 -- n3 ) \ 94
 \ n3 - меньшее из n1 и n2.
       XCHG EBP, ESP
       POP EAX
       POP ECX
       CMP ECX, EAX
       JG @@1
       PUSH ECX
       JMP @@2
@@1:   PUSH EAX
@@2:   XCHG EBP, ESP
       RET
END-CODE

CODE 2/ ( x1 -- x2 ) \ 94
\ x2 - результат сдвига x1 на один бит вправо без изменения старшего бита.
     MOV EAX, [EBP]
     SAR EAX, # 1
     MOV [EBP], EAX
     RET
END-CODE

CODE */MOD ( n1 n2 n3 -- n4 n5 ) \ 94
\ Умножить n1 на n2, получить промежуточный двойной результат d.
\ Разделить d на n3, получить остаток n4 и частное n5.
       XCHG EBP, ESP
       POP EBX
       POP ECX
       POP EAX
       IMUL ECX
       IDIV EBX
       PUSH EDX
       PUSH EAX
       XCHG EBP, ESP
       RET
END-CODE

CODE M* ( n1 n2 -- d ) \ 94
\ d - знаковый результат умножения n1 на n2.
     MOV EAX, [EBP]
     MOV EDX, 4 [EBP]
     IMUL EDX
     MOV 4 [EBP], EAX
     MOV [EBP], EDX
     RET
END-CODE

CODE LSHIFT ( x1 u -- x2 ) \ 94
\ Сдвинуть x1 на u бит влево. Поместить нули в наименее значимые биты,
\ освобождаемые при сдвиге.
\ Неоднозначная ситуация возникает, если u больше или равно
\ числу бит в ячейке.
     XCHG EBP, ESP
     POP ECX
     POP EAX
     SHL EAX, CL
     PUSH EAX
     XCHG EBP, ESP
     RET
END-CODE


CODE RSHIFT ( x1 u -- x2 ) \ 94
\ Сдвинуть x1 на u бит вправо. Поместить нули в наиболее значимые биты,
\ освобождаемые при сдвиге.
\ Неоднозначная ситуация возникает, если u больше или равно
\ числу бит в ячейке.
     XCHG EBP, ESP
     POP ECX
     POP EAX
     SHR EAX, CL
     PUSH EAX
     XCHG EBP, ESP
     RET
END-CODE

CODE DLSHIFT ( d1 u -- d2 ) 
     XCHG EBP, ESP
     POP ECX
     POP EAX
     POP EBX
     SHLD EBX, EAX, CL
     SHL EBX, CL
     PUSH EBX
     PUSH EAX
     XCHG EBP, ESP
     RET
END-CODE

CODE DRSHIFT ( d1 u -- d2 ) 
     XCHG EBP, ESP
     POP ECX
     POP EAX
     POP EBX
     SHRD EAX, EBX, CL
     SHR EAX, CL
     PUSH EBX
     PUSH EAX
     XCHG EBP, ESP
     RET
END-CODE

CODE SM/REM ( d1 n1 -- n2 n3 ) \ 94
\ Разделить d1 на n1, получить симметричное частное n3 и остаток n2.
\ Входные и выходные аргументы знаковые.
\ Неоднозначная ситуация возникает, если n1 ноль, или частное вне
\ диапазона одинарных знаковых чисел.
     XCHG EBP, ESP
     POP EBX
     POP EDX
     POP EAX
     IDIV EBX
     PUSH EDX
     PUSH EAX
     XCHG EBP, ESP
     RET
END-CODE

CODE FM/MOD ( d1 n1 -- n2 n3 ) \ 94
\ Разделить d1 на n1, получить частное n3 и остаток n2.
\ Входные и выходные аргументы знаковые.
\ Неоднозначная ситуация возникает, если n1 ноль, или частное вне
\ диапазона одинарных знаковых чисел.
     XCHG EBP, ESP
     POP EBX
     POP EDX
     POP EAX
     PUSH EAX
     IDIV EBX
     OR EAX, EAX
     JS @@1
@@2: POP EBX
     PUSH EDX
     PUSH EAX
     XCHG EBP, ESP
     RET
@@1: OR EDX, EDX
     JZ @@2
     DEC EAX
     MOV ECX, EAX
     IMUL EBX
     POP EBX
     SUB EBX, EAX
     PUSH EBX
     PUSH ECX
     XCHG EBP, ESP
     RET
END-CODE

CODE DIGIT ( C, N1 -> N2, TF / FF ) \ N2 - значение литеры C как
           \ цифры в системе счисления по основанию N1
       XCHG EBP, ESP
       POP ECX
       POP EAX
       CMP AL, # 30
       JC @@1       \ если меньше '0' возвращем false
       CMP AL, # 3A
       JNC @@2      \ если больше '9' проверяем буквы
       SUB AL, # 30
       CMP AL, CL   
       JNC @@1      \ если больше или равно BASE - false
       PUSH EAX
       JMP @@3
@@2:   AND AL, # DF     \ преобразуем из нижнего в верхний
       CMP AL, # 41
       JC @@1       \ если меньше 'A', то false
       SUB AL, # 37
       CMP AL, CL   
       JNC @@1
       PUSH EAX
@@3:   MOV EAX, # -1
       PUSH EAX
@@4:   XCHG EBP, ESP
       RET
@@1:   XOR EAX, EAX
       PUSH EAX
       XCHG EBP, ESP
       RET
END-CODE

\ ================================================================
\ Сравнения

CODE = ( x1 x2 -- flag ) \ 94
\ flag "истина" тогда и только тогда, когда x1 побитно равен x2.
     MOV EAX, [EBP]
     ADD EBP, # 4
     CMP [EBP], EAX
     MOV EAX, # 0
     JNZ @@1
     NOT EAX
@@1: MOV [EBP], EAX
     RET
END-CODE

CODE <> ( x1 x2 -- flag ) \ 94 CORE EXT
\ flag "истина" тогда и только тогда, когда x1 не равен x2.
     MOV EAX, [EBP]
     ADD EBP, # 4
     CMP [EBP], EAX
     MOV EAX, # -1
     JNZ @@1
     NOT EAX
@@1: MOV [EBP], EAX
     RET
END-CODE

CODE < ( n1 n2 -- flag ) \ 94
\ flag "истина" тогда и только тогда, когда n1 меньше n2.
       MOV ECX, [EBP]
       ADD EBP, # 4
       MOV EAX, [EBP]
       SUB EAX, ECX
       MOV EAX, # 0
       JNL @@1
       NOT EAX
@@1:   MOV [EBP], EAX
       RET
END-CODE

CODE > ( n1 n2 -- flag ) \ 94
\ flag "истина" тогда и только тогда, когда n1 больше n2.
       MOV ECX, [EBP]
       ADD EBP, # 4
       MOV EAX, [EBP]
       SUB EAX, ECX
       MOV EAX, # 0
       JNG @@1
       NOT EAX
@@1:   MOV [EBP], EAX
       RET
END-CODE

CODE D< ( d1 d2 -- flag ) \ DOUBLE
\ flag "истина" тогда и только тогда, когда d1 меньше d2.
       XCHG EBP, ESP
       POP  EBX
       POP  EAX
       POP  EDX
       POP  ECX
       CMP  ECX, EAX
       SBB  EDX, EBX
       MOV  EAX, # 0
       JGE  @@1
       DEC  EAX
@@1:   PUSH EAX
       XCHG EBP, ESP
       RET
END-CODE

\      MOV EDX, [EBP]
\      CMP 8 [EBP], EDX
\      SBB 4 [EBP], EAX
\      MOV EAX, # 0
\      JGE SHORT @@1
\        DEC EAX
\ @@1: LEA EBP, 0C [EBP]
\      RET

CODE U< ( u1 u2 -- flag ) \ 94
\ flag "истина" тогда и только тогда, когда u1 меньше u2.
       XCHG EBP, ESP
       POP  ECX
       POP  EAX
       CMP  EAX, ECX
       JB   @@1
       XOR  EAX, EAX
       JMP  @@2
@@1:   MOV  EAX, # -1
@@2:   PUSH EAX
       XCHG EBP, ESP
       RET
END-CODE

CODE 0< ( n -- flag ) \ 94
\ flag "истина" тогда и только тогда, когда n меньше нуля.
       MOV EAX, [EBP]
       SHL EAX, # 1  \ по рекомендации Владимира Ибатулина :)
       SBB EAX, EAX
@@1:   MOV [EBP], EAX
       RET
END-CODE

CODE 0= ( x -- flag ) \ 94
\ flag "истина" тогда и только тогда, когда x равно нулю.
     XOR EAX, EAX
     CMP DWORD [EBP], # 0
     JNZ @@1
     NOT EAX
@@1: MOV [EBP], EAX
     RET
END-CODE

CODE 0<> ( x -- flag ) \ 94 CORE EXT
\ flag "истина" тогда и только тогда, когда x не равно нулю.
     XOR EAX, EAX
     CMP DWORD [EBP], # 0
     JZ  @@1
     NOT EAX
@@1: MOV [EBP], EAX
     RET
END-CODE

CODE D0= ( xd -- flag ) \ 94 DOUBLE
\ flag "истина" тогда и только тогда, когда xd равен нулю.
        XCHG EBP, ESP
        POP EAX
        POP ECX
        OR EAX, ECX
        MOV EAX, # -1
        JZ @@1
        NOT EAX
@@1:    PUSH EAX
        XCHG EBP, ESP
        RET
END-CODE

\ ================================================================
\ Строки

CODE -TRAILING ( c-addr u1 -- c-addr u2 ) \ 94 STRING
\ Если u1 больше нуля, u2 равно u1, уменьшенному на количество пробелов в конце
\ символьной строки, заданной c-addr и u1. Если u1 ноль или вся строка состоит
\ из пробелов, u2 ноль.
      PUSH EDI
      MOV ECX, [EBP]
      JECXZ @@1
      MOV EDI, 4 [EBP]
      ADD EDI, ECX
      ADD EDI, ECX
      DEC EDI
      DEC EDI
      MOV AX, # 20
      STD
      REPZ SCAS WORD
      JZ  @@2
      INC ECX
@@2:  CLD
      MOV [EBP], ECX
@@1:  POP EDI
      RET
END-CODE

CODE COMPARE ( c-addr1 u1 c-addr2 u2 -- n ) \ 94 STRING
\ Сравнить строку, заданную c-addr1 u1, со строкой, заданной c-addr2 u2.
\ Строки сравниваются, начиная с заданных адресов, символ за символом, до длины
\ наиболее короткой из строк или до нахождения различий. Если две строки
\ идентичны, n ноль. Если две строки идентичны до длины наиболее короткой из
\ строк, то n минус единица (-1), если u1 меньше u2, иначе единица (1).
\ Если две строки не идентичны до длины наиболее короткой из строк, то n минус
\ единица (-1), если первый несовпадающий символ строки, заданной c-addr1 u1
\ имеет меньшее числовое значение, чем соответствующий символ в строке,
\ заданной c-addr2 u2, и единица в противном случае.
      PUSH EDI
      MOV EDX,   [EBP]
      MOV EDI, 4 [EBP]
      MOV ECX, 8 [EBP]
      MOV ESI, 0C [EBP]
      ADD EBP, # 0C
      CMP ECX, EDX
      PUSHFD
      JC  @@1
      MOV ECX, EDX
@@1:  JECXZ @@2
      CLD
      REPZ CMPS WORD
      JZ  @@2
      POP EBX
      MOV EAX, # -1
      JC  @@3
      NEG EAX
      JMP @@3
@@2:  XOR EAX, EAX
      POPFD
      JZ  @@3
      MOV EAX, # -1
      JC  @@3
      NEG EAX
@@3:  MOV [EBP], EAX
      POP EDI
      RET
END-CODE

CODE SEARCH ( c-addr1 u1 c-addr2 u2 -- c-addr3 u3 flag ) \ 94 STRING
\ Произвести поиск в строке, заданной c-addr1 u1, строки, заданной c-addr2 u2.
\ Если флаг "истина", совпадение найдено по адресу c-addr3 с оставшимися u3
\ символами. Если флаг "ложь", совпадения не найдено, и c-addr3 есть c-addr1,
\ и u3 есть u1.
      PUSH EDI
      CLD
      MOV EBX,   [EBP]     \ длина искомой строки в WCHAR
      SAL EBX, # 1     \ перевод в байты
      OR EBX, EBX          \ ноль?
      JZ @@5               \ да, на выход
      MOV EDX, 8 [EBP]     \ длина строки, в котрой ищем в WCHAR
      SAL EDX, # 1     \ перевод в байты
      MOV EDI, 0C [EBP]    \ адрес этой строки
      ADD EDX, EDI
@@4:  MOV ESI, 4 [EBP]
      LODS WORD
      MOV ECX, EDX
      SUB ECX, EDI
      SAR ECX, # 1
      JECXZ @@1
      REPNZ SCAS WORD
      JNZ @@1   \ во всей строке нет первого символа искомой строки
      CMP EBX, # 2
      JZ @@2   \ искомая строка имела длину 1 и найдена
      MOV ECX, EBX
      DEC ECX
      DEC ECX
      MOV EAX, EDX
      SUB EAX, EDI
      CMP EAX, ECX
      JC @@1  \ остаток строки короче искомой строки
      PUSH EDI
      SAR ECX, # 1
      REPZ CMPS WORD
      POP EDI
      JNZ @@4
@@2:  DEC EDI           \ нашли полное совпадение
      DEC EDI
      SUB EDX, EDI
      SAR EDX, # 1
      MOV 0C [EBP], EDI
      MOV  8 [EBP], EDX
@@5:  MOV EAX, # -1
      JMP @@3
@@1:  XOR EAX, EAX
@@3:  ADD EBP, # 4
      MOV [EBP], EAX
      POP EDI
      RET
END-CODE


CODE BCOMPARE ( c-addr1 u1 c-addr2 u2 -- n ) \ 94 STRING
\ Сравнить строку, заданную c-addr1 u1, со строкой, заданной c-addr2 u2.
\ Строки сравниваются, начиная с заданных адресов, символ за символом, до длины
\ наиболее короткой из строк или до нахождения различий. Если две строки
\ идентичны, n ноль. Если две строки идентичны до длины наиболее короткой из
\ строк, то n минус единица (-1), если u1 меньше u2, иначе единица (1).
\ Если две строки не идентичны до длины наиболее короткой из строк, то n минус
\ единица (-1), если первый несовпадающий символ строки, заданной c-addr1 u1
\ имеет меньшее числовое значение, чем соответствующий символ в строке,
\ заданной c-addr2 u2, и единица в противном случае.
      PUSH EDI
      MOV EDX,   [EBP]
      MOV EDI, 4 [EBP]
      MOV ECX, 8 [EBP]
      MOV ESI, 0C [EBP]
      ADD EBP, # 0C
      CMP ECX, EDX
      PUSHFD
      JC  @@1
      MOV ECX, EDX
@@1:  JECXZ @@2
      CLD
      REPZ CMPS BYTE
      JZ  @@2
      POP EBX
      MOV EAX, # -1
      JC  @@3
      NEG EAX
      JMP @@3
@@2:  XOR EAX, EAX
      POPFD
      JZ  @@3
      MOV EAX, # -1
      JC  @@3
      NEG EAX
@@3:  MOV [EBP], EAX
      POP EDI
      RET
END-CODE

CODE BSEARCH ( c-addr1 u1 c-addr2 u2 -- c-addr3 u3 flag ) \ 94 STRING
\ Произвести поиск в строке, заданной c-addr1 u1, строки, заданной c-addr2 u2.
\ Если флаг "истина", совпадение найдено по адресу c-addr3 с оставшимися u3
\ символами. Если флаг "ложь", совпадения не найдено, и c-addr3 есть c-addr1,
\ и u3 есть u1.
      PUSH EDI
      CLD
      MOV EBX,   [EBP]
      OR EBX, EBX
      JZ @@5
      MOV EDX, 8 [EBP]
      MOV EDI, 0C [EBP]
      ADD EDX, EDI
@@4:  MOV ESI, 4 [EBP]
      LODS BYTE
      MOV ECX, EDX
      SUB ECX, EDI
      JECXZ @@1
      REPNZ SCAS BYTE
      JNZ @@1   \ во всей строке нет первого символа искомой строки
      CMP EBX, # 1
      JZ @@2   \ искомая строка имела длину 1 и найдена
      MOV ECX, EBX
      DEC ECX
      MOV EAX, EDX
      SUB EAX, EDI
      CMP EAX, ECX
      JC @@1  \ остаток строки короче искомой строки
      PUSH EDI
      REPZ CMPS BYTE
      POP EDI
      JNZ @@4
@@2:  DEC EDI           \ нашли полное совпадение
      SUB EDX, EDI
      MOV 0C [EBP], EDI
      MOV  8 [EBP], EDX
@@5:  MOV EAX, # -1
      JMP @@3
@@1:  XOR EAX, EAX
@@3:  ADD EBP, # 4
      MOV [EBP], EAX
      POP EDI
      RET
END-CODE



\ CODE CMOVE ( c-addr1 c-addr2 u -- ) \ 94 STRING
\ Если u больше нуля, копировать u последовательных символов из пространства
\ данных начиная с адреса c-addr1 в c-addr2, символ за символом, начиная с
\ младших адресов к старшим.
\        PUSH EDI
\        XCHG EBP, ESP
\        POP ECX
\        POP EDI
\        POP ESI
\        JCXZ @@1
\        CLD
\        REP MOVS BYTE
\ @@1:   XCHG EBP, ESP
\        POP EDI
\        RET
\ END-CODE
( заменено более быстрой реализацией [C] Dmitry Yakimov [ftech@tula.net] )
( 07.03.2000 )

CODE CMOVE ( c-addr1 c-addr2 u -- ) \ 94 STRING
\ Если u больше нуля, копировать u последовательных символов из пространства
\ данных начиная с адреса c-addr1 в c-addr2, символ за символом, начиная с
\ младших адресов к старшим.
       PUSH EDI
       XCHG EBP, ESP
       POP ECX \ u
       POP EDI \ addr2
       POP ESI \ addr1
       JECXZ @@2
       CLD
       MOV EAX, ECX
       SHR ECX, # 1
       JECXZ @@1
       REP MOVS DWORD
@@1:   MOV ECX, EAX
       AND ECX, # 1
       REP MOVS WORD
@@2:   XCHG EBP, ESP
       POP EDI
       RET
END-CODE


CODE CMOVE> ( c-addr1 c-addr2 u -- ) \ 94 STRING
\ Если u больше нуля, копировать u последовательных символов из пространства
\ данных начиная с адреса c-addr1 в c-addr2, символ за символом, начиная со
\ старших адресов к младшим.
       PUSH EDI
       XCHG EBP, ESP
       POP ECX
       POP EDI
       POP ESI
       OR ECX, ECX
       JZ @@1
       STD
       ADD EDI, ECX
       ADD EDI, ECX
       DEC EDI
       DEC EDI
       ADD ESI, ECX
       ADD ESI, ECX
       DEC ESI
       DEC ESI
       REP MOVS WORD
@@1:   CLD
       XCHG EBP, ESP
       POP EDI
       RET
END-CODE

CODE FILL ( c-addr u char -- ) \ 94
\ Если u больше нуля, заслать char в u байтов по адресу c-addr.
       PUSH EDI
       XCHG EBP, ESP
       POP  EAX
       POP  ECX
       POP  EDI
       OR   ECX, ECX
       JZ   @@1
       CLD
       REP STOS WORD
@@1:   XCHG EBP, ESP
       POP EDI
       RET
END-CODE

CODE ASCIIZ> ( c-addr -- c-addr u )
     MOV  EBX, [EBP]
     XOR  EAX, EAX
@@1: MOV  AX, [EBX]
     INC  EBX
     INC  EBX
     OR   AX, AX
     JNZ  @@1
     DEC  EBX
     DEC  EBX
     SUB  EBX, [EBP]
     SAR  EBX
     SUB  EBP, # 4
     MOV  [EBP], EBX
     RET
END-CODE

\ ================================================================
\ байтовые слова

CODE BMOVE ( c-addr1 c-addr2 u -- ) \ 94 STRING
\ Если u больше нуля, копировать u последовательных символов из пространства
\ данных начиная с адреса c-addr1 в c-addr2, символ за символом, начиная с
\ младших адресов к старшим.
       PUSH EDI
       XCHG EBP, ESP
       POP ECX \ u
       POP EDI \ addr2
       POP ESI \ addr1
       JECXZ @@2
       CLD
       MOV EAX, ECX
       SHR ECX, # 2
       JECXZ @@1
       REP MOVS DWORD
@@1:   MOV ECX, EAX
       AND ECX, # 3
       REP MOVS BYTE
@@2:   XCHG EBP, ESP
       POP EDI
       RET
END-CODE


CODE BMOVE> ( c-addr1 c-addr2 u -- ) \ 94 STRING
\ Если u больше нуля, копировать u последовательных символов из пространства
\ данных начиная с адреса c-addr1 в c-addr2, символ за символом, начиная со
\ старших адресов к младшим.
       PUSH EDI
       XCHG EBP, ESP
       POP ECX
       POP EDI
       POP ESI
       OR ECX, ECX
       JZ @@1
       STD
       ADD EDI, ECX
       DEC EDI
       ADD ESI, ECX
       DEC ESI
       REP MOVS BYTE
@@1:   CLD
       XCHG EBP, ESP
       POP EDI
       RET
END-CODE

CODE BFILL ( c-addr u char -- ) \ 94
\ Если u больше нуля, заслать char в u байтов по адресу c-addr.
       PUSH EDI
       XCHG EBP, ESP
       POP  EAX
       POP  ECX
       POP  EDI
       OR   ECX, ECX
       JZ   @@1
       CLD
       REP STOS BYTE
@@1:   XCHG EBP, ESP
       POP EDI
       RET
END-CODE

CODE WIDE>BYTES ( a u -- a u)
       PUSH EDI
       MOV ESI, 4 [EBP]
       ADD ESI, # 2
       MOV EDI, ESI
       DEC EDI
       MOV ECX, [EBP]
       CLD
@@1:       
       DEC ECX
       JZ @@2
       LODS WORD
       STOS BYTE
       JMP @@1
@@2:
       POP EDI
       RET
END-CODE

\ ================================================================
\ Указатели стеков

CODE SP! ( A -> )
     MOV EAX, [EBP]
     MOV EBP, EAX
     RET
END-CODE

CODE RP! ( A -> )
     MOV EAX, [EBP]
     ADD EBP, # 4
     POP EBX
     MOV ESP, EAX
     PUSH EBX
     RET
END-CODE

CODE SP@ ( -> A )
     MOV EAX, EBP
     SUB EBP, # 4
     MOV [EBP], EAX
     RET
END-CODE

CODE RP@ ( -- RP )
     POP EBX
     SUB EBP, # 4
     MOV [EBP], ESP
     PUSH EBX
     RET
END-CODE

\ ================================================================
\ Константы

CODE 0 ( -> 0 )
     SUB EBP, # 4
     MOV DWORD [EBP], # 0
     RET
END-CODE

CODE 1 ( -> 1 )
     SUB EBP, # 4
     MOV DWORD [EBP], # 1
     RET
END-CODE

CODE -1 ( -> -1 )
     SUB EBP, # 4
     MOV DWORD [EBP], # -1
     RET
END-CODE

CODE 2 ( -> 2 )
     SUB EBP, # 4
     MOV DWORD [EBP], # 2
     RET
END-CODE

CODE 3 ( -> 3 )
     SUB EBP, # 4
     MOV DWORD [EBP], # 3
     RET
END-CODE

\ ================================================================
\ Вызов подпрограммы (для подпрограммного шитого кода)

CODE EXECUTE ( i*x xt -- j*x ) \ 94
\ Убрать xt со стека и выполнить заданную им семантику.
\ Другие изменения на стеке определяются словом, которое выполняется.
     MOV EBX, [EBP]
     ADD EBP, # 4
     JMP EBX
END-CODE

\ CODE EXIT \ 94
\ \ Интерпретация: семантика неопределена.
\ \ Выполнение: ( -- ) ( R: nest-sys -- )
\ \ Возвратить управление вызывающему определению, заданному nest-sys.
\ \ Перед выполнением EXIT внутри do-loop программа должна убрать параметры цикла
\ \ выполнением UNLOOP.
\      POP EAX
\      RET
\ END-CODE

\ ================================================================
\ Регистр потока (задачи внутри форта)

CODE TlsIndex! ( x -- ) \ указатель локального пула потока
     MOV  EDI, [EBP]
     ADD  EBP, # 4
     RET
END-CODE

CODE TlsIndex@ ( -- x )
     SUB  EBP, # 4
     MOV  [EBP], EDI
     RET
END-CODE

CODE FS@ ( addr -- x )
     MOV  EBX, [EBP]
     MOV  EAX, FS: [EBX]
     MOV  [EBP], EAX
     RET
END-CODE

CODE FS! ( x addr -- )
     MOV  EBX, [EBP]
     MOV  EAX, 4 [EBP]
     MOV  FS: [EBX], EAX
     ADD  EBP, # 8
     RET
END-CODE

\ ================================================================
\ Поддержка LOCALS

CODE DRMOVE ( x1 ... xn n*4 -- )
\ перенести n чисел со стека данных на стек возвратов
     POP  EDX \ адрес возврата
     MOV  ESI, [EBP]
@@1:
     8B C, 44 C, 35 C, 00 C, \ MOV  EAX, [EBP] [ESI]
     PUSH EAX
     SUB  ESI, # 4
     JNZ  @@1
     MOV  EAX, [EBP]
     ADD  EBP, EAX
     ADD  EBP, # 4
     JMP  EDX
END-CODE

CODE NR> ( R: x1 ... xn n -- D: x1 ... xn n )
\ Перенести n чисел со стека возвратов на стек данных
\ Если n=0 возвратить 0
     POP  EDX \ адрес возврата
\     LEA  EBP, -4 [EBP]     
\     MOV  [EBP], EAX
     POP  EAX
     OR   EAX, EAX
     JNZ  @@2
     LEA  EBP, -4 [EBP]     \ кладём 0
     MOV  [EBP], EAX
     JMP  EDX

@@2: LEA  EAX, [EAX*4]
     MOV  ESI, EAX
@@1: 
     MOV  EBX, EBP
     SUB  EBX, ESI
     POP  [EBX]
     SUB  ESI, # 4
     JNZ  SHORT @@1
     SUB  EBP, EAX
     SAR  EAX, # 2
     LEA  EBP, -4 [EBP]     \ кладём n
     MOV  [EBP], EAX
     JMP  EDX
END-CODE

CODE N>R ( D: x1 ... xn n -- R: x1 ... xn n )
\ перенести n чисел со стека данных на стек возвратов
\     LEA  EBP, -4 [EBP]
\     MOV  [EBP], EAX
     MOV EAX, [EBP]
     LEA EAX, 4 [EAX*4]

     POP  EDX \ адрес возврата
     MOV  ESI, EAX
@@1: 
     PUSH -4 [EBP] [ESI] 
     SUB  ESI, # 4
     JNZ  SHORT @@1
     ADD  EBP, EAX
\     MOV  EAX, [EBP]
\     LEA  EBP, 4 [EBP]
     JMP  EDX
END-CODE

CODE NRCOPY ( D: i*x i -- D: i*x i R: i*x i )
\ скопировать n чисел со стека данных на стек возвратов
     MOV  ECX, [EBP]
     MOV  EAX, ECX
     LEA  ECX, [ECX*4]
     POP  EDX \ адрес возврата
@@1:      
     MOV  ESI, ECX
     PUSH [ESI] [EBP]
     JECXZ SHORT @@2
     SUB  ECX, # 4
     JMP SHORT @@1
@@2:     
     JMP  EDX
END-CODE

CODE RP+@ ( offs -- x )
\ взять число со смещением offs байт от вершины стека возвратов (0 RP+@ == RP@)
     MOV  ESI, [EBP] A;
     8B C, 44 C, 34 C, 04 C, \ MOV EAX, 4 [ESP] [ESI]
     MOV [EBP], EAX
     RET
END-CODE

CODE RP+ ( offs -- addr )
\ взять адрес со смещением offs байт от вершины стека возвратов
     MOV  ESI, [EBP] A;
     8D C, 44 C, 34 C, 04 C, \ LEA EAX, 4 [ESP] [ESI]
     MOV [EBP], EAX
     RET
END-CODE

CODE RP+! ( x offs -- )
\ записать число x по смещению offs байт от вершины стека возвратов
     MOV  EAX, 4 [EBP]
     MOV  ESI, [EBP]
     ADD  EBP, # 8  A;
     89 C, 44 C, 34 C, 04 C, \ MOV  4 [ESP] [ESI], EAX
     RET
END-CODE

CODE RALLOT ( n -- addr )
\ зарезервировать n ячеек на стеке возвратов
(     POP  EAX
     MOV  EBX, [EBP]
     SUB  ESP, EBX
     MOV  [EBP], ESP
     JMP  EAX
) \ сделаем с инициализацией (а то если больше 8К выделим, exception может)
     POP  EDX
     XOR  EAX, EAX
     MOV  ECX, [EBP]
@@1: PUSH EAX
     DEC  ECX
     JNZ  @@1
     MOV  [EBP], ESP
     JMP  EDX
END-CODE

CODE (RALLOT) ( n -- )
\ зарезервировать n ячеек на стеке возвратов
     POP  EDX
     XOR  EAX, EAX
     MOV  ECX, [EBP]
@@1: PUSH EAX
     DEC  ECX
     JNZ  @@1
     ADD  EBP, # 4
     JMP  EDX
END-CODE


\ CODE RFREE ( n -- )
\ вернуть n ячеек стека возвратов
\      MOV  EAX, [EBP]
\      ADD  EBP, # 4
\      ADD  EAX, EAX
\      ADD  EAX, EAX
\      ADD  ESP, EAX
\      RET
\ END-CODE

( исправлено ~DAY 21.10.2000 )

CODE RFREE ( n -- )
\ вернуть n ячеек стека возвратов
     POP  EDX
     MOV  EAX, [EBP]
     ADD  EBP, # 4
     ADD  EAX, EAX
     ADD  EAX, EAX
     ADD  ESP, EAX
     JMP  EDX
END-CODE

CODE (LocalsExit) ( -- )
\ вернуть память в стек вовратов, число байт лежит на стеке
     POP  EAX
     ADD  ESP, EAX
     RET
END-CODE


CODE TIMER@ ( -- tlo thi ) \ Только для Intel Pentium и выше!!!
\ Возвратить значение таймера процессора как ud
   RDTSC
   MOV -8 [EBP], EDX
   MOV -4 [EBP], EAX
   SUB EBP, # 8
   RET
END-CODE


DECIMAL
