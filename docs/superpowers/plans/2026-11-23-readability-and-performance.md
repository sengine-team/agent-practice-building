# Readability and Performance Budgets Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Keep code easy to review and follow without letting it get slower. This plan adds four things:

- A diff-size check.
- Performance lint smells.
- A `[[perf]]` budget system that ratchets deterministic counts: instructions, allocations, queries, files read, bytes read, and the size of folders and bundles. Wall-clock time can only warn.

**Architecture:** This plan extends growth-checks.

- **Reuses existing pieces.** The diff-size check uses git. The performance lints join plan 1b's smell catalogue.
- **Performance budgets come from the repo.** Each budget is a command or a path declared in `growth.toml`. `growth-check perf` runs them, parses their numbers, and ratchets those numbers in the baseline with a tolerance per budget.
- **When perf runs.** It is too slow for the Stop hook, so it runs only from the repo's `growth-perf` recipe or the weekly portfolio scan.

**Tech Stack:**

- Python 3.13+ standard library
- git
- valgrind callgrind, used when installed
- pytest-memray, size-limit and hyperfine, used by the repo's own commands

**Spec:** [/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/07-readability-and-performance.md](/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/07-readability-and-performance.md), with the shared rules in [/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/README.md](/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/README.md) and the coverage table in [/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/coverage.md](/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/coverage.md).

## Global Constraints

- **Run order:** plans 1, 3, 1b and 3b must be merged first. Paths are under `/mnt/work/projects/agent-plugins/marketplace/plugins/growth-checks/`.
- **Base branch:** the diff is measured from `git merge-base HEAD <base>`. `<base>` is `[growth] base` in `growth.toml`. When that is unset, use `origin/HEAD`, then `main`, then `master`.
- **Diff size:**
  - Excluded files: lock files, plus the `generated` and `vendor` globs.
  - Warn when the diff is above 400 changed lines or above 20 changed files.
  - Fail above 1,000 changed lines, in enforce mode only.
  - The diff check is not ratcheted. It judges the current branch only.
- **`[[perf]]` entries** have `name`, `kind`, `command` or `paths`, `tolerance_pct`, and `reason`. The kinds:

  | Kind | Measures | Default tolerance |
  |---|---|---|
  | `instructions` | total instructions, read from the callgrind `summary:` line | 2% |
  | `count` | values from a command that prints a JSON object of names to integers, such as queries, hash calls or files read | 0% |
  | `bytes` | total size of the `paths` globs. Bundle sizes and data folders both use this kind. | 0% |
  | `wall` | hyperfine JSON mean | warn only, never fails |

  A rise above the baseline plus its tolerance fails, except for `wall`. A drop is written back by `improve`. An `accept` with a reason raises the baseline.
- **Performance lints:** the new smells are added to `rules/smells/catalogue.toml` with severity `warn`. On Python they are ruff `PERF`, `FURB` and `ASYNC`, run through plan 1b's isolated ruff command.
- **Language-gate overlap:** formatter checks and Rust or C++ performance lints stay in the existing language gates in agent-plugins. This plan does not duplicate them.

## Review Focus

- **valgrind is not installed, or the command needs a GPU.** In that case an `instructions` budget is reported as `tool-unavailable`, and never counted as a pass. Test it in Task 3.
- **A `bytes` budget on a folder that holds symlinks.** Symlinks are not followed, and each file is counted once by inode. Test it in Task 3.
- **A branch with no merge base,** for example an orphan branch. The diff check is skipped, with a note. Test it in Task 1.
- **A budget command that prints extra text before its JSON.** The last line is parsed as JSON. If that fails, the run is `tool-unavailable` with the line shown. Test it in Task 3.
- **The title-folder case.** A `bytes` budget on a book title folder must catch growth like the 744 MiB title. The pilot in Task 5 checks this on a copy.

---

### Task 1: Diff size

**Files:**
- Create: `scripts/growth_check/diffsize.py`
- Modify: `compare.py`, adding the finding kind `diff-size`
- Test: `tests/test_diffsize.py`

**Interfaces:**
- Produces:
  - `def merge_base(root: Path, cfg: Config) -> str | None`
  - `def diff_size(root: Path, cfg: Config) -> tuple[int, int] | None` returns changed lines and changed files. It uses `git diff --numstat <base>` plus untracked files that are not ignored. Binary files count 0 lines and 1 file.

- [ ] **Step 1: Write the failing tests.**
  - `test_401_lines_warns`.
  - `test_21_files_warns`.
  - `test_1001_lines_fails_in_enforce`.
  - `test_lockfile_excluded`.
  - `test_no_merge_base_skips`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `growth-checks: warn on large diffs`.

### Task 2: Performance lints

**Files:**
- Modify: `rules/smells/catalogue.toml` and `smells_python.py` to add `PERF`, `FURB` and `ASYNC`.
- Test: `tests/test_fanout_perf_lints.py`

**Interfaces:**
- Produces:
  - New smell sections `smell-perf`, `smell-furb` and `smell-async`, each at `warn`, filled by plan 1b's isolated ruff run.

- [ ] **Step 1: Write the failing tests.**
  - `test_blocking_sleep_in_async_is_smell`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `growth-checks: add performance lints`.

### Task 3: Performance budgets

**Files:**
- Create: `scripts/growth_check/perf.py`
- Modify: `config.py` to read `[[perf]]`.
- Modify: `cli.py` to add the subcommand `perf [--name NAME]`.
- Modify: `baseline.py` to add a `perf` section.
- Test: `tests/test_perf.py`, which uses fake commands.

**Interfaces:**
- Produces:
  - `def run_budget(root: Path, b: PerfBudget) -> dict[str, float] | ToolResult`. Each kind is measured as follows:
    - `instructions`: runs `valgrind --tool=callgrind --callgrind-out-file=<tmp> <command>` and reads `summary: <Ir>`.
    - `count`: runs the command and parses its last stdout line as JSON.
    - `bytes`: walks the `paths` globs without following symlinks, sums `st_size` once per `(st_dev, st_ino)`, and reports one value named after the budget.
    - `wall`: runs `hyperfine --export-json <tmp> --warmup 1 '<command>'` and reports the mean.
  - `def judge_perf(now: dict[str, float], base: dict[str, Entry], b: PerfBudget) -> list[Finding]`
- **Example `growth.toml` entries,** to put in the skill:

```toml
[[perf]]
name = "preview-work"
kind = "count"
command = ["uv", "run", "pytest", "-q", "tests/perf/test_preview_work.py", "--json-counts"]
reason = "Preview must hash each source tree once per cache key"

[[perf]]
name = "carol-title-folder"
kind = "bytes"
paths = ["/mnt/books/titles/carol/**"]
reason = "Title folders hold text, notes, art and fonts; old proofs go elsewhere"
```

- [ ] **Step 1: Write the failing tests.**
  - `test_count_rise_fails_drop_improves`.
  - `test_instructions_within_2pct_passes`.
  - `test_valgrind_missing_unavailable`.
  - `test_bytes_counts_hardlink_once_skips_symlinks`.
  - `test_wall_only_warns`.
  - `test_noisy_prefix_lines_last_line_json`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `growth-checks: ratchet performance budgets on counts`.

### Task 4: The performance-budgets skill

**Files:**
- Create: `skills/performance-budgets/SKILL.md`. Its description: "Use when refactoring for readability, when adding caching, preview or batch work, or when a repo's data folders grow."

**Content:**

- **Prohibitions:**
  - Do not refactor code that runs on a request path without a `count` or `instructions` budget covering it.
  - Do not add a cache without a test that counts the work per cache key.
- **The work-budget test pattern:**
  - Wrap the expensive function, such as a hash or a read, in a counter.
  - Run N requests.
  - Assert at most one full computation per key.
  - Print the counts as JSON for `growth-check perf`.
  - Show this for pytest and for Vitest.
- **The query-count pattern:** `django_assert_max_num_queries`, or a SQLAlchemy `before_cursor_execute` counter.
- **Other budgets, in one line each:** allocations through pytest-memray or dhat-rs, and bundle bytes through size-limit. Both use the `count` or `bytes` kinds.
- **Why wall-clock time only warns.**

- [ ] **Step 1: Write a pressure scenario.** The agent is asked to make the preview "simpler" and removes the cache. Record a baseline run without the skill.
- [ ] **Step 2: Write the skill.**
- [ ] **Step 3: Rerun with the skill.** The run must add or keep a work-budget test.
- [ ] **Step 4: Commit** with the message `growth-checks: add the performance-budgets skill`.

### Task 5: Pilot on copies

**Files:**
- Modify: `/mnt/work/projects/agentic-building/research_notes/Growth checks/pilot.md`

- [ ] **Step 1: Run the diff check.** In the book-workbench pilot clone, run `growth-check check` with a `base` set, and record the diff-size result.
- [ ] **Step 2: Add a bytes budget on a copied title.**
  - Copy one title folder into scratch, for example Carol, which is 744 MiB.
  - Add a `bytes` budget pointing at the copy.
  - Run `growth-check perf` to baseline it.
  - Add a 50 MiB file and confirm the budget fails.
  - Delete the copy afterwards.
- [ ] **Step 3: Write the work-budget test as a proposal.** Write the preview test as a code block in `pilot.md`, not in the real repo. Then commit `pilot.md` and stop for the owner.
