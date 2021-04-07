@echo off
call ver.cmd
SET PROG=mondir
del %PROG%.exe
%HOME%\src\spfw\spf385w.exe mondir.f

if not exist %PROG%.exe goto exit

rem copy %PROG%.exe %PROG%.ex_

del %PROG%.zip
zip %PROG%.zip %PROG%.exe readme.txt readme.rus.txt history.txt
cp %PROG%.zip %HOME%\src\versions\%PROG%%VER%.zip


set FTPPUT="%WIN%\NcFTP\ncftpput.exe"
if not exist %FTPPUT% echo %FTPPUT% does not exist
%HOME%\src\cron\nncrond.exe S" Заливать %PROG%.zip на фтп?" QUERY HALT
IF %ERRORLEVEL%==0 goto exit
echo put to server

%FTPPUT% -u nncron38 -p %NNFTP% ftp.nncron.ru htdocs/download %PROG%.zip


rem %bin%\postie\postie.exe -host:mail.pskov.ru -to:office@vdk.ellink.ru -from:scipio.nn@gmail.com -s:"%PROG% new version" -file:history.txt -a:%PROG%.zip

:exit