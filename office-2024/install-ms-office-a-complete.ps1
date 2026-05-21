# Office Installation Script - Fixed Version
# Requires Administrator privileges

# Get the script's folder (safe way)
$ScriptDir = Split-Path -Parent $PSCommandPath

# Define the path to the image file (relative to script folder)
$ImagePath = Join-Path $ScriptDir "ProPlus2024Retail.img"

# Define the path to the XML file (relative to script folder)
$ConfigXml = Join-Path $ScriptDir "ms-office-a-complete.xml"

# Validate required files exist
if (-not (Test-Path $ImagePath)) {
    Write-Error "Image file not found: $ImagePath"
    exit 1
}

if (-not (Test-Path $ConfigXml)) {
    Write-Error "Config XML file not found: $ConfigXml"
    exit 1
}

Write-Host "Starting Office installation process..."
Write-Host "Image: $ImagePath"
Write-Host "Config: $ConfigXml"

try {
    # Mount the image
    Write-Host "Mounting disk image..."
    $Mount = Mount-DiskImage -ImagePath $ImagePath -PassThru -ErrorAction Stop
    
    # Get the drive letter of the mounted image (more reliable method)
    $DriveLetter = $null
    $MaxRetries = 10
    $RetryCount = 0
    
    do {
        Start-Sleep -Seconds 1
        $Volume = $Mount | Get-Volume -ErrorAction SilentlyContinue
        if ($Volume -and $Volume.DriveLetter) {
            $DriveLetter = $Volume.DriveLetter + ":"
            break
        }
        $RetryCount++
        Write-Host "Waiting for drive letter assignment... (attempt $RetryCount/$MaxRetries)"
    } while ($RetryCount -lt $MaxRetries)
    
    if (-not $DriveLetter) {
        throw "Failed to get drive letter for mounted image"
    }
    
    Write-Host "Image mounted successfully on drive: $DriveLetter"
    
    # Full path to setup.exe in the office folder (standard Office layout)
    $SetupExe = Join-Path $DriveLetter "office\setup64.exe"
    
    # Verify setup64.exe exists
    if (-not (Test-Path $SetupExe)) {
        throw "Setup64.exe not found at: $SetupExe"
    }
    
    Write-Host "Found setup64.exe at: $SetupExe"
    Write-Host "Starting Office installation..."
    
    # Run setup64.exe with config XML
    $Process = Start-Process -FilePath $SetupExe -ArgumentList "/configure", "`"$ConfigXml`"" -Wait -PassThru -ErrorAction Stop
    
    # Check exit code
    if ($Process.ExitCode -eq 0) {
        Write-Host "Office installation completed successfully!" -ForegroundColor Green
    } else {
        Write-Warning "Setup64.exe exited with code: $($Process.ExitCode)"
        Write-Host "This may indicate an installation issue. Check the Office installation logs."
    }
    
} catch {
    Write-Error "An error occurred during installation: $($_.Exception.Message)"
    exit 1
} finally {
    # Always attempt to dismount the image
    if ($Mount) {
        try {
            Write-Host "Dismounting disk image..."
            Dismount-DiskImage -ImagePath $ImagePath -ErrorAction Stop
            Write-Host "Image dismounted successfully."
        } catch {
            Write-Warning "Failed to dismount image: $($_.Exception.Message)"
            Write-Host "You may need to manually dismount the image."
        }
    }
}

Write-Host "Script execution completed."