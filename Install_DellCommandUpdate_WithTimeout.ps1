
# Define variables
$msiPath = "C:\Temp\DellCommandUpdateApp.msi"
$logPath = "C:\Temp\DCU_InstallLog.txt"
$appName = "Dell Command | Update"
$msiUrl = "https://westbayhousing-my.sharepoint.com/personal/acordova_brilliantcorners_org/_layouts/15/download.aspx?SourceUrl=https://westbayhousing-my.sharepoint.com/:u:/g/personal/acordova_brilliantcorners_org/EbhyRsyTWR5JoIFDsGZU5q8BHOe150e0_DVIRvuo5YYK4A"

# Ensure Temp folder exists
if (!(Test-Path "C:\Temp")) {
    New-Item -Path "C:\Temp" -ItemType Directory -Force
}

# Log start
Add-Content -Path $logPath -Value "[$(Get-Date)] Starting Dell Command | Update MSI install..."

# Check if already installed
$installed = Get-WmiObject -Class Win32_Product | Where-Object { $_.Name -like "*$appName*" }

if ($installed) {
    Add-Content -Path $logPath -Value "[$(Get-Date)] $appName is already installed."
    Write-Host "$appName is already installed."
    exit 0
}

# Download MSI from OneDrive
try {
    Invoke-WebRequest -Uri $msiUrl -OutFile $msiPath
    Add-Content -Path $logPath -Value "[$(Get-Date)] MSI downloaded successfully."
} catch {
    Add-Content -Path $logPath -Value "[$(Get-Date)] Failed to download MSI: $_"
    Write-Host "Failed to download MSI: $_"
    exit 1
}

# Run silent MSI install with timeout
try {
    $process = Start-Process "msiexec.exe" -ArgumentList "/i `"$msiPath`" /qn" -PassThru
    $timeout = 300  # seconds
    $elapsed = 0

    while (!$process.HasExited -and $elapsed -lt $timeout) {
        Start-Sleep -Seconds 5
        $elapsed += 5
    }

    if (!$process.HasExited) {
        $process.Kill()
        Add-Content -Path $logPath -Value "[$(Get-Date)] MSI install timed out and was terminated."
        Write-Host "MSI install timed out and was terminated."
        exit 1
    }

    Add-Content -Path $logPath -Value "[$(Get-Date)] MSI exited with code $($process.ExitCode)."

    # Check if app installed
    $postInstall = Get-WmiObject -Class Win32_Product | Where-Object { $_.Name -like "*$appName*" }

    if ($postInstall) {
        Add-Content -Path $logPath -Value "[$(Get-Date)] $appName installed successfully."
        Write-Host "$appName installed successfully."
        exit 0
    } else {
        Add-Content -Path $logPath -Value "[$(Get-Date)] Installation failed."
        Write-Host "Installation failed."
        exit 1
    }
} catch {
    Add-Content -Path $logPath -Value "[$(Get-Date)] Error during installation: $_"
    Write-Host "Error during installation: $_"
    exit 1
}
