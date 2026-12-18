@echo off
cd /d "%~dp0"
py -3 gateway\launch.py
if errorlevel 1 pause
