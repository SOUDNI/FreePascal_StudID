@echo off
cd /d "%~dp0"
call compiler.bat
if errorlevel 1 (
  pause
  exit /b 1
)
start "" "%~dp0Dijoska.exe"
