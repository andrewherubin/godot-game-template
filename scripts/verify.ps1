#!/usr/bin/env pwsh
# Local verification: runs tests and enforces coverage threshold (same intent as CI).
# Usage: ./scripts/verify.ps1

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $PSScriptRoot

& (Join-Path $RepoRoot "scripts/run_tests.ps1")
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$report = Get-ChildItem -Path (Join-Path $RepoRoot "reports") -Recurse -Filter "*coverage*.xml" -ErrorAction SilentlyContinue | Select-Object -First 1
if ($report) {
    & (Join-Path $RepoRoot "scripts/check_coverage.ps1") -ReportPath $report.FullName -MinLineRate 0.80
    exit $LASTEXITCODE
} else {
    Write-Host "No coverage report found; skipping coverage check. See docs/testing.md."
}
