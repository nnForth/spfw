\ $Id: vocdb.f,v 1.1 2013/02/17 12:02:19 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-02-16 22:08

REQUIRE CLASS: ~nn/lib/class.f

CLASS: VOC-DB-ROW
    VM: ToString S" " ;     \ для вывода в файл
    VM: FromString 2DROP ;  \ для чтения из файла
;CLASS

CLASS: VOC-DB-CLASS
    var vWID        \ wordlist
    var vFileName   \ для ввода/вывода
;CLASS

