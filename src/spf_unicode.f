WINAPI: MultiByteToWideChar KERNEL32.DLL
WINAPI: WideCharToMultiByte KERNEL32.DLL


BASE @ HEX

CODE W-TRAILING ( w-addr wu1 -- w-addr wu2 ) \ 94 STRING
\ Если u1 больше нуля, u2 равно u1, уменьшенному на количество пробелов в конце
\ символьной строки, заданной c-addr и u1. Если u1 ноль или вся строка состоит
\ из пробелов, u2 ноль.
      PUSH EDI
      MOV ECX, [EBP]
      JCXZ @@1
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


CODE WCOMPARE ( c-addr1 u1 c-addr2 u2 -- n ) \ 94 STRING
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


CODE WSEARCH ( w-addr1 wu1 w-addr2 wu2 -- w-addr3 wu3 flag ) \ 94 STRING
\ Произвести поиск в строке, заданной c-addr1 u1, строки, заданной c-addr2 u2.
\ Если флаг "истина", совпадение найдено по адресу c-addr3 с оставшимися u3
\ символами. Если флаг "ложь", совпадения не найдено, и c-addr3 есть c-addr1,
\ и u3 есть u1.
\ [EBP]-u2 [EBP+4]-a2 [EBP+8]-u1 [EBP+0C]-a1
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
      JCXZ @@1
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

CODE WASCIIZ> ( w-addr -- w-addr wu )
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

DECIMAL

: (>UNICODE) ( a u cp \ buf len -- wa wu )
\ Преобразование строки заданной a u в уникоды.
\ cp задаёт кодовую сраницу исходной строки.
\ wa - выходной буфер (надо освобождать, если не нужен)
\ wu - длина результирующей строки (в wide char символах, не в байтах)
    >R SWAP ( u a )
    0 0 2OVER 0 R@ MultiByteToWideChar DUP ERR THROW  ( u a len)
    DUP 1+ 2* ALLOCATE THROW ( u a len buf)
    2SWAP 2OVER 2SWAP
    0 R> MultiByteToWideChar ERR THROW
\    len buf u a 0 cp  MultiByteToWideChar ERR THROW
    ( len buf )
    SWAP 2DUP 2* + 0 SWAP W!
\    buf len 2* + 0 SWAP W!
\    buf len
;

: (UNICODE>) ( wa wu cp \ buf len -- a u )
\ Преобразование unicode строки заданной wa wu в заданную кодовую страницу.
\ cp задаёт кодовую сраницу результирующей строки.
\ a - выходной буфер (надо освобождать, если не нужен)
\ u - длина результирующей строки (в байтах)
    >R SWAP 2DUP 2>R
    0 0 0 0 2R> 0 R@ WideCharToMultiByte DUP ERR THROW ( wu wa len)
    DUP 1+ ALLOCATE THROW  ( wu wa len buf)
    2SWAP 2OVER 2SWAP ( len buf len buf wu wa) 2>R 2>R 
    0 0 2R> 2R> 0 R> WideCharToMultiByte ERR THROW
\    0 0 len buf wu wa 0 cp WideCharToMultiByte ERR THROW
    SWAP 2DUP + 0 SWAP C!    
\    buf len + 0 SWAP C!
\    buf len
;


: S>UNICODE ( a u1 -- wa u2 ) 0 ( CP_ACP) (>UNICODE) ;
: UNICODE>S ( a1 u1 -- a2 u2 ) 0 ( CP_ACP) (UNICODE>) ;
: UTF8>UNICODE ( a u1 -- wa u2 ) 65001 ( CP_UTF8) (>UNICODE) ;
: UNICODE>UTF8 ( a1 u1 -- a2 u2 ) 65001 ( CP_UTF8) (UNICODE>) ;

: S>UTF8 S>UNICODE 2DUP UNICODE>UTF8 2SWAP DROP FREE DROP ;
: UTF8>S UTF8>UNICODE 2DUP UNICODE>S 2SWAP DROP FREE DROP ;

: KOI8>UNICODE 21866 (>UNICODE) ;
: UNICODE>KOI8 21866 (UNICODE>) ;

: OEM>UNICODE 1 ( CP_OEMCP) (>UNICODE) ;
: UNICODE>OEM 1 ( CP_OEMCP) (UNICODE>) ;

BASE !