\ $Id: err1c.f,v 1.1 2011/02/14 15:54:14 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2011-02-14 14:03

2490552 CONSTANT err-offset

: test { \ f size buf1 buf2 size2 usize -- }
    S" E:\tmp\tis-data2-2-1.xml" R/O OPEN-FILE THROW DUP . CR  TO f
    f FILE-SIZE THROW DROP TO size
    size 4 + ALLOCATE THROW TO buf1
    size 2* TO size2
    size2 ALLOCATE THROW TO buf2
    buf1 size f READ-FILE THROW ." read " . ." bytes" CR
    buf1 size buf2 size2 CP_UTF8 >UNICODE TO usize
    buf1 err-offset 10 - + 100 DUMP CR
    buf2 err-offset 10 - CHARS + 100 DUMP CR
    buf1 err-offset 11 - + 100 TYPE CR
    buf2 err-offset 11 - CHARS + 100 TYPE CR
;

test
