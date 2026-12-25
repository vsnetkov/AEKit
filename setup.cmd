@echo off
setlocal DisableDelayedExpansion
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -File "%~dp0setup.ps1"
set "AEKIT_EXIT=%ERRORLEVEL%"
echo.
pause
exit /b %AEKIT_EXIT%
