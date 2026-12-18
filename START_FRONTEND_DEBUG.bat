@echo off
setlocal EnableExtensions
if /I "%~1"=="__RUN" goto :RUN
start "NOVALAB Frontend - Debug Console" cmd.exe /k call "%~f0" __RUN
exit /b 0

:RUN
title NOVALAB V8.1.0 - Frontend Debug Console
echo.
echo ============================================================
echo   NOVALAB V8.1.0 - FRONTEND DIAGNOSTICS
 echo   This window will stay open even when startup fails.
echo ============================================================
echo.
set "APPDIR=%~dp0frontend"
if not exist "%APPDIR%\package.json" (
  echo [ERROR] frontend\package.json not found.
  echo Put this BAT file in the same folder as START_BACKEND.bat
  echo and the frontend folder. Extract the ZIP first.
  goto :FAIL
)
cd /d "%APPDIR%"
if errorlevel 1 (
  echo [ERROR] Unable to enter frontend folder: "%APPDIR%"
  goto :FAIL
)
echo [INFO] Working folder: %CD%
echo.
where node
if errorlevel 1 (
  echo [ERROR] Node.js not found. Install Node.js 22.12+ LTS and reopen this window.
  goto :FAIL
)
where npm
if errorlevel 1 (
  echo [ERROR] npm not found. Install Node.js 22.12+ LTS and reopen this window.
  goto :FAIL
)
echo.
node --version
call npm --version
if errorlevel 1 goto :FAIL
fc /b package-lock.json node_modules\.novalab-lock >nul 2>nul
if errorlevel 1 (
  echo.
  echo [INFO] Installing frontend dependencies - first run may take time...
  call npm ci --no-audit --no-fund
  if errorlevel 1 goto :FAIL
  copy /y package-lock.json node_modules\.novalab-lock >nul
)
echo.
echo [INFO] Starting Vite on http://127.0.0.1:5173
echo [INFO] Keep this window open while using NOVALAB.
call npm run dev -- --strictPort
if errorlevel 1 goto :FAIL
echo [INFO] Vite process stopped.
goto :END
:FAIL
echo.
echo [ERROR] Frontend start failed. Copy or screenshot the error above.
echo [INFO] Common causes: missing Node.js, npm install failure, or port 5173 in use.
:END
echo.
echo [INFO] Console intentionally stays open. Type exit to close it.
exit /b 0
