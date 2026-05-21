# Windows Debloat Script - Architecture

## Stack

- **Language:** PowerShell 5.1+
- **Platform:** Windows 10/11
- **Privileges:** Administrator required

---

## Project Structure

```
datatrade-cleanup-script/
├── datatrade-cleanup-script.ps1   # Main script
├── modules/                        # Additional toolkit scripts
│   ├── choco-install.ps1          # Chocolatey package installation
│   ├── driver-management.ps1      # Driver management
│   ├── system-restore.ps1         # Restore point management
│   ├── windows-settings.ps1       # Windows settings config
│   ├── windows-update.ps1         # Update management
│   └── windows-version-specific.ps1
├── docs/                           # Documentation
│   ├── ai-stack/                  # AI workflow docs
│   ├── OVERVIEW.md
│   ├── ARCHITECTURE.md
│   ├── MODULES.md
│   └── TASKS.md
├── logs-old/                       # Archived logs
└── reg-backup/                     # Registry backups
```

---

## Parameters

| Parameter | Function | Scope |
|-----------|----------|-------|
| `-RemoveBloatware` | Remove-Bloatware | User/System |
| `-DisableServices` | Disable-UnnecessaryServices | System |
| `-RegistryTweaks` | Apply-RegistryTweaks | User/System |
| `-PrivacySettings` | Apply-PrivacySettings | User/System |
| `-ScheduledTasks` | Manage-ScheduledTasks | System |
| `-AdditionalTweaks` | Apply-AdditionalTweaks | User/System |
| `-All` | All functions | User/System |

---

## Implementation Status

### Working
- All 6 main functions operational
- Bloatware removal (temp + permanent)
- Service management
- Registry modifications
- Privacy settings

### Known Issues
- No confirmation prompts before changes
- No automatic rollback on error
- Limited logging

---

## Commands

```powershell
# Run with admin privileges
.\datatrade-cleanup-script.ps1 -All

# Create restore point first (recommended)
Checkpoint-Computer -Description "Before Debloat"

# Selective execution
.\datatrade-cleanup-script.ps1 -RemoveBloatware
.\datatrade-cleanup-script.ps1 -PrivacySettings -AdditionalTweaks
```
