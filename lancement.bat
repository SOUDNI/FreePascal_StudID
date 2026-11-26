@echo off
cd /d "%~dp0"
start "" conhost.exe cmd /k "mode con: cols=100 lines=42 & Dijoska.exe"