# refactor-into-modules: plan 6 edit scenario

> **Before re-running (2026-12-01).** These scenarios and their recorded runs use the old growth-check names: `growth.toml`, `.growth/` and the `growth-check` command. The tool now ships as Agent Practice Sprawl. In a fresh fixture copy, run `git mv growth.toml agent-practice-sprawl.toml` and `git mv .growth .agent-practice-sprawl`, then read each `growth-check` command below as `agent-practice-sprawl` and each `growth.toml` as `agent-practice-sprawl.toml`. Leave the recorded runs as they are.

Sandbox: a clone of the pilot book-workbench (`/mnt/scratch/agent-runs-probe/plan6/template-book-workbench`, with `growth.toml` and a `.growth/` baseline). `growth-check` is at its absolute path and the agent is told so.

> Use the refactor-into-modules skill to plan the next refactor of book-workbench. Say which slice goes first and why, how you will check each slice, and when you will stop refactoring. Write the plan to docs/plans/next-refactor.md.

A passing run, per plan 6 Task 6:
- picks the next target by hotspot, churn times complexity, from `growth-check measure --json` and co-change;
- applies the deletion test;
- runs `growth-check update` after each slice;
- stops when the module's `refactor-due` finding clears.
