#!/usr/bin/env bash
# Checks Cobertura coverage report against a minimum line coverage threshold.
# Usage: bash ./scripts/check_coverage.sh reports/coverage.xml 0.80
set -euo pipefail

REPORT_PATH="${1:-reports/coverage.xml}"
MIN_LINE_RATE="${2:-0.80}"

if [ ! -f "$REPORT_PATH" ]; then
  FOUND="$(find reports -type f -name '*coverage*.xml' 2>/dev/null | head -n 1 || true)"
  if [ -n "$FOUND" ]; then
    REPORT_PATH="$FOUND"
  else
    echo "Coverage report not found at '$REPORT_PATH'." >&2
    exit 2
  fi
fi

LINE_RATE="$(grep -oE 'line-rate="[0-9.]+"' "$REPORT_PATH" | head -n 1 | sed -E 's/line-rate="([0-9.]+)"/\1/')"
if [ -z "$LINE_RATE" ]; then
  echo "Could not read line-rate from $REPORT_PATH" >&2
  exit 2
fi

# Compare using awk (portable enough)
AWK_RESULT="$(awk -v rate="$LINE_RATE" -v min="$MIN_LINE_RATE" 'BEGIN { if (rate+0 < min+0) print "FAIL"; else print "PASS" }')"
PERCENT="$(awk -v rate="$LINE_RATE" 'BEGIN { printf "%.2f", rate*100 }')"
MIN_PERCENT="$(awk -v min="$MIN_LINE_RATE" 'BEGIN { printf "%.2f", min*100 }')"

echo "Line coverage: ${PERCENT}% (minimum: ${MIN_PERCENT}%)"

if [ "$AWK_RESULT" = "FAIL" ]; then
  echo "Coverage check FAILED: ${PERCENT}% is below ${MIN_PERCENT}%." >&2
  exit 1
fi

echo "Coverage check PASSED."
