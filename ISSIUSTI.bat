@echo off
rem Issiuncia tavo pakeitimus kitam. Unreal gali likti atidarytas, bet pirma jame issaugok (Ctrl+Shift+S).
setlocal
cd /d "%~dp0"
set "DV=%USERPROFILE%\.diversion\bin\dv.exe"
if not exist "%DV%" (echo Truksta Diversion: diversion.dev & pause & exit /b 1)
"%DV%" commit -a -m "Pakeitimai %DATE% %TIME:~0,5%"
if errorlevel 1 (echo. & echo NEISSIUSTA. Jei parasyta "conflicts", abu pakeitet ta pati faila: nieko nedingo, parodyk si langa savo AI. Jei nera ka siusti, viskas gerai. & pause & exit /b 1)
echo Issiusta.
"%SystemRoot%\System32\timeout.exe" /t 4 >nul
exit /b 0
