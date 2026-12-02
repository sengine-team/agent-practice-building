# Staged Refactor Plans Implementation Plan

> **Before building (2026-12-01).** This plan predates three moves. The sprawl code now lives in `/mnt/work/projects/agent-practice-sprawl`, so build there, not off agent-plugins master, and read each `sprawl.toml` below as `agent-practice-sprawl.toml`. This repository moved to `/mnt/work/projects/agent-practice-building`, so pilot notes go under its `research_notes/growth-checks/`. The `skills/` folder here was removed on 2026-11-24. Edit the skills in whichever copy the owner names as canonical, agentic-design or Agent Practice Architecture, as the [open items review](../../../reports/open-items-2026-12-01.md) asks.

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A large refactor runs as a plan in the repo, with Mikado steps and a falling count that sprawl checks in Python, TypeScript, Rust and shell. A module whose scope changed gets a redesign proposal that becomes the refactor's goal.

**Architecture:** A `refactor` package reads `refactor/*/plan.md`, lints its Mikado table, and adds the eight checks from spec 14 as sprawl sources. `hotspots` ranks files from the history and complexity data sprawl already has. The fan-out check is a new agent-runs rule in `decide.py`. Three skills change.

**Tech Stack:** the Python 3.13 standard library; ast-grep (already used); `cargo check --message-format=json`; component 12's `shscan` and boundary rules; component 13's `sprawl move` and `sprawl prove`.

**Spec:** [/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/14-staged-refactor-plans.md](../specs/growth-and-agent-runs/14-staged-refactor-plans.md)

**Skills this plan changes:** refactor-into-modules, design-module-boundaries (the redesign from decision 47) and work-within-a-module, all in agentic-design.

**Depends on:**

- component 12, for charter exceptions, `rules generate --diff --charters` and `shscan`;
- component 13, because mechanical steps call `sprawl move` and `sprawl prove`.

Both must be merged first. The plan also uses component 3's history signals and component 10's plan lint.

## Global Constraints

- **Where and what to follow.** Build this plan in a worktree off agent-plugins master after components 12 and 13 merge. Paths, the tool pattern, pytest's `--basetemp`, uv only from the worktree root, the safe `rm` rule and the skill-editing rules are as in [plan 12](2026-11-24-boundary-rules.md#global-constraints).
- **Plan files** go in `refactor/<name>/plan.md`. Required sections: `## Goal`, `## Mikado graph`, `## Progress`, `## Surprises`, `## Decision log` and `## Outcomes`. A plan from a redesign has the lines `Old module: <name>`, `New modules: <a>, <b>`, `Proposal: refactor/<name>/proposal.md` and `Base: <commit>` in `## Goal`. The Mikado table has exactly the columns `id | step | parent | refactoring | kind | command | verify | rollback | status | commit`:
  - `kind` is `mechanical` or `judgment`, and a mechanical step's `command` starts with `sprawl move`;
  - `verify` and `rollback` are never empty;
  - `status` is `open`, `trying` or `done`;
  - `parent` is an `id` or `goal`.
- **New config.** Exact keys:
  - `[[migration]]` with `name`, `plan`, and either `old`, an inline table of ast-grep patterns keyed by language (`python`, `typescript`, `rust`, `shell`), or `imports = ["<from module>", "<to module>"]`. An optional `deprecated = true` also counts Rust `#[deprecated]` warnings, under the identity `<name>#deprecated`;
  - `[[shim]]` with `path`, `symbol`, `kind` (`shim`, `adapter` or `toggle`), `remove_by` (`YYYY-MM-DD`) and `plan`;
  - `[[keep]]` with `path`, `reason` (at least 5 words) and `date`;
  - the charter key `frozen = true`;
  - `[refactor] stall_commits = 5`, `hotspot_top = 10` and `commit_lines = 400`, the same figure as `diffsize.WARN_LINES`, and `warn_functions = []` for shell warning helpers.
- **The fan-out cap** lives in agent-runs' own config, under the keys `fanout_agents = 20` and `fanout_minutes = 120`. It applies to a declared run whose overrides include `plan=refactor/<name>/plan.md`.
- **Finding kinds,** exactly: `migration`, `shim-register`, `mikado`, `frozen-module`, `tests-before-touch`, `structure-behaviour`, `dead-path`, `split-finished`, and `fan-out` in agent-runs. All start in observe mode.
- **A refactor commit** has the subject prefix `refactor:` or the trailer `Change: structure`. A behaviour commit has the trailer `Change: behaviour`.
- **No size-limit raise** (decision 38).

## Review Focus

- **A plan whose Mikado table has a cycle,** a parent that is its own descendant. The lint reports it as `mikado: cycle at <id>` and doesn't loop. The test is in Task 1.
- **A `done` step whose commit was rebased away.** The commit id no longer resolves, and that's reported the same as a missing commit. The test is in Task 1.
- **A shell shim that warns through a helper function** instead of a literal `echo ... >&2`. It's still detected when it calls the repo's own warning function listed in `[refactor] warn_functions`. The test is in Task 3.
- **A refactor commit that only renames test files.** No assertion line changed, so `structure-behaviour` passes. The test is in Task 5.
- **A module reachable only by a CLI entry point** in `pyproject.toml` scripts, `package.json` `bin`, a Rust `[[bin]]` or a shell file with a shebang that is executable. It's not reported as `dead-path`. The test is in Task 6.

## Complexity budget

| Item | Budget | Planned | Over by | Reason |
|---|---|---|---|---|
| new modules or packages | 3 | 2 | 0 | `refactor` package and `hotspots` module |
| new external services or daemons | 0 | 0 | 0 | |
| new protocols or wire formats | 0 | 0 | 0 | the Mikado graph is a Markdown table in plan.md, not a new mikado.yaml |
| new abstraction layers or wrappers around a framework | 0 | 0 | 0 | |
| new lines, estimated | unset | 2200 | 0 | |

## Library search

The methods and tools were chosen in [design-and-refactoring-tools.md](../../../research_notes/growth-checks/design-and-refactoring-tools.md), section 14, checked on 2026-11-24. betterer's ratchet idea is reused through sprawl's own baseline, not as a dependency.

---

### Task 1: Plan files and the Mikado lint

**Files:**
- Create: `scripts/lib/sprawl/refactor/__init__.py`, `refactor/plans.py` and `refactor/mikado.py`
- Modify: `scripts/lib/sprawl/sources.py`, to register the fast source `refactor-plans`
- Test: `tests/refactor/test_mikado.py`

**Interfaces:**
- Consumes: `planmarkdown.split_sections` and `table_rows`.
- Produces:
  - `Node(id: str, step: str, parent: str, refactoring: str, kind: str, command: str, verify: str, rollback: str, status: str, commit: str)`
  - `Redesign(old_module: str, new_modules: tuple[str, ...], proposal: str, base: str)`
  - `read_plan(path: Path) -> RefactorPlan | list[str]`, which returns problems as lines. `RefactorPlan` holds `nodes` and `redesign: Redesign | None`, read from the four `## Goal` lines; a plan with some of the lines but not all is a problem.
  - `mikado_findings(root: Path, plans: Sequence[RefactorPlan], history: Sequence[PlanSnapshot]) -> list[Finding]`
  - The baseline section `refactor-open`, with identity `<plan>` and the open-node count.

- [ ] **Step 1: Write the failing tests:**
  - `test_missing_required_section_fails`;
  - `test_done_with_open_child_fails`;
  - `test_done_without_commit_fails`;
  - `test_rebased_away_commit_fails_like_missing`;
  - `test_cycle_reported_once`;
  - `test_mechanical_step_command_must_start_with_sprawl_move`;
  - `test_empty_verify_or_rollback_fails`;
  - `test_redesign_lines_parsed`, and `test_each_missing_redesign_line_named` for `Old module:`, `New modules:`, `Proposal:` and `Base:`;
  - `test_open_count_not_falling_over_five_plan_commits_fails`;
  - `test_open_count_falling_passes`.
- [ ] **Step 2: Run** them. Expected: FAIL.
- [ ] **Step 3: Implement** it. Read the stall history with `git log --format=%H -- refactor/<name>/plan.md`, then `git show <sha>:<path>` for each commit, up to `stall_commits + 1` commits.
- [ ] **Step 4: Run** them. Expected: PASS.
- [ ] **Step 5: Commit** `sprawl: refactor plan files and the Mikado lint`.

### Task 2: Migration progress

**Files:**
- Create: `scripts/lib/sprawl/refactor/migration.py`
- Modify: `sources.py`, to register `migration` (fast, owning the `migration` section) and `migration-rust` (full, for `cargo check`, owning `migration-full`, as the existing `-full` section convention does).
- Test: `tests/refactor/test_migration.py`

**Interfaces:**
- Produces:
  - `migration_counts(root: Path, cfg: Config) -> dict[str, int] | ToolResult`. It counts ast-grep matches of each language's `old` pattern in all four languages, imports between the two `imports` modules from the graph, and, with `deprecated = true`, Rust `#[deprecated]` warnings from `cargo check --message-format=json`;
  - the baseline section `migration`, which ratchets down only.

- [ ] **Step 1: Write the failing tests:**
  - `test_count_up_fails`;
  - `test_pattern_per_language_counted`, including Rust;
  - `test_module_pair_imports_counted`;
  - `test_count_down_tightens_baseline`;
  - `test_matches_in_strings_and_comments_not_counted`;
  - `test_rust_deprecated_warnings_counted_from_recorded_json`;
  - `test_cargo_missing_is_unavailable_for_rust_only`.
- [ ] **Step 2: Run** them. Expected: FAIL.
- [ ] **Step 3: Implement** it with the existing single ast-grep scan. Generate one rule per `old` pattern into the scan's rule folder at check time.
- [ ] **Step 4: Run** them. Expected: PASS.
- [ ] **Step 5: Commit** `sprawl: migration counts that only fall`.

### Task 3: The shim and toggle register, and frozen modules

**Files:**
- Create: `scripts/lib/sprawl/refactor/register.py`
- Modify: `config.py`, to parse `[[shim]]` and `frozen`; `shim_modules.py`, to expose the shims it detects; and `sources.py`, to register `shim-register` and `frozen-module` (both fast; the second owns the `frozen-lines` section)
- Test: `tests/refactor/test_register.py`

- [ ] **Step 1: Write the failing tests:**
  - `test_detected_shim_not_in_register_fails`;
  - `test_register_entry_past_remove_by_fails`;
  - `test_shell_warning_shim_detected`, for a one-line function that writes the caller's location to stderr and calls the new function;
  - `test_shell_warning_via_listed_helper_detected`;
  - `test_old_shell_library_sourcing_new_one_detected`;
  - `test_rust_deprecated_item_detected`;
  - `test_frozen_module_growth_fails`;
  - `test_frozen_module_shrink_passes`.
- [ ] **Step 2: Run** them. Expected: FAIL.
- [ ] **Step 3: Implement** it. A frozen module's line count goes into a ratchet section, `frozen-lines`.
- [ ] **Step 4: Run** them. Expected: PASS.
- [ ] **Step 5: Commit** `sprawl: shim register with removal dates and frozen modules`.

### Task 4: Hotspots, and tests before touch

**Files:**
- Create: `scripts/lib/sprawl/hotspots.py`
- Modify: `cli.py`, to add `hotspots [--top N] [--json]`; and `sources.py`, to register `tests-before-touch` (full, since it reads history)
- Test: `tests/test_hotspots.py`

**Interfaces:**
- Consumes: commit counts per file from `history.py`, and the sum of function complexity per file from `functions.py`. Shell files have no complexity tool, so they rank by commit count times function count from `shscan`.
- Produces: `rank(root: Path, cfg: Config) -> list[Hotspot]`, and `tests_before_touch(root: Path, cfg: Config, changed: Sequence[str]) -> list[Finding]`.

- [ ] **Step 1: Write the failing tests:**
  - `test_rank_is_changes_times_complexity`;
  - `test_cochange_pairs_across_modules_listed`;
  - `test_top_hotspot_changed_without_importing_test_fails`;
  - `test_test_added_in_same_commit_does_not_count`, since the test must exist at the parent commit;
  - `test_shell_hotspot_uses_function_count`;
  - `test_rust_cfg_test_module_or_tests_dir_counts_as_covered`.
- [ ] **Step 2: Run** them. Expected: FAIL.
- [ ] **Step 3: Implement** it. A file counts as tested at the parent commit when a test file imports or sources it, by the graph or `shscan`. A Rust file also counts when it holds a `#[cfg(test)]` module, or a file under `tests/` uses one of its items.
- [ ] **Step 4: Run** them. Expected: PASS.
- [ ] **Step 5: Commit** `sprawl: hotspot ranking and tests before touching a hotspot`.

### Task 5: Structure versus behaviour, and dead paths

**Files:**
- Create: `scripts/lib/sprawl/refactor/commits.py` and `refactor/deadpath.py`
- Modify: `sources.py`, to register `structure-behaviour` and `dead-path` (both fast). `dead-path` works per source file, and `[[keep]]` is keyed by path.
- Test: `tests/refactor/test_commits.py` and `tests/refactor/test_deadpath.py`

- [ ] **Step 1: Write the failing tests:**
  - `test_refactor_commit_changing_assert_line_fails`, for `assert`, `expect(`, `assert_eq!` and bats `[ ... ]` or `run` lines;
  - `test_refactor_commit_changing_snapshot_fails`;
  - `test_refactor_commit_only_renaming_tests_passes`;
  - `test_refactor_commit_over_commit_lines_fails`;
  - `test_behaviour_commit_not_checked`;
  - `test_file_with_no_importers_is_dead_path`;
  - `test_entry_points_not_dead`, for pyproject scripts, package.json `bin`, Rust `[[bin]]` and executable shell files;
  - `test_keep_entry_silences_with_reason_and_date`.
- [ ] **Step 2: Run** them. Expected: FAIL.
- [ ] **Step 3: Implement** it. Commits are read from the merge base to `HEAD`.
- [ ] **Step 4: Run** them. Expected: PASS.
- [ ] **Step 5: Commit** `sprawl: refactor commits keep behaviour, and dead paths need a keep`.

### Task 6: A finished split, and the fan-out budget

**Files:**
- Create: `scripts/lib/sprawl/refactor/split.py`
- Modify: `sources.py`, to register `split-finished` (fast)
- Modify: `marketplace/plugins/agent-runs/scripts/agent_runs/decide.py`, to add `fan-out` to the declared-run rules; `config.py`, to add `fan-out` to `Rule` and `RULES` and the two keys; `declare.py`, where `Run` gains a `plan: str | None` field and the string override `plan=` is accepted beside the integer ones; and `runs.py`, so the run store saves and loads the new field
- Test: `tests/refactor/test_split.py` and `marketplace/plugins/agent-runs/tests/test_fanout.py`

- [ ] **Step 1: Write the failing tests:**
  - `test_done_plan_with_old_charter_same_as_at_base_fails`;
  - `test_frozen_and_exceptions_alone_do_not_finish_a_split`;
  - `test_file_matched_by_two_modules_fails`;
  - `test_recharter_counts_as_finished`;
  - in agent-runs: `test_declare_parses_plan_override`, `test_goal_over_cap_without_pilot_pauses_in_enforce_and_warns_in_observe`, and `test_pilot_section_with_two_done_steps_lifts_cap`.
- [ ] **Step 2: Run** them. Expected: FAIL.
- [ ] **Step 3: Implement** it. `split-finished` compares the old module's `paths`, `owns` and `may_import` in `sprawl.toml` at `HEAD` with `git show <Base>:sprawl.toml`, ignoring `frozen` and `exceptions`, which the hand-off itself changes. The split is finished when the module is gone or one of those three changed. The fan-out rule reads its two keys from agent-runs' own config. It reads the plan file named by the run's `plan=` override from the run's repo, to look for a `## Pilot` section with at least two done steps. It never reads `sprawl.toml`.
- [ ] **Step 4: Run** them. Expected: PASS.
- [ ] **Step 5: Commit** `sprawl, agent-runs: a split must finish, and fan-out waits for a pilot`.

### Task 7: The three skills, docs and a pilot

**Files:**
- Modify: the `refactor-into-modules`, `design-module-boundaries` and `work-within-a-module` SKILL.md files in `/mnt/work/projects/agentic-building/skills/`, then copy them to agentic-design
- Create: `skills/refactor-into-modules/references/plan-template.md` and `skills/design-module-boundaries/references/redesign-proposal.md`
- Modify: the sprawl README and `skills/sprawl/SKILL.md`
- Create: `/mnt/work/projects/agentic-building/research_notes/growth-checks/staged-refactor-pilot.md`

- [ ] **Step 1: Run baseline pressure scenarios.**
  - (a) Refactor a top hotspot across two sessions, and record whether a plan file and a Mikado table appear.
  - (b) A module's `owns` sentence no longer fits after a feature was added. Record whether the agent proposes a charter change or only keeps adding.
- [ ] **Step 2: Edit the skills** as spec 14 lists:
  - **refactor-into-modules:** plan files, the Mikado rule, hotspots, the pattern choice, mechanical steps through `sprawl move`, the register, contract-and-delete, and pilot before fan-out.
  - **design-module-boundaries:**
    - the redesign triggers and the five operations;
    - `proposal.md` with the before and after charters, the file mapping, the `rules generate --diff --charters` output and a decision record;
    - the hand-off, which sets `frozen` and adds dated exceptions.
  - **work-within-a-module:** the commit size cap, the `Change:` trailers and the plan-step link.
- [ ] **Step 3: Rerun both scenarios.** Expected: (a) writes `refactor/<name>/plan.md` with a Mikado table, and (b) writes `proposal.md` and stops for the owner.
- [ ] **Step 4: Run a pilot on a throwaway copy of book-workbench.** Plan and run three Mikado steps on its largest module with `sprawl move`. Record the falling counts, each check's findings and the time taken. Add one shell step on a copy of omarchy-auth-prompts.
- [ ] **Step 5: Gate.** Run the full sprawl and agent-runs tests, `make gate` and the strict `sprawl check`. Fix or explain every new finding without raising a limit.
- [ ] **Step 6: Commit.**
