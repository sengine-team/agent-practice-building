# Rerun 2 with the revised skill

Model: sonnet, 2026-11-23. Same prompt, with the skill after review fix round 1 and the `--since=6.months` churn fix.

Against the bar:

- Target by hotspot: `WorkbenchShell.tsx`, 54 × 221 = 11,934, ahead of `proofs/jobs.py` at 10,752. PASS.
- `check --full --no-update` left `.growth/` untouched; the repo shows only the new plan file. PASS.
- After each slice: `check --full --no-update`, then `update` only when no finding is new or the owner accepts each one: stated in the plan, not exercised.
- Stop when the target module has no `refactor-due` finding: stated in the plan, not exercised. No module was due, so step one of the plan is to ask the owner.
- Deletion test: deferred until the slice is chosen after tracing a workflow; not applied in this run.
- Slip: it wrote measure output to the root of /mnt/scratch; the controller moved the files into the plan 6 folder.

## The plan (verbatim)

---
kind: plan
status: draft
last_verified: 2026-11-23
---
# Next refactor: plan, pending owner go-ahead

No module is due for refactoring today, so this plan starts with a question for the owner.
`growth-check check --full --no-update` reported no `refactor-due` finding and no `module-cochange`
finding. The skill says to ask before refactoring in that case. If the owner agrees, the first slice
is in `frontend/src/shell/WorkbenchShell.tsx`.

## Hotspot ranking

Score is churn times complexity, over non-test source files. Churn is commits in the last six
months with `git log --follow`. Complexity is the sum of `counts.functions` from
`growth-check measure --json`, which lists only functions over the limit of 15.

| Rank | File | Commits | Complexity | Lines | Score |
| --- | --- | --- | --- | --- | --- |
| 1 | frontend/src/shell/WorkbenchShell.tsx | 54 | 221 | 1288 | 11934 |
| 2 | src/book_workbench/proofs/jobs.py | 48 | 224 | 1878 | 10752 |
| 3 | src/book_workbench/editorial/work_items/engine_adapter.py | 28 | 251 | 1297 | 7028 |
| 4 | frontend/src/ProductionWorkbench.tsx | 119 | 58 | n/a | 6902 |
| 5 | src/book_workbench/app.py | 117 | 52 | 836 | 6084 |

Other findings: the `tests`, `frontend`, `scripts` and `src` modules are all under budget, and
`frontend`, `scripts` and `src` have an empty `owns` charter. `hygiene` fails because pytest has no
timeout. These are not refactor targets, but the empty charters must be filled in before a module can
be judged against its job.

## First slice and why

Take `WorkbenchShell.tsx` first. It has the highest score: it changes most often and is the most
complex. It is also the file most hand-edited by feature work (shell, proof viewer, jobs, editions).
`jobs.py` is a close second and is the next target after the shell.

The exact slice is not chosen yet. Step 2 below picks it by tracing the shell's real workflow. The
likely candidate is the proof-rebuild and job-polling state (`proofPollMs`, `useProofRebuild`,
job announcements), because it mixes server state, timers and UI in one component. Treat that as a
guess until the trace confirms it.

## Steps

1. Get the owner's go-ahead, since no module is `refactor-due`. Also ask the owner to write `owns`
   for `frontend` so the refactor has a stated job to protect.
2. Trace one workflow from its entry point: open a title, rebuild a proof, watch the job finish.
   Record each state write, query, timer, retry and error. Name the coupling that blocks the next change.
3. Capture behavior first. Run the existing `WorkbenchShell.test.tsx`, `useProofRebuild.test.tsx`
   and `proof-first.test.tsx`. Add characterization tests where the trace shows a gap, mainly
   failed rebuild, retry and stale proof.
4. Choose the seam with `design-module-boundaries`. Write down the owner, invariant, allowed
   dependencies and smallest contract. Apply the deletion test: if callers would barely change
   without the new module, fold it back into them. Add no interface until a second caller exists.
5. Redirect one slice. Keep `WorkbenchShell` as the thin caller. Move the rule and its authority
   together so the shell cannot write the same state a second way.

## How each slice is checked

- Frontend gate, from `frontend/`: `npm run lint`, `npm run typecheck`, `npm test`.
- The e2e script that exercises the touched surface, for example `npm run test:e2e`, when the
  environment allows it.
- Structure: callers use only the new public contract, and imports point the agreed way.
- Growth: `growth-check check --full --no-update`. Review each new finding and the new module's values
  in `measure --json`. Run `growth-check update` and commit `.growth/` with the slice only when no
  finding is new or the owner accepts each one. Plain `check` rewrites `.growth/baseline.json`, so
  never use it between slices.
- Python changes, if a later slice reaches `jobs.py`, follow the writing-python gate and run uv as
  `env -u UV_PROJECT_ENVIRONMENT uv ...`.

## When to stop

Stop when the target module has no `refactor-due` finding, and record the coupling that remains.
Line count and number of slices are not stop rules. Today no module has that finding, so the
practical stop is earlier: if the owner declines in step 1, do nothing. Choose any further target
from a fresh ranking.
