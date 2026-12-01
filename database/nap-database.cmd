@echo off
setlocal
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0nap-database.ps1" %*
set "napDatabaseExitCode=%ERRORLEVEL%"
pause
exit /b %napDatabaseExitCode%
