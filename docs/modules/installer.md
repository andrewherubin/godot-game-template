# Single-EXE Installer (Windows)

Goal: ship the game as a **single installer `.exe`** that a non-technical player can run.

## How it works

1. Godot exports the game to `build/windows/` (Windows Desktop preset).
2. Inno Setup packages that export into **one** setup executable: `build/installer/<AppName>-Setup-<Version>.exe`.

## Prerequisites

- Godot 4.5+ installed (`GODOT_BIN` env var or `godot` on PATH)
- [Inno Setup 6](https://jrsoftware.org/isinfo.php) installed (`ISCC.exe` on PATH or default install location)
- A Godot **Windows Desktop** export preset

## Configure the export preset (one-time)

1. In Godot: `Project > Export...`
2. Add a **Windows Desktop** preset named `Windows Desktop`.
3. Set the export path if desired (the build script passes an output path).
4. Ensure export templates are installed (`Editor > Manage Export Templates`).

> Tip: commit `export_presets.cfg` if your team wants shared presets. If it contains machine-specific paths, keep a sanitized example instead.

## Build

```powershell
./scripts/build_installer.ps1
```

Options:

```powershell
./scripts/build_installer.ps1 -Preset "Windows Desktop" -AppExe "MyGame.exe"
```

Output:
- Export: `build/windows/`
- Installer (single exe): `build/installer/`

## Customize

- Edit `installer/windows/installer.iss` for app name, publisher, icon, license page, etc.
- The version is read from `project.godot` by the build script and passed to the installer.

## CI / releases

The release workflow (`.github/workflows/release.yml`) is a skeleton. To automate installer builds:
- run on a Windows runner
- install Godot + export templates + Inno Setup
- run `./scripts/build_installer.ps1`
- upload the installer exe to the GitHub Release
