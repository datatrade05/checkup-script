# CONTEXT.md

## Current Focus
**Task ID:** TASK-002
**Description:** Preset step selection UI + disk optimization (SSD TRIM / HDD defrag)
**Status:** ready
**Step:** 0 of 6
**Last Action:** TASK-001 completed
**Next Action:** Start TASK-002 - extract inline preset blocks to Core functions

## Background Tasks (Paused)
- None

## Code State
**Branch:** none (no git)
**Uncommitted:** N/A
**Working:** All 4 menu sections functional (System, Software, Debloat, Finalize). 4 presets working (Desktop/Laptop × Fresh/Used). Conservative vs aggressive bloatware removal.
**Broken:** Nothing broken. Missing features listed in TASK-001.

## Context for Better Output
**Domain Knowledge:**
- Windows cleanup/prep tool for DataTrade IT use (internal tooling)
- Used when setting up new or refurbishing existing Windows machines
- Presets target 4 scenarios: Desktop Fresh, Desktop Used, Laptop Fresh, Laptop Used
- Conservative mode preserves apps user may have configured (OneDrive, Phone Link, Mail, Todos)
- Aggressive mode for fresh installs removes everything including OneDrive

**Technical Context:**
- Language: PowerShell 5.1+ (Windows 10/11), requires admin
- Single monolithic script: datatrade-machine-prep.ps1 (~1180 lines)
- Pattern for menu items: Write-Host → do action → Pause-Script
- Pattern for destructive actions: Confirm-Action check first
- Helper modules in modules/ folder (not yet integrated into main script)
- Office installer lives in .office-2024/ folder

**Anti-patterns:**
- Never disable WSearch, Themes, ShellHWDetection, WlanSvc, BluetoothUserService, Spooler, DeviceInstall
- Don't break UX - no silent removals of things users actively use
- Don't use -ErrorAction Stop in service operations (use SilentlyContinue)
- No interactive prompts inside functions called from presets (presets are non-interactive after confirm)

**User Preferences:**
- Script output: colored Write-Host, not Write-Output
- Confirm-Action before destructive ops
- Pause-Script at end of each interactive function

## Decisions Pending
- Q: OOShutUp10 - winget install or just open download page?
  A: waiting for user
- Q: Should logging be per-session file or append-only?
  A: waiting for user

## Blockers
- None

## Session History (Append Only)
- 2026-02-19: Claude Code - Project fully reviewed. Gaps identified: no logging, no registry backup, restore point 24h limit not handled, OOShutUp10 missing, DNS confirmed working.
- 2026-02-19: Claude Code - TASK-001 completed. Logging, registry backup, restore point fix, WerSvc, OOShutUp10, Clear-ThumbnailCache, Clear-DeliveryOptCache, Disable-SysMain added. Debloat menu updated. Choco cleanup fixed.
