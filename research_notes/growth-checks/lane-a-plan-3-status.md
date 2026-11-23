# Lane A: plan 1 follow-ups done, plan 3 built and stopped at its pilot (Task 7)

Branch growth-checks in /mnt/work/projects/agent-plugins/.worktrees/growth-checks, head ab28dfd. Not merged, pushed, released or installed. Gate green: 335 plugin tests pass, ruff and basedpyright are clean, and make plugin-check passes.

## Plan 1 follow-ups (d11e591..a7842d6)

- **Decisions 1, 3 and 4:**
  - init uses +15% headroom.
  - A `tests` module gets its own budget. Only files matching the tests globs count toward it, and tests stay out of complexity, clones and edges.
  - `unassigned` gets +15% too.
- **F3:** no config-change warnings while growth.toml or .growth/ are untracked. init ends with "commit growth.toml and .growth/ before the first check".
- **F2:** each source's runtime is in `measure --json`, and `check --verbose` prints one line per source.
- **F5:** the Grok installer reads its plugin list from marketplace/shared/hooks/manifest.toml, so the growth-checks Grok hook installs when the plugin is selected. It stays opted out by default.
- **F1:** /mnt/scratch/growth-checks-pilot/f1-jscpd-minimum.md.
  - Recommends min-tokens 50 with dup_min_lines 8. 17 of the 20 hand-read new pairs were real duplication (85%).
  - The current default is 50 tokens and 12 lines; it is unchanged until the owner decides.

## Plan 3 (a7842d6..ab28dfd)

Tasks 1-6 are built:
- module charters;
- one ast-grep scan;
- clusters, capabilities, consumers, surface, prefix groups and co-change (--full);
- refactor-due at 3 points, and no-charter warnings;
- seeding for new sections and modules.

Every task passed review. The whole-branch review asked for one fix; it is done and re-reviewed clean.

## What the owner should know before the pilot

- **Re-init:** the pilot clones already have a plan 1 growth.toml, and init will not overwrite it. Task 7 must delete growth.toml and .growth/ in each clone before running init again, or the modules get no detected charters (only no-charter warnings).
- **Upgrade path:** a plan-1 config upgrades cleanly. The first check seeds the 5 new sections, with one warning each, and the next check is quiet.
- **No system-bus on auth's `lib`:** it reaches D-Bus only by running /usr/bin/busctl, not by importing a library. Capability rules see imports, not commands, so `lib` will not show system-bus (plan Step 3 expects it). `privilege` shows crypto and system-bus.
- **Files outside packages:** Python files outside any package are left out of clusters. auth has 205 of them, which had given false cluster points. They still form prefix groups.
- **C headers:** .h and .c files are not scanned for #include, so C headers in privilege/native are missed.
- **Warm the cache:** run `uvx --from ast-grep-cli==0.51.3 ast-grep --version` before the pilot. A cold download can exceed the 30 s ast-grep timeout, and init then refuses to write.
- **Owner decision:** a module already above the cluster ratio (clusters ÷ files > 0.2 with 5+ files) carries 2 points permanently (Ruling V). One more signal then makes it refactor-due.

## Ledgers

They hold every ruling and parked minor:
- Plan 1: /mnt/work/projects/agent-plugins/.worktrees/growth-checks/.superpowers/sdd/2026-11-23-growth-checks/progress.md
- Plan 3: /mnt/work/projects/agent-plugins/.worktrees/growth-checks/.superpowers/sdd/2026-11-23-module-scope/progress.md
