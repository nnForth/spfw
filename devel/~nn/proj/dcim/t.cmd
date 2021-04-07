@echo off
call m.cmd
rem dcim.exe -i C:\HOME\Videos\Camera -o C:\HOME\Videos\Camera\%%fYYYY%%\%%fMM%% -m *.MP4 -de -move
rem dcim.exe -i F:\DCIM -o C:\HOME\Pictures -m *.jpeg,*.jpg,*.dng -de -d -y -t
dcim.exe -i G:\PRIVATE\M4ROOT\CLIP -o C:\HOME\Videos\Camera -y -d -m *.mp4 -on "%%fYYYY%%%%fMM%%%%fDD%%-%%fhh%%%%fmm%%%%fss%%.%%fEXT%%" 