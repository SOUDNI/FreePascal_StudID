@echo off
cd /d "%~dp0"
start "DIJOSKA" conhost.exe cmd /k "mode con: cols=120 lines=48 & Dijoska.exe"
