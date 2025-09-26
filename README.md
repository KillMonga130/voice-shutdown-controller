# Voice Shutdown Controller

🎤 **Control your Windows PC shutdown with voice commands!**

A Python application that listens for voice commands to safely shutdown your Windows computer. Features automatic startup, safety confirmations, and comprehensive logging.

## ✨ Features

- 🎤 **Voice Recognition** - Uses Google Speech Recognition for accurate command detection
- 🔒 **Safety First** - Requires confirmation and provides 20-second countdown with cancel options
- 🚀 **Auto-Startup** - Automatically starts when you log into Windows
- 🔔 **Smart Notifications** - Visual and system notifications for all actions
- 📝 **Complete Logging** - Detailed logs for troubleshooting and monitoring
- 🛠️ **Easy Management** - Desktop shortcuts for control and configuration
- 🗑️ **Clean Uninstall** - Complete removal tool included

## 🎯 Voice Commands

### Shutdown Commands
- "shutdown computer"
- "shut down computer" 
- "shutdown pc"
- "shut down pc"
- "turn off computer"
- "power off"
- "shutdown now"

### Control Commands
- "stop voice shutdown" - Stops the service
- "disable voice service" - Stops the service
- "exit voice program" - Stops the service

## 🚀 Quick Start

### Prerequisites
- Windows 10/11
- Python 3.7+ installed
- Working microphone
- Internet connection (for speech recognition)

## Installation

### Method 1: Easy Setup (Recommended)
1. Right-click on `setup.bat` and select "Run as administrator"
2. Follow the on-screen instructions

### Method 2: Manual Installation
1. Make sure Python 3.7+ is installed
2. Open Command Prompt as Administrator
3. Run: `pip install -r requirements.txt`

## Usage

### Running the Program
1. **Right-click** on Command Prompt and select "Run as administrator" (recommended)
2. Navigate to the program folder
3. Run: `python voice_shutdown.py`

### Voice Commands

**Shutdown Commands** (will trigger shutdown):
- "shutdown computer"
- "shut down computer" 
- "shutdown pc"
- "shut down pc"
- "turn off computer"
- "power off"
- "shutdown now"

**Exit Commands** (will close the program):
- "exit program"
- "stop listening"
- "quit program"
- "goodbye"

### How It Works

1. 📢 Say one of the shutdown commands
2. ✋ Program asks for confirmation
3. 🗣️ Say "yes" or "confirm" to proceed, or "no"/"cancel" to abort
4. ⏰ 10-second countdown begins
5. ⌨️ Press Ctrl+C during countdown to cancel
6. 💻 Computer shuts down

## Safety Features

- **Confirmation Required**: You must confirm shutdown commands
- **Countdown Timer**: 10-second delay before shutdown
- **Cancel Options**: Multiple ways to cancel (voice, keyboard)
- **Clear Feedback**: Visual and audio feedback for all actions

## Troubleshooting

### "Could not understand audio"
- Check your microphone is working
- Speak clearly and loudly
- Reduce background noise
- Try moving closer to the microphone

### PyAudio Installation Failed
This is common on Windows. Try these solutions:
1. Install Microsoft Visual C++ Build Tools
2. Use Anaconda: `conda install pyaudio`
3. Download pre-compiled wheel from https://www.lfd.uci.edu/~gohlke/pythonlibs/#pyaudio

### Program Not Responding
- Make sure you're running as Administrator
- Check Windows microphone permissions
- Ensure internet connection (for Google Speech Recognition)

### Shutdown Doesn't Work
- Must run as Administrator
- Check Windows User Account Control settings
- Verify you have shutdown privileges

## Technical Details

- **Speech Recognition**: Google Speech Recognition API
- **Audio Input**: PyAudio for microphone access
- **Shutdown Method**: Windows `shutdown /s /t 0` command
- **Platform**: Windows 10/11

## Security Note

This program requires:
- Microphone access (to hear voice commands)
- Administrator privileges (to shutdown the system)
- Internet connection (for speech recognition)

Only run this program if you trust it and understand its functionality.

## License

This is a personal utility program. Use at your own risk.

---

**⚠️ Important**: Always run as Administrator for proper functionality!