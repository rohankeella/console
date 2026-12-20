param(
    [int]$UdpPort = 26760,
    [int]$HttpPort = 8000,
    [switch]$NoBrowser
)

$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
$sln = Join-Path $root "windows\UniPlay.sln"
$receiverDll = Join-Path $root "windows\UniPlayReceiver\bin\Release\net8.0\UniPlayReceiver.dll"
$backendDir = Join-Path $root "backend"

if (-not (Test-Path $receiverDll)) {
    Write-Host "Building Windows receiver..."
    dotnet build $sln --configuration Release --no-restore
    if ($LASTEXITCODE -ne 0) { throw "dotnet build failed" }
}

Write-Host "Starting UniPlayReceiver on UDP :$UdpPort ..."
$rxProc = Start-Process -FilePath "dotnet" -ArgumentList @($receiverDll, "$UdpPort") -PassThru -NoNewWindow

Write-Host "Starting UniPlay Backend + Web Controller on http://127.0.0.1:$HttpPort/controller ..."
$apiProc = Start-Process -FilePath "python" -ArgumentList @("-m", "uvicorn", "main:app", "--app-dir", $backendDir, "--host", "0.0.0.0", "--port", "$HttpPort") -PassThru -NoNewWindow

try {
    Start-Sleep -Seconds 2
    if (-not $NoBrowser) {
        Start-Process "http://127.0.0.1:$HttpPort/controller"
    }
    Write-Host "UniPlay combined controller stack is running. Press Ctrl+C to stop."
    Wait-Process -Id $apiProc.Id
}
finally {
    Write-Host "Stopping UniPlay services..."
    Stop-Process -Id $rxProc.Id -Force -ErrorAction SilentlyContinue
    Stop-Process -Id $apiProc.Id -Force -ErrorAction SilentlyContinue
}
