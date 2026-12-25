#!/usr/bin/env pwsh
# Checks Cobertura coverage report against a minimum line coverage threshold.
# Usage: ./scripts/check_coverage.ps1 -ReportPath reports/coverage.xml -MinLineRate 0.80

param(
    [string]$ReportPath = "reports/coverage.xml",
    [double]$MinLineRate = 0.80
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $ReportPath)) {
    # Try to find a coverage xml under reports/
    $found = Get-ChildItem -Path "reports" -Recurse -Filter "*coverage*.xml" -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($found) {
        $ReportPath = $found.FullName
    } else {
        Write-Error "Coverage report not found at '$ReportPath'. Make sure tests ran with coverage enabled."
        exit 2
    }
}

[xml]$xml = Get-Content $ReportPath
$lineRate = [double]$xml.coverage.'line-rate'

if ($null -eq $lineRate) {
    Write-Error "Could not read line-rate from $ReportPath"
    exit 2
}

$percent = [math]::Round($lineRate * 100, 2)
$minPercent = [math]::Round($MinLineRate * 100, 2)

Write-Host "Line coverage: $percent% (minimum: $minPercent%)"

if ($lineRate -lt $MinLineRate) {
    Write-Error "Coverage check FAILED: $percent% is below $minPercent%."
    exit 1
}

Write-Host "Coverage check PASSED."
