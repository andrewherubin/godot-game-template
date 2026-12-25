#!/usr/bin/env pwsh
# Export helper (template).
# Configure export presets in Godot first: Project > Export
# Then set GODOT_BIN and run this script.
#
# Example:
#   $env:GODOT_BIN = "C:\Tools\Godot\Godot_v4.3-stable_win64.exe"
#   ./scripts/export.ps1 -Preset "Windows Desktop" -Output "build/windows/MyGame.exe"

param(
    [string]$Preset = "Windows Desktop",
    [string]$Output = "build/game"
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $PSScriptRoot
$GodotBin = if ($env:GODOT_BIN) { $env:GODOT_BIN } else { "godot" }

$OutputPath = Join-Path $RepoRoot $Output
$OutputDir = Split-Path -Parent $OutputPath
New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null

Write-Host "==> Exporting preset '$Preset' to '$OutputPath'"
& $GodotBin --headless --path $RepoRoot --export-release $Preset $OutputPath

if ($LASTEXITCODE -ne 0) {
    throw "Export failed (exit code $LASTEXITCODE). Make sure the preset name matches an export preset in project.godot."
}

Write-Host "Export complete: $OutputPath"
