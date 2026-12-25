#!/usr/bin/env pwsh
# Installs project tooling (gdUnit4) for local development.
# Run from the repo root: ./scripts/setup.ps1

$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent $PSScriptRoot
$AddonsDir = Join-Path $RepoRoot "addons"
$GdUnitDir = Join-Path $AddonsDir "gdUnit4"
# Default pinned version. Pick a gdUnit4 version compatible with your Godot version.
# See https://github.com/MikeSchulze/gdUnit4/releases
$GdUnitVersion = if ($env:GDUNIT_VERSION) { $env:GDUNIT_VERSION } else { "v6.0.3" }
$ZipUrl = "https://github.com/MikeSchulze/gdUnit4/archive/refs/tags/$GdUnitVersion.zip"
$TmpZip = Join-Path ([System.IO.Path]::GetTempPath()) "gdUnit4-$GdUnitVersion.zip"
$TmpExtract = Join-Path ([System.IO.Path]::GetTempPath()) "gdUnit4-extract-$GdUnitVersion"

Write-Host "==> Godot Game Template setup"
Write-Host "Repo root: $RepoRoot"
Write-Host "gdUnit4 version: $GdUnitVersion"

if (Test-Path $GdUnitDir) {
    Write-Host "gdUnit4 already exists at $GdUnitDir"
    Write-Host "Delete it first if you want to reinstall."
    exit 0
}

New-Item -ItemType Directory -Force -Path $AddonsDir | Out-Null

Write-Host "Downloading $ZipUrl"
Invoke-WebRequest -Uri $ZipUrl -OutFile $TmpZip

if (Test-Path $TmpExtract) {
    Remove-Item -Recurse -Force $TmpExtract
}
New-Item -ItemType Directory -Force -Path $TmpExtract | Out-Null

Write-Host "Extracting..."
Expand-Archive -Path $TmpZip -DestinationPath $TmpExtract -Force

# The zip may contain addons/gdUnit4 or gdUnit4 at the root depending on release.
$Source = Join-Path $TmpExtract "addons\gdUnit4"
if (-not (Test-Path $Source)) {
    $Source = Join-Path $TmpExtract "gdUnit4"
}
if (-not (Test-Path $Source)) {
    # fallback: find it
    $Found = Get-ChildItem -Path $TmpExtract -Recurse -Directory -Filter "gdUnit4" | Select-Object -First 1
    if ($Found) { $Source = $Found.FullName }
}

if (-not (Test-Path $Source)) {
    throw "Could not find gdUnit4 folder in the downloaded archive."
}

Copy-Item -Recurse -Force $Source $GdUnitDir

Remove-Item -Force $TmpZip -ErrorAction SilentlyContinue
Remove-Item -Recurse -Force $TmpExtract -ErrorAction SilentlyContinue

Write-Host "gdUnit4 installed to $GdUnitDir"
Write-Host ""
Write-Host "Next steps:"
Write-Host "  1. Open the project in Godot 4."
Write-Host "  2. Enable the gdUnit4 plugin (Project > Project Settings > Plugins) if needed."
Write-Host "  3. Run tests: ./scripts/run_tests.ps1"
