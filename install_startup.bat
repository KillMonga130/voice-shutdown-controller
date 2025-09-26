@echo off
echo Installing Voice Shutdown Controller with Startup Support...
echo.

REM Check if running as Administrator
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo ERROR: This script must be run as Administrator
    echo Right-click this file and select "Run as administrator"
    pause
    exit /b 1
)

REM Check if Python is installed
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Python is not installed or not in PATH
    echo Please install Python from https://www.python.org/downloads/
    pause
    exit /b 1
)

echo Python found. Installing required packages...
echo.

REM Install pip packages
pip install speechrecognition==3.10.0
pip install pyaudio==0.2.11
pip install win10toast==0.9

if %errorlevel% neq 0 (
    echo.
    echo WARNING: Some packages failed to install. Trying alternative methods...
    echo.
    
    REM Try installing PyAudio from wheel
    pip install https://github.com/intxcc/pyaudio_portaudio/releases/download/v19.7.0/PyAudio-0.2.11-cp39-cp39-win_amd64.whl
)

REM Create program data directory
echo Creating program directory...
if not exist "C:\ProgramData\VoiceShutdown" mkdir "C:\ProgramData\VoiceShutdown"

REM Copy files to program directory
echo Copying program files...
copy "%~dp0voice_shutdown_startup.py" "C:\ProgramData\VoiceShutdown\" >nul
copy "%~dp0voice_shutdown.py" "C:\ProgramData\VoiceShutdown\" >nul

REM Create startup task
echo Creating startup task...
schtasks /delete /tn "VoiceShutdownService" /f >nul 2>&1

schtasks /create /tn "VoiceShutdownService" /tr "python \"C:\ProgramData\VoiceShutdown\voice_shutdown_startup.py\"" /sc onlogon /ru "%USERNAME%" /rl highest /f

if %errorlevel% neq 0 (
    echo WARNING: Failed to create startup task. You can manually add the program to startup.
) else (
    echo ✅ Startup task created successfully!
)

REM Create desktop shortcut for manual control
echo Creating desktop shortcuts...
powershell -Command "$WshShell = New-Object -comObject WScript.Shell; $Shortcut = $WshShell.CreateShortcut('%USERPROFILE%\Desktop\Voice Shutdown (Manual).lnk'); $Shortcut.TargetPath = 'python'; $Shortcut.Arguments = 'C:\ProgramData\VoiceShutdown\voice_shutdown.py'; $Shortcut.WorkingDirectory = 'C:\ProgramData\VoiceShutdown'; $Shortcut.Save()"

REM Create shortcut to disable startup
powershell -Command "$WshShell = New-Object -comObject WScript.Shell; $Shortcut = $WshShell.CreateShortcut('%USERPROFILE%\Desktop\Disable Voice Shutdown.lnk'); $Shortcut.TargetPath = 'schtasks'; $Shortcut.Arguments = '/delete /tn VoiceShutdownService /f'; $Shortcut.WorkingDirectory = 'C:\Windows\System32'; $Shortcut.Save()"

echo.
echo ✅ Installation complete!
echo.
echo The voice shutdown program will now start automatically when you log in.
echo.
echo Created desktop shortcuts:
echo • "Voice Shutdown (Manual)" - Run the program manually
echo • "Disable Voice Shutdown" - Remove from startup
echo.
echo Voice Commands:
echo • "shutdown computer" / "power off" - Shutdown PC
echo • "stop voice shutdown" - Stop the service
echo.
echo Logs are saved to: C:\ProgramData\VoiceShutdown\voice_shutdown_startup.log
echo.
echo Restart your computer to activate automatic startup, or run manually now?
echo.
choice /c YN /m "Start the voice service now (Y/N)"
if errorlevel 2 goto :end
if errorlevel 1 goto :start

:start
echo Starting voice service...
start python "C:\ProgramData\VoiceShutdown\voice_shutdown_startup.py"
echo Service started! Check the system tray for notifications.

:end
echo.
pause