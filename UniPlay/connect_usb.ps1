param(
    [int]$Port = 26760
)

$ErrorActionPreference = "Stop"

$adb = Get-Command adb -ErrorAction SilentlyContinue
if (-not $adb) {
    Write-Warning "adb.exe not found on PATH. Install Android Platform-Tools, or use Android USB Tethering (Settings -> Hotspot & tethering -> USB tethering) with Wi-Fi/Tether UDP mode."
    Write-Host ""
    Write-Host "Available local IPv4 addresses for USB Tethering / Wi-Fi:"
    Get-NetIPAddress -AddressFamily IPv4 |
        Where-Object { $_.IPAddress -ne "127.0.0.1" -and $_.PrefixOrigin -ne "WellKnown" } |
        Select-Object InterfaceAlias, IPAddress |
        Format-Table -AutoSize
    exit 0
}

Write-Host "Checking connected USB devices..."
& $adb.Source devices
Write-Host "Setting up ADB USB reverse tunnel tcp:$Port -> tcp:$Port ..."
& $adb.Source reverse "tcp:$Port" "tcp:$Port"
if ($LASTEXITCODE -ne 0) {
    throw "adb reverse failed. Ensure USB Debugging is enabled and authorized on your phone."
}

Write-Host "USB tunnel ready! Open the UniPlay mobile app, choose 'USB Cable (ADB)', and tap Connect (127.0.0.1:$Port)."
