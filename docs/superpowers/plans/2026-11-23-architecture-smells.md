# Architecture Smells Implementation Plan (plan 3b)

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Extend `growth-check` to flag the architecture smells agents leave behind. It also adds smells that combine structure with history, API-break gates, and dead-code ratchets. The agent-specific smells are:

- a v2 left beside the old version;
- shims and re-exports that are never removed;
- an abstraction with only one implementation;
- pass-through methods and classes;
- one decision repeated as literals across modules.

The structure-and-history smells are unstable interface, crossing and divergent change.

**Architecture:** This plan extends the growth-checks plugin. It writes no new parsers.

- **ast-grep rules** in `rules/architecture/` find the patterns.
- **Plan 1's import graph** and **plan 3's `commit_file_sets`** supply structure and history.
- **Existing tools** are griffe, cargo-semver-checks, knip, vulture, deptry and cargo-machete. They run when the repo has the relevant files, as `full` sources.
- **Fast and full sources.** ast-grep-based smells read plan 3's single scan and are `fast`. History smells and the tool gates are `full`.

Findings join plan 1's sectioned ratchet. Every section starts at `warn`, except the dead-shim, API-break and dead-code sections, whose suggested severity is `fail`.

**Tech Stack:**

- Python 3.13+ standard library
- ast-grep 0.51.3
- griffe through `uvx griffe`
- cargo-semver-checks, used if installed
- knip through `npx --yes knip`
- vulture and deptry through `uvx`
- cargo-machete, used if installed
- universal-ctags, for definitions. This plan produces `Definition` and `definitions()`, and plan 4 reuses them.

**Spec:** [/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/04-architecture-smells.md](/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/04-architecture-smells.md), with the shared rules in [/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/README.md](/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/README.md) and the coverage table in [/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/coverage.md](/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/coverage.md).

## Global Constraints

- **Order:** plans 1, 1b and 3 must be merged first. Paths are under `/mnt/work/projects/agent-plugins/marketplace/plugins/growth-checks/`.
- **New `growth.toml` table, `[architecture]`:**
  - `seams = ["<path::symbol>", ...]` lists abstractions that are allowed one implementation.
  - `literal_allowlist = [...]` lists literal values that may repeat.
  - `public_packages = [...]` lists packages whose API is checked for breaks.
  - Every edit to this table is reported by `config_changes`.
- **Thresholds:**

  | Smell | Threshold | Source |
  |---|---|---|
  | Unstable interface | more than 10 dependents, and more than 10 of them co-changed more than 2 times | published |
  | Crossing | fan-in and fan-out both above 4, counting edges that co-changed more than 2 times | published |
  | Divergent change | 3 or more separate co-change clusters per file | published |
  | Middle man | 0.5 of methods delegate | published |
  | Re-export module | 0.9 of statements are re-exports | proposal |
  | v2 pair | both alive more than 30 days | proposal |
  | Repeated literal | 2 or more modules | proposal |

  Values marked "proposal" are to be tuned in the pilot.
- **Severities:**
  - **fail when new:** a shim or re-export module with 0 importers, a public API break, and new dead code.
  - **warn:** every other finding.

  `[smells.<id>]` overrides from plan 1b apply here too.
- **No new histories:** history-based smells reuse plan 3's history window and its rule of at least 20 commits. They are skipped when that rule is not met.

## Review Focus

- **A package's own `__init__.py` or `index.ts` re-exports its public API on purpose.** These files are not shims unless they carry a compat or deprecated marker, or are named `compat`, `legacy` or `shim`. Test it in Task 1.
- **Test doubles implement an interface.** Files under `tests` globs do not count as implementations. Test it in Task 2.
- **Literals that legitimately repeat**, such as `"utf-8"`, `"\n"`, `"GET"`, `0` and `1`. Only literals shaped like paths, ports, sockets, env-var names or URLs are grouped, and the allowlist applies. Test it in Task 4.
- **griffe without a previous release to compare against.** It compares against `git merge-base` with the base branch, and is skipped with a note when there is none. Test it in Task 5.
- **An agent renaming `store_v2` to `store_next`.** The marker list is a fixed regex. A name outside it escapes this check, but the copied code still shows up in plan 1's clone check. Test that a renamed pair is still caught as a clone in Task 1.

---

### Task 1: v2 pairs, and shims or re-exports

**Files:**
- Create: `rules/architecture/reexport.yml`, which matches `from $M import *`, `from $M import ($$$) as` lists, `export * from`, `export {$$$} from` and `pub use`.
- Create: `rules/architecture/compat-marker.yml`, which matches comments with `/(backward[s]? compat|deprecated|legacy shim|kept for compatibility)/i`.
- Create: `scripts/growth_check/architecture.py`
- Test: `tests/test_arch_leftovers.py`

**Interfaces:**
- Produces:
  - `@dataclass(frozen=True) class Definition: repo: str; path: str; name: str; kind: str; line: int`
  - `def definitions(root: Path, files: list[str], repo: str) -> list[Definition] | ToolResult`. It runs `ctags --output-format=json --fields=+nKlS --map-TypeScript=+.tsx -f - <files>` and keeps the kinds function, method and class. If `GROWTH_CHECK_SYMBOLS=tree-sitter` is set, it uses tree-sitter-language-pack `process()` instead, through `uv run --with tree-sitter-language-pack==1.27.1`. Plan 4 Task 3 consumes this function.
  - `def version_pairs(defs: list[Definition], files: list[str]) -> list[tuple[str, str]]`. It strips these markers from file stems and definition names: `_v\d+`, `^new_`, `^old_`, `^legacy_`, `_compat`, `_legacy`, `_old`, `_new`, and a trailing `2`. Names that collide after stripping form a pair. 
  - `def live_pairs(pairs, edges) -> list[VersionPair]`. Keeps pairs where both sides have importers or callers outside tests. Each pair records the old side's caller count, and the baseline records the date it was first seen.
  - `def shims(matches, edges, files) -> list[Shim]`. A module where 90% or more of its statements are re-exports, or that carries a compat marker. Each shim records its importer count.
  - The finding kinds:

    | Kind | Severity | When |
    |---|---|---|
    | `version-pair` | warn | the pair has been seen for more than 30 days, or the old side's caller count went up |
    | `dead-shim` | fail when new | 0 importers |
    | `shim` | warn | otherwise |

- [ ] **Step 1: Write the failing tests.**
  - `test_store_v2_and_store_both_called_is_pair`.
  - `test_old_side_callers_rising_warns`.
  - `test_package_init_reexport_not_shim`.
  - `test_compat_module_with_no_importers_fails`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `growth-checks: flag v2 pairs and leftover shims`.

### Task 2: Single-implementation abstractions and pass-throughs

**Files:**
- Create: `rules/architecture/abstractions/`. These rules capture abstraction declarations and their implementers:
  - Python: `class $C(Protocol)`, `class $C(ABC)`, `class $C(metaclass=ABCMeta)`, and subclasses that name them.
  - TS: `interface $I` and `implements $I`.
  - Rust: `trait $T` and `impl $T for $X`.
  - C++: classes with `virtual ... = 0`, and derived classes.
- Create: `rules/architecture/passthrough.yml`. It matches a function body that is a single `return $F($$$ARGS)` or `$F($$$ARGS)`, where the arguments are exactly the function's own parameters in order.
- Modify: `architecture.py`
- Test: `tests/test_arch_abstractions.py`

**Interfaces:**
- Produces:
  - `def single_impl(matches, cfg) -> list[str]`. Returns abstraction ids, as `path::Name`, that have exactly 1 implementer outside tests and are not listed in `seams`.
  - `def passthroughs(matches, funcs) -> dict[str, int]`. Maps each file to its count of pass-through functions.
  - `def middle_men(matches, funcs) -> list[str]`. Classes where at least half the methods are pass-throughs.
  - All three report at warn level.

- [ ] **Step 1: Write the failing tests.**
  - `test_protocol_with_one_impl_warns`.
  - `test_test_double_not_counted`.
  - `test_seam_exempt`.
  - `test_forwarding_function_found`.
  - `test_reordered_args_not_passthrough`.
  - `test_half_delegating_class_is_middle_man`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `growth-checks: flag one-implementation abstractions and pass-throughs`.

### Task 3: Smells from structure plus history

**Files:**
- Modify: `scripts/growth_check/history.py` and `architecture.py`
- Test: `tests/test_arch_history.py`

**Interfaces:**
- Consumes: `FileEdge` from plan 1, and `commit_file_sets` from plan 3.
- Produces:
  - `def cochange_counts(commits) -> dict[tuple[str, str], int]`
  - `def unstable_interfaces(edges, counts) -> list[str]`. Files with more than 10 dependents, where more than 10 of those dependents co-changed with the file more than 2 times.
  - `def crossings(edges, counts) -> list[str]`. Files with more than 4 dependents and more than 4 dependencies, each counted only where the pair co-changed more than 2 times.
  - `def divergent_files(commits, min_clusters=3) -> list[str]`. For each file, build a graph of its commits, joining two commits when they share another file. Report the file if that graph has 3 or more connected components, each of at least 2 commits.
  - All three report at warn level. Each is skipped when plan 3's history rule is not met.

- [ ] **Step 1: Write the failing tests**, using scripted repos.
  - `test_unstable_interface_thresholds`.
  - `test_crossing_needs_both_sides`.
  - `test_divergent_three_clusters`.
  - `test_short_history_skips`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `growth-checks: add structure-plus-history smells`.

### Task 4: Repeated literals

**Files:**
- Create: `rules/architecture/literals.yml`. It captures string literals shaped like:
  - absolute or home paths;
  - `:\d{2,5}` ports and `localhost` URLs;
  - socket names ending `.sock`;
  - env-var names in `UPPER_SNAKE` passed to `os.environ`, `getenv`, `process.env` or `std::env::var`.
- Modify: `architecture.py`
- Test: `tests/test_arch_literals.py`

**Interfaces:**
- Produces:
  - `def repeated_literals(matches, cfg) -> dict[str, list[str]]`. Maps each value to the modules that use it, keeping values used in 2 or more modules and not in `literal_allowlist`.

- [ ] **Step 1: Write the failing tests.**
  - `test_socket_path_in_two_modules_warns`.
  - `test_utf8_not_grouped`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `growth-checks: flag repeated literals`.

### Task 5: Tool gates for API breaks and dead code

**Files:**
- Create: `scripts/growth_check/toolgates.py`
- Test: `tests/test_toolgates.py`, which uses recorded tool outputs.

**Interfaces:**
- Produces: `def tool_gates(root, cfg) -> dict[str, list[str]] | dict[str, ToolResult]`. Each gate runs only when its condition holds:

  | Gate | Runs when | Command | Finding |
  |---|---|---|---|
  | API break, Python | each package in `public_packages` | `uvx griffe check <pkg> --against <merge-base sha> -s <src>` | `api-break`, fail when new |
  | API break, Rust | `cargo-semver-checks` is installed and a crate is listed | `cargo semver-checks --baseline-rev <sha>` | `api-break` |
  | Dead code, TS | a `package.json` exists | `npx --yes knip --reporter json` | `dead-code`, counts ratcheted, fail when new |
  | Dead code, Python | Python sources exist | `uvx vulture --min-confidence 80` and `uvx deptry . --json-output <tmp>` | `dead-code` |
  | Dead code, Rust | `cargo-machete` is installed | `cargo machete` | `dead-code` |

  A tool that is missing is reported as `tool-unavailable`, never as a pass.

- [ ] **Step 1: Write the failing tests.**
  - `test_griffe_break_fails`.
  - `test_no_merge_base_skips_api`.
  - `test_knip_counts_ratchet`.
  - `test_absent_tool_unavailable`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `growth-checks: add API-break and dead-code gates`.

### Task 6: Pilot on the copies

- [ ] **Step 1: Run every check above on both pilot clones.** Expect these findings:
  - The omarchy-auth-prompts clone should show repeated socket paths shared by the broker and its helpers.
  - The book-workbench clone should show unstable interfaces around `production_data.py` and `app.py`.

  Record what matched those expectations and what didn't, and the runtime of each source.
- [ ] **Step 2: Tune the proposal thresholds.** The v2 age, the re-export ratio and the repeated-literal count are proposals. Change them only if the pilot gives a reason, and record that reason in `rules/smells/DECISIONS.md`.
- [ ] **Step 3: Update `pilot.md` and stop.** Commit it, then stop for the owner.
