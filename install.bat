@echo off
setlocal enabledelayedexpansion
title HackCode - installer

set "REPO=Texcry/HackCode"
set "EXE=HackCode.exe"
set "DEST=%LOCALAPPDATA%\HackCode"
set "URL=https://github.com/%REPO%/releases/latest/download/%EXE%"
set "MINRAM=8"
set "MINDISK=5"
set "OLLAMA=%LOCALAPPDATA%\Programs\Ollama\ollama.exe"

echo ============================================================
echo    HackCode - local AI security auditor (Windows)
echo    For AUTHORIZED security testing ONLY.
echo ============================================================
echo.
echo Minimum requirements:
echo    - Windows 10/11, 64-bit
echo    - RAM %MINRAM% GB, free disk %MINDISK% GB
echo    Recommended (full AI): NVIDIA GPU 16+ GB VRAM, 32 GB RAM, ~80 GB disk.
echo.

REM ---- require 64-bit Windows ----
if /i "%PROCESSOR_ARCHITECTURE%"=="x86" if not defined PROCESSOR_ARCHITEW6432 (
  echo [ERROR] 64-bit Windows is required. This PC is not supported.
  pause
  exit /b 1
)

REM ---- detect RAM and free disk ----
set "RAMGB=0"
set "DISKGB=0"
for /f "usebackq delims=" %%i in (`powershell -NoProfile -Command "[math]::Floor((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory/1GB)"`) do set "RAMGB=%%i"
for /f "usebackq delims=" %%i in (`powershell -NoProfile -Command "$d=$env:SystemDrive.TrimEnd(':'); [math]::Floor((Get-PSDrive $d).Free/1GB)"`) do set "DISKGB=%%i"
echo Detected: RAM %RAMGB% GB, free disk %DISKGB% GB on %SystemDrive%
echo.

set "BELOW="
if %RAMGB% LSS %MINRAM% set "BELOW=1"
if %DISKGB% LSS %MINDISK% set "BELOW=1"
if defined BELOW (
  echo [WARNING] This computer is BELOW the minimum requirements.
  echo HackCode may run only in limited mode: simulation + static code scanner.
  choice /C YN /M "Continue anyway"
  if errorlevel 2 (
    echo Cancelled.
    exit /b 1
  )
)

if not exist "%DEST%" mkdir "%DEST%"

echo.
echo [1/3] Downloading %EXE% from the latest release...
where curl >nul 2>nul
if %errorlevel%==0 (
  curl -L --fail -o "%DEST%\%EXE%" "%URL%"
) else (
  powershell -NoProfile -Command "try{Invoke-WebRequest -Uri '%URL%' -OutFile '%DEST%\%EXE%' -UseBasicParsing}catch{exit 1}"
)
if not exist "%DEST%\%EXE%" (
  echo.
  echo [ERROR] Could not download %EXE%. Open the releases page manually:
  echo   https://github.com/%REPO%/releases
  pause
  exit /b 1
)

echo.
echo [2/3] Checking the local AI engine (Ollama)...
set "HAVE_OLLAMA="
where ollama >nul 2>nul && set "HAVE_OLLAMA=1"
if not defined HAVE_OLLAMA if exist "%OLLAMA%" set "HAVE_OLLAMA=1"
if defined HAVE_OLLAMA (
  echo    Ollama is already installed.
) else (
  echo    Ollama not found - installing it automatically...
  set "DONE="
  where winget >nul 2>nul
  if !errorlevel!==0 (
    winget install --id Ollama.Ollama -e --silent --accept-source-agreements --accept-package-agreements
    if !errorlevel!==0 set "DONE=1"
  )
  if not defined DONE (
    echo    Downloading the Ollama installer...
    powershell -NoProfile -Command "try{Invoke-WebRequest -Uri 'https://ollama.com/download/OllamaSetup.exe' -OutFile '%TEMP%\OllamaSetup.exe' -UseBasicParsing}catch{exit 1}"
    if exist "%TEMP%\OllamaSetup.exe" (
      echo    Running the Ollama installer - please follow its prompts...
      start /wait "" "%TEMP%\OllamaSetup.exe"
    ) else (
      echo    [NOTE] Could not fetch Ollama automatically.
      echo    Install it later from https://ollama.com/download - HackCode still
      echo    runs without it ^(simulation + code scanner^).
    )
  )
)

REM ---- start the Ollama service (best effort) ----
where ollama >nul 2>nul && (start "" ollama serve) || (if exist "%OLLAMA%" start "" "%OLLAMA%" serve)

echo.
echo [3/3] Starting HackCode...
start "" "%DEST%\%EXE%"
echo.
echo Done. The console opens in your browser: http://127.0.0.1:8777
echo On first launch open "Models" and click "Download all" - HackCode downloads
echo and wires up the AI models for you.
timeout /t 5 >nul
endlocal
