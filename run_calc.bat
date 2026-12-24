@echo off
wsl chmod +x ./calc
wsl ./calc
echo %ERRORLEVEL%
pause