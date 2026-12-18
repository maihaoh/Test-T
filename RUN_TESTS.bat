@echo off
setlocal
cd /d "%~dp0"
if not exist "backend\.venv\Scripts\python.exe" (
    echo Run START_BACKEND.bat once to set up the Python environment.
    pause
    exit /b 1
)
echo Running offline safety and simulated-broker tests...
"backend\.venv\Scripts\python.exe" -m pip install -r backend\requirements-dev.txt
if errorlevel 1 goto :failed
"backend\.venv\Scripts\python.exe" -m pytest -q tests
if errorlevel 1 goto :failed
echo.
echo Tests passed. This does NOT verify Windows MT5 Demo order execution.
pause
exit /b 0
:failed
echo Tests failed. DO NOT enable auto trading until resolved.
pause
exit /b 1
