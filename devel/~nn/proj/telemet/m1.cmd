@echo off
call ver.cmd
SET PROG=tele2granit
set SPForthProject=debug
%HOME%\src\spfw\spf385w.exe tele.f
%PROG%