#!/usr/bin/env pwsh
# Builds a Windows export and packages it into a single installer .exe (Inno Setup).
#
# Prereqs:
#   - Godot 4 installed (set GODOT_BIN or have `godot` on PATH)
#   - Inno Setup 6 installed (ISCC.exe on PATH or default location)
#   - A Windows Desktop export preset configured in Godot (see docs/modules/installer.md)
#
# Usage:
#   ./scripts/build_installer.ps1
#   ./scripts/build_installer.ps1 -Preset "Windows Desktop" -AppExe "Game.exe"

param(
    [string]$Preset = "Windows Desktop",
    [string]$AppExe = "Game.exe",
    [string]$Version = ""
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $PSScriptRoot
$GodotBin = if ($env:GODOT_BIN) { $env:GODOT_BIN } else { "godot" }
$BuildDir = Join-Path $RepoRoot "build\windows"
$ExportPath = Join-Path $BuildDir $AppExe
$IssPath = Join-Path $RepoRoot "installer\windows\installer.iss"
$Iscc = if ($env:ISCC_BIN) { $env:ISCC_BIN } else { "ISCC.exe" }

if (-not $Version) {
    $project = Get-Content (Join-Path $RepoRoot "project.godot") -Raw
    if ($project -match 'config/version="([^"]+)"') { $Version = $Matches[1] } else { $Version = "0.0.0" }
}

Write-Host "==> Building Windows export"
New-Item -ItemType Directory -Force -Path $BuildDir | Out-Null

& $GodotBin --headless --path $RepoRoot --export-release $Preset $ExportPath
if ($LASTEXITCODE -ne 0) {
    throw "Godot export failed. Ensure a '$Preset' export preset exists (Project > Export)."
}

if (-not (Test-Path $ExportPath)) {
    throw "Expected export not found at $ExportPath"
}

# Resolve ISCC if not on PATH
$isccCmd = Get-Command $Iscc -ErrorAction SilentlyContinue
if (-not $isccCmd) {
    $defaultIscc = "C:\Program Files (x86)\Inno Setup 6\ISCC.exe"
    if (Test-Path $defaultIscc) {
        $Iscc = $defaultIscc
    } else {
        throw "ISCC.exe not found. Install Inno Setup 6 or set ISCC_BIN."
    }
} else {
    $Iscc = $isccCmd.Source
}

Write-Host "==> Building installer (single exe)"
& $Iscc "/DAppVersion=$Version" "/DAppExeName=$AppExe" $IssPath
if ($LASTEXITCODE -ne 0) {
    throw "Inno Setup build failed."
}

Write-Host "Installer build complete. Output: build/installer/"
Write-Host "Version: $Version"
