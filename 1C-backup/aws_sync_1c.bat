@echo off
setlocal
powershell.exe -NoProfile -File "%~dp0sync.ps1" %*
exit /b %errorlevel%
