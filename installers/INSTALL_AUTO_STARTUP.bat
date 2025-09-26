@echo off
echo Voice Shutdown Auto-Startup Installer
echo =====================================
echo.
echo This will install the Voice Shutdown service to start automatically when you log in.
echo.
pause

REM Check if running as Administrator
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo Requesting Administrator privileges...
    powershell -Command "Start-Process PowerShell -ArgumentList '-ExecutionPolicy Bypass -File \"%~dp0install_auto_startup.ps1\"' -Verb RunAs"
) else (
    echo Running PowerShell installer...
    powershell -ExecutionPolicy Bypass -File "%~dp0install_auto_startup.ps1"
)

echo.
pause