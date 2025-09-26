# Voice Shutdown Controller - Auto-Startup Edition

A Python program that automatically starts at boot and allows you to shutdown your Windows PC using voice commands - no need to manually start the program each time!

## 🚀 Auto-Startup Features

- ✅ **Automatic startup** - Runs when you log into Windows
- 🔔 **System notifications** - Visual feedback for all actions
- 📝 **Logging** - All activity logged for troubleshooting
- 🛡️ **Safety delays** - 20-second shutdown delay with cancel options
- 🔧 **Easy management** - Desktop shortcuts for control

## 📦 Quick Installation (Recommended)

1. **Right-click** on `install_startup.bat` and select **"Run as administrator"**
2. Follow the prompts - it will:
   - Install required Python packages
   - Set up automatic startup
   - Create desktop shortcuts
   - Start the service immediately (optional)

That's it! The program will now start automatically every time you boot your computer.

## 🎤 Voice Commands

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

## 🔧 How It Works (Auto-Startup Mode)

1. 🔄 **Program starts automatically** when you log into Windows
2. 🎤 **Listens continuously** for voice commands in the background
3. 🔔 **Shows notification** when a shutdown command is detected
4. ⏰ **20-second delay** with multiple notifications before shutdown
5. 🚫 **Cancel anytime** by running `shutdown /a` in Command Prompt

## 🛡️ Enhanced Safety Features

- **Longer delay**: 20 seconds instead of 10 for more time to cancel
- **Multiple notifications**: Toast notifications + system messages
- **Clear cancel instructions**: Shows how to cancel in all messages
- **Logging**: All commands and actions are logged
- **Manual override**: Desktop shortcuts for control

## 📂 File Structure After Installation

```
C:\ProgramData\VoiceShutdown\
├── voice_shutdown_startup.py    (Auto-startup version)
├── voice_shutdown.py           (Manual version)
└── voice_shutdown_startup.log  (Activity log)

Desktop Shortcuts:
├── Voice Shutdown (Manual).lnk      (Run manually)
└── Disable Voice Shutdown.lnk       (Remove from startup)
```

## 🔧 Management

### Desktop Shortcuts Created:
- **"Voice Shutdown (Manual)"** - Run the program manually (with GUI feedback)
- **"Disable Voice Shutdown"** - Remove from startup (uninstalls the auto-start)

### Manual Control:
```powershell
# Check if running
tasklist | findstr python

# Stop the service
taskkill /f /im python.exe /fi "WINDOWTITLE eq voice_shutdown*"

# Remove from startup
schtasks /delete /tn "VoiceShutdownService" /f

# View logs
notepad "C:\ProgramData\VoiceShutdown\voice_shutdown_startup.log"
```

## 🔧 Troubleshooting

### Program Not Starting Automatically
1. Check if Task Scheduler entry exists: `schtasks /query /tn "VoiceShutdownService"`
2. Run `install_startup.bat` as administrator again
3. Check logs at `C:\ProgramData\VoiceShutdown\voice_shutdown_startup.log`

### "Could not understand audio"
- Ensure microphone is working and set as default
- Check Windows microphone permissions
- Speak clearly and reduce background noise
- Check logs for detailed error messages

### No Notifications Appearing
- Ensure Windows notifications are enabled
- Check if Focus Assist is blocking notifications
- The program will still work, just without visual feedback

### Shutdown Not Working
- Ensure you have shutdown privileges
- Check Windows User Account Control settings
- Try running as administrator manually to test

### Cancel a Shutdown
- **Method 1**: Open Command Prompt as admin and run: `shutdown /a`
- **Method 2**: Open PowerShell as admin and run: `shutdown /a`
- **Method 3**: Press Windows+R, type `shutdown /a`, press Enter

## 📊 Logs and Monitoring

All activity is logged to: `C:\ProgramData\VoiceShutdown\voice_shutdown_startup.log`

The log includes:
- Service start/stop times
- Voice commands detected
- Errors and warnings
- Shutdown attempts

## 🗑️ Uninstallation

Run `uninstall.bat` as administrator to:
- Remove from startup
- Delete desktop shortcuts
- Optionally remove program files
- Stop any running instances

## ⚠️ Important Notes

- **Always runs as background service** - no visible window
- **Requires internet** for Google Speech Recognition
- **Microphone always listening** when service is active
- **Administrator privileges** recommended for full functionality
- **20-second delay** gives you time to cancel accidental shutdowns

## 🔒 Security Considerations

- Program runs with user privileges (not system-level)
- Only responds to specific voice commands
- All activity is logged for audit purposes
- Can be easily disabled or uninstalled

---

**🎯 Pro Tip**: Test the voice commands after installation by saying "shutdown computer" and then immediately running `shutdown /a` in Command Prompt to cancel - this verifies everything is working properly!