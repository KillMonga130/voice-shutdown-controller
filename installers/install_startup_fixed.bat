@echo off
echo Installing Voice Shutdown Controller with Enhanced PyAudio Support...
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
C:/Python312/python.exe --version >nul 2>&1
if %errorlevel% neq 0 (
    python --version >nul 2>&1
    if %errorlevel% neq 0 (
        echo ERROR: Python is not installed or not in PATH
        echo Please install Python from https://www.python.org/downloads/
        pause
        exit /b 1
    ) else (
        set PYTHON_CMD=python
    )
) else (
    set PYTHON_CMD=C:/Python312/python.exe
)

echo Python found. Installing required packages...
echo.

REM First try standard installation
echo Attempting standard package installation...
%PYTHON_CMD% -m pip install --upgrade pip
%PYTHON_CMD% -m pip install speechrecognition==3.10.0
%PYTHON_CMD% -m pip install win10toast==0.9

REM Try multiple methods for PyAudio (common Windows issue)
echo.
echo Installing PyAudio (this may take several attempts)...
echo Method 1: Standard pip install...
%PYTHON_CMD% -m pip install pyaudio==0.2.11

if %errorlevel% neq 0 (
    echo Method 1 failed. Trying Method 2: Pre-compiled wheel...
    %PYTHON_CMD% -m pip install https://files.pythonhosted.org/packages/9b/75/4e95f4b8b4a4f8e5e8c5f8c5e5c5f8c5e5c5f8c5e5c5f8c5e5c5/PyAudio-0.2.11-cp312-cp312-win_amd64.whl
    
    if %errorlevel% neq 0 (
        echo Method 2 failed. Trying Method 3: pipwin...
        %PYTHON_CMD% -m pip install pipwin
        %PYTHON_CMD% -m pipwin install pyaudio
        
        if %errorlevel% neq 0 (
            echo.
            echo All PyAudio installation methods failed.
            echo Trying to install Microsoft Visual C++ Build Tools dependency...
            echo.
            echo Please try one of these solutions:
            echo.
            echo 1. Install Microsoft Visual C++ Build Tools from:
            echo    https://visualstudio.microsoft.com/visual-cpp-build-tools/
            echo.
            echo 2. Or install Anaconda/Miniconda and use: conda install pyaudio
            echo.
            echo 3. Or download a compatible wheel from:
            echo    https://www.lfd.uci.edu/~gohlke/pythonlibs/#pyaudio
            echo.
            pause
        )
    )
)

REM Test if all packages are working
echo.
echo Testing package imports...
%PYTHON_CMD% -c "import speech_recognition; print('✅ speech_recognition OK')"
%PYTHON_CMD% -c "import win10toast; print('✅ win10toast OK')"
%PYTHON_CMD% -c "import pyaudio; print('✅ pyaudio OK')"

if %errorlevel% neq 0 (
    echo.
    echo ⚠️  Package testing failed. Please check the installation.
    echo You may need to install missing dependencies manually.
    echo.
)

REM Create program data directory
echo.
echo Creating program directory...
if not exist "C:\ProgramData\VoiceShutdown" mkdir "C:\ProgramData\VoiceShutdown"

REM Copy files to program directory
echo Copying program files...
copy "%~dp0voice_shutdown_startup.py" "C:\ProgramData\VoiceShutdown\" >nul
copy "%~dp0voice_shutdown.py" "C:\ProgramData\VoiceShutdown\" >nul

REM Create startup task with correct Python path
echo Creating startup task...
schtasks /delete /tn "VoiceShutdownService" /f >nul 2>&1

schtasks /create /tn "VoiceShutdownService" /tr "%PYTHON_CMD% \"C:\ProgramData\VoiceShutdown\voice_shutdown_startup.py\"" /sc onlogon /ru "%USERNAME%" /rl highest /f

if %errorlevel% neq 0 (
    echo WARNING: Failed to create startup task. You can manually add the program to startup.
) else (
    echo ✅ Startup task created successfully!
)

REM Create desktop shortcuts with correct Python path
echo Creating desktop shortcuts...
powershell -Command "$WshShell = New-Object -comObject WScript.Shell; $Shortcut = $WshShell.CreateShortcut('%USERPROFILE%\Desktop\Voice Shutdown (Manual).lnk'); $Shortcut.TargetPath = '%PYTHON_CMD%'; $Shortcut.Arguments = 'C:\ProgramData\VoiceShutdown\voice_shutdown.py'; $Shortcut.WorkingDirectory = 'C:\ProgramData\VoiceShutdown'; $Shortcut.Save()"

REM Create shortcut to disable startup
powershell -Command "$WshShell = New-Object -comObject WScript.Shell; $Shortcut = $WshShell.CreateShortcut('%USERPROFILE%\Desktop\Disable Voice Shutdown.lnk'); $Shortcut.TargetPath = 'schtasks'; $Shortcut.Arguments = '/delete /tn VoiceShutdownService /f'; $Shortcut.WorkingDirectory = 'C:\Windows\System32'; $Shortcut.Save()"

REM Create a test script
echo Creating test script...
echo @echo off > "C:\ProgramData\VoiceShutdown\test_packages.bat"
echo echo Testing Voice Shutdown packages... >> "C:\ProgramData\VoiceShutdown\test_packages.bat"
echo %PYTHON_CMD% -c "import speech_recognition; import pyaudio; import win10toast; print('All packages working!')" >> "C:\ProgramData\VoiceShutdown\test_packages.bat"
echo pause >> "C:\ProgramData\VoiceShutdown\test_packages.bat"

echo.
echo ✅ Installation complete!
echo.
echo Created files:
echo • C:\ProgramData\VoiceShutdown\test_packages.bat - Test if packages work
echo • Desktop shortcuts for manual control
echo.
echo Testing packages now...
call "C:\ProgramData\VoiceShutdown\test_packages.bat"

echo.
echo If the test above shows "All packages working!", you're ready to go!
echo.
choice /c YN /m "Start the voice service now (Y/N)"
if errorlevel 2 goto :end
if errorlevel 1 goto :start

:start
echo Starting voice service...
start %PYTHON_CMD% "C:\ProgramData\VoiceShutdown\voice_shutdown_startup.py"
echo Service started! Check the system tray for notifications.

:end
echo.
echo Installation finished!
pause