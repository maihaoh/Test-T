@echo off
setlocal EnableExtensions
if /I "%~1"=="__RUN" goto :RUN
start "NOVALAB V8.1.0 Backend" cmd.exe /k call "%~f0" __RUN
exit /b 0

:RUN
title NOVALAB V8.1.0 - MT5 Local Account Backend (persistent console)
set "APPDIR=%~dp0backend"
echo.
echo ================================================
echo   NOVALAB V8.1.0 - DEMO TRADE / LIVE READ-ONLY BACKEND
 echo  Auto trading always starts STOPPED.
echo ================================================
if not exist "%APPDIR%\app.py" (
 echo [ERROR] backend\app.py not found.
 goto :FAILED
)
cd /d "%APPDIR%"
set "PORT_PID="
for /f %%I in ('powershell -NoProfile -Command "(Get-NetTCPConnection -LocalPort 8000 -State Listen -ErrorAction SilentlyContinue ^| Select-Object -First 1 -ExpandProperty OwningProcess)"') do set "PORT_PID=%%I"
if defined PORT_PID (
 echo [ERROR] Port 8000 occupied by PID %PORT_PID%.
 echo [ERROR] Stop the previous backend FIRST. Never run two engine versions.
 goto :FAILED
)
set "PYTHON_CMD=python"
where py >nul 2>nul
if not errorlevel 1 (
 py -3.12 -V >nul 2>nul
 if not errorlevel 1 (set "PYTHON_CMD=py -3.12") else (
  py -3.11 -V >nul 2>nul
  if not errorlevel 1 set "PYTHON_CMD=py -3.11"
 )
)
%PYTHON_CMD% -V
if errorlevel 1 (
 echo [ERROR] Install 64-bit Python 3.12 with Add to PATH.
 goto :FAILED
)
if not exist ".venv\Scripts\python.exe" (
 echo [INFO] Creating Python environment...
 %PYTHON_CMD% -m venv ".venv"
 if errorlevel 1 goto :ERROR
)
echo [INFO] Checking backend dependencies...
".venv\Scripts\python.exe" -c "import MetaTrader5, fastapi, uvicorn" >nul 2>nul
if errorlevel 1 (
 echo [SETUP] Installing missing backend dependencies. This may take a while.
 ".venv\Scripts\python.exe" -m pip install --disable-pip-version-check -r requirements.txt
 if errorlevel 1 goto :ERROR
)
".venv\Scripts\python.exe" -c "import MetaTrader5, fastapi, uvicorn; print('Backend dependencies OK')"
if errorlevel 1 goto :ERROR
echo [INFO] Open Windows MT5. Demo orders are supported; LIVE account information is VIEW ONLY.
echo [INFO] Starting http://127.0.0.1:8000
".venv\Scripts\python.exe" -m uvicorn app:app --host 127.0.0.1 --port 8000 --workers 1
if errorlevel 1 goto :ERROR
echo [INFO] Backend stopped.
goto :END
:ERROR
echo [ERROR] Backend failed. Screenshot the text above.
:FAILED
if defined NOVALAB_LAUNCH_FAILURE echo failed>"%NOVALAB_LAUNCH_FAILURE%"
:END
echo.
echo [INFO] This window stays open. Type exit to close it.
exit /b 0
