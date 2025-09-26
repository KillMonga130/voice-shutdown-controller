@echo off
echo Installing Voice Shutdown Controller Dependencies...
echo.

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

if %errorlevel% neq 0 (
    echo.
    echo WARNING: PyAudio installation failed. This is common on Windows.
    echo Trying alternative installation method...
    echo.
    
    REM Try installing from wheel
    pip install https://github.com/intxcc/pyaudio_portaudio/releases/download/v19.7.0/PyAudio-0.2.11-cp39-cp39-win_amd64.whl
    
    if %errorlevel% neq 0 (
        echo.
        echo PyAudio installation still failed. Please try one of these solutions:
        echo 1. Install Microsoft Visual C++ Build Tools
        echo 2. Use conda: conda install pyaudio
        echo 3. Download PyAudio wheel from https://www.lfd.uci.edu/~gohlke/pythonlibs/#pyaudio
        echo.
        pause
        exit /b 1
    )
)

echo.
echo ✅ Installation complete!
echo.
echo To run the program:
echo   python voice_shutdown.py
echo.
echo For best results, run as Administrator!
echo.
pause