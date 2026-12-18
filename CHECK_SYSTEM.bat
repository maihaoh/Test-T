@echo off
setlocal
cd /d "%~dp0"
echo ================= NOVALAB V8.1.0 =================
echo Checking Windows setup; no trading orders will be sent.
echo --------------------------------------------------
where node
node --version
where npm
call npm --version
where py
py -3.12 -V
where python
python -V
echo.
echo Ports in use:
powershell -NoProfile -Command "Get-NetTCPConnection -LocalPort 8000,5173 -State Listen -ErrorAction SilentlyContinue | Select-Object LocalPort,OwningProcess"
echo.
echo Check that your MT5 terminal is logged in to a DEMO account.
echo This script does not delete anything.
pause
