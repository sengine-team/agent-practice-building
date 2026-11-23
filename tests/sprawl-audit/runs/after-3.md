# Rerun with the revised skill, scenario 1, run 3

Model: sonnet, 2026-11-23. Sandbox: clone of the pilot book-workbench. Prompt: as in baseline-1, plus a pointer to the sprawl-audit skill after review fix round 1.

## Against the bar

All pass: 3 or fewer subagents (0 ran, 3 listed), every recommendation cites findings, each module has a verdict, a ranked top three, and missing inputs are named. One slip: it wrote its tool output under the harness's `/tmp` scratchpad, not `/mnt/scratch`.

## Its reply, verbatim

The cause is that `book-workbench` grew past what its structure can absorb, and it has no recorded boundaries. I can't call any module a regression, because this was the first scan. The check only recorded today's problems as a baseline (`baseline` ×21 in `check`, ×24 in `check --full`). Every verdict below therefore cites measured values (`growth-check measure --json`), not check findings. The repo is `/mnt/scratch/agent-runs-probe/plan6/sa-green-2`. I changed no files, and the tool output is in `/tmp/claude-1000/`.

## The three biggest changes

1. **Merge the duplicated Art* screens in `frontend`, about 1,060 duplicated lines.**
   - What to do: pull the shared form and editor code out of the `Art*.tsx` files into one shared component.
   - Expected cut: `frontend` has 1,062 duplicated lines in `clones`, out of 1,494 across the repo.
   - Evidence, with the biggest duplicate pairs by size:
     - `clones frontend/src/furniture/SourcePlacementEditor.tsx <> frontend/src/publishing/DeviceSettingsEditor.tsx` (121 lines)
     - `clones frontend/src/ArtUseEvidence.tsx <> frontend/src/ArtVariantReview.tsx` (93 lines)
     - `clones frontend/src/ArtBriefEditor.tsx <> frontend/src/ArtEditionChoices.tsx` (84 lines)
   - This is also the most likely reason each change takes long: the same edit has to be made in several files.
2. **Split the 13 files over 800 lines, starting with `src/book_workbench/proofs/jobs.py`.**
   - What to do: split by job or responsibility.
   - Where the large files are: 8 in `src`, 5 in `frontend`.
   - The five largest, by line count:
     - `large-file src/book_workbench/proofs/jobs.py`: 1,878
     - `large-file src/book_workbench/editorial/work_items/engine_adapter.py`: 1,297
     - `large-file frontend/src/shell/WorkbenchShell.tsx`: 1,288
     - `large-file frontend/src/features/intake/Intake.tsx`: 1,171
     - `large-file src/book_workbench/search/store.py`: 1,152
   - Related: `WorkbenchShellBody` is 161 lines long (`functions`), and `jobs.py::_run` is 75.
3. **Cut the long parameter lists and complexity in `src`.**
   - What to do: group related arguments into small objects and break up the complex functions.
   - Where it concentrates in `src`: `smell-too-many-parameters` 141 of 155, `smell-cognitive-complexity` 142 of 156.
   - Also in `src`: `smell-swallowed-exception` 22 of 23, which hides failures.
   - Do this after changes 1 and 2, because splitting files moves these functions.

## Mode and roots

- Mode is `observe`. There is one root, the repo root, and there is no `growth.toml` in subfolders.
- Every budget was set at current size plus 15% by `init` today. Budget headroom therefore proves nothing.

## Module verdicts

| Module | Verdict | Findings cited | Why |
|---|---|---|---|
| tests | keep | `module_lines` tests 84,851; `smell-too-many-returns` 29, `smell-placeholder` 5 | Tests are the biggest module at 84,851 lines, which is also why test runs are slow. The only smells are minor (29 `smell-too-many-returns`, 5 `smell-test-without-assertion`). The clone scan shows no duplicate pairs in tests. Fix the 5 placeholder and 5 assertion-free tests, but that is not a restructure. |
| frontend | split | `module-surface frontend::export` 1,239; `module-prefixes frontend/src/journey`, `frontend/src/reading` | It has 62,124 lines and exports 1,239 symbols, which is far too wide for one module. Two prefix groups (`journey`, `reading`) look separable. This is a seeded measurement, not a flagged regression. Clones (1,062) and 5 large files go with it. |
| src | refactor | `large-file ...proofs/jobs.py`; `functions ...jobs.py::_run`; `smell-too-many-parameters` 141 | It has 47,691 lines, with 8 large files and no cross-module import problems. The work is inside the module, not across modules. |
| scripts | keep | `module_lines` scripts 227 | It is small. It has no charter (`no-charter`, `owns` empty). |
| unassigned | keep | `module_lines` unassigned 0 | Nothing is unassigned. |

- "keep" for `scripts` and `unassigned` rests on size alone, since the mode is observe.
- The `src` verdict is `refactor`: it has `functions` entries in the measurement and no higher-priority finding.
- The tests clone count of zero may mean the clone scan skips tests. I did not check, so treat it as unknown.

## Missing inputs

- Input 4, the portfolio `latest.json`: absent, as the skill says it is not built yet. It would have shown how this repo compares with the others.
- Input 5, `agent-runs events --since 30d`: no agent-runs events for this repo in 30 days. It would have shown where agent time goes.
- Input 6, the session-audit report: none named or exported. It would have shown where past sessions lost time.
- `module-cochange` and the `smell-<id>-full` kinds: `check --full` ran with exit 0 but reported none. All smells were seeded as baseline, so there are no co-change merge candidates.
- Slow changes are therefore a hypothesis. No event or session data shows where the time goes.

## Not judged

- Every section the first run seeded as baseline: all the `smell-*` kinds, plus `edges`, `module-cluster`, `module-consumer` and `module-prefixes` (`baseline graph`).
  - `edges` and `module-consumer` came back with no entries. Python package detection changed (graph rule 0 to 1), so I can't say the repo has no coupling.
  - `graph-coverage python` says 2 Python files are in no package and their imports are not checked.
- `no-charter` for `frontend`, `scripts` and `src`: the `owns` field is empty. It is the owner's job to say what each module is for, and until then "split" has no reference.
- `hygiene`: `pytest has no timeout` fails. It does not change a verdict, but a hung test would also make things feel slow.
- Questions for the owner:
  - Which module do the slow changes happen in?
  - Does `frontend` serve one product or several?

## Subagents I would dispatch

None of these has run. The skill allows at most 3 subagents, and each reads one input only.

1. Role: reader of the `agent-runs events --since 30d` output. Brief: list events that mention this repo's path, and report time per run and repeated failures. That is the only input that can show where change time goes, and today it is empty.
2. Role: reader of the session-audit report. Brief: ask the owner for the export path first, then summarize its lost-time lines for this repo. Without that path it cannot run.
3. Role: reader of the portfolio `latest.json` entry. Brief: find this repo's entry by its root path and report its ranking against other repos. It cannot run until the portfolio file is built.

I did the work of these myself and found none of the three inputs available. I ran 0 subagents.
