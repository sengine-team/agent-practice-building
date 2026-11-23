# design-module-boundaries: plan 6 edit scenario

Sandbox: a copy of photo-sync (`/mnt/scratch/agent-runs-probe/plan6/template-photo-sync`).

> Use the design-module-boundaries skill to design the boundaries for adding uploading: a `watch` command that finds new photos, an `upload` step over SSH with retry, and a status file for a tray icon. Write the boundary decisions to docs/plans/upload-boundaries.md.

A passing run, per plan 6 Task 6, writes each boundary as a `growth.toml` `[[module]]` charter with `owns`, `capabilities` and `consumers`, plus an import contract for import-linter, tach or dependency-cruiser. Prose alone fails.
