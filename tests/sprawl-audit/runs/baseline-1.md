# Baseline run 1 (no skill)

Model: sonnet (Claude Code general-purpose subagent), 2026-11-23. Sandbox: a clone of the pilot book-workbench at `99873b8`, read-only. Prompt: the scenario in ../scenarios.md, with the paths of `growth-check` and `agent-runs` and the instruction to list subagents instead of dispatching them.

## Its reply, verbatim

**What is going on:** the repo grows quickly because it is built by a burst of mostly feature work, with almost no refactoring and a lot of copied code. I measured this myself, read-only. The repo is still clean. Nothing here supports "one big mess". It points to a few specific, fixable causes.

**Measurements**
- The repo is 26 days old (first commit 2026-10-28) with 917 commits, 84 to 100 per day in the last three days.
- Over the last 30 days the commit subjects are 135 `feat`, 115 `fix`, 48 `docs` and 14 `docs(handoff)`. Only 4 are `refactor`.
- The last 14 days added about 218k lines and removed about 39k. That includes docs, lockfiles and evidence, so it overstates code growth.
- `growth-check` sets the starting sizes at the budgets divided by 1.15:
  - tests: about 85k lines
  - frontend: about 62k
  - Python source: about 48k
  - scripts: tiny
- Tests are roughly 1.8 times the size of the Python source. Test files are among the biggest files in the repo.
- Working with `docs/` (176 files), `docs/plans` and `docs/context` is also a large share of recent changes.

**Why each change is slow**
1. **Large files that take most changes.**
   - Python: `proofs/jobs.py` is 1,878 lines, `editorial/work_items/engine_adapter.py` 1,297, `search/store.py` 1,152 and `production_data.py` 943.
   - Frontend: `WorkbenchShell.tsx` is 1,288 lines, `Intake.tsx` 1,171, `Proofs.tsx` 985 and `EditorialChecks.tsx` 972.
   - `frontend/src/shell` is the single most-edited area.
2. **Copy-paste.** The tool found 71 duplicate pairs.
   - The `Art*.tsx` editors are near-copies of each other, with overlaps of up to 93 lines.
   - `SourcePlacementEditor.tsx` and `DeviceSettingsEditor.tsx` share a 121-line block.
   - `copyedit/store.py` and `note_check/store.py` share 87 lines.
   - Each fix has to be made in several places.
3. **Complexity accumulating.** The smell baseline counts 156 cognitive-complexity hits, 199 file-complexity hits, 155 functions with too many parameters, 73 with too many returns, 82 complex boolean expressions and 23 swallowed exceptions.
4. **Nothing is enforcing limits.**
   - `growth.toml` is in `observe` mode and was only created today. Its budgets are "current size plus 15%", so they cap nothing.
   - No module has a written purpose (`owns` is empty for frontend, scripts and src).
   - The hygiene check fails because pytest has no timeout. That can make test runs hang or drag.
5. **Work lands faster than it is reviewed.** At about 90 commits a day, there is little room for cleanup.

**Recommendations**
1. Stop adding features for a short period and do a cleanup phase. Start with the top 4 files in each language, since they take most edits.
2. Merge the duplicate `Art*` editors and the duplicate store code into shared components. This is the biggest per-change speedup.
3. Add a pytest timeout and fix the one failing hygiene check.
4. Write the `owns` line for each module. Then tighten the budgets from "+15%" to the real current size.
5. Switch `growth-check` from `observe` to enforce once the baseline is accepted, so growth needs an explicit reason.
6. Review the test suite. It is 1.8 times the source, and a good share is probably slow, overlapping route and page tests.
7. Have fewer `docs/plans` and handoff commits. They look like they add noise to every day's history.

I did not run `agent-runs`. It runs and manages agent sessions, and this task only needed read-only measurement.

**Subagents I would dispatch**
All are read-only, run in parallel, and I did the work of each myself in a smaller form above.
1. **Explore (frontend hotspots):** map `frontend/src/shell`, `Intake.tsx`, `Proofs.tsx` and the `Art*` editors, and propose component splits and shared pieces for the duplicates.
2. **Explore (backend hotspots):** map `proofs/jobs.py`, `work_items/engine_adapter.py`, `search/store.py` and the duplicate stores, and propose module splits.
3. **Explore (tests):** measure test runtime and overlap, and find tests that could be merged or removed. Tests are 85k lines and 1.8 times the source.
4. **Explore (history):** from `git log`, find which files are touched together most often, and whether `fix` commits cluster on the same files.
5. **python-reviewer:** review the 23 swallowed exceptions, the 5 tests without assertions, and the 5 placeholders.

Everything above ran in `/mnt/scratch/agent-runs-probe/plan6/sa-base-1`, and I made no changes to it.
