# Rerun with the edited skill, before review fixes

This run used the first edited text. The review then changed step 1 (complexity covers only over-limit functions; churn uses `git log --follow --since=6.months`; stop when there is no `growth.toml`), step 6 (`check --full --no-update` and a findings review before `update`) and step 7 (`--no-update` stop check). This run's plan runs `check --full` then `update`, which contradicts the revised step 6. See `after-2.md` for a run on the revised text.

Model: sonnet, 2026-11-23. Same prompt as baseline-1, with the edited skill.

Against the bar:

- Target by hotspot: `WorkbenchShell.tsx`, 54 commits × complexity 221 = 11,934, top of the churn × complexity ranking. PASS, with a caveat found in review: `counts.functions` lists only functions over the complexity limit, so the sum undercounts files of many smaller functions.
- Deletion test applied to the proposed hooks, with "fold the poll hook back if it turns out to be one option": applied as a condition, not yet decided.
- `growth-check update` and a commit of `.growth/` after each slice: stated in the plan, not exercised (no slice ran).
- Stop when the target module has no `refactor-due` finding: stated in the plan, not exercised. No module was due, so the plan is framed as a recommendation and asks the owner first, as the skill says.
- It ran `check --full`, which rewrote `.growth/baseline.json`, and restored the file with git.

## The plan (verbatim)

# Next refactor plan: WorkbenchShell first

Status: proposal, awaiting the owner's go-ahead. No module is due yet, so no code moves until the owner agrees.

## Finding: no module is due

`growth-check check --full --no-update` on 2026-11-23 reports no `refactor-due` and no `module-cochange` finding. It reports one hygiene failure (pytest has no timeout), 13 large-file warnings and three `no-charter` warnings (frontend, scripts, src). Observe mode does not block. Under the skill, the target is the top-ranked file in a due module, and none is due. Naming a slice below is therefore a recommendation. The owner decides whether to refactor now.

The three modules have no charter (`owns` is empty), so the skill's "module due" test has little to judge against. Writing the charters is the cheapest first step and the owner's to do.

## Hotspot ranking (churn x complexity)

Churn is commits touching the file in the last 6 months. Complexity is the sum of `counts.functions` from `growth-check measure --json`.

| Rank | File | Churn | Complexity | Score |
| --- | --- | --- | --- | --- |
| 1 | frontend/src/shell/WorkbenchShell.tsx | 54 | 221 | 11934 |
| 2 | frontend/src/ProductionWorkbench.tsx | 119 | 58 | 6902 |
| 3 | src/book_workbench/app.py | 117 | 52 | 6084 |
| 4 | frontend/src/route-state.ts | 25 | 234 | 5850 |
| 5 | src/book_workbench/proofs/jobs.py | 11 | 224 | 2464 |
| 6 | frontend/src/NotesDesk.tsx | 24 | 85 | 2040 |

Churn counts by current path, so files that moved lose earlier history. Check with `git log --follow` before trusting ranks 3 and 5.

## Slice 1: the proof pane state in WorkbenchShell

Go first with WorkbenchShell.tsx. It ranks first by a wide margin and has 1,344 lines, mostly one function, `WorkbenchShellBody`, which mixes layout, three polling queries (job list, proofs, art discovery), the proof pane width stored in localStorage, journey focus requests and key handling.

Why this slice and not the file's other parts: the proof pane width, its localStorage read and write, and the proof polling interval change together and already sit in one spot (lines about 96 to 125, 225, 272 to 282, 445, 1247 to 1253). They have a small contract: the width, a setter, and the proof list with its poll state. That makes the smallest first move and the easiest to characterize.

Step 1 of the skill needs a trace before any move. Before coding I will trace the entry points (the shell route, the proof pane resize, the proof poll and its stop condition) and record each state write, error and retry.

### Seam and deletion test

- Owner: a `useProofPane` hook (width, persistence, clamp) and a `useProofJobs` hook (proofs query and poll rule), under `frontend/src/shell/`.
- Allowed edges: the hooks import `../api` query options and `react`. They do not import the shell, so the dependency points one way.
- Deletion test: without the hooks, the clamp, storage and poll rules return to `WorkbenchShellBody`, and `ProofPane` callers must restate them. The hook earns its place because the rules have one authority. If the poll rule turns out to be a single option, I will fold it back into the query options instead of adding a hook.
- No interface is added without a second implementation or caller.

## How each slice is checked

1. Before moving: run the existing frontend checks (`npm run typecheck`, `npm run lint`, `npm test`) and the proof e2e scripts that touch the shell (`test:e2e`, `test:e2e:annotation-keyboard`). Record the results as the baseline.
2. Add characterization tests where missing, through the real shell entry (`WorkbenchShell.test.tsx`, `ProofPane.test.tsx`): stored width restored and clamped, bad stored value ignored, resize persists, proofs poll while a job is active and stop after, and the poll error path. Known defects are recorded, not fixed.
3. Move one slice. Keep the old exports in place as thin adapters. Give each adapter a removal condition: the last caller migrated.
4. Re-run the baseline and the new tests. Check that only the hooks write the storage key and that nothing imports back from the shell.
5. Run `growth-check check --full` and `growth-check update`, then commit `.growth/` with the slice. All uv commands use `env -u UV_PROJECT_ENVIRONMENT uv ...`.

## When to stop

Stop when the target module has no `refactor-due` finding, as `growth-check check --full` reports it after a slice. Today the frontend module has none, so the honest stop rule for this plan is narrow: finish slice 1, re-run the check, and stop. A line count or a fixed number of slices is not a stop rule. Pick any further target (for example app.py or route-state.ts) from a fresh ranking, and only if a module is then due or the owner asks.

## Open items for the owner

- Confirm refactoring now, since no module is due.
- Write `owns` charters for frontend, src and scripts.
- Decide on the pytest timeout hygiene failure, which is separate from this plan.
