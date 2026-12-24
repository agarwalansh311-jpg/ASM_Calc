@echo off
wsl chmod +x ./calc
wsl ./calc
echo exit code: 
echo %ERRORLEVEL%
pause