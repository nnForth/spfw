@echo off
call ver.cmd
del teplo2granit.exe
%HOME%\src\spfw\spf385w.exe teplo2granit.f

if not exist teplo2granit.exe goto exit

copy teplo2granit.exe teplo2granit.ex_

del teplo.zip
zip teplo.zip teplo2granit.ex_ teplo2granit.txt history.txt regexp.dll

rem %bin%\postie\postie.exe -host:192.168.1.211 -to:office@vdk.ellink.ru -from:scipio.nn@gmail.com -s:"teplo2granit new version" -file:history.txt -a:teplo.zip

:exit