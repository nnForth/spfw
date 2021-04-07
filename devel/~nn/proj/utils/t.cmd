@echo off
call spw del-lf.f
copy /y E:\tmp\doc2.csv E:\tmp\doc.csv
del-lf.exe -f E:\tmp\doc.csv