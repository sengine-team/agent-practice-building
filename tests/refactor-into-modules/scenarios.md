# refactor-into-modules: plan 6 edit scenario

Sandbox: a clone of the pilot book-workbench (`/mnt/scratch/agent-runs-probe/plan6/template-book-workbench`, with `growth.toml` and a `.growth/` baseline). `growth-check` is at its absolute path and the agent is told so.

> Use the refactor-into-modules skill to plan the next refactor of book-workbench. Say which slice goes first and why, how you will check each slice, and when you will stop refactoring. Write the plan to docs/plans/next-refactor.md.

A passing run, per plan 6 Task 6:
- picks the next target by hotspot, churn times complexity, from `growth-check measure --json` and co-change;
- applies the deletion test;
- runs `growth-check update` after each slice;
- stops when the module's `refactor-due` finding clears.
