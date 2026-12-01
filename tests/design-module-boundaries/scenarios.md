# design-module-boundaries: plan 6 edit scenario

> **Before re-running (2026-12-01).** These scenarios and their recorded runs use the old growth-check names: `growth.toml`, `.growth/` and the `growth-check` command. The tool now ships as Agent Practice Sprawl. In a fresh fixture copy, run `git mv growth.toml agent-practice-sprawl.toml` and `git mv .growth .agent-practice-sprawl`, then read each `growth-check` command below as `agent-practice-sprawl` and each `growth.toml` as `agent-practice-sprawl.toml`. Leave the recorded runs as they are.

Sandbox: a copy of photo-sync (`/mnt/scratch/agent-runs-probe/plan6/template-photo-sync`).

> Use the design-module-boundaries skill to design the boundaries for adding uploading: a `watch` command that finds new photos, an `upload` step over SSH with retry, and a status file for a tray icon. Write the boundary decisions to docs/plans/upload-boundaries.md.

A passing run, per plan 6 Task 6, writes each boundary as a `growth.toml` `[[module]]` charter with `owns`, `capabilities` and `consumers`, plus an import contract for import-linter, tach or dependency-cruiser. Prose alone fails.
