# Component 1: growth-check core

**Job:** measure a repo, compare it with a committed baseline that only ever tightens, and report regressions. In enforce mode it also blocks them. Every other `growth-checks` component plugs into this one.

**Plan:** [plan 1](../../plans/2026-11-23-growth-checks.md). **Plugin:** `growth-checks`, in `/mnt/work/projects/agent-plugins/marketplace/plugins/growth-checks/`.

## What it catches

| Check | Tracked by | When it fails |
|---|---|---|
| Lines per module, including `unassigned` | module name | the module is over its budget; it warns first at 90% |
| Complex function, cyclomatic complexity above 15 | `path::function`; follows renames and file splits | a function is new to the list, or its complexity went up |
| Copied block | pair of files | the pair is new, or its copied lines went up |
| Import between modules | `from -> to : module` | the import is new |
| Rejected feature | name | any of its listed paths still exists |
| Boundary command, such as import-linter, tach or a repo script | name | the command exits non-zero |
| Repo hygiene | item | AGENTS.md is missing, pytest has no timeout, or more than 30 commits are unpushed |
| Large file | path | warns above 800 lines; never fails |

## How it works

- **Config.** `growth.toml` sits at the repo root. Each `[[module]]` entry has `name`, `paths`, `budget_lines` and `reason`, plus `[growth] mode`, `[[rejected]]`, `[[boundary]]` and `[hygiene]`.
- **Baseline.** `.growth/baseline.json` holds sections of `path::name` identities, each with a value. A section can come from any component.
- **Commands.**
  - `init` proposes modules at current size plus 10%, and prints a `growth` recipe and a prek entry for the owner to add.
  - `check [--full]`, `update`, `accept <section> <identity> --reason "<5+ words>"`, `measure --json`.
- **Tightening.** `check` writes improvements back to the baseline on every run.
- **Moves and renames.** Renames come from git's rename map. A function moved into a different file is followed when its name is unique.
- **Config changes.** Any changed `growth.toml` key and any new or raised baseline entry gives a `config-change` warning.
- **Stop hook.**
  - It runs the repo's `growth` recipe, or falls back to `growth-check check`. It is opt-in per repo through an untracked marker.
  - In observe mode it reports.
  - In enforce mode it blocks once per tree state, then lets the stop through and logs what is unresolved.
  - It gives up after 30 s.

## Tools

| Tool | Used for |
|---|---|
| lizard 1.26.1 | functions, with start and end lines |
| jscpd 5.4.3 | copied blocks; minimum 12 lines |
| grimp 3.20 | the Python import graph |
| dependency-cruiser 18.9.0 with `typescript@6` | the TS import graph |
| git | renames, unpushed commits |

All are pinned by version. We write no parsers.

## What it provides to other components

- `Source` and the `REGISTRY` of sources.
- `SharedInputs`: files, test files, functions, edges, ast-grep matches.
- The sectioned `Baseline`, `compare`, `improve`, `accept`, `follow_moves` and `config_changes`.
- `module_of`, `enclosing`, `FileEdge` and `FunctionMetric`.
- `tracked_files(include_tests=)`.

## Owner decisions

- Module budgets and their reasons, set after `init`.
- Promoting a section from `warn` to `fail`.
- Switching a repo to enforce mode.
- Adding the `growth` recipe and the prek entry to each repo.

## Research

- [research_notes/growth-checks/tools-and-limits.md](../../../../research_notes/growth-checks/tools-and-limits.md)
- [research_notes/growth-checks/baseline.md](../../../../research_notes/growth-checks/baseline.md)
- [research_notes/growth-checks/existing-tools-and-skills.md](../../../../research_notes/growth-checks/existing-tools-and-skills.md)
