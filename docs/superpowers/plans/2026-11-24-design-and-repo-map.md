# Design and Repo Map Implementation Plan

> **Before building (2026-12-01).** This plan predates three moves. The sprawl code now lives in `/mnt/work/projects/agent-practice-sprawl`, so build there, not off agent-plugins master, and read each `sprawl.toml` below as `agent-practice-sprawl.toml`. This repository moved to `/mnt/work/projects/agent-practice-building`, so pilot notes go under its `research_notes/growth-checks/`. The `skills/` folder here was removed on 2026-11-24. Edit the skills in whichever copy the owner names as canonical, agentic-design or Agent Practice Architecture, as the [open items review](../../../reports/open-items-2026-12-01.md) asks.

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Every design step leaves a file a check verifies, and `sprawl map` generates a short `REPOMAP.md` for Python, TypeScript, Rust and shell that fails the check when it's stale.

**Architecture:**

- The decision-record lint gains design rules for records marked `kind: design`.
- A `designfiles` module validates Context Mapper and LikeC4 files with their own CLIs.
- A `repomap` module builds the map from edges and symbols sprawl already reads, plus component 12's charter fields and shell scanner. It writes one Markdown file, and a stale-map check compares it.

**Tech Stack:**

- the Python 3.13 standard library;
- Context Mapper's `cm` CLI (Java) and `likec4` 1.61 through `npx`, both through `run_tool` with an environment override;
- `cargo metadata` and cargo-modules for Rust;
- the existing grimp, dependency-cruiser and ast-grep sources.

**Spec:** [/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/15-design-and-repo-map.md](../specs/growth-and-agent-runs/15-design-and-repo-map.md)

**Skills this plan changes:** design-module-boundaries and decision-records, both in agentic-design.

**Depends on:**

- component 12, for the `may_import`, `public` and `layer` fields, the Rust edge reader and `shscan`;
- component 10's ADR lint;
- the merge with the `sprawl` rename (decisions 42, 44 and 48).

It doesn't need components 13 or 14, so it can run beside them once 12 is merged.

## Global Constraints

- **Where and what to follow.** Build this plan in a worktree off agent-plugins master after component 12 merges. Paths, the tool pattern, pytest's `--basetemp`, uv only from the worktree root, the safe `rm` rule and the skill-editing rules are as in [plan 12](2026-11-24-boundary-rules.md#global-constraints).
- **Design-record front matter:** `kind: design`, plus an optional `accepts_cycles: [a+b, c+d+e]`. A cycle's identity is its member modules, sorted and joined with `+`, using names from `sprawl.toml`. The baseline section `module-cycles` uses the same identity.
- **Design-record sections,** in MADR 4.0's names: `## Context and Problem Statement`, `## Considered Options` with at least two list items, `## Decision Outcome`, `## Quality Scenarios` and `## Risks`.
  - `## Quality Scenarios` is a table with the columns `scenario | quality attribute | priority | response measure`.
  - `## Risks` is a table with the columns `risk | probability | impact | score | mitigation`. Probability and impact are 1 to 3, and the score is their product, which the lint recomputes. A score of 6 or more is red.
- **Finding kinds,** exactly:
  - `adr`, already existing, for design-record problems;
  - `design-file` for `cm` and `likec4` failures, and for a bounded context with no charter;
  - `cycle` for an undecided new cycle;
  - `repomap-stale`.

  All start in observe mode.
- **The map** is written only when `[map] enabled = true` in `sprawl.toml`. Its path is `[map] path`, default `REPOMAP.md`. Its token limit is `[map] max_tokens = 2000`, estimated as characters divided by 4. The output is byte-stable: it's sorted, with no dates and no absolute paths.
- **No `repomap.json`** and no dependenpy. The reasons are in the spec.
- **No size-limit raise** (decision 38).

## Review Focus

- **A repo with no charters yet.** The map still lists modules from `[[module]]` names and paths, and shows `owns: (no charter)`. It never invents a sentence. The test is in Task 3.
- **A map over the token limit even at one symbol per module.** It drops the symbol lines, keeps every module, and says so in one line. It never drops a module silently. The test is in Task 3.
- **A cycle that exists in the baseline before this plan.** It isn't a new cycle, so it doesn't fail, and it's marked in the matrix. The test is in Task 4.
- **A design record missing a required section,** such as `## Considered Options`, even though it has MADR's optional `## Decision Drivers`. It fails naming the missing section. The test is in Task 1.
- **No Java for `cm`.** `cm` is reported unavailable when `.cml` files exist, and the check is silent when none do. The test is in Task 2.

## Complexity budget

| Item | Budget | Planned | Over by | Reason |
|---|---|---|---|---|
| new modules or packages | 3 | 2 | 0 | `designfiles` and `repomap` modules |
| new external services or daemons | 0 | 0 | 0 | |
| new protocols or wire formats | 0 | 0 | 0 | REPOMAP.md is Markdown; repomap.json deferred |
| new abstraction layers or wrappers around a framework | 0 | 0 | 0 | |
| new lines, estimated | unset | 1400 | 0 | |

## Library search

The tools were chosen in [design-and-refactoring-tools.md](../../../research_notes/growth-checks/design-and-refactoring-tools.md), section 15, checked on 2026-11-24. Task 3 starts with a trial of codebase-memory-mcp 0.12 before anything is built.

---

### Task 1: Design rules in the decision-record lint

**Files:**
- Modify: `scripts/lib/sprawl/adrlint.py` and `adrfront.py`, to read `kind` and `accepts_cycles`
- Create: `scripts/lib/sprawl/adrdesign.py`, holding the section and table rules so `adrlint.py` stays small
- Test: `tests/test_adrdesign.py`

**Interfaces:**
- Produces:
  - `design_problems(text: str, front: Mapping[str, object]) -> list[str]`
  - `accepted_cycles(root: Path) -> set[frozenset[str]]`

- [ ] **Step 1: Write the failing tests:**
  - `test_record_without_kind_design_unchanged`;
  - `test_design_record_needs_two_considered_options`;
  - `test_scenario_without_response_measure_fails`;
  - `test_red_risk_without_mitigation_fails`;
  - `test_wrong_score_is_recomputed_and_reported`;
  - `test_missing_required_section_named`;
  - `test_accepts_cycles_parsed`.
- [ ] **Step 2: Run** them. Expected: FAIL.
- [ ] **Step 3: Implement** it with `planmarkdown.split_sections` and `table_rows`.
- [ ] **Step 4: Run** them. Expected: PASS.
- [ ] **Step 5: Commit** `sprawl: design records need options, quality scenarios and mitigated risks`.

### Task 2: Context Mapper and LikeC4 files

**Files:**
- Create: `scripts/lib/sprawl/designfiles.py`
- Modify: `sources.py`, to register the full source `design-files`
- Test: `tests/test_designfiles.py`, using the fake tool and recorded `likec4 validate --json` output

**Interfaces:**
- Produces: `design_file_findings(root: Path, cfg: Config) -> list[Finding]`. It reads `BoundedContext <Name>` declarations from `.cml` files with a line pattern, and compares the names to charter module names, ignoring case and `-` or `_`.

- [ ] **Step 1: Write the failing tests:**
  - `test_no_design_files_silent`;
  - `test_cm_validate_failure_is_design_file`;
  - `test_bounded_context_without_charter_fails`;
  - `test_likec4_warning_fails_with_max_warnings_zero`;
  - `test_likec4_format_check_failure_fails`;
  - `test_missing_java_is_unavailable_only_when_cml_exists`.
- [ ] **Step 2: Run** them. Expected: FAIL.
- [ ] **Step 3: Implement** it. Before relying on it, check on a scratch file that `cm validate` exits nonzero on an invalid `.cml`, and record the result.
- [ ] **Step 4: Run** them. Expected: PASS.
- [ ] **Step 5: Commit** `sprawl: validate Context Mapper and LikeC4 design files`.

### Task 3: The repo map

**Files:**
- Create: `scripts/lib/sprawl/repomap.py`
- Modify: `cli.py`, to add `map [--check]`; and `sources.py`, to register the fast source `repomap`
- Test: `tests/test_repomap.py`, with a fixture repo holding one module per language

**Interfaces:**
- Consumes:
  - `graph.py` edges;
  - `boundaries.rust.rust_edges` and `shscan.scan_shell` from component 12;
  - import-name captures from component 3's rules;
  - the charters.
- Produces:
  - `build_map(root: Path, cfg: Config) -> str`
  - `map_findings(root: Path, cfg: Config) -> list[Finding]`, which gives `repomap-stale`.

- [ ] **Step 1: Trial codebase-memory-mcp 0.12.** Run it on a throwaway copy of book-workbench and compare its `get_architecture` output with the three parts of the map. Write the result into the task report. If it covers all four languages, stop and record a ruling to adopt it, with the rest of this task rewritten as glue. Otherwise continue.
- [ ] **Step 2: Write the failing tests:**
  - `test_map_lists_every_module_with_owns_size_and_edges`;
  - `test_module_without_charter_shows_no_charter`;
  - `test_symbols_ranked_by_module_use_count_then_file_pagerank`;
  - `test_output_byte_stable`;
  - `test_over_limit_drops_symbols_then_says_so`;
  - `test_invariants_from_charters_listed`;
  - `test_shell_sourced_libraries_and_cross_file_calls_listed`;
  - `test_rust_crates_and_modules_listed`;
  - `test_stale_map_fails_and_map_check_exits_1`;
  - `test_disabled_map_silent`.
- [ ] **Step 3: Run** them. Expected: FAIL.
- [ ] **Step 4: Implement** it. Use PageRank by power iteration over the file graph, with damping 0.85 and 50 iterations, all in the standard library. Rank symbols by the number of other modules that use them, breaking ties by the PageRank of the defining file.
- [ ] **Step 5: Run** them. Expected: PASS.
- [ ] **Step 6: Commit** `sprawl: generate REPOMAP.md from charters, edges and symbols`.

### Task 4: The matrix and new cycles

**Files:**
- Modify: `scripts/lib/sprawl/repomap.py`, for the matrix section
- Create: the baseline section `module-cycles`
- Test: `tests/test_repomap_cycles.py`

- [ ] **Step 1: Write the failing tests:**
  - `test_matrix_marks_cycles`;
  - `test_three_module_cycle_identity_is_sorted_members`;
  - `test_new_cycle_without_record_fails`;
  - `test_new_cycle_listed_in_accepts_cycles_passes`;
  - `test_baseline_cycle_not_new`;
  - `test_cycle_in_shell_sources_found`.
- [ ] **Step 2: Run** them. Expected: FAIL.
- [ ] **Step 3: Implement** it with Tarjan's strongly connected components over module edges, in the standard library.
- [ ] **Step 4: Run** them. Expected: PASS.
- [ ] **Step 5: Commit** `sprawl: module matrix, and new cycles need a decision record`.

### Task 5: The two skills, docs and a pilot

**Files:**
- Modify: the `design-module-boundaries` SKILL.md and the `decision-records` SKILL.md and `references/adr-template.md` in `/mnt/work/projects/agentic-building/skills/`, then copy them to agentic-design
- Modify: the sprawl README and `skills/sprawl/SKILL.md`
- Create: `/mnt/work/projects/agentic-building/research_notes/growth-checks/design-and-repo-map-pilot.md`

- [ ] **Step 1: Run baseline pressure scenarios.**
  - (a) Design a new module in book-workbench with no map. Record which files the agent reads first, and how many tool calls it takes before proposing.
  - (b) Record a design choice in a hurry. Record whether it lists two options and the risks.
- [ ] **Step 2: Edit the skills.**
  - **design-module-boundaries:** read `REPOMAP.md` first, and write a context map only when the design crosses domains.
  - **decision-records:** design records carry `kind: design`, the MADR sections and both tables, and record a new cycle in `accepts_cycles`. The template gains the two tables.
- [ ] **Step 3: Rerun both scenarios.** Expected: (a) reads the map first and takes fewer calls, and (b) writes both tables.
- [ ] **Step 4: Run a pilot on throwaway copies.** Use book-workbench, omarchy-auth-prompts and ggengine. Record the map's token count, its generation time and its cycles, and have one fresh agent answer three "where does X live" questions from the map alone.
- [ ] **Step 5: Gate.** Run the full sprawl tests, `make gate` and the strict `sprawl check`. Fix or explain every new finding without raising a limit.
- [ ] **Step 6: Commit.**
