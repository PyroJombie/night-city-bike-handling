# Night City Bike Handling - rollback script
# Restores CVO *.lua files from *.lua.bak created by patch-cvo.ps1.
#
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\tools\restore-cvo.ps1
#   powershell -ExecutionPolicy Bypass -File .\tools\restore-cvo.ps1 -GamePath "C:\Games\Cyberpunk 2077"

param(
    [string]$GamePath = ""
)

$ErrorActionPreference = "Stop"

function Find-GamePath {
    $candidates = @(
        "C:\Steam\steamapps\common\Cyberpunk 2077",
        "C:\Program Files (x86)\Steam\steamapps\common\Cyberpunk 2077",
        "C:\Games\Cyberpunk 2077",
        "D:\Steam\steamapps\common\Cyberpunk 2077",
        "D:\Games\Cyberpunk 2077"
    )
    foreach ($c in $candidates) {
        if (Test-Path (Join-Path $c "bin\x64\Cyberpunk2077.exe")) { return $c }
    }
    return $null
}

if (-not $GamePath) {
    $GamePath = Find-GamePath
    if (-not $GamePath) { $GamePath = Read-Host "Enter Cyberpunk 2077 folder" }
}

$modules = Join-Path $GamePath "bin\x64\plugins\cyber_engine_tweaks\mods\Cyber Vehicle Overhaul\modules"
if (-not (Test-Path $modules)) {
    Write-Host "ERROR: CVO not found: $modules" -ForegroundColor Red
    exit 1
}

$restored = 0
Get-ChildItem $modules -Filter "*.lua.bak" | ForEach-Object {
    $target = $_.FullName -replace "\.bak$", ""
    Copy-Item $_.FullName $target -Force
    Write-Host "  [restored] $(Split-Path $target -Leaf)" -ForegroundColor Green
    $restored++
}

Write-Host ""
Write-Host "Restored $restored file(s)." -ForegroundColor Cyan
Write-Host "GVF files (DriveModelData/RotationLimiter/bike.yaml) need manual revert from *.off / *.bak if desired." -ForegroundColor DarkGray
