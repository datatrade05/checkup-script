# TASK-001: Infrastructure + Missing Features + Choco Fix

**Created:** 2026-02-19
**Status:** active

## Scope
**Included:** datatrade-machine-prep.ps1, install-software-chocolatey.ps1
**Excluded:** modules/, .office-2024/, docs/
**Depends on:** None

## Success Criteria
- [ ] logs/ folder auto-created on script start; all major operations timestamped to log file
- [ ] reg-backup/ folder auto-created; registry exported before Apply-RegistryTweaks runs
- [ ] Restore point creation bypasses 24h Windows limit (or shows explicit warning on failure)
- [ ] OOShutUp10 installed via winget and launched from Debloat menu, temp files removed after
- [ ] Additional safe optimizations added: SysMain disable, WER disable, thumbnail cache clear, Delivery Opt cache clear
- [ ] Chocolatey cleanup actually works (choco cache remove, correct paths, no broken commands)

## Plan
- [ ] Step 1: Add Write-Log function + $script:LogFile init + auto-create logs/ and reg-backup/ at script start
- [ ] Step 2: Add Backup-Registry function, call it at start of Apply-RegistryTweaks
- [ ] Step 3: Fix Create-RestorePoint - bypass 24h limit via SystemRestorePointCreationFrequency reg key
- [ ] Step 4: Add Open-OOShutUp10 function to Debloat menu (winget install, run, uninstall after)
- [ ] Step 5: Add safe optimizations (SysMain, WER, thumbnail cache, Delivery Opt) - new function or extend Apply-AdditionalTweaks
- [ ] Step 6: Fix install-software-chocolatey.ps1 cleanup (replace choco clean, add real cache paths, fix temp logic)

## Context for AI

**Key constraints:**
- PowerShell 5.1+ compatible
- Must not disable preserved services: WSearch, WlanSvc, BluetoothUserService, Spooler, Themes, ShellHWDetection, DeviceInstall
- logs/ goes in: $PSScriptRoot\logs\
- reg-backup/ goes in: $PSScriptRoot\reg-backup\
- OOShutUp10 should be installed, run, then removed (portable/temp use - not a permanent install)
- Preset functions call these non-interactively after the initial confirm

**Write-Log pattern:**
```powershell
$script:LogFile = Join-Path $PSScriptRoot "logs\prep-$(Get-Date -Format 'yyyy-MM-dd-HHmm').log"

function Write-Log {
    param([string]$Message, [string]$Level = "INFO")
    $entry = "[$(Get-Date -Format 'HH:mm:ss')] [$Level] $Message"
    Add-Content -Path $script:LogFile -Value $entry -ErrorAction SilentlyContinue
    # Don't output to console - Write-Host calls handle that separately
}
```

**Backup-Registry pattern:**
```powershell
function Backup-Registry {
    $stamp = Get-Date -Format "yyyy-MM-dd-HHmm"
    $backupDir = Join-Path $PSScriptRoot "reg-backup\$stamp"
    New-Item -Path $backupDir -ItemType Directory -Force | Out-Null
    reg export "HKCU\Software\Microsoft\Windows\CurrentVersion" "$backupDir\HKCU-CurrentVersion.reg" /y 2>$null
    reg export "HKLM\SOFTWARE\Policies\Microsoft\Windows" "$backupDir\HKLM-Policies.reg" /y 2>$null
    Write-Host "Registry backed up to: reg-backup\$stamp" -ForegroundColor Gray
    Write-Log "Registry backed up to reg-backup\$stamp"
}
```

**Restore point 24h bypass:**
```powershell
# Temporarily allow multiple restore points per day
Set-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SystemRestore" "SystemRestorePointCreationFrequency" -Type DWord -Value 0
try {
    Checkpoint-Computer -Description $description -RestorePointType "MODIFY_SETTINGS"
    Write-Host "Restore point created." -ForegroundColor Green
} catch {
    Write-Host "Restore point failed: $_" -ForegroundColor Red
} finally {
    Set-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SystemRestore" "SystemRestorePointCreationFrequency" -Type DWord -Value 1440
}
```

**OOShutUp10 approach:**
```powershell
function Open-OOShutUp10 {
    Write-Host "Installing O&O ShutUp10++..." -ForegroundColor Cyan
    winget install OO-Software.ShutUp10 --accept-source-agreements --accept-package-agreements
    # Launch it - user applies settings manually
    Start-Process "ooshutup10"
    Write-Host "Close ShutUp10 when done. Press any key to uninstall it." -ForegroundColor Yellow
    Pause-Script
    # Uninstall after use
    winget uninstall OO-Software.ShutUp10 --silent 2>$null
    Write-Host "OOShutUp10 removed." -ForegroundColor Gray
}
```

## Chocolatey Cleanup Issues (install-software-chocolatey.ps1)

**Problem 1:** `choco clean --yes` is NOT a valid Chocolatey command. It returns an error silently.
**Fix:** Replace with `choco cache remove` (valid in Chocolatey 1.x+) or direct folder deletion.

**Problem 2:** Missing the main Chocolatey cache folder.
**Real cache location:** `$env:ChocolateyInstall\.cache` or `C:\ProgramData\chocolatey\.cache`

**Problem 3:** Generic temp cleanup uses Get-ChildItem -Recurse piped to Remove-Item -Recurse which is redundant and causes errors on locked files.
**Fix:** Use `Remove-Item "$path\*" -Recurse -Force -ErrorAction SilentlyContinue`

**Correct cleanup block:**
```powershell
# Cache remove (valid command)
choco cache remove 2>$null

# Direct cache folder deletion
$chocoCachePaths = @(
    "$env:ChocolateyInstall\.cache",
    "C:\ProgramData\chocolatey\.cache",
    "$env:TEMP\chocolatey",
    "C:\Windows\Temp\chocolatey"
)
foreach ($path in $chocoCachePaths) {
    if (Test-Path $path) {
        Remove-Item -Path "$path\*" -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# Generic temp cleanup
$genericTempPaths = @($env:TEMP, "C:\Windows\Temp")
foreach ($path in $genericTempPaths) {
    if (Test-Path $path) {
        Remove-Item -Path "$path\*" -Recurse -Force -ErrorAction SilentlyContinue
    }
}
```

## Additional Safe Optimizations

| Optimization | Risk | Notes |
|---|---|---|
| Disable SysMain (Superfetch) | LOW-MED | Helps on SSD, may hurt HDD. Add as optional. |
| Disable WER (Windows Error Reporting) | LOW | WerSvc was in "preserved" list - can safely remove from there |
| Clear thumbnail cache | LOW | Deletes thumbcache_*.db files, Windows rebuilds them |
| Clear Delivery Optimization cache | LOW | `Delete-DeliveryOptimizationCache -Force` or netsh command |
| Disable Fast Startup | LOW | `powercfg /h off` already does this as side effect on desktop preset |

## Notes & Decisions
- 2026-02-19: DNS providers (Set-DNSServers) confirmed working. No change needed.
- 2026-02-19: OOShutUp10 - use winget (built-in, no choco dependency). Install, run, uninstall.
- 2026-02-19: WerSvc should be moved from preserved list to disabled list.
- 2026-02-19: SysMain disable should be optional (show in menu, not in Run-AllDebloat auto sequence)

## Handoff Notes
**For next AI:** Start with Step 1 (logging + folder init). Then go in order. Chocolatey fix is a separate file - do it last (Step 6). Do not touch modules/ or .office-2024/.
