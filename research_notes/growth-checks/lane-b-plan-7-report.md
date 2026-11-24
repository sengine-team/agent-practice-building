# Lane B report: readability and performance budgets (plan 7)

**Three things need your decision, listed first below. The four build tasks are done and reviewed, and the pilot ran on throwaway copies.** growth-checks gains three checks and one skill:

- a warning for diffs too big to review;
- ruff's performance lints as warnings;
- budgets that ratchet down on stable counts;
- the performance-budgets skill.

The branch is `perf-budgets` in `/mnt/work/projects/agent-plugins/.worktrees/perf-budgets`, with its head at `4f0c612`. The pilot is recorded in agentic-building `ce6b5e6`. Nothing was merged into master, pushed, released or installed.

## Decisions for you

1. **Whether a moved file counts in full toward the diff size.** The check counts a move as a delete plus an add. In the pilot, `refactor/phase-g` is 283 lines in 18 files by git's count, mostly renames, but 4,609 lines in 33 files by the check's. So a refactor that only moves files warns, and above 1,000 lines it would fail in enforce mode. My recommendation is to count renames as git does.
2. **The growth_check module's line budget.** On my own changes, growth-check's only remaining failure is that budget. The module now has 8,959 lines against a budget of 8,700. Plan 7's changes total 1,390 changed lines across code, tests and docs, and lane A's merged work also adds to the module. I did not raise the budget. Raising it is your call, and until then the repo's own check fails in enforce mode.
3. **The new diff limit on long-lived lane branches.** In enforce mode, any lane branch measured against master fails the 1,000-line limit. This branch alone has 1,390 lines of its own changes. No repo has turned on the Stop hook yet, so nothing is blocked today.

## What was built

- **A warning for diffs too large to review.**
  - It warns above 400 changed lines or 20 files, and fails above 1,000 lines in enforce mode.
  - It measures from the merge base with `[growth] base`. When that is unset, it tries `origin/HEAD`, then `main`, then `master`.
  - Lock, generated and vendored files don't count, and neither does growth-check's own `.growth/` folder.
  - A branch with no merge base gets a note, not a finding.
  - Commits: `26aec90` and `8f02339`.
- **Performance lints.** ruff's PERF, FURB and ASYNC rules are warn-level smells. Prefix codes such as PERF401 are matched to their smell. Commit `4ce40f0`.
- **Performance budgets.**
  - `growth-check perf` runs `[[perf]]` entries of four kinds:
    - an instruction count under valgrind;
    - counts printed as JSON;
    - folder sizes in bytes;
    - wall time under hyperfine, which only warns.
  - It records new budgets, fails on a rise above tolerance and writes drops back. `accept perf` raises a budget, with a reason.
  - A missing tool, an unreadable path or unparsable output reports the budget as unavailable and exits 1. It never counts as a pass.
  - A count key that disappears from a run fails. A budget removed from `growth.toml` warns.
  - `check` and the Stop hook never run budgets, and a test proves it.
  - Commits: `4e92c78`, `f9b9965`, `c4e6b57` and `4f0c612`.
- **The performance-budgets skill.**
  - It tells an agent to write a test that counts the expensive work per cache key before refactoring or caching code that runs on every request.
  - The agent then adds a count budget for that work.
  - It shows the pattern for pytest and Vitest, a query count, and when each budget kind fits.
  - Commits: `b18b253`, `4c9985c` and `a8cb758`.

## How the skill was tested

I gave two fresh agents a task without the skill: make the cached preview code simpler. Both kept the cache, and both knew what it saved, but neither added a test that counts the work. Nothing would catch a later change that broke the cache.

With the skill, both agents wrote the counting test first and confirmed it passed before and after the change. Both then added a count budget and recorded it with the real `growth-check perf`. The evidence is in `/mnt/scratch/perf-budgets/skilltest/BASELINE.md`.

## What the pilot showed

The pilot used a clone of book-workbench and a copy of the 744 MiB Carol title folder, all under `/mnt/scratch/perf-budgets/pilot/`. The copy is deleted. Details are in the pilot note's last section.

- **The diff check on real branches.**
  - It warned on `feat/prep-flag-hits` at 810 lines in 12 files.
  - It warned on the pilot's own growth files. That led to excluding `.growth/`.
  - It counted moved files in full. That is the first decision above.
- **The bytes budget on the Carol copy.**
  - It measured the folder to the byte. It skipped the 2 symlinks and counted 18 hard-linked files once.
  - It caught a 50 MiB addition, exactly 52,428,800 bytes. That fails in enforce mode and only reports in observe mode.
  - With the folder moved away, it reported unavailable and kept the baseline.
- **The performance lints on real code.** They found 5 PERF, 1 FURB and 1 ASYNC spots in book-workbench.
- **A proposed preview test for book-workbench.** It counts how often the art sources preview reads each unchanged title. It is written in the pilot note as a proposal only. `ArtData.sources` calls the engine's preview on every request, so the test is expected to fail until a cache keyed on the source revision exists.

## Reviews and checks

- **Task reviews.** Every task had one, and every finding was fixed and re-reviewed. The review of the performance budgets found the most serious bug. A missing folder read as size 0 and became the new baseline.
- **Final review.** The review of the whole branch found six important issues. One fix wave closed all six, and its re-review passed.
- **Tests.** 788 growth-checks tests pass. ruff, ruff format and basedpyright are clean on the changed code, and no function is above complexity 15.
- **growth-check on my own changes.** It ran in a scratch clone, with the baseline from the plan's starting commit and `check --full` at `4f0c612`. It first failed twice:
  - the module line budget, the second decision above;
  - `perf.py` too complex as a whole file. I split it into three files, and that failure is gone.
- **Shared files.** I merged lane A's growth-checks twice, at `3e1561e` and `8ed771e`. The one conflict, in `report.py`, kept both lanes' notes. The final review found that the branch merges cleanly with lane A's newer `495cccc` and lane C's `portfolio-scan` at `aec34b6`.
- **Not tested.** valgrind and hyperfine are not installed here. Their paths are tested only with stand-in programs.

## Small items left open

These are small follow-ups. None blocks the work.

- **The instruction budget measures only the command's own process.** valgrind runs without following child processes, so a command such as `uv run` measures only the wrapper. The skill says so.
- **A count key that disappears fails until someone removes its baseline entry by hand.** There is no command to drop it.
- **Budget names that contain a dot can claim another budget's entries.**
- **`perf` output is rough in two places.** A new key is printed twice, and the "seeded" lines still print under `--no-update`.
- **Two functions find the merge base and disagree.** Lane A's ignores `[growth] base` and checks `master` before `main`. Unify them after lane A merges.
- **Section severity tables are ignored by the diff check and by perf.**
- **A wall-time budget has 0% tolerance by default, so it will warn on most runs.**
- **perf has no JSON output yet for the weekly scan.**
- **Nothing runs perf automatically yet.** The docs show a `growth-perf` recipe, but neither a repo recipe nor lane C's weekly scan is wired.

## Rulings I made

In order, each with what it costs if wrong:

1. **The diff-size task also reads `[growth] base` in the config file.** The plan names the key. Cost: one extra file changed.
2. **Budget values are stored as whole numbers, and wall time in microseconds.** Cost: wall time loses precision below a microsecond. It only warns anyway.
3. **"Stop at the pilot step" means run the pilot on copies, then stop where the plan says to stop for you.** Cost: if you meant stop before the pilot, the pilot work is extra. It touched only copies.
4. **The skill was built by the writing-skills method, with test runs in sandboxes under `/mnt/scratch/perf-budgets`.** Cost: none.
5. **The diff finding is wired into `check` directly, not through the comparison code.** That code has no repo root, and the plan and ADR checks are wired the same way. Cost: a small move if lane A prefers otherwise.
6. **A count budget's entries are named budget-dot-key. Other kinds use the budget name.** Cost: a rename if lane A wants another shape.
7. **`perf` records new budgets and writes drops back unless `--no-update` is given, as `check` does. `accept perf` raises one.** Cost: little.
8. **A budget that cannot be measured is reported with its reason and makes `perf` exit 1.** Cost: a failing exit on machines without valgrind, which is intended.
9. **valgrind and hyperfine are tested with stand-in programs, and nothing was installed.** Cost: the real tools are untested.
10. **A budget rise fails only in enforce mode, as in `check`. Unavailable always exits 1.** Cost: a repo in observe mode misses the failure, which is what observe means.
11. **The diff check skips growth-check's own `.growth/` folder.** Cost: a huge hand edit to the baseline would not warn, though the config-change check still reports it.
12. **Whether moved files count in full is left to you.** Cost: a refactor that only moves files warns until you decide. This is the first decision above.
13. **The module line budget and the lane-branch diff limit are left to you.** Cost: the repo's own check fails in enforce mode until you decide. These are the second and third decisions above.
14. **Some final-review points were deferred.** These are the merge-base helpers, section severities, wall tolerance, JSON output and the reviewer's list of minor points. Cost: the small items above stay open.
15. **The re-review's remaining small points were parked, because the process allows only one fix wave.** They are the double print, the "seeded" lines under `--no-update`, dotted budget names, a vanished key, and a test that depends on the size of `init`'s `growth.toml`. Cost: each is a small fix if it causes trouble.

The plan's progress log, with every ruling, is copied to `/mnt/scratch/perf-budgets/plan-7-ledger.md`.
