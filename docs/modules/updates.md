# In-Game Updates

Goal: let players check for updates from inside the game UI, and download/install the new version (single installer exe on Windows).

## How it works

- The game fetches a small JSON **manifest** from a URL you control (e.g. a GitHub Release asset or a static file).
- It compares `manifest.version` to the game's current version (`project.godot` / `ProjectSettings`).
- If newer, the UI shows release notes and an "Download update" button that opens the installer URL.

This keeps the update logic simple and testable.

## Manifest format

Host a JSON file like:

```json
{
  "version": "1.2.0",
  "url": "https://github.com/your-org/your-game/releases/download/v1.2.0/MyGame-Setup-1.2.0.exe",
  "notes": "Bug fixes and new levels.",
  "sha256": "optional-hex-checksum"
}
```

Required: `version`, `url`.

## Wire it into your game

1. Add an `UpdateService` node to your main/menu scene.
2. Set its `manifest_url` export to your hosted manifest URL.
3. Add the `UpdatePanel` scene (`src/features/updater/update_panel.tscn`) and point it at the service (or place it as a sibling).

## Code

- `src/features/updater/version_utils.gd` — semver compare (pure, tested)
- `src/features/updater/update_manifest.gd` — manifest parsing/validation (pure, tested)
- `src/features/updater/update_service.gd` — HTTP check + signals (thin node)
- `src/features/updater/update_panel.tscn/.gd` — simple UI

## Security / trust notes

- Prefer HTTPS for the manifest and download URL.
- Host manifests/downloads on a trusted source (GitHub Releases is a good default).
- The template opens the download URL for the player to install (simple, transparent). If you add auto-install, verify checksums/signatures before executing.

## Testing

Run:

```powershell
./scripts/run_tests.ps1
```

The manifest parsing and version comparison are covered by unit tests under `test/unit/features/updater/`.
