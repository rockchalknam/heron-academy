@echo off
title Quaver: Heron Edition Launcher
REM ============================================================
REM  Quaver: Heron Edition launcher for VRMS VGD
REM  Built on Quaver (quavergame.com), standalone build by Adri
REM  Copies the game from the shared drive to this laptop,
REM  then opens it. Only new or changed files get copied, so
REM  after the first run it starts fast and keeps scores.
REM ============================================================

REM Shared drive folder with the game
set "SHARE=\\FILESERVER\student$\VRMS\VRMS Tech\Nguyen\QuaverHeronEdition"

set "LOCAL=%LOCALAPPDATA%\QuaverHeronEdition"
set "OLDLOCAL=%LOCALAPPDATA%\HeronKeys"

if not exist "%SHARE%\Quaver.exe" (
  echo.
  echo  Can't find Quaver: Heron Edition on the shared drive.
  echo  Looked in: %SHARE%
  echo  Tell Mr. Nguyen!
  echo.
  pause
  exit /b 1
)

REM Move last version's folder over so students keep their scores
if exist "%OLDLOCAL%\Quaver.exe" if not exist "%LOCAL%" (
  move "%OLDLOCAL%" "%LOCAL%" >nul
)

echo.
echo  Getting Quaver: Heron Edition ready... (first time takes a minute)
echo.

REM /E  = include subfolders
REM /XO = skip files older than the laptop's copy
REM /XF = never copy over each student's own scores, settings, or logs,
REM       and never copy launcher files (this one could be overwritten
REM       while it's running, which breaks it)
REM /XD = never copy replays or logs from the share
robocopy "%SHARE%" "%LOCAL%" /E /XO /XF quaver.db quaver.cfg *.log *.bat /XD Logs r /NFL /NDL /NJH /NJS /NP /R:1 /W:1 >nul

REM First run only: give new students Mr. N's starting settings (keys, etc.)
if not exist "%LOCAL%\quaver.cfg" if exist "%SHARE%\quaver.cfg" (
  copy /Y "%SHARE%\quaver.cfg" "%LOCAL%\quaver.cfg" >nul
)

if not exist "%LOCAL%\Quaver.exe" (
  echo  Copy didn't finish. Try again or tell Mr. Nguyen.
  pause
  exit /b 1
)

REM Students download this file from Flock. Save a copy on the laptop,
REM then make a desktop shortcut to that copy (gets new songs too),
REM remove the old HeronKeys shortcut, and clear the "downloaded from
REM the internet" flag so Windows doesn't warn every time.
if /I not "%~f0"=="%LOCAL%\Play_QuaverHeronEdition.bat" (
  copy /Y "%~f0" "%LOCAL%\Play_QuaverHeronEdition.bat" >nul
)
powershell -NoProfile -ExecutionPolicy Bypass -Command "Unblock-File -LiteralPath '%LOCAL%\Play_QuaverHeronEdition.bat' -ErrorAction SilentlyContinue; $d=[Environment]::GetFolderPath('Desktop'); Remove-Item (Join-Path $d 'HeronKeys.lnk') -ErrorAction SilentlyContinue; $s=(New-Object -ComObject WScript.Shell).CreateShortcut((Join-Path $d 'Quaver Heron Edition.lnk')); $s.TargetPath='%LOCAL%\Play_QuaverHeronEdition.bat'; $s.WorkingDirectory='%LOCAL%'; $s.IconLocation='%LOCAL%\Quaver.exe,0'; $s.Save()" >nul 2>&1

start "" /D "%LOCAL%" "%LOCAL%\Quaver.exe"
exit /b 0
