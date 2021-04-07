rem @echo off
call vc.cmd
rem Build wincon.dll

rem Create wincon.i from standard windows headers.
rem Also creates wincon.x for all the non-included constants
rem Change the -I option to point to your windows include directory.
rem cpp.exe -I/msdev/include build.c > nul
cpp.exe -I"C:\Program Files (x86)\Microsoft SDKs\Windows\v7.0A\Include" build.c > nul 2>&1

rem rebuild the dll
nmake /f wincon.mak CFG="wincon - Win32 Release" >errors.txt

grep wincon.i errors.txt | gawk -F ( "$0~/.*\(.*?\).*/ { print $2 }" | gawk -F ) " { print $1 }" | %bin%\sort -nru | gawk "{ print $0\"d\" }" >corr.sed
rem gawk -F ( "$0~/.*\(.*?\).*/ { print $2 }" errors.txt | gawk -F ) " { print $1 }" | %bin%\sort -nru | gawk "{ print $0\"d\" }" >corr.sed

sed -f corr.sed wincon.i >wincon.i2
del wincon.i
move wincon.i2 wincon.i


nmake /f wincon.mak CFG="wincon - Win32 Release" >errors.txt

rem nmake /f wincon.mak CFG="wincon - Win32 Release"

rem copy the files to the current directory
copy release\wincon.dll .
rem copy release\wincon.lib .

rd /s /q release
del wincon.MDP wincon.i wincon.x corr.sed errors.txt

del wincon_unp.dll
ren wincon.dll wincon_unp.dll
call upx -9 -owincon.dll wincon_unp.dll
