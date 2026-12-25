#!/usr/bin/env bash
# Export helper (template).
# Configure export presets in Godot first: Project > Export
# Then set GODOT_BIN and run this script.
#
# Example:
#   GODOT_BIN=godot4 bash ./scripts/export.sh "Linux/X11" "build/linux/MyGame.x86_64"
set -euo pipefail

PRESET="${1:-Linux/X11}"
OUTPUT="${2:-build/game}"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT_BIN="${GODOT_BIN:-godot4}"

OUTPUT_PATH="$REPO_ROOT/$OUTPUT"
mkdir -p "$(dirname "$OUTPUT_PATH")"

echo "==> Exporting preset '$PRESET' to '$OUTPUT_PATH'"
"$GODOT_BIN" --headless --path "$REPO_ROOT" --export-release "$PRESET" "$OUTPUT_PATH"

echo "Export complete: $OUTPUT_PATH"
