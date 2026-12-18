@echo off
setlocal
cd /d "%~dp0backend"
if not exist ".venv\Scripts\python.exe" (
 echo Run START_ALL.bat once to install Python, then run this installer again.
 pause
 exit /b 1
)
".venv\Scripts\python.exe" -m pip install --only-binary=llama-cpp-python --extra-index-url https://abetlen.github.io/llama-cpp-python/whl/cpu llama-cpp-python
if errorlevel 1 goto :failed
".venv\Scripts\python.exe" install_model.py
if errorlevel 1 goto :failed
echo Local AI is ready. Open Aster Guide.
pause
exit /b 0
:failed
echo Installation failed. Read the error above. The offline rule guide remains available.
pause
exit /b 1
