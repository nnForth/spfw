WARNING 0! \ чтобы не было сообщений isn't unique

: B! C! ; : B, C, ; : B@ C@ ;
S" lib/ext/tools.f" INCLUDED

S" lib\ext\spf-asm.f"                INCLUDED
S" src\spf_date.f"                   INCLUDED
S" src\tc_spf.f"                     INCLUDED

\ ==============================================================
\ Начало двоичного образа Форт-системы
\ в начале команда CALL подпрограммы инициализации.
\ Возврата из подпрограммы не будет - адрес на стеке
\ возвратов может использоваться для fixups.

HERE
HERE TC-CALL,

\ ==============================================================
\ Основные низкоуровневые слова Форта,
\ независимые от операционной системы

S" src\spf_forthproc.f"              INCLUDED
\ S" src\spf_unicode.f"                INCLUDED
S" src\spf_defkern.f"                INCLUDED
S" src\spf_forthproc_hl.f"           INCLUDED

\ ==============================================================
\ Средства вызова функций Win32 и импорт
\ функций Windows, используемых ядром SP-Forth

S" src\win\spf_win_api.f"            INCLUDED
S" src\win\spf_win_proc.f"           INCLUDED
S" src\win\spf_win_const.f"          INCLUDED

S" src\win\spf_win_ver.f"            INCLUDED

\ ==============================================================
\ Управление памятью

S" src\win\spf_win_memory.f"         INCLUDED

\ ==============================================================
\ Структурированная обработка исключений (см.также init)

S" src\spf_except.f"                 INCLUDED
S" src\win\spf_win_except.f"         INCLUDED

\ ==============================================================
\ Временные буферы

S" src\win\spf_win_temp_memory.f"         INCLUDED

\ ==============================================================
\ Строки переменной длины

S" src\compiler\spf_varstr.f"         INCLUDED

\ Имя модуля.
S" src\win\spf_win_module.f"         INCLUDED

\ ==============================================================
\ Файловый и консольный ввод-вывод (Windows-зависимые)

S" src\win\spf_win_conv.f"           INCLUDED
S" src\win\spf_win_io.f"             INCLUDED
S" src\win\spf_win_con_io.f"         INCLUDED
S" src\spf_con_io.f"                 INCLUDED

\ ==============================================================
\ Печать чисел

S" src\spf_stack.f"                  INCLUDED
S" src\spf_print.f"                  INCLUDED

\ ==============================================================
\ Парсер исходного текста форт-программ
S" src\compiler\spf_parser.f"        INCLUDED
S" src\compiler\spf_read_source.f"   INCLUDED

\ ==============================================================
\ Компиляция чисел и строк в словарь.
\ Создание словарных статей.
\ Поиск слов в словарях.
\ Печать словарей.

S" src\compiler\spf_compile.f"       INCLUDED
S" src\compiler\spf_wordlist.f"      INCLUDED
S" src\compiler\spf_find.f"          INCLUDED
S" src\compiler\spf_words.f"         INCLUDED

\ ==============================================================
\ Трансляция исходных текстов.
\ Обработка ошибок.
\ Определяющие слова.
\ Числовые литералы.
\ Управление компиляцией.
\ Компиляция управляющих структур.

S" src\compiler\spf_error.f"         INCLUDED
S" src\compiler\spf_translate.f"     INCLUDED
S" src\compiler\spf_defwords.f"      INCLUDED
S" src\compiler\spf_immed_transl.f"  INCLUDED
S" src\compiler\spf_immed_lit.f"     INCLUDED
S" src\compiler\spf_literal.f"       INCLUDED
S" src\compiler\spf_immed_control.f" INCLUDED
S" src\compiler\spf_immed_loop.f"    INCLUDED
S" src\compiler\spf_modules.f"       INCLUDED

\ ==============================================================
\ Окружение (environment).
\ Определяющие слова для Windows.
\ Многозадачность.
\ CGI

S" src\win\spf_win_envir.f"          INCLUDED
S" src\win\spf_win_defwords.f"       INCLUDED
S" src\win\spf_win_mtask.f"          INCLUDED
S" src\win\spf_win_cgi.f"            INCLUDED


S" src\spf_floatkern.f"              INCLUDED

\ ==============================================================
\ Сохранение системы в exe-файле.

S" src\win\spf_pe_save.f"            INCLUDED

\ ==============================================================
\ Инициализация переменных, startup

S" src\spf_init.f"                   INCLUDED

\ ==============================================================

: DONE S" src\done.f" INCLUDED ;

TC-LATEST-> FORTH-WORDLIST
HERE ' (DP) ( целевой DP) EXECUTE !
TC-WINAPLINK @ ' WINAPLINK EXECUTE !

CR .( =============================================================)
CR .( Done. Saving the system.)
CR .( =============================================================)
CR
\ DUP  HERE OVER - S" spf.bin" R/W CREATE-FILE THROW WRITE-FILE THROW
\ dump0
\ dump1
HEX
\ 4B2B78 100 - 200 DUMP CR
DECIMAL
\ записываем "DONE" в командную строку
\ S"  DONE " GetCommandLineW ASCIIZ> S"  " SEARCH 2DROP SWAP 1+ MOVE
\ S"  QUIT " GetCommandLineA ASCIIZ> S"  " SEARCH 2DROP SWAP 1+ MOVE

TC-COMMAND-LINE GetCommandLineW 32 MOVE

\ на стеке - token слова INIT целевой системы, запускаем её для
\ того чтобы она сама себя сохранила в spf37x.exe выполнением слова DONE,
\ переданного ей в командной строке
EXECUTE
