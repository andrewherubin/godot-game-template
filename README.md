# Godot Game Template

[![CI](https://github.com/andrewherubin/godot-game-template/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/andrewherubin/godot-game-template/actions/workflows/ci.yml)

A clone-and-go starter repo for building Godot 4 games. It includes a sensible project layout, a ready-to-run test setup, CI workflows, and opinionated agent/contributor instructions so you can focus on making the game instead of wiring up tooling.

> **Use this template:** click "Use this template" on GitHub (or clone/fork) and follow the Quick start below.

## What's included

- **Godot 4 project skeleton** with a clear `src/` layout and a runnable main scene.
- **Test suite** powered by [gdUnit4](https://github.com/MikeSchulze/gdUnit4) (unit + integration folders, example tests, coverage settings).
- **Coverage gate**: CI checks a Cobertura coverage report against a minimum threshold (80% by default). Set `COVERAGE_ENFORCE=true` in the CI workflow once coverage report output is wired for your gdUnit4 version.
- **GitHub Actions** for tests/coverage on every push and PR, plus a release workflow skeleton.
- **Agent & contributor instructions** (`AGENTS.md`, `CONTRIBUTING.md`) that define how work should be done in this repo.
- **Helper scripts** for setup, testing, exporting, and installer builds.
- **Core game capabilities (ready to extend):**
  - **Single-exe Windows installer** (Inno Setup template + build script)
  - **In-game update checks** (manifest/version logic + UI panel)
  - **Multiplayer host/join** over Tailscale/LAN (ENet session + lobby UI)

## Quick start

### Prerequisites

- [Godot 4.5+](https://godotengine.org/download) (standard build)
- Git
- PowerShell (Windows) or bash (macOS/Linux)

### 1. Clone

```bash
git clone <your-repo-url> my-game
cd my-game
```

### 2. Set up tools (installs gdUnit4)

**Windows (PowerShell):**
```powershell
./scripts/setup.ps1
```

**macOS/Linux:**
```bash
bash ./scripts/setup.sh
```

### 3. Open in Godot

Open the project folder in Godot 4 and run the main scene (`F5`).

### 4. Run tests

**Windows:**
```powershell
./scripts/run_tests.ps1
```

**macOS/Linux:**
```bash
bash ./scripts/run_tests.sh
```

Tests also run automatically in CI on every push and pull request.

## Project layout

```
.
├── project.godot          # Godot project config
├── AGENTS.md              # Instructions for AI agents (read this first)
├── CONTRIBUTING.md        # How humans/agents should contribute
├── src/                   # Game code (all gameplay lives here)
│   ├── main/              # Entry scene and bootstrap
│   ├── autoloads/         # Singletons (registered in project.godot)
│   ├── features/          # One folder per feature/domain
│   │   ├── updater/       # In-game update check (manifest + UI)
│   │   └── multiplayer/   # Host/join session + lobby UI (Tailscale/LAN)
│   └── shared/            # Reusable utilities shared across features
├── assets/                # Art, audio, fonts (raw/imported assets)
├── test/                  # Tests mirror src/
│   ├── unit/              # Fast, isolated tests
│   └── integration/       # Scene/system tests
├── installer/             # Installer packaging (Windows Inno Setup)
├── scripts/               # Setup, test, export, installer helpers
├── docs/                  # Project docs + module guides
└── .github/workflows/     # CI and release automation
```

## Core conventions (opinionated)

- **All gameplay code goes in `src/`.** Do not put scripts at the repo root.
- **One feature per folder** under `src/features/<feature_name>/`.
- **Autoloads are thin.** Prefer signals and dependency passing over global state.
- **Scenes and scripts live together.** A scene's script sits next to its `.tscn`.
- **Tests mirror source.** `src/features/player/player.gd` -> `test/unit/features/player/test_player.gd`.
- **No untested logic for core systems.** New gameplay logic ships with tests.
- **Keep it simple.** This template is a starting point, not a framework.

See [AGENTS.md](AGENTS.md) for the full rules.

## CI & coverage

- Workflow: `.github/workflows/ci.yml`
- Runs gdUnit4 tests headlessly on push/PR.
- Generates a coverage report and enforces a minimum line coverage threshold (default **80%**, configured in `scripts/check_coverage.ps1` / `.github/workflows/ci.yml`).
- To change the threshold, update `COVERAGE_MIN` in the CI workflow and the check scripts.

## Core capabilities

### Single-exe installer (Windows)
- Template: `installer/windows/installer.iss` (Inno Setup)
- Build script: `scripts/build_installer.ps1` (exports game, then builds one setup `.exe`)
- Guide: [`docs/modules/installer.md`](docs/modules/installer.md)

### In-game updates
- Manifest-based update check (version compare + JSON manifest + download URL).
- UI panel: `src/features/updater/update_panel.tscn`
- Logic is tested (version/manifest parsing) under `test/unit/features/updater/`.
- Guide: [`docs/modules/updates.md`](docs/modules/updates.md)

### Multiplayer (host + Tailscale)
- Host/join ENet session with a simple lobby UI.
- Designed for Tailscale "LAN-like" play: host shares their Tailscale IP, clients join by IP:port (default `7000`).
- Logic is tested (address/port/config validation) under `test/unit/features/multiplayer/`.
- Guide: [`docs/modules/multiplayer.md`](docs/modules/multiplayer.md)

## Releasing / exporting

- `scripts/export.sh` / `scripts/export.ps1` export helpers.
- `scripts/build_installer.ps1` builds a Windows export + a single installer exe.
- `.github/workflows/release.yml` is a skeleton release workflow triggered by version tags (`v*`). Configure export presets in Godot (`Project > Export`) and update the workflow for your target platforms.

## Adapting this template

1. Rename the project in `project.godot` (`config/name`).
2. Replace `src/main/` with your real main scene.
3. Update `LICENSE` with your name/year.
4. Set your coverage threshold and CI details.
5. Start building features under `src/features/`.

## License

MIT. See [LICENSE](LICENSE).
