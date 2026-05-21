# DataTrade Machine Prep Script - Modules

## System Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                  datatrade-machine-prep.ps1                      │
│                     (Interactive Menu)                           │
└──────────────────────────┬──────────────────────────────────────┘
                           │
     ┌─────────┬───────────┼───────────┬─────────┐
     │         │           │           │         │
     ▼         ▼           ▼           ▼         ▼
┌─────────┐ ┌─────────┐ ┌─────────┐ ┌─────────┐ ┌─────────┐
│ Section │ │ Section │ │ Section │ │ Section │ │ Section │
│    1    │ │    2    │ │    3    │ │    4    │ │    5    │
│ System  │ │Software │ │ Debloat │ │Security │ │Finalize │
└─────────┘ └─────────┘ └─────────┘ └─────────┘ └─────────┘
```

---

## Section 1: System & Updates

### Functions

| Option | Function | Description |
|--------|----------|-------------|
| 1 | Open-WindowsUpdate | Opens Windows Update settings |
| 2 | Open-DeviceManager | Opens Device Manager |
| 3 | Open-DriverInstaller | Opens SDI download page |
| 4 | Run-ActivationScript | Runs MAS activation script |
| 5 | Show-NetworkMenu | DNS, IPv4, network config submenu |
| 6 | Show-PowerMenu | Hibernation & power plan submenu |
| 7 | Apply-UITweaks | System-wide UI optimizations |
| 8 | Create-RestorePoint | Creates system restore point |
| 9 | Set-ComputerNamePrompt | Renames computer |
| A | Set-TimeZonePrompt | Sets time zone |
| B | Toggle-RemoteDesktop | Enable/disable RDP |

### Network Submenu

| Option | Function | Description |
|--------|----------|-------------|
| 1 | Open Network Settings | Opens Windows network settings |
| 2 | Set-DNSServers | Cloudflare (1.1.1.1) |
| 3 | Set-DNSServers | Google (8.8.8.8) |
| 4 | Set-DNSServers | Quad9 (9.9.9.9) |
| 5 | Reset-DNS | Reset to DHCP |
| 6 | Show-NetworkConfig | Display current config |
| 7 | Flush-DNS | Clear DNS cache |
| 8 | Reset-NetworkStack | Reset Winsock/IP stack |

### Power Submenu

| Option | Function | Description |
|--------|----------|-------------|
| 1 | Disable-Hibernation | Desktop mode (frees disk space) |
| 2 | Enable-Hibernation | Laptop mode |
| 3-5 | Set-PowerPlan | High Performance/Balanced/Power Saver |
| 6 | Open Power Options | Opens powercfg.cpl |

---

## Section 2: Software Install

### Functions

| Option | Function | Description |
|--------|----------|-------------|
| 1 | Run-SoftwareInstallScript | Runs software-install.ps1 |
| 2 | Run-OfficeInstallScript | Runs office-install.ps1 |
| 3 | Open-CTTWinUtil | Opens Chris Titus Tech WinUtil |
| 4 | Show-WingetInstallMenu | Winget software installer |

### Winget Software Menu

- **Browsers:** Chrome, Firefox, Brave
- **Utilities:** 7-Zip, VLC, Notepad++
- **Development:** VS Code, Git
- **Communication:** Discord, Zoom

---

## Section 3: Debloat

### Functions

| Option | Function | Description |
|--------|----------|-------------|
| 1 | Remove-Bloatware | Remove 120+ bloatware apps |
| 2 | Disable-UnnecessaryServices | Disable telemetry/privacy services |
| 3 | Apply-RegistryTweaks | Privacy/performance registry mods |
| 4 | Apply-PrivacySettings | Restrict app permissions |
| 5 | Manage-ScheduledTasks | Open Task Scheduler |
| 6 | Apply-AdditionalTweaks | Windows 11 + Edge debloat |
| 7 | Run-DiskCleanup | Opens Disk Cleanup utility |
| 8 | Clean-TempFiles | Cleans temp/prefetch/recent |
| 9 | Remove-OneDrive | Uninstalls OneDrive completely |
| A | Run-AllDebloat | Runs options 1-6 in sequence |

### Remove-Bloatware (120+ Apps)

**Microsoft Communication:**
- Teams, Skype, Messaging, Phone Link, Mail, Outlook, People

**Microsoft AI:**
- Copilot, Cortana, Windows AI features

**Microsoft Entertainment:**
- Solitaire, Minecraft, Groove, Films & TV, Clipchamp

**Microsoft Bing:**
- News, Weather, Finance, Sports, Translator, Travel

**Microsoft Xbox:**
- All Xbox apps, Gaming Overlay, Game DVR

**Microsoft Productivity:**
- Tips, Get Help, Todos, Feedback Hub, Alarms, Maps, OneNote

**Third-Party Bundleware:**
- Social: Disney, Spotify, Netflix, Facebook, TikTok, etc.
- Games: CandyCrush, BubbleWitch, Roblox, etc.
- Media: Plex, Shazam, Pandora, iHeartRadio, etc.
- Utilities: DrawboardPDF, WinZip, Duolingo, etc.

**OEM Bloatware:**
- HP (15 apps): HPJumpStarts, HPSupportAssistant, myHP, etc.
- Dell (4 apps): DellCommandUpdate, DellSupportAssist, etc.
- Lenovo (3 apps): LenovoCompanion, LenovoSettings, etc.

### Disable-UnnecessaryServices

**Disabled:**
- Telemetry: DiagTrack, dmwappushservice
- Xbox: XboxGipSvc, XblAuthManager, XblGameSave, XboxNetApiSvc
- Location: lfsvc, SensrSvc, SensorDataService, SensorService
- Privacy: CDPSvc, WpnService, OneSyncSvc, MessagingService
- Remote: RemoteAccess, RemoteRegistry, Wecsvc
- Other: MapsBroker, WalletService, wisvc, icssvc

**Preserved (UX):**
- WSearch, Themes, ShellHWDetection, DeviceInstall
- WlanSvc, BluetoothUserService, Spooler, WerSvc

### Apply-RegistryTweaks

| Category | Changes |
|----------|---------|
| Telemetry | AllowTelemetry=0, CEIP disabled, AutoLoggers disabled |
| Search | Cortana disabled, Bing search disabled (WSearch preserved) |
| Advertising | Advertising ID disabled (user + GP) |
| Input Data | Inking, typing, linguistic collection blocked |
| Content | App suggestions, silent installs, spotlight disabled |
| Activity | Activity history, timeline disabled |
| Feedback | Feedback frequency minimized |
| WiFi | WiFi Sense disabled |
| Delivery Opt | Local only (no P2P over internet) |
| Windows Update | Notify only, no forced restarts |

### Apply-AdditionalTweaks (Windows 11)

**Windows 11 AI:**
- Copilot disabled (registry + policy)
- Recall disabled
- Widgets disabled

**Taskbar:**
- Search box hidden
- Task View button hidden
- Widgets button hidden
- Chat/Teams button hidden
- Copilot button hidden

**UI:**
- Classic context menu restored (Win10 style)
- Start menu recommended section hidden
- Animations disabled
- Transparency disabled

**Edge Debloat:**
- Telemetry disabled
- Shopping assistant disabled
- Collections disabled
- Sidebar/Hub disabled
- Copilot in Edge disabled
- First run experience hidden

---

## Section 4: Security

### Functions

| Option | Function | Description |
|--------|----------|-------------|
| 1 | Open Windows Security | Opens Defender |
| 2 | Open Firewall Settings | Opens firewall.cpl |
| 3 | Configure-UAC | Set UAC notification level |
| 4 | Toggle-SMBv1 | Enable/disable SMBv1 protocol |
| 5 | Clear-EventLogs | Clear Windows event logs |
| 6 | Remove-Printers | Remove pre-installed printers |
| 7 | Open Startup Programs | Opens Task Manager startup tab |

---

## Section 5: Finalize

### Functions

| Option | Function | Description |
|--------|----------|-------------|
| 1 | Run-FullMachinePrep | Runs all operations in sequence |
| 2 | Generate-SystemReport | Creates detailed system report |
| 3 | Restart-Explorer | Restarts Windows Explorer |
| 4 | Restart-Computer-Prompt | Restarts the computer |

### Run-FullMachinePrep Sequence

1. Create system restore point
2. Remove bloatware (120+ apps)
3. Disable unnecessary services
4. Apply privacy registry tweaks
5. Restrict app permissions
6. Apply Windows 11 tweaks
7. Clean temporary files
8. Apply UI tweaks

---

## Risk Levels

| Function | Risk | Notes |
|----------|------|-------|
| Remove-Bloatware | LOW | Apps can be reinstalled from Store |
| Disable-UnnecessaryServices | LOW | Essential services preserved |
| Apply-RegistryTweaks | LOW | Search works, reversible |
| Apply-PrivacySettings | LOW | Blocks app permissions only |
| Apply-AdditionalTweaks | LOW | Cosmetic + Win11 specific |
| Remove-OneDrive | MEDIUM | Complete removal, reinstallable |
| Clear-EventLogs | LOW | Logs can be regenerated |
| Reset-NetworkStack | MEDIUM | May require reboot |

---

## Rollback Commands

```powershell
# Re-enable a service
Set-Service [ServiceName] -StartupType Manual
sc.exe start [ServiceName]

# Restore Windows 11 context menu
Remove-Item -Path "HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}" -Recurse

# Re-enable Copilot
Remove-ItemProperty -Path "HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot" -Name "TurnOffWindowsCopilot"

# Re-enable taskbar items
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "ShowTaskViewButton" -Value 1
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarDa" -Value 1
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search" -Name "SearchboxTaskbarMode" -Value 1

# Re-enable hibernation
powercfg /hibernate on

# Restart Explorer for changes
Stop-Process -Name explorer -Force
Start-Process explorer
```
