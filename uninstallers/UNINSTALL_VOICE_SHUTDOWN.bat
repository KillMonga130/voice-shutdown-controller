@echo off
title Voice Shutdown - Complete Uninstaller
color 0C

echo.
echo  ╔══════════════════════════════════════════════╗
echo  ║        Voice Shutdown - UNINSTALLER         ║
echo  ║                                              ║
echo  ║    This will completely remove Voice         ║
echo  ║    Shutdown from your system                 ║
echo  ╚══════════════════════════════════════════════╝
echo.
echo WARNING: This will remove ALL traces of Voice Shutdown:
echo.
echo   • Stop running processes
echo   • Remove from startup
echo   • Delete all files
echo   • Remove shortcuts
echo   • Clean registry
echo.

pause
echo.

REM Check if running as Administrator
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo Requesting Administrator privileges for complete removal...
    echo.
    powershell -Command "Start-Process PowerShell -ArgumentList '-ExecutionPolicy Bypass -File \"%~dp0uninstall_voice_shutdown.ps1\"' -Verb RunAs"
    echo.
    echo If UAC prompt appeared, the uninstaller is running in the new window.
    echo You can close this window.
    pause
) else (
    echo Running PowerShell uninstaller...
    powershell -ExecutionPolicy Bypass -File "%~dp0uninstall_voice_shutdown.ps1"
)

echo.
echo Uninstaller finished.
pause