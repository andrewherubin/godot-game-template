# Dependencies

This template keeps dependencies minimal. Document any addon or external tool you add.

## Runtime / dev dependencies

| Name | Version | Purpose | License | Notes |
|---|---|---|---|---|
| Godot Engine | 4.3+ (recommended 4.5+) | Game engine | MIT | Install separately |
| gdUnit4 | pinned via `GDUNIT_VERSION` (setup scripts / CI) | Unit/integration testing | MIT | Installed into `addons/gdUnit4/` by `scripts/setup.*` (gitignored) |

## Policy

- Prefer no external addons unless they solve a real problem.
- Pin versions.
- Record license and purpose here.
- Update `scripts/setup.*` and CI when tool versions change.
