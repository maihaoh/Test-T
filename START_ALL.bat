@echo off
setlocal EnableExtensions
cd /d "%~dp0"
title NOVALAB V8.1.0 - Launcher
echo =============================================
echo   NOVALAB V8.1.0 - START ALL
echo =============================================
echo Starting the backend first. Initial dependency setup may take a few minutes.
if not exist "%~dp0backend\app.py" (
  echo [ERROR] backend\app.py was not found.
  pause
  exit /b 1
)
if not exist "%~dp0frontend\package.json" (
  echo [ERROR] frontend\package.json was not found.
  pause
  exit /b 1
)
set "NOVALAB_LAUNCH_FAILURE=%TEMP%\novalab-start-%RANDOM%-%RANDOM%.txt"
call "%~dp0START_BACKEND.bat"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0WAIT_BACKEND.ps1" -FailureFile "%NOVALAB_LAUNCH_FAILURE%"
set "NOVALAB_START_RESULT=%ERRORLEVEL%"
if exist "%NOVALAB_LAUNCH_FAILURE%" del "%NOVALAB_LAUNCH_FAILURE%" >nul 2>nul
if not "%NOVALAB_START_RESULT%"=="0" (
  echo [INFO] Frontend startup was skipped. Check the NOVALAB Backend window.
  pause
  exit /b 1
)
if exist "%~dp0frontend\dist\index.html" (
  echo Opening the bundled dashboard. Keep the backend window open.
  start "" "http://127.0.0.1:8000/"
  exit /b 0
)
call "%~dp0START_FRONTEND.bat"
echo.
echo Backend should show: Uvicorn running on http://127.0.0.1:8000
echo Frontend should show: VITE ready, local http://127.0.0.1:5173
echo The launcher window now closes. The two servers remain open.
exit /b 0
