# First run of growth-check on its own code

Run on 2026-11-23, using the growth-check tool at `growth-checks` commit `8ddd9db`. The target was a repo holding only the two new plugins, copied from `agent-runs` commit `86c19a6`. All work was in `/mnt/scratch/dogfood` (expires 2026-11-30). The smell checks from plan 1b were not wired in yet.

## The answer: the tool works on its own code, but can't see the plugins' Python packages

The results below point at concrete fixes. The biggest gap is in the tool itself: it found no Python packages in the plugins' `scripts/` folders, so the import graph is empty.

## Sizes

| Part | Lines |
|---|---|
| agent-runs code | 7,930 |
| growth-checks code | 4,111 |
| tests, both plugins | 17,964 |

Both plugins were written in under a day.

## Functions over cyclomatic complexity 15

There are 17 such functions. The worst are listed below, and all but `growth-checks hook.py::handle` are in agent-runs.

| Function | Complexity |
|---|---|
| agent-runs `hook.py::_reply` | 27 |
| agent-runs `hook.py::_rules_step` | 26 |
| agent-runs `cli.py::main` | 25 |
| agent-runs `scope_gate.py::claim_step` | 24 |
| agent-runs `claims.py::claim` | 22 |
| agent-runs `hosts.py::report_write_command` | 21 |
| growth-checks `hook.py::handle` | 20 |

## Copies

- The Grok installer is 61 lines, identical in both plugins. It is rendered from a shared template, so this copy is expected.
- growth-checks repeats the code that runs a tool in three places: `astgrep.py` matches `duplication.py` (21 lines), `graph.py` (12) and `hook.py` (9). The tool commits the same "helper written again" smell it is meant to catch.
- agent-runs repeats 9 lines inside `claims.py`.

## Hygiene

- Neither plugin sets a pytest timeout. A hanging test went unstopped for the same reason in omarchy-auth-prompts.
- AGENTS.md is reported missing. That is expected: these are plugins inside agent-plugins, which has its own AGENTS.md.

## Gaps in the tool

- **No packages found.** 55 Python files sit outside any package that growth-check recognises. The tool looks for `src/` or packages at the top level, but the plugins' code lives in `<plugin>/scripts/<package>/`. As a result the import graph is empty, and so are the edges, clusters and consumers.
- **`init` can't be limited to part of a monorepo.** To scope it, the two plugins had to be copied into a repo of their own.
- **Modules are too coarse.** `init` made each plugin a single module. For a plugin, the useful modules are its subpackages and its hooks.

## Follow-ups

- **Lane A:**
  - Detect packages anywhere under the source globs, including `scripts/`, or add a `[graph] python_roots` setting.
  - Add `init --paths <glob>...` to limit `init` to part of a repo.
  - Have `init` propose subpackages as modules.
  - Pull the tool-runner code into one helper.
  - Add a pytest timeout to growth-checks.
- **Lane B:**
  - Add a pytest timeout to agent-runs.
  - Bring its five worst functions to complexity 15 or below.
- **Standing step:** each lane runs growth-check on its own plugin at the end of every plan, and fixes or explains any new finding.
