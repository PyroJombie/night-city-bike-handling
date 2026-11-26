# Night City Bike Handling - patch script
# Applies bike handling fixes to a local Cyber Vehicle Overhaul (CVO) install.
# Original files are backed up next to them as *.lua.bak
#
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\tools\patch-cvo.ps1
#   powershell -ExecutionPolicy Bypass -File .\tools\patch-cvo.ps1 -GamePath "C:\Games\Cyberpunk 2077"
#   powershell -ExecutionPolicy Bypass -File .\tools\patch-cvo.ps1 -SkipGVF

param(
    [string]$GamePath = "",
    [switch]$SkipGVF
)

$ErrorActionPreference = "Stop"

function Find-GamePath {
    $candidates = @(
        "C:\Steam\steamapps\common\Cyberpunk 2077",
        "C:\Program Files (x86)\Steam\steamapps\common\Cyberpunk 2077",
        "C:\Program Files\Steam\steamapps\common\Cyberpunk 2077",
        "C:\Games\Cyberpunk 2077",
        "D:\Steam\steamapps\common\Cyberpunk 2077",
        "D:\Games\Cyberpunk 2077"
    )
    foreach ($c in $candidates) {
        if (Test-Path (Join-Path $c "bin\x64\Cyberpunk2077.exe")) { return $c }
    }
    # try Steam library folders
    $steam = (Get-ItemProperty "HKCU:\Software\Valve\Steam" -ErrorAction SilentlyContinue).SteamPath
    if ($steam) {
        $vdf = Join-Path $steam "steamapps\libraryfolders.vdf"
        if (Test-Path $vdf) {
            foreach ($line in Get-Content $vdf) {
                if ($line -match '"path"\s+"(.+)"') {
                    $p = Join-Path ($Matches[1] -replace '\\\\','\') "steamapps\common\Cyberpunk 2077"
                    if (Test-Path (Join-Path $p "bin\x64\Cyberpunk2077.exe")) { return $p }
                }
            }
        }
        $p = Join-Path $steam "steamapps\common\Cyberpunk 2077"
        if (Test-Path (Join-Path $p "bin\x64\Cyberpunk2077.exe")) { return $p }
    }
    return $null
}

if (-not $GamePath) {
    $GamePath = Find-GamePath
    if (-not $GamePath) {
        $GamePath = Read-Host "Cyberpunk 2077 install folder not found. Enter full path"
    }
}

if (-not (Test-Path (Join-Path $GamePath "bin\x64\Cyberpunk2077.exe"))) {
    Write-Host "ERROR: Cyberpunk2077.exe not found in '$GamePath'" -ForegroundColor Red
    exit 1
}

$modules = Join-Path $GamePath "bin\x64\plugins\cyber_engine_tweaks\mods\Cyber Vehicle Overhaul\modules"
if (-not (Test-Path $modules)) {
    Write-Host "ERROR: CVO not found at '$modules'" -ForegroundColor Red
    Write-Host "Install Cyber Vehicle Overhaul first." -ForegroundColor Yellow
    exit 1
}

Write-Host "Game:    $GamePath"
Write-Host "CVO:     $modules"
Write-Host ""

# ---------------------------------------------------------------- CVO patches
$patches = @{
    "arch_superbike_tweak.lua" = @(
        @('MaxTorque = 245\*MaxTorqueMult', 'MaxTorque = 285*MaxTorqueMult'),
        @('airResistanceFactor = 0\.7 --DEFAULT', 'airResistanceFactor = 0.55 --DEFAULT'),
        @('BikeMaxTilt = 45', 'BikeMaxTilt = 79'),
        @('BikeTiltSpeed = 92', 'BikeTiltSpeed = 225'),
        @('BikeTiltReturnSpeed = 97', 'BikeTiltReturnSpeed = 110'),
        @('MomentOfInertia = Vector3\.new\(220, 142, 310\)', 'MomentOfInertia = Vector3.new(220, 42, 210)'),
        @('WheelsFrictionMapToSet = \[\[BikeDrivingFrictionMap\.DirtTire\]\]', 'WheelsFrictionMapToSet = [[BikeDrivingFrictionMap.Default]]'),
        @('burnOutGripBonus = 4\.0', 'burnOutGripBonus = 7.0'),
        @('gripBonusMaxLaunchSpeed = 1\.75', 'gripBonusMaxLaunchSpeed = 9.75'),
        @('gripBonusMaxSpeedMultiplier = 1\.1', 'gripBonusMaxSpeedMultiplier = 1.9'),
        @('ForwardWeightTransferFactor = 0\.01', 'ForwardWeightTransferFactor = 1.0'),
        @('MaxBrakingTorqueFront = 600\*BrakingTorqueMult', 'MaxBrakingTorqueFront = 1100*BrakingTorqueMult'),
        @('MaxBrakingTorqueRear = 600\*BrakingTorqueMult', 'MaxBrakingTorqueRear = 1000*BrakingTorqueMult'),
        @('BrakingFrictionFactor = 0\.75\*BrakingFrictionFactorMult', 'BrakingFrictionFactor = 1.25*BrakingFrictionFactorMult')
    )
    "arch_superbike_jackie_tweak.lua" = @(
        @('MaxTorque = 255\*MaxTorqueMult', 'MaxTorque = 295*MaxTorqueMult'),
        @('airResistanceFactor = 0\.69 --DEFAULT', 'airResistanceFactor = 0.54 --DEFAULT'),
        @('BikeMaxTilt = 45', 'BikeMaxTilt = 79'),
        @('BikeTiltSpeed = 92', 'BikeTiltSpeed = 225'),
        @('BikeTiltReturnSpeed = 97', 'BikeTiltReturnSpeed = 110'),
        @('MomentOfInertia = Vector3\.new\(220, 142, 310\)', 'MomentOfInertia = Vector3.new(220, 42, 210)'),
        @('WheelsFrictionMapToSet = \[\[BikeDrivingFrictionMap\.DirtTire\]\]', 'WheelsFrictionMapToSet = [[BikeDrivingFrictionMap.Default]]'),
        @('burnOutGripBonus = 4\.0', 'burnOutGripBonus = 7.0'),
        @('gripBonusMaxLaunchSpeed = 1\.75', 'gripBonusMaxLaunchSpeed = 9.75'),
        @('gripBonusMaxSpeedMultiplier = 1\.1', 'gripBonusMaxSpeedMultiplier = 1.9'),
        @('ForwardWeightTransferFactor = 0\.01', 'ForwardWeightTransferFactor = 1.0'),
        @('MaxBrakingTorqueFront = 600\*BrakingTorqueMult', 'MaxBrakingTorqueFront = 1100*BrakingTorqueMult'),
        @('MaxBrakingTorqueRear = 600\*BrakingTorqueMult', 'MaxBrakingTorqueRear = 1000*BrakingTorqueMult'),
        @('BrakingFrictionFactor = 0\.75\*BrakingFrictionFactorMult', 'BrakingFrictionFactor = 1.25*BrakingFrictionFactorMult'),
        @('(?m)^--\tTweakDB:SetFlat\(RearWheelSuspension\.\."\.maxBrakingTorque", MaxBrakingTorqueRear\)', "`tTweakDB:SetFlat(RearWheelSuspension..`".maxBrakingTorque`", MaxBrakingTorqueRear)")
    )
    "brennan_apollo_tweak.lua" = @(
        @('MaxBrakingTorqueFront = 840\.0', 'MaxBrakingTorqueFront = 1200'),
        @('MaxBrakingTorqueRear = 460\.0', 'MaxBrakingTorqueRear = 850'),
        @('BrakingFrictionFactor = 0\.8', 'BrakingFrictionFactor = 1.3'),
        @('ForwardWeightTransferFactor = 0\.01', 'ForwardWeightTransferFactor = 1.0'),
        @('WheelsFrictionMapToSet = \[\[BikeDrivingFrictionMap\.DirtTire\]\]', 'WheelsFrictionMapToSet = [[BikeDrivingFrictionMap.Default]]')
    )
    "kusanagi_ct3x_tweak.lua" = @(
        @('MaxBrakingTorqueFront = 650', 'MaxBrakingTorqueFront = 1200'),
        @('MaxBrakingTorqueRear = 550', 'MaxBrakingTorqueRear = 850'),
        @('BrakingFrictionFactor = 0\.90', 'BrakingFrictionFactor = 1.3'),
        @('ForwardWeightTransferFactor = 0\.01', 'ForwardWeightTransferFactor = 1.0'),
        @('WheelsFrictionMapToSet = \[\[BikeDrivingFrictionMap\.DirtTire\]\]', 'WheelsFrictionMapToSet = [[BikeDrivingFrictionMap.Default]]')
    )
    "_dlc_brennan_apollo_650s_tweak.lua" = @(
        @('MaxBrakingTorqueFront = 840\.0000', 'MaxBrakingTorqueFront = 1200'),
        @('MaxBrakingTorqueRear = 460\.0000', 'MaxBrakingTorqueRear = 850'),
        @('BrakingFrictionFactor = 0\.82', 'BrakingFrictionFactor = 1.3'),
        @('ForwardWeightTransferFactor = 0\.01', 'ForwardWeightTransferFactor = 1.0'),
        @('WheelsFrictionMapToSet = \[\[BikeDrivingFrictionMap\.DirtTire\]\]', 'WheelsFrictionMapToSet = [[BikeDrivingFrictionMap.Default]]')
    )
}

$changed = 0
foreach ($file in $patches.Keys) {
    $path = Join-Path $modules $file
    if (-not (Test-Path $path)) {
        Write-Host "  [skip] $file not found" -ForegroundColor DarkGray
        continue
    }

    $backup = "$path.bak"
    if (-not (Test-Path $backup)) { Copy-Item $path $backup -Force }

    $text = Get-Content $path -Raw
    $original = $text
    foreach ($pair in $patches[$file]) {
        $text = $text -replace $pair[0], $pair[1]
    }

    if ($text -ne $original) {
        Set-Content -LiteralPath $path -Value $text -Encoding UTF8
        Write-Host "  [patched] $file" -ForegroundColor Green
        $changed++
    } else {
        Write-Host "  [already] $file" -ForegroundColor DarkGray
    }
}

# ---------------------------------------------------------------- GVF patches
if (-not $SkipGVF) {
    $gvf = Join-Path $GamePath "r6\tweaks\General Vehicle Fixes"
    if (Test-Path $gvf) {
        Write-Host ""
        Write-Host "GVF found, disabling lean blockers..."

        foreach ($rel in @("Feature\DriveModelData.yaml", "Base\DriveHelpers\RotationLimiter.yaml")) {
            $p = Join-Path $gvf $rel
            if ((Test-Path $p) -and -not (Test-Path "$p.off")) {
                Rename-Item $p "$(Split-Path $p -Leaf).off" -Force
                Write-Host "  [off] $rel" -ForegroundColor Green
            } elseif (Test-Path "$p.off") {
                Write-Host "  [already off] $rel" -ForegroundColor DarkGray
            }
        }

        $bikeYaml = Join-Path $gvf "Base\Downforce\bike.yaml"
        if (Test-Path $bikeYaml) {
            if (-not (Test-Path "$bikeYaml.bak")) { Copy-Item $bikeYaml "$bikeYaml.bak" -Force }
            $t = Get-Content $bikeYaml -Raw
            $t2 = $t -replace 'maxSpeedFactorGround: 0\.1', 'maxSpeedFactorGround: 0.0' -replace 'maxSpeedFactorAir: -0\.9', 'maxSpeedFactorAir: 0.0'
            if ($t2 -ne $t) {
                Set-Content -LiteralPath $bikeYaml -Value $t2 -Encoding UTF8
                Write-Host "  [patched] Base\Downforce\bike.yaml (downforce -> 0)" -ForegroundColor Green
            }
        }
    }
}

Write-Host ""
Write-Host "Done. Patched $changed CVO file(s)." -ForegroundColor Cyan
Write-Host "Backups: *.lua.bak next to the originals." -ForegroundColor DarkGray
Write-Host "Rollback: tools\restore-cvo.ps1" -ForegroundColor DarkGray

