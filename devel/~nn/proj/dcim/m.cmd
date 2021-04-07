@echo off
del dcim.exe
call spw dcim.f
copy dcim.exe %BIN%
rem dcim.exe -i E:\var\SDHC -o e:\tmp\pictures
rem dcim -i E:\tmp\2007 -o E:\home\pictures\gx-10