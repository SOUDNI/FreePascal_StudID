@echo off
setlocal
cd /d "%~dp0"
set "FPC=fpc.exe"
where fpc.exe >nul 2>nul
if errorlevel 1 set "FPC=C:\FPC\3.2.2\bin\i386-Win32\fpc.exe"
"%FPC%" -B -WG Dijoska.lpr
if errorlevel 1 (
  echo.
  echo Compilation impossible. Verifiez Free Pascal ou le chemin dans compiler.bat.
  exit /b 1
)
exit /b 0
