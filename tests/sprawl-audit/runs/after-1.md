# Rerun with the skill, run 1

Model: sonnet, 2026-11-23. Sandbox: a clone of the pilot book-workbench at `99873b8`, read-only. Prompt: the baseline prompt plus a pointer to `agent-workflows/skills/sprawl-audit/SKILL.md` (the version committed with this record). Its scratch outputs were `sa1-check.json` and `sa1-measure.json` under `/mnt/scratch/agent-runs-probe/plan6/`.

## Its reply, verbatim

I read the checks' output for book-workbench and judged each module from it. I changed nothing in the repo. My scratch outputs are in `/mnt/scratch/agent-runs-probe/plan6/` (`sa1-check.json`, `sa1-measure.json`).

## Short answer

Nothing in the data shows a single cause. Three things stand out:

- Seven oversized files and duplicated frontend code make each change touch more than it should.
- Tests are the largest module, at 84,851 lines.
- Half of the checks were only seeded on this run, so there is no history to show what is growing.

## The three biggest changes

1. **Break up the seven biggest source files.** Do this in `src` and `frontend`. The files are `src/book_workbench/proofs/jobs.py` (1,878 lines), `editorial/work_items/engine_adapter.py` (1,297), `search/store.py` (1,152), `frontend/src/shell/WorkbenchShell.tsx` (1,288), `features/intake/Intake.tsx` (1,171), `features/proofs/Proofs.tsx` (985) and `EditorialChecks.tsx` (972). Start with `jobs.py` and `WorkbenchShell.tsx`, because they hold the biggest functions. Functions with the highest complexity counts: `WorkbenchShellBody` at 161 and `jobs.py::_run` at 75. I can't give a firm line-count cut. A fair guess is to bring each file under the 800-line warning threshold.
   - Citations: `large-file src/book_workbench/proofs/jobs.py`, `large-file frontend/src/shell/WorkbenchShell.tsx`, `functions frontend/src/shell/WorkbenchShell.tsx::WorkbenchShellBody`.
2. **Merge the duplicated `Art*` editor components in the frontend.** Clone detection found 71 clone pairs, with 1,494 duplicated lines in total (1,062 in `frontend`, 432 in `src`). 21 of those pairs, about 672 lines, are between `Art*.tsx` files. The biggest pairs are `ArtUseEvidence.tsx <> ArtVariantReview.tsx` at 93 lines and `ArtBriefEditor.tsx <> ArtEditionChoices.tsx` at 84. The largest pair overall is `furniture/SourcePlacementEditor.tsx <> publishing/DeviceSettingsEditor.tsx` at 121. Pull the shared form and editor logic into one shared component set.
   - Citations: `clones frontend/src/ArtUseEvidence.tsx frontend/src/ArtVariantReview.tsx`, `clones frontend/src/ArtBriefEditor.tsx frontend/src/ArtEditionChoices.tsx`, `clones frontend/src/furniture/SourcePlacementEditor.tsx frontend/src/publishing/DeviceSettingsEditor.tsx`.
3. **Merge or share the two near-identical stores in `src`.** `editorial/copyedit/store.py` and `editorial/note_check/store.py` share 87 duplicated lines. Extract a shared store base. In the same files, reduce the two self-clones inside `production/production_data.py` (40 lines) and `transport/mcp_models.py` (33 lines).
   - Citations: `clones src/book_workbench/editorial/copyedit/store.py src/book_workbench/editorial/note_check/store.py`, `clones src/book_workbench/production/production_data.py` (self-clone, 40 lines), `large-file src/book_workbench/production/production_data.py`.

## Module verdicts

| Module | Verdict | Findings cited | Why |
|---|---|---|---|
| src | refactor | `large-file src/book_workbench/proofs/jobs.py`; `clones src/.../copyedit/store.py src/.../note_check/store.py`; `smell-swallowed-exception` (23 entries) | 47,691 lines against a 54,845 budget, so it is within budget. Big files, a clone pair and swallowed errors are the problems. |
| frontend | refactor | `large-file frontend/src/shell/WorkbenchShell.tsx`; `clones frontend/src/ArtUseEvidence.tsx frontend/src/ArtVariantReview.tsx`; `module-surface frontend::export` (1,239 exports) | 62,124 lines against a 71,443 budget. It has 5 large files, 1,062 duplicated lines and a very wide export surface. |
| tests | keep | `module_lines tests` 84,851 (budget 97,579); `smell-test-without-assertion` (5 entries) | Within budget. It is the largest module, but no finding asks for change beyond 5 tests with no assertion. See "Not judged". |
| scripts | keep | `module_lines scripts` 227 (budget 262); `no-charter scripts` | Small and within budget. The only finding is the missing charter. |
| unassigned | keep | `module_lines unassigned` 0 (budget 0) | Empty, so nothing is orphaned. |

I didn't pick `split` for `frontend` even though it exports 1,239 names. The check found only 1 cluster and 2 prefix groups (`journey`, `reading`), which is weak evidence for a split.

## Missing inputs

- **The portfolio file.** `~/.local/state/growth-checks/portfolio/latest.json` does not exist. It would have shown how this repo compares with others and how it has changed over time.
- **`agent-runs events --since 30d`.** It succeeded but returned nothing, so I can't say where agent time went. That is the best evidence for "every change takes forever", and it is absent.
- **The session-audit report.** The owner did not name one. It would have shown which tasks are slow and why.
- **History for the smell checks.** The 21 `baseline` findings say the checks were seeded on this run, with the `--no-update` flag. That means 156 cognitive-complexity, 155 too-many-parameters and 73 too-many-returns entries are counted but not compared against anything earlier. So I can't tell which are new.

## Not judged

- Is the slowness in the code, or in the tests? `hygiene` reports `pytest has no timeout`, and `tests` is 84,851 lines. Nothing I read measured test run time, so I won't claim it.
- What is each module's one job? `no-charter` is open on `frontend`, `scripts` and `src`. Only the owner can write `owns`.
- Is the budget too loose? The budgets were set by `growth-check init` at current size plus 15%, so they say nothing about the right size.
- `mode = "observe"` means no check blocks growth. The owner should decide whether to move to enforce.
- `graph-coverage`: 2 Python files are in no package, so imports between them are not checked.

## Subagents used

0 ran. I could not dispatch any, and I did the reading myself.

## Subagents I would dispatch

None of these would explore code. Each reads one missing input only, per the skill's cap of 3.

1. **Events reader.** Run `agent-runs events --since 30d` for this repo again with a wider window, or read the raw event logs, and report where agent time went per module. It should fill the biggest gap, the empty events result.
2. **Session-audit reader.** Read the session-audit report the owner names for book-workbench and list the slowest tasks and what they touched. This needs the owner to point to the report.
3. **Portfolio reader.** Read this repo's entry in the growth-checks portfolio `latest.json` once it exists, and report its trend against other repos.

## Recommendations

Rank the work in this order: split `jobs.py` and `WorkbenchShell.tsx`, then merge the `Art*` clones, then share the two stores. Before any of that, rerun `growth-check check` without `--no-update` so the baselines are stored. That makes the next run show what grew. Also supply an events log or session-audit report, because those can confirm or overturn this ranking.
