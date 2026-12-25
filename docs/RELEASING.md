# Releasing

This project ships as a Godot game. Releases should be reproducible and versioned.

## Versioning

- Use Semantic Versioning: `MAJOR.MINOR.PATCH`
- The canonical version lives in `project.godot` (`config/version`).
- Tag releases as `vX.Y.Z`.

## Release checklist

1. **Make sure CI is green** on `main`.
2. **Update the version**:
   ```powershell
   ./scripts/bump_version.ps1 -Version 0.2.0
   ```
3. **Update `CHANGELOG.md`**:
   - Move items from `[Unreleased]` into a new version section.
   - Add the release date.
4. **Run tests locally**:
   ```powershell
   ./scripts/run_tests.ps1
   ```
5. **Export builds** (after configuring export presets in Godot):
   ```powershell
   ./scripts/export.ps1 -Preset "Windows Desktop" -Output "build/windows/MyGame.exe"
   ```
6. **Commit and tag**:
   ```bash
   git commit -am "chore: release v0.2.0"
   git tag v0.2.0
   git push origin main --tags
   ```
7. **Verify the release workflow** (GitHub Actions) or attach builds to the GitHub Release.

## Export presets

Configure export presets in Godot via `Project > Export`. The export preset names you use in scripts/CI must match the preset names in Godot.

Recommended starting targets (pick what fits your game):
- Windows Desktop
- Linux/X11
- macOS
- Web

## In-game version display

The template exposes the version via `App.get_app_version()` / `App.get_version_string()`. Keep this in sync with `project.godot` when releasing.
