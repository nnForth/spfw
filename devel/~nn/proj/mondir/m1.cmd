@echo off
call ver.cmd
SET PROG=mondir
set SPForthProject=debug
%HOME%\src\spfw\spf385w.exe mondir.f
IF "%COMPUTERNAME%"=="N2" GOTO N2
%PROG% -i \\ms\q\tmp -g "+,!,-" -l "%%YYYY%%-%%MM%%-%%DD%% %%hh%%:%%mm%%:%%ss%% [%%LOG-FLAG%%] %%LOG-DF%% %%CUR-PATH%%"
GOTO exit
:N2
%PROG% -ncd -i c:\users\nemtsev\download 
:exit