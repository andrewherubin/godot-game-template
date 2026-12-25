# Testing Guide

This project uses [gdUnit4](https://github.com/MikeSchulze/gdUnit4) for GDScript tests.

## Setup

Install gdUnit4 locally:

```powershell
# Windows
./scripts/setup.ps1
```

```bash
# macOS/Linux
bash ./scripts/setup.sh
```

The setup script downloads gdUnit4 into `addons/gdUnit4/` (which is gitignored). You can pin a version:

```bash
GDUNIT_VERSION=v6.0.1 bash ./scripts/setup.sh
```

> **Version note:** Pick a gdUnit4 version compatible with your Godot version. See the [gdUnit4 releases](https://github.com/MikeSchulze/gdUnit4/releases) for compatibility. Update `GDUNIT_VERSION` in the setup scripts/CI when you change Godot versions.

## Running tests

### In the Godot editor

1. Open the project in Godot 4.
2. Make sure the gdUnit4 plugin is enabled (Project > Project Settings > Plugins).
3. Use the gdUnit4 panel to run tests.

### From the command line

```powershell
# Windows
./scripts/run_tests.ps1
```

```bash
# macOS/Linux
bash ./scripts/run_tests.sh
```

Environment variables:
- `GODOT_BIN` — path to the Godot 4 executable (defaults to `godot` / `godot4` on PATH).

Reports are written to `reports/`.

## Writing tests

- Put tests under `test/` mirroring `src/`.
- Extend `GdUnitTestSuite`.
- Name test files `test_<thing>.gd`.
- Name test functions `test_<behavior>`.
- Keep tests deterministic.

Example:

```gdscript
extends GdUnitTestSuite

func test_apply_damage_clamps_to_zero() -> void:
    var result: int = GameMath.apply_damage(10, 999)
    assert_int(result).is_equal(0)
```

## Coverage

The project enforces a **minimum 80% line coverage** threshold in CI.

- The threshold is configured via `COVERAGE_MIN` in `.github/workflows/ci.yml`.
- The check script is `scripts/check_coverage.sh` (and `.ps1`).
- CI expects a Cobertura XML coverage report under `reports/`.

### Enabling coverage output

gdUnit4 coverage support depends on the gdUnit4/Godot version. To wire it up:

1. Confirm your gdUnit4 version supports coverage reports.
2. Configure gdUnit4 to output a Cobertura XML report into `reports/` (see gdUnit4 docs for your version).
3. Ensure CI finds the report (the workflow looks for `*coverage*.xml` or `cobertura.xml` under `reports/`).
4. Keep `COVERAGE_ENFORCE=true` in the CI workflow once coverage is emitting.

If you need to temporarily make coverage advisory while bootstrapping, set `COVERAGE_ENFORCE` to `"false"` in `.github/workflows/ci.yml` (but treat this as temporary).

## What to test

**Good candidates:**
- Pure logic (math, rules, state transitions)
- Data transforms / serialization
- Signal emission and state changes
- Edge cases (empty input, zero, negative, max values)

**Usually skip:**
- Trivial property pass-through
- Engine behavior you don't control
- Purely visual layout
