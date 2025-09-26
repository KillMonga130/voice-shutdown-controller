# Voice Shutdown Service - Auto-Startup Installer
# Run this script as Administrator

Write-Host "Installing Voice Shutdown Service for Auto-Startup..." -ForegroundColor Green
Write-Host ""

# Check if running as Administrator
$currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = New-Object Security.Principal.WindowsPrincipal($currentUser)
$isAdmin = $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host "ERROR: This script must be run as Administrator" -ForegroundColor Red
    Write-Host "Right-click PowerShell and select 'Run as administrator'" -ForegroundColor Yellow
    Read-Host "Press Enter to exit"
    exit 1
}

# Create program directory
Write-Host "Creating program directory..." -ForegroundColor Yellow
$programDir = "C:\ProgramData\VoiceShutdown"
if (-not (Test-Path $programDir)) {
    New-Item -ItemType Directory -Path $programDir -Force | Out-Null
}

# Copy files if they don't exist
$sourceDir = $PSScriptRoot
if (Test-Path "$sourceDir\voice_shutdown_startup.py") {
    Write-Host "Copying program files..." -ForegroundColor Yellow
    Copy-Item "$sourceDir\voice_shutdown_startup.py" "$programDir\" -Force
    Copy-Item "$sourceDir\voice_shutdown.py" "$programDir\" -Force -ErrorAction SilentlyContinue
}

# Remove existing task if it exists
Write-Host "Removing any existing scheduled task..." -ForegroundColor Yellow
try {
    Unregister-ScheduledTask -TaskName "VoiceShutdownService" -Confirm:$false -ErrorAction SilentlyContinue
} catch {
    # Task doesn't exist, that's fine
}

# Create scheduled task
Write-Host "Creating scheduled task for auto-startup..." -ForegroundColor Yellow
try {
    $action = New-ScheduledTaskAction -Execute "C:\Python312\python.exe" -Argument "$programDir\voice_shutdown_startup.py" -WorkingDirectory $programDir
    $trigger = New-ScheduledTaskTrigger -AtLogon
    $principal = New-ScheduledTaskPrincipal -UserId $env:USERNAME -RunLevel Highest -LogonType Interactive
    $settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable -RestartCount 3 -RestartInterval (New-TimeSpan -Minutes 1)
    
    Register-ScheduledTask -TaskName "VoiceShutdownService" -Action $action -Trigger $trigger -Principal $principal -Settings $settings -Description "Voice-controlled shutdown service that starts at login" -Force
    
    Write-Host "✅ Scheduled task created successfully!" -ForegroundColor Green
} catch {
    Write-Host "❌ Failed to create scheduled task: $($_.Exception.Message)" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

# Create desktop shortcuts
Write-Host "Creating desktop shortcuts..." -ForegroundColor Yellow

# Manual control shortcut
$WshShell = New-Object -comObject WScript.Shell
$Shortcut = $WshShell.CreateShortcut("$([Environment]::GetFolderPath('Desktop'))\Voice Shutdown (Manual).lnk")
$Shortcut.TargetPath = "C:\Python312\python.exe"
$Shortcut.Arguments = "$programDir\voice_shutdown.py"
$Shortcut.WorkingDirectory = $programDir
$Shortcut.Description = "Run Voice Shutdown manually with interactive feedback"
$Shortcut.Save()

# Disable service shortcut
$Shortcut = $WshShell.CreateShortcut("$([Environment]::GetFolderPath('Desktop'))\Disable Voice Shutdown.lnk")
$Shortcut.TargetPath = "powershell.exe"
$Shortcut.Arguments = "-Command `"Unregister-ScheduledTask -TaskName 'VoiceShutdownService' -Confirm:`$false; Write-Host 'Voice Shutdown Service disabled'; Read-Host 'Press Enter to close'`""
$Shortcut.WorkingDirectory = "C:\Windows\System32"
$Shortcut.Description = "Remove Voice Shutdown from auto-startup"
$Shortcut.Save()

# Start service shortcut
$Shortcut = $WshShell.CreateShortcut("$([Environment]::GetFolderPath('Desktop'))\Start Voice Shutdown.lnk")
$Shortcut.TargetPath = "C:\Python312\python.exe"
$Shortcut.Arguments = "$programDir\voice_shutdown_startup.py"
$Shortcut.WorkingDirectory = $programDir
$Shortcut.Description = "Start Voice Shutdown service manually"
$Shortcut.Save()

Write-Host ""
Write-Host "✅ Installation Complete!" -ForegroundColor Green
Write-Host ""
Write-Host "The Voice Shutdown service will now start automatically when you log in." -ForegroundColor Cyan
Write-Host ""
Write-Host "Desktop shortcuts created:" -ForegroundColor Yellow
Write-Host "• Voice Shutdown (Manual) - Run with interactive feedback" -ForegroundColor White
Write-Host "• Start Voice Shutdown - Start the background service" -ForegroundColor White  
Write-Host "• Disable Voice Shutdown - Remove from startup" -ForegroundColor White
Write-Host ""
Write-Host "Voice Commands:" -ForegroundColor Yellow
Write-Host "• 'shutdown computer' / 'power off' - Shutdown PC" -ForegroundColor White
Write-Host "• 'stop voice shutdown' - Stop the service" -ForegroundColor White
Write-Host ""
Write-Host "Logs are saved to: $programDir\voice_shutdown_startup.log" -ForegroundColor Cyan
Write-Host ""

$choice = Read-Host "Start the voice service now? (y/n)"
if ($choice -eq 'y' -or $choice -eq 'Y' -or $choice -eq 'yes') {
    Write-Host "Starting Voice Shutdown service..." -ForegroundColor Green
    Start-Process -FilePath "C:\Python312\python.exe" -ArgumentList "$programDir\voice_shutdown_startup.py" -WorkingDirectory $programDir
    Write-Host "Service started! It's now listening for voice commands." -ForegroundColor Green
    Write-Host "Try saying 'shutdown computer' to test it." -ForegroundColor Yellow
} else {
    Write-Host "Service will start automatically on next login." -ForegroundColor Cyan
}

Write-Host ""
Write-Host "Installation complete! The service will start automatically on boot." -ForegroundColor Green
Read-Host "Press Enter to close"