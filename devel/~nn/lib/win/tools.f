\ $Id: tools.f,v 1.2 2013/02/27 19:08:28 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2009-11-16 11:49

WINAPI: Beep KERNEL32.DLL
: BEEP ( dur freq -- )
    Beep DROP
;


?WINAPI: SetProcessWorkingSetSize KERNEL32.DLL
?WINAPI: GetCurrentProcess KERNEL32.DLL

: SetProcWorkSet
    WinNT?
    IF        
        -1 -1 GetCurrentProcess SetProcessWorkingSetSize DROP
    THEN
;
