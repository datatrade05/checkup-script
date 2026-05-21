# Toolkit Modules

This directory contains modular scripts that handle specific functions within the Windows Setup Toolkit.

## Contents

- `choco-install.ps1` - Chocolatey package installation
- `driver-management.ps1` - Driver management
- `system-restore.ps1` - System restore point management
- `windows-settings.ps1` - Windows settings configuration
- `windows-update.ps1` - Windows update management
- `windows-version-specific.ps1` - Windows 10/11 specific optimizations

## Usage

These modules are called by the main toolkit scripts:
- `windows-setup-toolkit.ps1` (main menu interface)
- `run-all-toolkit.ps1` (all-in-one execution)

They can also be run individually if needed, though it's recommended to use the main toolkit interface for proper coordination and safety measures.

## Integration

All modules are integrated with the `WindowsSetupToolkit.psm1` PowerShell module for programmatic access to individual functions.