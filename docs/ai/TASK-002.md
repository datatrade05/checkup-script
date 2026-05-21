# TASK-002: Preset Step Selection + Disk Optimization

**Created:** 2026-02-19
**Status:** active
**Depends on:** TASK-001 (Write-Log, Backup-Registry must exist first)

## Scope
**Included:** datatrade-machine-prep.ps1 only
**Excluded:** modules/, .office-2024/, install-software-chocolatey.ps1, docs/

## Success Criteria
- [ ] All 4 presets offer "Run ALL" or "Select manually" before executing
- [ ] Manual mode shows a numbered step list; recommended steps for that profile marked with ★
- [ ] User enters step numbers (space-separated); only those steps run
- [ ] C: drive type detected (SSD/HDD); correct optimization runs automatically
- [ ] SSD TRIM runs via Optimize-Volume -ReTrim
- [ ] HDD Defrag runs via Optimize-Volume -Defrag (with warning about duration)
- [ ] Disk optimization accessible as standalone option from Debloat or System menu

## Plan
- [ ] Step 1: Extract inline preset blocks into silent functions (prerequisite)
- [ ] Step 2: Define step tables for each preset (label, function ref, recommended flag)
- [ ] Step 3: Build Show-PresetRunMode - ask auto vs manual, dispatch accordingly
- [ ] Step 4: Build Show-StepSelectionMenu - numbered list with ★ on recommended
- [ ] Step 5: Add Get-PrimaryDiskType + Optimize-Disk functions
- [ ] Step 6: Wire Optimize-Disk into step tables + add as Debloat menu option

## Step 1 Detail - Functions to Extract

The presets currently inline code that already exists as interactive functions.
Problem: interactive functions have Pause-Script and Confirm-Action at end - presets bypass
them by duplicating the inner logic inline.

Fix: split each into a -Core (silent, no pause) + wrapper (interactive, calls Core + Pause-Script).

| Currently inlined in presets | Extract to |
|---|---|
| OneDrive removal block | `Remove-OneDrive-Core` |
| Temp file cleanup block | (already `Clean-TempFiles` has inline version) - make `Clean-TempFiles-Core` |
| Desktop power (hibernate off + High Performance) | `Set-DesktopPower` |
| Laptop power (hibernate on + Balanced) | `Set-LaptopPower` |
| Disk Cleanup (cleanmgr) | `Run-DiskCleanup-Core` |

Interactive wrappers keep their current behavior; presets call the Core versions.

## Step 2 Detail - Step Table Structure

```powershell
# Example for Desktop Fresh profile
$steps_DesktopFresh = @(
    @{ Id=1;  Label="Create restore point";                  Func={ Create-RestorePoint-Core };   Recommended=$true  },
    @{ Id=2;  Label="Remove bloatware (AGGRESSIVE)";         Func={ Remove-Bloatware };           Recommended=$true  },
    @{ Id=3;  Label="Remove OneDrive";                       Func={ Remove-OneDrive-Core };       Recommended=$true  },
    @{ Id=4;  Label="Disable unnecessary services";          Func={ Disable-UnnecessaryServices };Recommended=$true  },
    @{ Id=5;  Label="Registry tweaks + backup";              Func={ Apply-RegistryTweaks };       Recommended=$true  },
    @{ Id=6;  Label="Privacy settings";                      Func={ Apply-PrivacySettings };      Recommended=$true  },
    @{ Id=7;  Label="Windows 11 tweaks";                     Func={ Apply-AdditionalTweaks };     Recommended=$true  },
    @{ Id=8;  Label="Power: disable hibernation + High Perf";Func={ Set-DesktopPower };           Recommended=$true  },
    @{ Id=9;  Label="UI tweaks";                             Func={ Apply-UITweaks };             Recommended=$true  },
    @{ Id=10; Label="Clean temp files";                      Func={ Clean-TempFiles-Core };       Recommended=$true  },
    @{ Id=11; Label="Disk cleanup (cleanmgr)";               Func={ Run-DiskCleanup-Core };       Recommended=$true  },
    @{ Id=12; Label="Disk optimization (TRIM or Defrag)";    Func={ Optimize-Disk-Core };         Recommended=$false },
    @{ Id=13; Label="OOShutUp10";                            Func={ Open-OOShutUp10 };            Recommended=$false },
    @{ Id=14; Label="Chocolatey software install";           Func={ Run-ChocolateyInstall-Core }; Recommended=$false },
    @{ Id=15; Label="Office 2024 Basic";                     Func={ Install-OfficeBasic-Core };   Recommended=$false }
)
# Desktop Used: same but Id=2 is Conservative, no Id=3 (OneDrive kept)
# Laptop Fresh: same as Desktop Fresh but Id=8 is Set-LaptopPower
# Laptop Used: same as Desktop Used but Id=8 is Set-LaptopPower
```

## Step 3-4 Detail - UX Flow

```
PRESET: DESKTOP - FRESH INSTALL

  [A] Run ALL steps automatically
  [M] Select steps manually
  [0] Cancel

  > M
```

If M selected, show step list:
```
  ══════════════════════════════════════════════════════════════
  SELECT STEPS  (★ = recommended for this profile)
  ══════════════════════════════════════════════════════════════

  [ 1] ★ Create restore point
  [ 2] ★ Remove bloatware (AGGRESSIVE)
  [ 3] ★ Remove OneDrive
  [ 4] ★ Disable unnecessary services
  [ 5] ★ Registry tweaks + backup
  [ 6] ★ Privacy settings
  [ 7] ★ Windows 11 tweaks
  [ 8] ★ Power: disable hibernation + High Performance
  [ 9] ★ UI tweaks
  [10] ★ Clean temp files
  [11] ★ Disk cleanup
  [12]   Disk optimization (TRIM/Defrag - auto-detect)
  [13]   OOShutUp10
  [14]   Chocolatey software install
  [15]   Office 2024 Basic

  Enter step numbers (space-separated) or 'rec' for recommended only:
  >
```

'rec' shortcut runs only ★ steps. 'all' runs everything.

## Step 5 Detail - Disk Optimization

```powershell
function Get-PrimaryDiskType {
    # Returns: "SSD", "HDD", or "Unknown"
    try {
        $partition = Get-Partition -DriveLetter C -ErrorAction Stop
        $disk = Get-Disk -Number $partition.DiskNumber -ErrorAction Stop
        $physDisk = Get-PhysicalDisk | Where-Object { $_.DeviceId -eq $disk.Number }
        return $physDisk.MediaType   # "SSD", "HDD", "Unspecified"
    } catch {
        return "Unknown"
    }
}

function Optimize-Disk-Core {
    $diskType = Get-PrimaryDiskType
    Write-Host "Drive C: detected as: $diskType" -ForegroundColor Cyan
    switch ($diskType) {
        "SSD" {
            Write-Host "Running SSD TRIM..." -ForegroundColor Cyan
            Optimize-Volume -DriveLetter C -ReTrim
            Write-Host "TRIM complete." -ForegroundColor Green
        }
        "HDD" {
            Write-Host "Running HDD defragmentation (this may take a while)..." -ForegroundColor Yellow
            Optimize-Volume -DriveLetter C -Defrag
            Write-Host "Defrag complete." -ForegroundColor Green
        }
        default {
            Write-Host "Drive type unknown. Opening Windows Optimize Drives..." -ForegroundColor Yellow
            Start-Process dfrgui.exe
        }
    }
}

function Optimize-Disk {
    # Interactive wrapper (for menu use)
    Optimize-Disk-Core
    Pause-Script
}
```

Add "Disk Optimization" to Debloat menu after option 8 (Remove OneDrive), before option 9 (Run ALL).

## Notes & Decisions
- 2026-02-19: 'rec' shortcut runs only ★ steps without having to type all numbers
- 2026-02-19: Core functions (silent, no Pause-Script) are the inner logic; interactive wrappers call Core + Pause-Script
- 2026-02-19: Disk optimization is NOT in recommended set by default (takes long, may not be needed every time)
- 2026-02-19: Defrag on HDD skips the Confirm-Action in Core version (user already selected it from the list)
- 2026-02-19: Optimize-Disk-Core called from presets; Optimize-Disk (wrapper) added to Debloat menu standalone

## Handoff Notes
**For next AI:** Do Step 1 first (extract Core functions) before touching any preset logic. The step tables (Step 2) reference these Core functions so they must exist first. Test that existing presets still work after extraction before building the selection UI.
