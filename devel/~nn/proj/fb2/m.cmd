@echo off
del fb2.exe
call spw fb2.f
if not exist fb2.exe goto exit

fb2.exe -id C:\home\Downloads\flibusta -od C:\home\Downloads\flibusta-out

:exit