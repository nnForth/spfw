@echo off
call spw stat.f
rem stat.exe -q -log-path \\ms\e$\win\eserv2\log -month 9 -from 28 -to 28 -xu base1s -xu *@* -xu flint -user-table2
rem stat.exe -log-path . -from 3 -to 3 -xu base1s -xu *@* -xu flint -user-table -day-table -hour-table -total-table
stat.exe -q -xu "postmaster@evkon.pskov.ru" -log-path E:\tmp\log -month 11 -from 01 -to 29 -sites-table
