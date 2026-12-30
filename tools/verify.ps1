[CmdletBinding()]
param(
    [ValidateSet("Sim", "Full")]
    [string]$Level = "Full",

    [string]$GodotExe = "",

    [switch]$SkipScreenshots
)

$ErrorActionPreference = "Stop"

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$SlnPath = Join-Path $RepoRoot "Paraverse.sln"
$LocalEnvPath = Join-Path $PSScriptRoot "local.env.ps1"
$SmokeOutDir = Join-Path $RepoRoot "build\smoke"

function Write-Step {
    param([string]$Message)
    Write-Host "`n=== [Paraverse Verify] $Message ===" -ForegroundColor Cyan
}

function Resolve-GodotConsoleExe {
    param([string]$ExplicitPath)

    if (-not [string]::IsNullOrWhiteSpace($ExplicitPath)) {
        if (Test-Path $ExplicitPath) { return (Resolve-Path $ExplicitPath).Path }
        throw "Explicit -GodotExe path does not exist: $ExplicitPath"
    }

    if (-not [string]::IsNullOrWhiteSpace($env:GODOT_EXE) -and (Test-Path $env:GODOT_EXE)) {
        return (Resolve-Path $env:GODOT_EXE).Path
    }

    if (Test-Path $LocalEnvPath) {
        $GodotConsoleExe = $null
        . $LocalEnvPath
        if (-not [string]::IsNullOrWhiteSpace($GodotConsoleExe) -and (Test-Path $GodotConsoleExe)) {
            return (Resolve-Path $GodotConsoleExe).Path
        }
    }

    $cmd = Get-Command "Godot*console*.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($null -ne $cmd) { return $cmd.Source }

    $searchRoots = @(
        "D:\",
        "C:\Program Files",
        "C:\Tools",
        "D:\Tools",
        "D:\Software",
        "$env:USERPROFILE\Downloads"
    )
    foreach ($root in $searchRoots) {
        if (-not (Test-Path $root)) { continue }
        $candidate = Get-ChildItem -Path $root -Filter "Godot*4.8*mono*console*.exe" -Depth 2 -ErrorAction SilentlyContinue |
            Sort-Object LastWriteTime -Descending |
            Select-Object -First 1
        if ($null -ne $candidate) { return $candidate.FullName }
    }

    throw "Could not auto-detect Godot 4.8 Mono console executable. Set `$env:GODOT_EXE or configure tools/local.env.ps1 (see tools/local.env.example.ps1)."
}

function Assert-NoGodotErrors {
    param(
        [string]$StageName,
        [string[]]$Lines
    )
    $errorPatterns = @(
        "SCRIPT ERROR:",
        "Failed to initialize simulation data",
        "SimBridge Autoload missing",
        "Failed to load res://",
        "Simulation clock did not advance",
        "Parse Error:",
        "Unable to load .NET assembly"
    )
    foreach ($line in $Lines) {
        foreach ($pat in $errorPatterns) {
            if ($line -match [regex]::Escape($pat)) {
                throw "[$StageName] Detected fatal Godot log error: $line"
            }
        }
    }
}

Push-Location $RepoRoot
try {
    # 1. C# Build
    Write-Step "1/4 dotnet build Paraverse.sln"
    & dotnet build $SlnPath --nologo
    if ($LASTEXITCODE -ne 0) {
        throw "dotnet build failed with exit code $LASTEXITCODE."
    }

    # 2. C# Unit Tests
    Write-Step "2/4 dotnet test Paraverse.sln"
    & dotnet test $SlnPath --no-build --nologo
    if ($LASTEXITCODE -ne 0) {
        throw "dotnet test failed with exit code $LASTEXITCODE."
    }

    if ($Level -eq "Sim") {
        Write-Host "`n[PASS] L1 Sim verification succeeded." -ForegroundColor Green
        exit 0
    }

    # 3. Godot 4.8 Headless Import Check
    $resolvedGodot = Resolve-GodotConsoleExe -ExplicitPath $GodotExe
    $godotVersion = (& $resolvedGodot --version 2>&1) | Select-Object -First 1
    Write-Step "3/4 Godot headless import check ($godotVersion)"
    Write-Host "GodotExe: $resolvedGodot"

    $prevEap = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    $importOutput = & $resolvedGodot --headless --path $RepoRoot --import 2>&1
    $importExit = $LASTEXITCODE
    $ErrorActionPreference = $prevEap

    $importOutput | ForEach-Object { Write-Host $_ }
    if ($importExit -ne 0) {
        throw "Godot headless import failed with exit code $importExit."
    }
    Assert-NoGodotErrors -StageName "HeadlessImport" -Lines ($importOutput | ForEach-Object { "$_" })

    # 4. Real-scene Smoke Test & Screenshots
    Write-Step "4/4 Godot smoke_test.tscn run"
    if (-not (Test-Path $SmokeOutDir)) {
        New-Item -ItemType Directory -Path $SmokeOutDir -Force | Out-Null
    }
    $overviewShot = Join-Path $SmokeOutDir "overview.png"
    $fleetShot = Join-Path $SmokeOutDir "fleet.png"

    $smokeArgs = @("--path", $RepoRoot, "res://tools/smoke_test.tscn")
    if (-not $SkipScreenshots) {
        if (Test-Path $overviewShot) { Remove-Item $overviewShot -Force }
        if (Test-Path $fleetShot) { Remove-Item $fleetShot -Force }
        $smokeArgs += @("--", "--shot", $overviewShot, "--fleet-shot", $fleetShot)
    }

    $prevEap = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    $smokeOutput = & $resolvedGodot @smokeArgs 2>&1
    $smokeExit = $LASTEXITCODE
    $ErrorActionPreference = $prevEap

    $smokeOutput | ForEach-Object { Write-Host $_ }
    if ($smokeExit -ne 0) {
        throw "Godot smoke_test.tscn failed with exit code $smokeExit."
    }
    Assert-NoGodotErrors -StageName "SmokeTest" -Lines ($smokeOutput | ForEach-Object { "$_" })

    if (-not $SkipScreenshots) {
        if (-not (Test-Path $overviewShot) -or -not (Test-Path $fleetShot)) {
            throw "Expected smoke screenshots were not generated under $SmokeOutDir."
        }
        Write-Host "Screenshots generated:" -ForegroundColor Green
        Write-Host "  - $overviewShot"
        Write-Host "  - $fleetShot"
    }

    Write-Host "`n[PASS] L2 Full verification succeeded (Godot $godotVersion)." -ForegroundColor Green
    exit 0
}
finally {
    Pop-Location
}
