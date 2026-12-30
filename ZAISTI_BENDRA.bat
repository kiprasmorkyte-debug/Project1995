@echo off
rem Bendras projektas: 1) gauna kito pakeitimus, 2) atidaro Unreal, 3) uzdarius Unreal issiuncia tavo pakeitimus.
setlocal
cd /d "%~dp0"
set "PS=powershell -NoProfile -Command"
set "DV=%USERPROFILE%\.diversion\bin\dv.exe"
if not exist "%DV%" (echo Truksta Diversion: diversion.dev & goto stop)
%PS% "$d=(Get-Location).Path; if(Get-CimInstance Win32_Process -Filter \"Name='UnrealEditor.exe'\" | Where-Object { $_.CommandLine -and $_.CommandLine.Replace('/','\').ToLower().Contains($d.ToLower()+'\') -and -not (Get-Process -Id $_.ProcessId -ErrorAction SilentlyContinue).HasExited }){exit 1}"
if errorlevel 1 (echo Sis projektas jau atidarytas Unreal. & goto stop)
echo Gaunu kito pakeitimus...
"%DV%" update
if errorlevel 1 (echo Nepavyko gauti. Parodyk si langa savo AI. & goto stop)
for /f "usebackq delims=" %%i in (`%PS% "$d=(Get-ItemProperty 'HKCU:\SOFTWARE\Epic Games\Unreal Engine\Builds' -ErrorAction SilentlyContinue).'5.9'; if(-not $d){$d=(Get-ItemProperty 'HKLM:\SOFTWARE\EpicGames\Unreal Engine\5.9' -ErrorAction SilentlyContinue).InstalledDirectory}; if(-not $d){$f=$env:ProgramData+'\Epic\UnrealEngineLauncher\LauncherInstalled.dat'; if(Test-Path $f){$d=((Get-Content -Raw $f | ConvertFrom-Json).InstallationList | Where-Object AppName -eq 'UE_5.9').InstallLocation}}; $d"`) do set "UE=%%i"
if not exist "%UE%\Engine\Binaries\Win64\UnrealEditor.exe" (echo Nerandu Unreal Engine 5.9. & goto stop)
echo.
echo Atidarau Unreal. SIO LANGO NEUZDARYK: kai uzdarysi Unreal, jis issius tavo pakeitimus.
start "" /wait "%UE%\Engine\Binaries\Win64\UnrealEditor.exe" "%~dp0Project1995.uproject" /Game/Project1995/Maps/L_P95_KvartalasAnime -nosplash
call "%~dp0ISSIUSTI.bat"
exit /b
:stop
pause
exit /b 1
