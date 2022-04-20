@echo off
del sync.exe
call spw sync.f
copy sync.exe %BIN%
rem sync.exe -i E:\var\SDHC -o e:\tmp\pictures
rem sync -i E:\tmp\2007 -o E:\home\pictures\gx-10