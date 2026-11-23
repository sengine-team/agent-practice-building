# Module Scope Checks Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Give each `[[module]]` in `growth.toml` an optional charter. `growth-check` reports when a module takes on a second job:

- a new unconnected cluster of files
- a new kind of side effect
- a new consumer
- a jump in its public surface
- groups of file-name prefixes
- files that change together with files in other modules

Once those signals reach a score of 3, it marks the module due for a refactor.

**Architecture:** This plan extends the growth-checks plugin from plan 1. Pattern facts come from ast-grep 0.51.3, run on a rule folder that ships with the plugin. The import graph comes from plan 1's `graph.py`, and co-change comes from `git log`. All signals live in one module, `scope.py`, and feed into plan 1's `compare`, `improve` and baseline.

**Tech Stack:** Python 3.13+ standard library, ast-grep 0.51.3 through `uvx --from ast-grep-cli==0.51.3 ast-grep`, plan 1's grimp and dependency-cruiser graph, and git.

**Spec:** [/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/03-module-scope.md](/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/03-module-scope.md), with the shared rules in [/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/README.md](/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/README.md) and the coverage table in [/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/coverage.md](/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/coverage.md).

## Global Constraints

- **Start condition.** Plan 1 must be merged first. All paths are under `/mnt/work/projects/agent-plugins/marketplace/plugins/growth-checks/` unless absolute.
- **No new parsers, and one ast-grep scan.** Patterns come from ast-grep rules.
  - One `rules/sgconfig.yml` lists every rule folder under `ruleDirs`. Later plans append their folders to that list.
  - A fast source named `astgrep` scans once per `check`, over source and test files, and fills `SharedInputs.matches`. Every consumer filters the matches by rule-id prefix, and none of them scans again.
  - `GROWTH_CHECK_ASTGREP` overrides the tool.
  - A starting point for the rules is in `/mnt/work/projects/agentic-building/research_notes/Growth checks/ast-trial/rules/`.
- **Sources and sections.** These follow plan 1 Task 7.
  - Plan 3 registers three sources:
    - `astgrep`, fast;
    - `scope`, fast. It produces the sections `module-cluster`, `module-capability`, `module-consumer`, `module-surface` and `module-prefixes`. Their identities use the module name as the path part, for example `proofs::network`.
    - `cochange`, full. It produces the section `module-cochange`, which runs only in `check --full` and the weekly portfolio.
  - `refactor-due` and `no-charter` are non-ratcheted findings, computed in `compare` from the scope sections.
- **Shared globs.** `[growth] generated = [...]` and `[growth] vendor = [...]` are defined here, in Task 1. Plans 1b, 3b, 5 and 7 use them.
- **Capability categories:** `subprocess`, `network`, `database`, `ui`, `llm`, `crypto`, `system-bus` and `browser`. The table mapping imports to categories lives in `rules/capabilities.toml`, not in code.
- **Thresholds**, exact values:
  - Clusters: at least 5 files, and a ratio above `0.2`; or a new cluster of at least 3 files.
  - Public surface: growth above `30%`.
  - File-name prefixes: at least 2 groups of at least 3 files.
  - Co-change: at least 5 shared commits and coupling of at least `0.30`. The repo needs at least 20 commits. Look back 6 months. Skip commits that touch more than 30 files.
  - Refactor score: `3`. A cluster and a capability score 2 points each; every other signal scores 1.
- **Severities.** Each signal is a `warn`. `refactor-due` is a `fail`, but only in enforce mode; in observe mode it is a `warn`.
- **Clusters are measured for Python and TypeScript only.** Rust, C++ and Bash modules get every other signal.
- **Signals only drop on their own.** The baseline stores each module's signals, and `improve` only lowers them. Charter edits appear as `config-change` warnings through plan 1's `config_changes`.

## Review Focus

- **A module with one file, or no Python or TS files.** It must skip the cluster signal, never divide by zero, and never fail. The test is in Task 3.
- **A shallow clone or a repo with fewer than 20 commits.** It must skip co-change with an `info` note, not raise. The test is in Task 5.
- **Generated or vendored files inside a module.** They inflate the surface and prefix groups. `growth.toml` `[growth] generated = [...]` globs exclude them from every scope signal. The test is in Task 4.
- **An agent clears a signal by editing the charter.** That edit must show as a `config-change` warning with the new capability or consumer named. The test is in Task 6.
- **ast-grep misses a capability import written as `importlib.import_module("requests")`.** It is a known gap. A rule flags `importlib.import_module` and `__import__` with a string literal as the capability of that literal. The test is in Task 2.

---

### Task 1: Charter fields in growth.toml

**Files:**
- Modify: `scripts/growth_check/config.py`
- Modify: `tests/test_config.py`

**Interfaces:**
- Produces:
  - `Module` gains four fields:
    - `owns: str | None = None`
    - `capabilities: tuple[str, ...] | None = None`. `None` means no charter list.
    - `consumers: tuple[str, ...] | None = None`
    - `risk: Literal["normal", "security"] = "normal"`. Plan 4 reads this.
  - `Config` gains `generated: tuple[str, ...] = ()` and `vendor: tuple[str, ...] = ()`. Both are read from `[growth]`, and both are left out of every scope signal and every smell.
  - An unknown capability name raises `ConfigError` and lists the valid names. A consumer that names no module, other than `app`, also raises `ConfigError`.

- [ ] **Step 1: Write the failing tests.**
  - `test_charter_fields_parsed`.
  - `test_unknown_capability_rejected`.
  - `test_consumer_must_name_module`.
  - `test_charter_optional`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement the fields.**
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `growth-checks: add module charter fields`.

### Task 2: The ast-grep runner, capability rules and surface rules

**Files:**
- Create: `scripts/growth_check/astgrep.py`
- Create: `rules/sgconfig.yml`, `rules/capabilities.toml`, and the rules in `rules/imports/` and `rules/surface/`
- Create: `tests/fixtures/scope-sample/`, a small repo with Python, TS, Rust and C++ files that hits each rule once
- Test: `tests/test_astgrep.py`

**Interfaces:**
- Produces:
  - `@dataclass(frozen=True) class Match: rule: str; path: str; line: int; captures: dict[str, str]`
  - `def run_astgrep(root: Path, paths: list[str], config: Path) -> list[Match] | ToolResult`. It runs `ast-grep scan -c <config> --json=stream` once, with the given paths, and parses one JSON object per line. Only the `astgrep` source calls it.
  - **Import rules, ids `import-<lang>`.** Each captures the imported module as `$M`:
    - Python: `import $M`, `from $M import $$$NAMES` and `importlib.import_module("$M")`. `$$$NAMES` captures the imported names, which plan 5 counts.
    - TS and TSX: the import source.
    - Rust: `use $M` and `extern crate`.
    - C++: `#include <$M>`.
    - Bash: the command name in `source $M` and `. $M`.
  - **Surface rules, ids `surface-<kind>`:**
    - `surface-export`: TS `export` declarations, and Python `__all__` entries.
    - `surface-route`: decorators matching `$R.get|post|put|delete|patch|route|websocket`.
    - `surface-cli`: argparse `add_parser($N)`, click `@$G.command`, typer `@$A.command`, and clap `#[derive(Subcommand)]` variants.
    - `surface-pub`: Rust `pub fn`, `pub struct` and `pub enum` at module level.
  - `rules/capabilities.toml` maps each category to module prefixes, per language. For example, `network.python = ["socket","http","urllib","requests","httpx","aiohttp","websockets"]`, `network.ts = ["node:http","node:net","axios","ws"]`, and `llm.python = ["anthropic","openai"]`.
  - `def capabilities_of(matches: list[Match], table: dict[str, dict[str, list[str]]]) -> dict[str, set[str]]`. Maps each path to its categories. A module matches a prefix when it equals the prefix or starts with the prefix plus `.`, `/` or `:`.

- [ ] **Step 1: Write the failing tests.**
  - `test_each_rule_hits_fixture_once`, run for every rule.
  - `test_import_module_string_counts_as_capability`.
  - `test_prefix_match_not_substring`: `requestsx` is not `requests`.
  - `test_astgrep_unavailable_returns_failed_result`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement.** Write the rules, then run `ast-grep test` if you add rule tests under `rules/tests/`.
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `growth-checks: add ast-grep rules for imports, capabilities and surface`.

### Task 3: Clusters and consumers from the import graph

**Files:**
- Create: `scripts/growth_check/scope.py`, the cluster, consumer and prefix parts
- Test: `tests/test_scope_graph.py`

**Interfaces:**
- Consumes: `FileEdge`, `python_file_edges`, `ts_file_edges` and `module_of` from plan 1 Task 5.
- Produces:
  - `def clusters(module: str, files: list[str], edges: list[FileEdge], cfg: Config) -> list[frozenset[str]]`. Uses union-find over the module's Python and TS files, treating edges between those files as undirected. Isolated files are clusters of one. Files whose language has no graph are left out.
  - `def cluster_signal(cl: list[frozenset[str]], baseline_count: int | None) -> tuple[bool, str]`. Fires when the module has at least 5 files and `len(cl) / files > 0.2`. It also fires when a cluster of at least 3 files appears that the baseline count did not include.
  - `def consumers(module: str, edges: list[FileEdge], cfg: Config) -> set[str]`. The modules that import any file in this one.
  - `def prefix_groups(files: list[str], edges: list[FileEdge]) -> list[tuple[str, list[str]]]`.
    - It looks only at files sitting directly in the same folder.
    - The prefix is the part of the file stem before the first `_` or `-`.
    - It keeps groups of at least 3 files.
    - It drops a group when files from two kept groups import each other.

- [ ] **Step 1: Write the failing tests.**
  - `test_two_islands_of_three_files_gives_two_clusters`.
  - `test_ratio_rule_needs_five_files`.
  - `test_new_cluster_of_three_fires_against_baseline`.
  - `test_single_file_module_skips`.
  - `test_consumers_from_edges`.
  - `test_prefix_groups_art_example`: the files `art_generation_a.py`, `art_generation_b.py`, `art_generation_c.py`, `comfy_x.py`, `comfy_y.py` and `comfy_z.py` give 2 groups.
  - `test_generated_globs_excluded`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `growth-checks: measure clusters, consumers and prefix groups`.

### Task 4: Public surface and capabilities per module

**Files:**
- Modify: `scripts/growth_check/scope.py`
- Test: `tests/test_scope_surface.py`

**Interfaces:**
- Consumes: `Match`, `run_astgrep` and `capabilities_of` from Task 2.
- Produces:
  - `def surface(module_files: set[str], matches: list[Match]) -> dict[str, int]`. Counts each `surface-*` kind over the module's files.
  - `def surface_signal(now: dict[str, int], base: dict[str, int] | None) -> tuple[bool, str]`. Fires when the total grew by more than 30% compared with the baseline total, or when a kind appears that the baseline lacked. With no baseline it never fires.
  - `def module_capabilities(module_files: set[str], caps: dict[str, set[str]]) -> set[str]`

- [ ] **Step 1: Write the failing tests.**
  - `test_surface_growth_31_percent_fires_30_does_not`.
  - `test_first_route_is_new_kind`.
  - `test_capabilities_union_over_files`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `growth-checks: measure public surface and capabilities per module`.

### Task 5: Co-change from git history

**Files:**
- Create: `scripts/growth_check/history.py`
- Test: `tests/test_history.py`

**Interfaces:**
- Produces:
  - `def commit_file_sets(root: Path, since: str = "6.months", max_files: int = 30) -> list[frozenset[str]] | None`. Runs `git log --no-merges --name-only --format=%x00 --since=<since>` and drops commits that touch more than `max_files` files. Returns `None` when there are fewer than 20 commits or the clone is shallow (`git rev-parse --is-shallow-repository`).
  - `def cochange_pairs(commits: list[frozenset[str]], cfg: Config, min_shared: int = 5, min_coupling: float = 0.30) -> list[tuple[str, str, int, float]]`. Coupling is `shared / mean(revs_a, revs_b)`, the code-maat definition. It keeps only pairs whose files sit in different modules, as `(file_a, file_b, shared, coupling)` sorted by coupling, highest first.
  - Plan 4 reuses `commit_file_sets`.

- [ ] **Step 1: Write the failing tests.** Build a `git_repo` with scripted commits.
  - `test_pair_across_modules_found`.
  - `test_pair_in_same_module_ignored`.
  - `test_big_commit_skipped`.
  - `test_under_twenty_commits_returns_none`.
  - `test_shallow_clone_returns_none`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `growth-checks: find files that change together across modules`.

### Task 6: Scoring, findings, baseline and init

**Files:**
- Modify: `scripts/growth_check/measure.py`, `compare.py`, `baseline.py` and `cli.py`
- Test: `tests/test_scope_compare.py`

**Interfaces:**
- Consumes: Tasks 3 to 5, and plan 1's sources, sections, `compare`, `improve` and `config_changes`.
- Produces:
  - The `scope` and `cochange` sources, which fill the sections listed in Global Constraints:
    - `module-cluster`: the identity `<module>::clusters` maps to the cluster count.
    - `module-capability` and `module-consumer`: identities `<module>::<name>`, each with value 1.
    - `module-surface`: identities `<module>::<kind>`, each holding a count.
    - `module-prefixes`: identities `<module>::<prefix>`, each with value 1.
    - `module-cochange`: identities `<file_a> <> <file_b>`, each holding the shared-commit count.
  - Capabilities or consumers listed in a module's charter are left out of its section, so charter entries never become findings.
  - `def scope_findings(m: Measurement, b: Baseline, cfg: Config) -> list[Finding]`. `compare` calls this after the section ratchet. It does two things:
    - It scores each module from that run's new section findings. A cluster or a capability scores 2, and every other signal scores 1.
    - It adds `refactor-due` when a module's score is at least 3, and `no-charter` when the module's `owns` is empty.

    The `refactor-due` detail lists the signals that scored and ends: "Stop adding to this module. Use refactor-into-modules, or have the owner widen the charter in growth.toml."
  - `init` writes each charter with `owns = ""` and with the detected capabilities and consumers.
  - Plan 1's generic `config_changes` already reports charter widening as changed key paths.

- [ ] **Step 1: Write the failing tests.**
  - `test_new_network_import_in_charterless_module_warns`.
  - `test_capability_in_charter_no_finding`.
  - `test_score_three_gives_refactor_due_fail_in_enforce_warn_in_observe`.
  - `test_improve_drops_but_never_adds_scope_entries`.
  - `test_charter_widening_reported_as_config_change`.
  - `test_cochange_only_with_full`.
  - `test_init_writes_detected_charter_with_empty_owns`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the tests and confirm they pass.** Then run the plugin gate from plan 1 Task 8, Step 4.
- [ ] **Step 5: Commit** with the message `growth-checks: score module scope and mark refactors due`.

### Task 7: Pilot on the copies from plan 1

**Files:**
- Modify: `/mnt/work/projects/agentic-building/research_notes/Growth checks/pilot.md`

- [ ] **Step 1: Run the scope checks on each pilot clone.** Use the clones at `/mnt/scratch/growth-checks-pilot/` and run `growth-check init` again in each.
- [ ] **Step 2: Check the book-workbench results.** The flat `art`, `editorial`, `proofs` and `production` folders should show prefix groups, matching the 31, 28, 25 and 22 top-level files the refactor session reported. If they don't, record why.
- [ ] **Step 3: Check the omarchy-auth-prompts results.** The `lib` module should show `subprocess` and `system-bus`, and the broker should show `crypto`. Record each module's score and the time each source took.
- [ ] **Step 4: Update `pilot.md` and stop.** Lead with which modules came out due for a refactor and whether that matches the earlier audits. Commit it in agentic-building, then stop for the owner's review.
