@echo off
rem Issiuncia tavo pakeitimus kitam. Unreal gali likti atidarytas, bet pirma jame issaugok (Ctrl+Shift+S).
setlocal
cd /d "%~dp0"
set "DV=%USERPROFILE%\.diversion\bin\dv.exe"
if not exist "%DV%" (echo Truksta Diversion: diversion.dev & pause & exit /b 1)
"%DV%" commit -a -m "Pakeitimai %DATE% %TIME:~0,5%"
if errorlevel 1 (echo. & echo Jei virs parasyta, kad nera pakeitimu, viskas gerai. Kitaip parodyk si langa savo AI. & pause & exit /b 1)
echo Issiusta.
timeout /t 4 >nul
exit /b 0
