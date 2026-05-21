# Tasks

## Done
- [x] Remove-Bloatware (120+ apps, conservative/aggressive modes)
- [x] Disable-UnnecessaryServices
- [x] Apply-RegistryTweaks
- [x] Apply-PrivacySettings
- [x] Apply-AdditionalTweaks (Win11 + Edge)
- [x] Interactive menu with 4 sections
- [x] 4 presets (Desktop/Laptop × Fresh/Used)
- [x] Network submenu (DNS providers, IPv4/IPv6, diagnostics)
- [x] Power submenu (hibernation, power plans)
- [x] Winget software installer
- [x] OfficeDeploy via ODT (.office-2024/)
- [x] Chocolatey software install script

---

## TASK-001: Infrastructure + Missing Features
**File:** datatrade-machine-prep.ps1, install-software-chocolatey.ps1

- [ ] Write-Log function + auto-create logs/ on startup
- [ ] Backup-Registry function + auto-create reg-backup/ before Apply-RegistryTweaks
- [ ] Fix Create-RestorePoint: bypass Windows 24h cooldown via SystemRestorePointCreationFrequency
- [ ] Add OOShutUp10 to Debloat menu (winget install → run → winget uninstall)
- [ ] Additional safe optimizations: disable SysMain (optional), disable WerSvc, clear thumbnail cache, clear Delivery Optimization cache
- [ ] Fix chocolatey cleanup: replace `choco clean --yes` with `choco cache remove`, add real cache paths, fix temp removal logic

---

## TASK-002: Preset Step Selection + Disk Optimization
**File:** datatrade-machine-prep.ps1
**Depends on:** TASK-001

- [ ] Extract inline preset blocks into Core functions (prerequisite)
- [ ] Define step tables per profile (label, function, recommended flag)
- [ ] Preset run mode: "Run ALL" vs "Select manually"
- [ ] Step selection UI: numbered list, ★ on recommended, 'rec' shortcut for recommended-only
- [ ] Get-PrimaryDiskType (SSD vs HDD detection for C:)
- [ ] Optimize-Disk-Core: SSD → Optimize-Volume -ReTrim / HDD → Optimize-Volume -Defrag
- [ ] Add disk optimization to Debloat menu (standalone) and step tables

---

## Backlog (future)
- [ ] Dry-run mode (show what would run, no changes)
- [ ] Rollback script (restore from reg-backup + re-enable services)
- [ ] Log viewer option in Finalize menu
