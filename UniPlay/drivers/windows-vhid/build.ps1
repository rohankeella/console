param(
    [ValidateSet("Debug", "Release")]
    [string]$Configuration = "Release",
    [ValidateSet("x64", "ARM64")]
    [string]$Platform = "x64"
)

$ErrorActionPreference = "Stop"

$infPath = Join-Path $PSScriptRoot "uniplay_vhid.inf"
if (-not (Test-Path $infPath)) {
    throw "Missing INF file: $infPath"
}

Write-Host "Validating driver metadata in $PSScriptRoot ($Configuration | $Platform)..."
$infVerif = Get-Command infverif.exe -ErrorAction SilentlyContinue
if ($infVerif) {
    & $infVerif.Source /w $infPath
    if ($LASTEXITCODE -ne 0) {
        throw "infverif failed with exit code $LASTEXITCODE"
    }
} else {
    Write-Warning "WDK infverif.exe not found on PATH; skipping WDK INF verification."
}

Write-Host "Driver validation completed."
