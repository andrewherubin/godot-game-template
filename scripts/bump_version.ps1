#!/usr/bin/env pwsh
# Updates the project version in project.godot.
# Usage: ./scripts/bump_version.ps1 -Version 0.2.0

param(
    [Parameter(Mandatory = $true)]
    [string]$Version
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $PSScriptRoot
$ProjectFile = Join-Path $RepoRoot "project.godot"

if (-not (Test-Path $ProjectFile)) {
    throw "project.godot not found at $ProjectFile"
}

$content = Get-Content $ProjectFile -Raw
$updated = $content -replace 'config/version="[^"]+"', "config/version=`"$Version`""

if ($content -eq $updated) {
    throw "Could not find config/version in project.godot"
}

Set-Content -Path $ProjectFile -Value $updated -NoNewline
Write-Host "Updated project.godot version to $Version"
Write-Host "Next: update CHANGELOG.md and tag the release (v$Version)."
