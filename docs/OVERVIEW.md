# Windows Debloat Script

**One-line:** PowerShell script to remove Windows bloatware and enhance privacy.

**Status:** MVP

---

## Problem

Windows comes with pre-installed apps, telemetry, and services that:
- Consume system resources
- Compromise user privacy
- Clutter the user experience

---

## Solution

Automated PowerShell script that:
- Removes bloatware apps (Microsoft and third-party)
- Disables unnecessary services
- Applies privacy-focused registry tweaks
- Preserves essential functionality (WiFi, printing, SmartScreen)

---

## Users

**For:**
- Power users who want a clean Windows install
- Privacy-conscious users
- IT admins deploying clean systems

**Not for:**
- Users who rely on Microsoft ecosystem apps
- Users unfamiliar with system administration

---

## Core Features

1. **Remove-Bloatware** - Removes 50+ unwanted apps (Teams, Xbox, Bing apps, third-party bundle-ware)
2. **Disable-UnnecessaryServices** - Disables telemetry, Xbox, and other non-essential services
3. **Apply-RegistryTweaks** - Disables Cortana, telemetry, app suggestions, activity history
4. **Apply-PrivacySettings** - Restricts app permissions (camera, mic, location, contacts)
5. **Apply-AdditionalTweaks** - Disables animations, transparency, Windows Spotlight

---

## Quick Start

```powershell
# Run all operations
.\datatrade-cleanup-script.ps1 -All

# Or selectively
.\datatrade-cleanup-script.ps1 -RemoveBloatware -PrivacySettings
```

---

## Safety

- Create a system restore point before running
- SmartScreen and essential services are preserved by default
- All changes are reversible
