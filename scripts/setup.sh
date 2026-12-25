#!/usr/bin/env bash
# Installs project tooling (gdUnit4) for local development.
# Run from the repo root: bash ./scripts/setup.sh
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ADDONS_DIR="$REPO_ROOT/addons"
GDUNIT_DIR="$ADDONS_DIR/gdUnit4"
# Default pinned version. Pick a gdUnit4 version compatible with your Godot version.
# See https://github.com/MikeSchulze/gdUnit4/releases
GDUNIT_VERSION="${GDUNIT_VERSION:-v6.0.3}"
ZIP_URL="https://github.com/MikeSchulze/gdUnit4/archive/refs/tags/${GDUNIT_VERSION}.zip"
TMP_ZIP="$(mktemp -t gdunit4-XXXXXX.zip)"
TMP_EXTRACT="$(mktemp -d -t gdunit4-XXXXXX)"

cleanup() {
  rm -f "$TMP_ZIP"
  rm -rf "$TMP_EXTRACT"
}
trap cleanup EXIT

echo "==> Godot Game Template setup"
echo "Repo root: $REPO_ROOT"
echo "gdUnit4 version: $GDUNIT_VERSION"

if [ -d "$GDUNIT_DIR" ]; then
  echo "gdUnit4 already exists at $GDUNIT_DIR"
  echo "Delete it first if you want to reinstall."
  exit 0
fi

mkdir -p "$ADDONS_DIR"

echo "Downloading $ZIP_URL"
curl -L --fail -o "$TMP_ZIP" "$ZIP_URL"

echo "Extracting..."
unzip -q "$TMP_ZIP" -d "$TMP_EXTRACT"

SOURCE="$TMP_EXTRACT/addons/gdUnit4"
if [ ! -d "$SOURCE" ]; then
  SOURCE="$TMP_EXTRACT/gdUnit4"
fi
if [ ! -d "$SOURCE" ]; then
  SOURCE="$(find "$TMP_EXTRACT" -type d -name gdUnit4 | head -n 1 || true)"
fi

if [ -z "${SOURCE:-}" ] || [ ! -d "$SOURCE" ]; then
  echo "Could not find gdUnit4 folder in the downloaded archive." >&2
  exit 1
fi

cp -R "$SOURCE" "$GDUNIT_DIR"

echo "gdUnit4 installed to $GDUNIT_DIR"
echo ""
echo "Next steps:"
echo "  1. Open the project in Godot 4."
echo "  2. Enable the gdUnit4 plugin (Project > Project Settings > Plugins) if needed."
echo "  3. Run tests: bash ./scripts/run_tests.sh"
