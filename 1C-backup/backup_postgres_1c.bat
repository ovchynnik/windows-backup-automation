@echo off
setlocal
powershell.exe -NoProfile -File "%~dp0backup.ps1" %*
exit /b %errorlevel%
