#!/usr/bin/env bash
# Runs gdUnit4 tests headlessly.
# Usage: bash ./scripts/run_tests.sh
# Requires: Godot 4 on PATH as `godot4`/`godot` (or set GODOT_BIN) and gdUnit4 installed (./scripts/setup.sh).
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT_BIN="${GODOT_BIN:-}"
REPORT_DIR="$REPO_ROOT/reports"

if [ -z "$GODOT_BIN" ]; then
  if command -v godot4 >/dev/null 2>&1; then
    GODOT_BIN="godot4"
  elif command -v godot >/dev/null 2>&1; then
    GODOT_BIN="godot"
  else
    echo "Godot binary not found. Set GODOT_BIN or install Godot 4." >&2
    exit 1
  fi
fi

if [ ! -d "$REPO_ROOT/addons/gdUnit4" ]; then
  echo "gdUnit4 is not installed. Run ./scripts/setup.sh first." >&2
  exit 1
fi

mkdir -p "$REPORT_DIR"

echo "==> Running tests"
echo "Godot: $GODOT_BIN"

# NOTE: gdUnit4 CLI flags can vary by version. Adjust as needed for your installed version.
# Common flags: -a <test dir>  --ignoreHeadlessMode  -c (continue on failures)
# For coverage (version-dependent), consult gdUnit4 docs and add the appropriate flag(s).
"$GODOT_BIN" --headless --path "$REPO_ROOT" \
  -s "res://addons/gdUnit4/bin/GdUnitCmdTool.gd" \
  -a "res://test" \
  --ignoreHeadlessMode \
  -c \
  --report-directory "$REPORT_DIR"

echo "Tests passed. Reports: $REPORT_DIR"
