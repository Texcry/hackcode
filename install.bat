@echo off
setlocal enabledelayedexpansion
title HackCode - installer

set "REPO=Texcry/HackCode"
set "EXE=HackCode.exe"
set "DEST=%LOCALAPPDATA%\HackCode"
set "URL=https://github.com/%REPO%/releases/latest/download/%EXE%"

echo ============================================================
echo    HackCode - local AI security auditor (Windows)
echo    For AUTHORIZED security testing ONLY.
echo ============================================================
echo.
echo Install folder: %DEST%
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
  echo [ERROR] Could not download %EXE%.
  echo Check your connection or open the releases page manually:
  echo   https://github.com/%REPO%/releases
  echo.
  pause
  exit /b 1
)

echo.
echo [2/3] Checking Ollama (local model engine)...
where ollama >nul 2>nul
if %errorlevel%==0 (
  echo   Ollama found - starting the service in the background.
  start "" ollama serve
) else (
  echo   [NOTE] Ollama is not installed.
  echo   HackCode still runs without models: simulation + static code scanner.
  echo   For full AI auditing install Ollama: https://ollama.com/download
  echo   then open "Models" in the app and click "Download all" -
  echo   HackCode downloads and wires them up automatically.
)

echo.
echo [3/3] Starting HackCode...
start "" "%DEST%\%EXE%"
echo.
echo Done. The console opens in your browser: http://127.0.0.1:8777
echo (If it does not open, visit that address manually.)
timeout /t 4 >nul
endlocal
