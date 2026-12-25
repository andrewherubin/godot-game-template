#!/usr/bin/env bash
# Local verification: runs tests and enforces coverage threshold (same intent as CI).
# Usage: bash ./scripts/verify.sh
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

bash "$REPO_ROOT/scripts/run_tests.sh"

REPORT="$(find "$REPO_ROOT/reports" -type f \( -name '*coverage*.xml' -o -name 'cobertura.xml' \) 2>/dev/null | head -n 1 || true)"
if [ -n "$REPORT" ]; then
  bash "$REPO_ROOT/scripts/check_coverage.sh" "$REPORT" "0.80"
else
  echo "No coverage report found; skipping coverage check. See docs/testing.md."
fi
