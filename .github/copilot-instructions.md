# Copilot / Agent Instructions

Read and follow [`AGENTS.md`](../AGENTS.md) in the repository root. It is the authoritative source for project structure, conventions, testing rules, and definition of done.

Key points:
- All gameplay code goes in `src/`.
- New/changed logic requires tests under `test/` (gdUnit4).
- Run tests before finishing: `./scripts/run_tests.ps1` (Windows) or `bash ./scripts/run_tests.sh`.
- Keep changes small, typed, and consistent with existing patterns.
- Do not lower the coverage threshold to make CI pass without a documented reason.
