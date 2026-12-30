@echo off
rem Bendras projektas: 1) gauna kito pakeitimus, 2) atidaro Unreal, 3) uzdarius Unreal issiuncia tavo pakeitimus.
rem Tik gauti ir issiusti, neatidarant Unreal: ZAISTI_BENDRA.bat tik
setlocal
cd /d "%~dp0"
set "GIT_MERGE_AUTOEDIT=no"
set "PS=powershell -NoProfile -Command"
where git >nul 2>&1 || (echo Truksta Git: git-scm.com & goto stop)
git lfs version >nul 2>&1 || (echo Truksta Git LFS: git-lfs.com & goto stop)
if exist ".git\MERGE_HEAD" (echo Liko nebaigtas sujungimas. Parodyk si langa savo AI. & goto stop)
git config user.name >nul || call :vardas
%PS% "$d=(Get-Location).Path; if(Get-CimInstance Win32_Process -Filter \"Name='UnrealEditor.exe'\" | Where-Object { $_.CommandLine -and $_.CommandLine.Replace('/','\').ToLower().Contains($d.ToLower()+'\') -and -not (Get-Process -Id $_.ProcessId -ErrorAction SilentlyContinue).HasExited }){exit 1}"
if errorlevel 1 (echo Sis projektas jau atidarytas Unreal. Issaugok, uzdaryk Unreal ir paleisk dar karta. & goto stop)

call :sinchronizuoti || goto stop
if /i "%~1"=="tik" (echo Baigta. & exit /b 0)

for /f "usebackq delims=" %%i in (`%PS% "$d=(Get-ItemProperty 'HKLM:\SOFTWARE\EpicGames\Unreal Engine\5.9' -ErrorAction SilentlyContinue).InstalledDirectory; if(-not $d){$f=$env:ProgramData+'\Epic\UnrealEngineLauncher\LauncherInstalled.dat'; if(Test-Path $f){$d=((Get-Content -Raw $f ^| ConvertFrom-Json).InstallationList ^| Where-Object AppName -eq 'UE_5.9').InstallLocation}}; $d"`) do set "UE=%%i"
if not exist "%UE%\Engine\Binaries\Win64\UnrealEditor.exe" (echo Nerandu Unreal Engine 5.9. & goto stop)
echo.
echo Atidarau Unreal. SIO LANGO NEUZDARYK: kai uzdarysi Unreal, jis issius tavo pakeitimus.
start "" /wait "%UE%\Engine\Binaries\Win64\UnrealEditor.exe" "%~dp0Project1995.uproject" /Game/Project1995/Maps/L_P95_KvartalasAnime -nosplash
call :sinchronizuoti || goto stop
echo Baigta. Tavo pakeitimai issiusti.
timeout /t 5 >nul
exit /b 0

:sinchronizuoti
echo Issaugau tavo pakeitimus...
git add -A || exit /b 1
git diff --cached --quiet || git commit -q -m "Pakeitimai %DATE% %TIME:~0,5%" || exit /b 1
echo Gaunu kito pakeitimus...
git fetch -q origin main || (echo Neprisijungiau prie GitHub. Tavo pakeitimai issaugoti kompiuteryje, bet NEISSIUSTI. & exit /b 1)
for /f "delims=" %%i in ('git log --format^="  %%an: %%s" HEAD..origin/main') do echo %%i
git merge -q --no-edit origin/main >nul 2>&1 || goto sutapo
echo Issiunciu...
git push -q origin HEAD:main || (echo NEISSIUSTA. Paleisk dar karta; jei kartojasi, parodyk si langa savo AI. & exit /b 1)
exit /b 0

:sutapo
echo.
echo ABU PAKEITET TA PATI FAILA. Nieko nedingo, bet reikia pasirinkti, kurio palikti:
git diff --name-only --diff-filter=U
git merge --abort
echo Parodyk si langa savo AI.
exit /b 1

:vardas
set /p "V=Tavo vardas: "
git config user.name "%V%"
git config user.email "komanda@project1995.invalid"
exit /b 0

:stop
pause
exit /b 1
