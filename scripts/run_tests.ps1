#!/usr/bin/env pwsh
# Runs gdUnit4 tests headlessly.
# Usage: ./scripts/run_tests.ps1
# Requires: Godot 4 on PATH as `godot` (or set GODOT_BIN env var) and gdUnit4 installed (./scripts/setup.ps1).

$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent $PSScriptRoot
$GodotBin = if ($env:GODOT_BIN) { $env:GODOT_BIN } else { "godot" }
$ReportDir = Join-Path $RepoRoot "reports"

if (-not (Test-Path (Join-Path $RepoRoot "addons/gdUnit4"))) {
    throw "gdUnit4 is not installed. Run ./scripts/setup.ps1 first."
}

New-Item -ItemType Directory -Force -Path $ReportDir | Out-Null

Write-Host "==> Running tests"
Write-Host "Godot: $GodotBin"

# NOTE: gdUnit4 CLI flags can vary by version. Adjust as needed for your installed version.
# Common flags: -a <test dir>  --ignoreHeadlessMode  -c (continue on failures)
# For coverage (version-dependent), consult gdUnit4 docs and add the appropriate flag(s).
& $GodotBin --headless --path $RepoRoot -s "res://addons/gdUnit4/bin/GdUnitCmdTool.gd" `
    -a "res://test" `
    --ignoreHeadlessMode `
    -c `
    --report-directory "$ReportDir"

$exitCode = $LASTEXITCODE
if ($exitCode -ne 0) {
    Write-Error "Tests failed (exit code $exitCode). See $ReportDir for reports."
    exit $exitCode
}

Write-Host "Tests passed. Reports: $ReportDir"
