# AGENTS.md — Instructions for AI Agents & Contributors

This file is the source of truth for how to work in this repository. Read it before making changes. These rules are **opinionated on purpose** so the codebase stays consistent and easy for both humans and agents to work in.

## Project at a glance

- **Engine:** Godot 4.5+ (GDScript)
- **Test framework:** gdUnit4
- **CI:** GitHub Actions (`.github/workflows/ci.yml`)
- **Coverage minimum:** 80% line coverage (CI gate; enforced when coverage report is wired — see `docs/testing.md`)
- **Main scene:** `res://src/main/main.tscn`

## Golden rules

1. **Read before you edit.** Understand the existing scene/script structure before changing it.
2. **Keep changes small and focused.** One feature/fix per change. Don't refactor unrelated code.
3. **All gameplay code lives in `src/`.** Never add game logic at the repo root.
4. **Tests are required for logic.** Any new or changed gameplay logic must include or update tests under `test/`.
5. **Run tests before you are done.** A change is not complete until tests pass.
6. **Don't break the coverage gate.** If you add code, add tests.
7. **Prefer simple, readable GDScript over clever abstractions.**
8. **Do not add dependencies or addons without documenting why** in the PR/commit and in `docs/`.

## Repository structure

```
src/
  main/         # Entry point scene + bootstrap script
  autoloads/    # Singletons (global services). Keep thin.
  features/     # Game features, one folder each (player, enemies, inventory, ...)
    updater/      # In-game update check (manifest/version + UI)
    multiplayer/  # Host/join networking (Tailscale/LAN) + lobby UI
  shared/       # Reusable helpers/utilities used by multiple features
assets/         # Art/audio/fonts. Keep organized by type.
test/
  unit/         # Fast isolated tests (no scene tree required when possible)
  integration/  # Tests that exercise scenes/nodes together
installer/      # Installer packaging templates (Windows Inno Setup)
scripts/        # Dev/CI helper scripts
docs/           # Project documentation and module guides
```

### Where to put new code

| You are adding... | Put it in... |
|---|---|
| A new gameplay feature | `src/features/<feature_name>/` |
| A reusable helper used by many features | `src/shared/` |
| A global service (save, audio, events) | `src/autoloads/` and register it in `project.godot` |
| A new scene's script | Next to the `.tscn` file |
| A unit test | `test/unit/` mirroring the source path |
| An integration/scene test | `test/integration/` |

## Naming & style conventions

- **Files/folders:** `snake_case` (e.g. `player_health.gd`, `main_menu.tscn`).
- **Classes:** `PascalCase` with `class_name` when the type is reused (e.g. `class_name PlayerHealth`).
- **Functions/variables:** `snake_case`.
- **Constants:** `UPPER_SNAKE_CASE`.
- **Signals:** past tense or descriptive (`health_changed`, `died`, `item_collected`).
- **Private members:** prefix with `_` (e.g. `_current_health`).
- **One responsibility per script.** If a script does two unrelated things, split it.
- **Prefer composition over deep inheritance.** Use nodes/components and signals.
- **Type your GDScript.** Use static types for function args, return values, and variables where practical.

Example:

```gdscript
class_name HealthComponent
extends Node

signal health_changed(current: int, maximum: int)
signal died

@export var max_health: int = 100

var _current_health: int = 0

func _ready() -> void:
    _current_health = max_health

func take_damage(amount: int) -> void:
    _current_health = maxi(_current_health - amount, 0)
    health_changed.emit(_current_health, max_health)
    if _current_health == 0:
        died.emit()

func get_health() -> int:
    return _current_health
```

## Scene & node conventions

- Main entry scene is `src/main/main.tscn`.
- Keep scenes small and composable.
- Use `@export` for tunable values instead of hardcoding magic numbers.
- Connect signals in code when the relationship is dynamic; in the editor when it's static and obvious.
- Name nodes clearly (`Player`, `HealthComponent`, `SpawnTimer`) — no `Node2D2`.

## Autoload rules

Autoloads (singletons) are powerful and easy to abuse.

- Only add an autoload when the state/service is truly global (e.g. save system, audio bus, event bus).
- Keep autoloads thin: delegate real logic to testable classes in `src/`.
- Register autoloads in `project.godot` and document them in `docs/`.
- Do **not** use autoloads as a grab-bag for random helpers.

## Core capabilities (do not reinvent)

This template includes baseline implementations. Extend them; don't duplicate them.

### Installer (single exe)
- Windows installer template: `installer/windows/installer.iss` (Inno Setup, single setup exe).
- Build script: `scripts/build_installer.ps1` (exports then builds installer).
- Keep installer config/version in sync with `project.godot` (build script reads version).
- See `docs/modules/installer.md`.

### In-game updates
- Use `src/features/updater/` for update logic/UI.
- **Pure logic goes in testable classes** (`VersionUtils`, `UpdateManifest`). Keep HTTP/UI thin.
- Manifest format is JSON with `version` + `url` (see `docs/modules/updates.md`).
- Never auto-run downloaded binaries without explicit user action; prefer HTTPS sources.

### Multiplayer (host + Tailscale)
- Use `src/features/multiplayer/` for session/lobby.
- **Model:** one host, others join by address:port. Tailscale provides LAN-like connectivity (players use host's Tailscale IP, e.g. `100.x.y.z`). No matchmaking/relay backend.
- Default port `7000`. Keep defaults in `NetConfig`.
- Validate addresses/ports via `NetConfig` (pure/tested). Keep networking node (`NetSession`) thin.
- Game-specific replication (RPCs, sync, spawning) belongs in game feature code, not in the template backbone.
- See `docs/modules/multiplayer.md`.

## Testing

### Framework

We use **gdUnit4**. Tests live in `test/` and mirror the `src/` structure.

### What to test

- **Do test:** pure logic, state machines, health/damage math, inventory rules, save/serialization logic, utility functions, signal emissions.
- **Consider integration tests for:** scene wiring, node interactions, input handling flows.
- **Don't obsess over testing:** trivial getters/setters, engine built-ins, purely visual layout.

### Test conventions

- Test files: `test_<name>.gd` (e.g. `test_health_component.gd`).
- Test classes extend `GdUnitTestSuite`.
- Test functions start with `test_` and describe behavior: `test_take_damage_clamps_to_zero`.
- Arrange/Act/Assert structure. One behavior per test.
- Tests must be deterministic (no real time, no random without seeding, no network).

Example:

```gdscript
extends GdUnitTestSuite

func test_take_damage_reduces_health() -> void:
    var health := HealthComponent.new()
    health.max_health = 100
    health._ready()

    health.take_damage(30)

    assert_int(health.get_health()).is_equal(70)
```

### Running tests

```bash
# Windows
./scripts/run_tests.ps1

# macOS/Linux
bash ./scripts/run_tests.sh
```

### Coverage

- Minimum line coverage: **80%** (CI enforces this).
- Coverage config lives in the gdUnit4 settings and CI workflow.
- If you touch logic, add tests. Don't lower the threshold to make CI pass unless there is a documented reason.

## CI

GitHub Actions runs on pushes and pull requests:

- **tests**: runs gdUnit4 headlessly.
- **coverage**: generates a coverage report and fails below the threshold.

Keep CI green. Do not merge with failing tests.

## Adding dependencies / addons

- Prefer no external addons unless they solve a real problem.
- Addons go in `addons/` (gitignored by default except what you intentionally vendor).
- The setup script installs gdUnit4. Update `scripts/setup.*` when adding required tooling.
- Document any new addon in `docs/DEPENDENCIES.md` (create it if needed) with: name, version, purpose, license.

## Documentation

- Update `README.md` when setup/usage changes.
- Update this `AGENTS.md` when conventions change.
- Add feature notes to `docs/` for non-obvious systems.

## Definition of done

A task is done when:

- [ ] The code works and fits the project structure.
- [ ] New/changed logic has tests.
- [ ] Tests pass locally.
- [ ] Coverage gate is not broken.
- [ ] Docs/AGENTS instructions are updated if behavior or conventions changed.
- [ ] No unrelated files were modified.

## Common commands

```bash
# Setup tooling
bash ./scripts/setup.sh        # or ./scripts/setup.ps1

# Run tests
bash ./scripts/run_tests.sh    # or ./scripts/run_tests.ps1

# Build Windows installer (single exe) - requires Godot export preset + Inno Setup
./scripts/build_installer.ps1
```

## When in doubt

- Match the existing pattern.
- Choose the simpler option.
- Leave the code easier to understand than you found it.
- Ask (or document the assumption) before making a structural change.
