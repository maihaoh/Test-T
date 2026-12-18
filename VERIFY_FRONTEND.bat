@echo off
setlocal EnableExtensions
if /I "%~1"=="__RUN" goto :RUN
start "NOVALAB V8.1.0 Frontend Build Test" cmd.exe /k call "%~f0" __RUN
exit /b 0
:RUN
cd /d "%~dp0frontend"
echo NOVALAB V8.1.0 - Frontend dependency installation and production build
echo Please keep the window open to read build errors.
where npm >nul 2>nul
if errorlevel 1 (
 echo [FAILED] npm not found. Install Node.js 22.12+ LTS first.
 goto :END
)
call npm ci --no-audit --no-fund
if errorlevel 1 (
 echo [FAILED] npm install failed. Check internet connectivity.
 goto :END
)
call npm run build
if errorlevel 1 (
 echo [FAILED] Frontend production build failed. Screenshot the error.
 goto :END
)
if not exist "dist\index.html" (
 echo [FAILED] Build reported success but dist\index.html is missing.
 goto :END
)
echo.
echo [PASSED] Frontend production build created frontend\dist\index.html
:END
echo Window remains open. Type exit when finished.
exit /b 0
