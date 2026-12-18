@echo off
setlocal EnableExtensions
if /I "%~1"=="__RUN" goto :RUN
start "NOVALAB V8.1.0 Frontend" cmd.exe /k call "%~f0" __RUN
exit /b 0

:RUN
title NOVALAB V8.1.0 - Frontend (persistent console)
set "APPDIR=%~dp0frontend"
echo.
echo ================================================
echo   NOVALAB V8.1.0 - FRONTEND
echo   This window stays open even if startup fails.
echo ================================================
if not exist "%APPDIR%\package.json" (
 echo [ERROR] frontend\package.json not found.
 goto :END
)
cd /d "%APPDIR%"
where node >nul 2>nul
if errorlevel 1 (
 echo [ERROR] Node.js not found. Install Node.js 22.12+ LTS.
 goto :END
)
where npm >nul 2>nul
if errorlevel 1 (
 echo [ERROR] npm not found. Install Node.js 22.12+ LTS.
 goto :END
)
set "PORT_PID="
for /f %%I in ('powershell -NoProfile -Command "(Get-NetTCPConnection -LocalPort 5173 -State Listen -ErrorAction SilentlyContinue ^| Select-Object -First 1 -ExpandProperty OwningProcess)"') do set "PORT_PID=%%I"
if defined PORT_PID (
 echo [INFO] Port 5173 is already running, PID %PORT_PID%.
 echo [INFO] Open http://127.0.0.1:5173 .
 echo [INFO] Stop the old frontend console before starting a new copy.
 goto :END
)
node --version
call npm --version
if errorlevel 1 goto :ERROR
fc /b package-lock.json node_modules\.novalab-lock >nul 2>nul
if errorlevel 1 (
 echo [SETUP] Installing frontend dependencies. Internet connection required.
 call npm ci --no-audit --no-fund
 if errorlevel 1 goto :ERROR
 copy /y package-lock.json node_modules\.novalab-lock >nul
)
echo.
echo [RUNNING] Starting frontend at http://127.0.0.1:5173
call npm run dev -- --strictPort
if errorlevel 1 goto :ERROR
echo [INFO] Frontend stopped.
goto :END
:ERROR
echo [ERROR] Frontend failed. Screenshot the text above for debugging.
:END
echo.
echo [INFO] This window stays open. Type exit to close it.
exit /b 0
