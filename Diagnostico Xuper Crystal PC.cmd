@echo off
title Xuper Crystal PC - modo diagnostico
echo Arrancando Xuper Crystal PC en modo visible...
echo.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0XuperCrystal.ps1" -KeepConsole
pause
