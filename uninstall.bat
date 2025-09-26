@echo off
echo Uninstalling Voice Shutdown Controller...
echo.

REM Check if running as Administrator
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo ERROR: This script must be run as Administrator
    echo Right-click this file and select "Run as administrator"
    pause
    exit /b 1
)

REM Remove startup task
echo Removing startup task...
schtasks /delete /tn "VoiceShutdownService" /f >nul 2>&1
if %errorlevel% equ 0 (
    echo ✅ Startup task removed
) else (
    echo ⚠️  No startup task found or already removed
)

REM Kill any running instances
echo Stopping any running instances...
taskkill /f /im python.exe /fi "WINDOWTITLE eq voice_shutdown*" >nul 2>&1

REM Remove desktop shortcuts
echo Removing desktop shortcuts...
del "%USERPROFILE%\Desktop\Voice Shutdown (Manual).lnk" >nul 2>&1
del "%USERPROFILE%\Desktop\Disable Voice Shutdown.lnk" >nul 2>&1

REM Remove program files (optional)
choice /c YN /m "Remove program files from C:\ProgramData\VoiceShutdown (Y/N)"
if errorlevel 1 (
    if exist "C:\ProgramData\VoiceShutdown" (
        rmdir /s /q "C:\ProgramData\VoiceShutdown"
        echo ✅ Program files removed
    )
)

echo.
echo ✅ Voice Shutdown Controller has been uninstalled!
echo The program will no longer start automatically.
echo.
pause