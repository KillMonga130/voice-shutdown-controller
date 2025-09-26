# Voice Shutdown Service - Complete Uninstaller
# This script removes all traces of the Voice Shutdown service

Write-Host "Voice Shutdown Service - Complete Uninstaller" -ForegroundColor Red
Write-Host "=============================================" -ForegroundColor Red
Write-Host ""

# Check if running as Administrator
$currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = New-Object Security.Principal.WindowsPrincipal($currentUser)
$isAdmin = $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host "WARNING: Not running as Administrator" -ForegroundColor Yellow
    Write-Host "Some operations may fail without admin privileges" -ForegroundColor Yellow
    Write-Host ""
}

Write-Host "This will completely remove the Voice Shutdown service from your system:" -ForegroundColor Yellow
Write-Host "• Stop any running Voice Shutdown processes" -ForegroundColor White
Write-Host "• Remove from Windows startup" -ForegroundColor White
Write-Host "• Delete scheduled tasks" -ForegroundColor White
Write-Host "• Remove program files" -ForegroundColor White
Write-Host "• Delete desktop shortcuts" -ForegroundColor White
Write-Host "• Clean up registry entries (if any)" -ForegroundColor White
Write-Host ""

$confirmation = Read-Host "Are you sure you want to completely uninstall Voice Shutdown? (yes/no)"
if ($confirmation -ne "yes" -and $confirmation -ne "y") {
    Write-Host "Uninstall cancelled." -ForegroundColor Green
    Read-Host "Press Enter to exit"
    exit 0
}

Write-Host ""
Write-Host "Starting uninstallation..." -ForegroundColor Red
Write-Host ""

$errors = @()
$success = @()

# Step 1: Stop any running Voice Shutdown processes
Write-Host "1. Stopping Voice Shutdown processes..." -ForegroundColor Yellow
try {
    $processes = Get-Process -Name "python" -ErrorAction SilentlyContinue | Where-Object { 
        $_.CommandLine -like "*voice_shutdown*" 
    }
    
    if ($processes) {
        foreach ($process in $processes) {
            Stop-Process -Id $process.Id -Force -ErrorAction Continue
            Write-Host "   ✅ Stopped process ID: $($process.Id)" -ForegroundColor Green
        }
        $success += "Stopped Voice Shutdown processes"
    } else {
        Write-Host "   ℹ️  No Voice Shutdown processes running" -ForegroundColor Cyan
    }
} catch {
    $errors += "Failed to stop processes: $($_.Exception.Message)"
    Write-Host "   ❌ Failed to stop some processes" -ForegroundColor Red
}

# Step 2: Remove from Windows startup folder
Write-Host "2. Removing from Windows startup..." -ForegroundColor Yellow
try {
    $startupFile = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup\VoiceShutdown.bat"
    if (Test-Path $startupFile) {
        Remove-Item $startupFile -Force
        Write-Host "   ✅ Removed startup file" -ForegroundColor Green
        $success += "Removed from Windows startup"
    } else {
        Write-Host "   ℹ️  No startup file found" -ForegroundColor Cyan
    }
} catch {
    $errors += "Failed to remove startup file: $($_.Exception.Message)"
    Write-Host "   ❌ Failed to remove startup file" -ForegroundColor Red
}

# Step 3: Remove scheduled tasks
Write-Host "3. Removing scheduled tasks..." -ForegroundColor Yellow
try {
    $taskNames = @("VoiceShutdownService", "Voice Shutdown Service", "VoiceShutdown")
    $tasksRemoved = 0
    
    foreach ($taskName in $taskNames) {
        try {
            $task = Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
            if ($task) {
                Unregister-ScheduledTask -TaskName $taskName -Confirm:$false -Force
                Write-Host "   ✅ Removed scheduled task: $taskName" -ForegroundColor Green
                $tasksRemoved++
            }
        } catch {
            # Continue with next task
        }
    }
    
    if ($tasksRemoved -eq 0) {
        Write-Host "   ℹ️  No scheduled tasks found" -ForegroundColor Cyan
    } else {
        $success += "Removed $tasksRemoved scheduled task(s)"
    }
} catch {
    $errors += "Failed to remove scheduled tasks: $($_.Exception.Message)"
    Write-Host "   ❌ Failed to remove scheduled tasks" -ForegroundColor Red
}

# Step 4: Remove desktop shortcuts
Write-Host "4. Removing desktop shortcuts..." -ForegroundColor Yellow
try {
    $shortcuts = @(
        "$([Environment]::GetFolderPath('Desktop'))\Voice Shutdown (Manual).lnk",
        "$([Environment]::GetFolderPath('Desktop'))\Start Voice Shutdown.lnk",
        "$([Environment]::GetFolderPath('Desktop'))\Disable Voice Shutdown.lnk",
        "$([Environment]::GetFolderPath('Desktop'))\Disable Auto-Startup.lnk"
    )
    
    $shortcutsRemoved = 0
    foreach ($shortcut in $shortcuts) {
        if (Test-Path $shortcut) {
            Remove-Item $shortcut -Force
            Write-Host "   ✅ Removed shortcut: $(Split-Path $shortcut -Leaf)" -ForegroundColor Green
            $shortcutsRemoved++
        }
    }
    
    if ($shortcutsRemoved -eq 0) {
        Write-Host "   ℹ️  No desktop shortcuts found" -ForegroundColor Cyan
    } else {
        $success += "Removed $shortcutsRemoved desktop shortcut(s)"
    }
} catch {
    $errors += "Failed to remove desktop shortcuts: $($_.Exception.Message)"
    Write-Host "   ❌ Failed to remove some desktop shortcuts" -ForegroundColor Red
}

# Step 5: Remove program files
Write-Host "5. Removing program files..." -ForegroundColor Yellow
try {
    $programDir = "C:\ProgramData\VoiceShutdown"
    if (Test-Path $programDir) {
        # First, try to back up the log file
        $logFile = "$programDir\voice_shutdown_startup.log"
        $backupDir = "$env:USERPROFILE\Desktop\VoiceShutdown_Backup"
        
        if (Test-Path $logFile) {
            try {
                if (-not (Test-Path $backupDir)) {
                    New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
                }
                Copy-Item $logFile "$backupDir\voice_shutdown_startup.log" -Force
                Write-Host "   ℹ️  Log file backed up to: $backupDir" -ForegroundColor Cyan
            } catch {
                Write-Host "   ⚠️  Could not backup log file" -ForegroundColor Yellow
            }
        }
        
        Remove-Item $programDir -Recurse -Force
        Write-Host "   ✅ Removed program directory: $programDir" -ForegroundColor Green
        $success += "Removed program files and directory"
    } else {
        Write-Host "   ℹ️  No program directory found" -ForegroundColor Cyan
    }
} catch {
    $errors += "Failed to remove program files: $($_.Exception.Message)"
    Write-Host "   ❌ Failed to remove program directory" -ForegroundColor Red
}

# Step 6: Clean up any remaining registry entries (if needed)
Write-Host "6. Cleaning up registry entries..." -ForegroundColor Yellow
try {
    # Check for any registry entries (uncommon for this type of app, but good practice)
    $regPaths = @(
        "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run",
        "HKLM:\Software\Microsoft\Windows\CurrentVersion\Run"
    )
    
    $regEntriesRemoved = 0
    foreach ($regPath in $regPaths) {
        try {
            if (Test-Path $regPath) {
                $regKey = Get-ItemProperty $regPath -ErrorAction SilentlyContinue
                if ($regKey.PSObject.Properties.Name -contains "VoiceShutdown") {
                    Remove-ItemProperty -Path $regPath -Name "VoiceShutdown" -Force
                    Write-Host "   ✅ Removed registry entry from $regPath" -ForegroundColor Green
                    $regEntriesRemoved++
                }
            }
        } catch {
            # Continue with next registry path
        }
    }
    
    if ($regEntriesRemoved -eq 0) {
        Write-Host "   ℹ️  No registry entries found" -ForegroundColor Cyan
    } else {
        $success += "Removed $regEntriesRemoved registry entry(ies)"
    }
} catch {
    $errors += "Failed to clean registry: $($_.Exception.Message)"
    Write-Host "   ❌ Failed to clean some registry entries" -ForegroundColor Red
}

# Step 7: Remove Python packages (optional)
Write-Host "7. Python packages..." -ForegroundColor Yellow
Write-Host "   ℹ️  Python packages (speechrecognition, pyaudio, win10toast) were left installed" -ForegroundColor Cyan
Write-Host "   ℹ️  They may be used by other programs" -ForegroundColor Cyan
$removePackages = Read-Host "   Remove Python packages used by Voice Shutdown? (y/n)"
if ($removePackages -eq "y" -or $removePackages -eq "yes") {
    try {
        Write-Host "   Removing Python packages..." -ForegroundColor Yellow
        & "C:\Python312\python.exe" -m pip uninstall speechrecognition pyaudio win10toast -y
        Write-Host "   ✅ Removed Python packages" -ForegroundColor Green
        $success += "Removed Python packages"
    } catch {
        $errors += "Failed to remove Python packages: $($_.Exception.Message)"
        Write-Host "   ❌ Failed to remove Python packages" -ForegroundColor Red
    }
} else {
    Write-Host "   ℹ️  Python packages kept (as requested)" -ForegroundColor Cyan
}

# Summary
Write-Host ""
Write-Host "========================================" -ForegroundColor White
Write-Host "UNINSTALLATION SUMMARY" -ForegroundColor White
Write-Host "========================================" -ForegroundColor White
Write-Host ""

if ($success.Count -gt 0) {
    Write-Host "✅ SUCCESSFUL OPERATIONS:" -ForegroundColor Green
    foreach ($item in $success) {
        Write-Host "   • $item" -ForegroundColor Green
    }
    Write-Host ""
}

if ($errors.Count -gt 0) {
    Write-Host "❌ ERRORS ENCOUNTERED:" -ForegroundColor Red
    foreach ($error in $errors) {
        Write-Host "   • $error" -ForegroundColor Red
    }
    Write-Host ""
    Write-Host "Some errors occurred during uninstallation." -ForegroundColor Yellow
    Write-Host "You may need to manually remove some files or run as Administrator." -ForegroundColor Yellow
} else {
    Write-Host "🎉 UNINSTALLATION COMPLETED SUCCESSFULLY!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Voice Shutdown has been completely removed from your system." -ForegroundColor Green
    Write-Host "It will no longer start automatically or respond to voice commands." -ForegroundColor Green
}

Write-Host ""
Write-Host "Additional Information:" -ForegroundColor Cyan
Write-Host "• No reboot required" -ForegroundColor White
Write-Host "• Original installation files in Downloads folder were not touched" -ForegroundColor White
if (Test-Path "$env:USERPROFILE\Desktop\VoiceShutdown_Backup") {
    Write-Host "• Log files backed up to Desktop\VoiceShutdown_Backup" -ForegroundColor White
}
Write-Host ""

Read-Host "Press Enter to close"