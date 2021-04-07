@echo off
call ver.cmd
SET PROG=tele2granit
del %PROG%.exe
%HOME%\src\spfw\spf385w.exe tele.f

if not exist %PROG%.exe goto exit

copy %PROG%.exe %PROG%.ex_

del %PROG%.zip
zip %PROG%.zip %PROG%.ex_

%bin%\postie\postie.exe -host:mail.pskov.ru -to:office@vdk.ellink.ru -from:scipio.nn@gmail.com -s:"%PROG% new version" -file:history.txt -a:%PROG%.zip

:exit