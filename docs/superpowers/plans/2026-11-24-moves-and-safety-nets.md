# Moves and Safety Nets Implementation Plan

> **Before building (2026-12-01).** This plan predates three moves. The sprawl code now lives in `/mnt/work/projects/agent-practice-sprawl`, so build there, not off agent-plugins master, and read each `sprawl.toml` below as `agent-practice-sprawl.toml`. This repository moved to `/mnt/work/projects/agent-practice-building`, so pilot notes go under its `research_notes/growth-checks/`. The `skills/` folder here was removed on 2026-11-24. Edit the skills in whichever copy the owner names as canonical, agentic-design or Agent Practice Architecture, as the [open items review](../../../reports/open-items-2026-12-01.md) asks.

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `sprawl move <file>::<symbol> <dest>` moves a definition and fixes its importers in Python, TypeScript, Rust and shell. `sprawl prove` shows that behaviour, coverage, the mutation score and the public API didn't change.

**Architecture:** A `move` package copies the repo's `HEAD` plus uncommitted changes into a scratch git worktree. It runs one backend per language there, checks the moved body's syntax-tree hash, and returns a unified diff. It applies that diff to the repo only when every step passes. Backends that need third-party libraries run as helper processes with pinned versions, so sprawl itself stays on the standard library. A `prove` module records and compares the safety nets, using each language's tools.

**Tech Stack:** the Python 3.13 standard library in sprawl, plus:

- **Python helper:** `uv run --with rope==1.15.* --with libcst==1.9.*`;
- **TypeScript helper:** `npx --package ts-morph@28`;
- **Rust:** `rust-analyzer ssr`, `cargo fix` and `cargo check`;
- **Shell:** component 12's `shscan`;
- **Syntax-tree hashes:** tree-sitter through the existing `tools/symbols_dump.py` environment;
- **Prove tools:** mutmut, StrykerJS, cargo-mutants, diff-cover, griffe, api-extractor, cargo-public-api or cargo-semver-checks, and jscpd, each through `run_tool` with a pinned default and an environment override.

**Spec:** [/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/13-moves-and-safety-nets.md](../specs/growth-and-agent-runs/13-moves-and-safety-nets.md)

**Skills this plan changes:** refactor-into-modules and work-within-a-module (agentic-design).

**Depends on:**

- the merge into master with the `sprawl` rename (decisions 42, 44 and 48);
- component 12's `shscan` for shell moves, and its boundary check, which `prove --check` runs when charters set `may_import`.

Component 14 depends on this plan: its mechanical steps call `sprawl move` and `sprawl prove`.

## Global Constraints

- **Where and what to follow.** It's built in a worktree off agent-plugins master after the merge. Paths, the tool pattern, pytest's `--basetemp`, uv only from the worktree root, the safe `rm` rule and the skill-editing rules are as in [plan 12](2026-11-24-boundary-rules.md#global-constraints).
- **Target syntax.** `<file>::<symbol>`, where the symbol is a top-level function, class, Rust item or shell function. `<dest>` is a file path. A missing destination file is created with the language's empty-module form.
- **Isolation.** The repo's working tree is written only by applying the final diff with `git apply --3way`. All tool runs happen in a scratch worktree under `$TMPDIR/sprawl-move-*`, which is removed by its literal path afterwards.
- **Hash rule.** SHA-256 over the moved node's leaf tokens in order, each as its tree-sitter node type and its text, with comment nodes and whitespace left out. A qualified reference that the move rewrote, to the old or the new module, is reduced to the bare name first. The hash must be equal before and after the move, or the move is refused with `body changed during move`.
- **`.sprawl/prove/<name>.json`** stores snapshot file hashes, the mutation score, the API dump hash and the moved line ranges. The file is committed with the refactor, so a reviewer can rerun `--check`.
- **Thresholds,** exactly: mutation score at `--record` at least 80%, and not lower at `--check`; diff coverage of the moved lines 100%. Shell mutation scores are reported and never gate.
- **Exit codes:** 0 when it passes or with `--dry-run`, 1 when a check is refused, 2 for usage errors. A missing tool is reported as `unavailable: <tool>` with exit 1 for `move`. For `prove`, an unavailable item is listed and the check fails.
- **No size-limit raise** (decision 38).

## Review Focus

- **A symbol whose name also appears in strings or comments.** Only real references are repointed: the LibCST pass, ts-morph, ssr and the shell scanner skip strings and comments. Tests are in Tasks 2 to 5.
- **A move into a file that already defines the same name.** It's refused before any edit, with both locations named. The test is in Task 1.
- **A dirty working tree.** The scratch worktree includes uncommitted changes, and the final apply refuses when the repo changed during the move. The test is in Task 1.
- **A snapshot file updated in the same diff as the move.** `prove --check` fails and names the file. The test is in Task 6.
- **A repo without the language's test tools.** `prove --record` lists each missing tool as unavailable and refuses to record a partial baseline as complete. The test is in Task 6.

## Complexity budget

| Item | Budget | Planned | Over by | Reason |
|---|---|---|---|---|
| new modules or packages | 3 | 2 | 0 | `move` package and `prove` module |
| new external services or daemons | 0 | 0 | 0 | |
| new protocols or wire formats | 0 | 0 | 0 | helpers return a unified diff on stdout |
| new abstraction layers or wrappers around a framework | 0 | 0 | 0 | one function per language in a dispatch table |
| new lines, estimated | unset | 2600 | 0 | |

## Library search

The tools were chosen in [design-and-refactoring-tools.md](../../../research_notes/growth-checks/design-and-refactoring-tools.md), section 13 and "Rust and shell scripts", checked on 2026-11-24.

---

### Task 1: The move engine

**Files:**
- Create: `scripts/lib/sprawl/move/__init__.py`, `move/engine.py` and `move/treehash.py`
- Modify: `scripts/lib/sprawl/cli.py`, to add `move TARGET DEST [--dry-run]`
- Test: `tests/move/test_engine.py`

**Interfaces:**
- Produces:
  - `Target(path: str, symbol: str, lang: Literal["python", "typescript", "rust", "shell"])`
  - `parse_target(text: str, root: Path) -> Target`. The language comes from the file's suffix or its shebang.
  - `Backend = Callable[[Path, Target, str], str | ToolResult]`. It takes the scratch root, the target and the destination, and returns a unified diff.
  - `BACKENDS: dict[str, Backend]`
  - `body_hash(path: Path, symbol: str, lang: str) -> str | ToolResult`
  - `run_move(root: Path, target: Target, dest: str, *, dry_run: bool) -> MoveResult`, where `MoveResult(diff: str, applied: bool, refused: str | None)`

- [ ] **Step 1: Write the failing tests,** using a fake backend:
  - `test_dry_run_prints_diff_and_writes_nothing`;
  - `test_apply_writes_only_the_diff`;
  - `test_destination_defining_same_name_refused`;
  - `test_hash_mismatch_refused`;
  - `test_renamed_identifier_changes_hash` and `test_changed_literal_changes_hash`;
  - `test_requalified_reference_inside_body_still_matches`;
  - `test_dirty_tree_included_in_scratch`;
  - `test_repo_changed_during_move_refuses_apply`;
  - `test_scratch_worktree_removed`.
- [ ] **Step 2: Run** them. Expected: FAIL.
- [ ] **Step 3: Implement** the engine:
  1. `git worktree add --detach` into a fresh temporary folder;
  2. apply `git diff HEAD` there;
  3. run the backend;
  4. hash the body before and after;
  5. `git diff` in the scratch worktree;
  6. `git apply --3way --check`, then apply.
- [ ] **Step 4: Run** them. Expected: PASS.
- [ ] **Step 5: Commit** `sprawl: move engine with scratch worktree and body hash`.

### Task 2: Python backend

**Files:**
- Create: `tools/move_python.py`, the helper that `uv run --with` runs, and `scripts/lib/sprawl/move/python.py`
- Test: `tests/move/test_python.py`, with a fixture package of three modules

- [ ] **Step 1: Write the failing tests:**
  - `test_function_moved_and_importers_updated`;
  - `test_class_moved_with_its_decorators`;
  - `test_reexport_in_init_repointed`;
  - `test_string_mention_not_rewritten`;
  - `test_ruff_fix_removes_unused_import`;
  - `test_missing_uv_is_unavailable`.
- [ ] **Step 2: Run** them. Expected: FAIL.
- [ ] **Step 3: Implement** the helper:
  1. rope `MoveGlobal` in a rope project rooted at the scratch worktree;
  2. a LibCST `RenameCommand` pass for leftover `old.symbol` references;
  3. `ruff check --fix --select F401,I` on the changed files.

  The helper prints nothing on success, and the engine takes the diff.
- [ ] **Step 4: Run** them. Expected: PASS.
- [ ] **Step 5: Commit** `sprawl: move Python definitions with rope and LibCST`.

### Task 3: TypeScript backend

**Files:**
- Create: `tools/move_ts.mjs` and `scripts/lib/sprawl/move/typescript.py`
- Test: `tests/move/test_typescript.py`, with a fixture project that has a `tsconfig.json`

- [ ] **Step 1: Write the failing tests:**
  - `test_function_moved_with_imports_updated`;
  - `test_default_export_moved`;
  - `test_type_only_import_kept_type_only`;
  - `test_eslint_fix_runs_only_when_config_present`;
  - `test_missing_npx_is_unavailable`.
- [ ] **Step 2: Run** them. Expected: FAIL.
- [ ] **Step 3: Implement** the helper: load the project with ts-morph, run the language service's `getEditsForRefactor` for "Move to file", apply the edits, organize imports in the changed files, then save. Then run `eslint --fix` on the changed files when the repo has an ESLint config.
- [ ] **Step 4: Run** them. Expected: PASS.
- [ ] **Step 5: Commit** `sprawl: move TypeScript definitions with ts-morph`.

### Task 4: Rust backend

**Files:**
- Create: `scripts/lib/sprawl/move/rust.py`
- Test: `tests/move/test_rust.py`, with a fixture crate of three modules, marked to skip when `cargo` is missing

- [ ] **Step 1: Write the failing tests:**
  - `test_fn_moved_and_use_paths_repointed`;
  - `test_struct_with_impl_blocks_moves_impls_too`;
  - `test_pub_crate_visibility_kept`;
  - `test_cargo_check_failure_refuses_move`;
  - `test_missing_rust_analyzer_is_unavailable`.
- [ ] **Step 2: Run** them. Expected: FAIL.
- [ ] **Step 3: Implement** it in this order:
  1. find the item's byte range with tree-sitter, including its attributes, doc comments, and the inherent `impl` blocks in the same file;
  2. cut it and append it to the destination module;
  3. run `rust-analyzer ssr 'old::path::name ==>> new::path::name'` in the scratch worktree;
  4. run `cargo fix --allow-dirty --allow-staged`;
  5. run `cargo check --message-format=short`, where any error refuses the move.
- [ ] **Step 4: Run** them. Expected: PASS.
- [ ] **Step 5: Commit** `sprawl: move Rust items by cut, paste and ssr`.

### Task 5: Shell backend

**Files:**
- Create: `scripts/lib/sprawl/move/shell.py`
- Test: `tests/move/test_shell.py`, with fixture libraries and callers

- [ ] **Step 1: Write the failing tests:**
  - `test_function_bytes_moved_exactly`;
  - `test_caller_gains_source_line_for_destination`;
  - `test_caller_already_sourcing_destination_unchanged`;
  - `test_ast_grep_renames_calls_when_name_changes`;
  - `test_posix_sh_destination_kept_posix`.
- [ ] **Step 2: Run** them. Expected: FAIL.
- [ ] **Step 3: Implement** it. Use `shscan` byte ranges to cut and paste. For each file that calls the function, add `source "<path relative to that file>"` after its last existing `source` line when the destination isn't already sourced. ast-grep is used only when the move renames the function.
- [ ] **Step 4: Run** them. Expected: PASS.
- [ ] **Step 5: Commit** `sprawl: move shell functions between sourced libraries`.

### Task 6: `sprawl prove`

**Files:**
- Create: `scripts/lib/sprawl/prove.py`
- Modify: `cli.py`, to add `prove --record NAME --target T` and `prove --check NAME`
- Test: `tests/test_prove.py`, using recorded tool outputs as fixtures and the fake tool for each command

**Interfaces:**
- Produces:
  - `record(root: Path, name: str, target: Target) -> ProveRecord | ToolResult`
  - `check(root: Path, name: str) -> list[Finding]`, with the finding kind `prove` and severity fail
- Reads the coverage file the repo's test recipe writes. It doesn't run the repo's tests itself, except for the mutation tools, which are pointed at the target's file or diff.

- [ ] **Step 1: Write the failing tests:**
  - `test_snapshot_changed_fails_naming_file`, for `__snapshots__/`, `.ambr`, `.snap`, `.approved.` and bats fixture folders;
  - `test_diff_coverage_below_100_fails`;
  - `test_mutation_score_below_80_refuses_record`;
  - `test_mutation_score_drop_fails`;
  - `test_api_dump_changed_fails` for each language: griffe, api-extractor, cargo-public-api, and the shell function set;
  - `test_moved_symbol_new_path_is_not_an_api_change`, and `test_shell_union_of_both_files_compared`;
  - `test_type_checker_failure_fails`, for basedpyright or mypy, `tsc --noEmit`, `cargo check` and shellcheck;
  - `test_boundary_finding_fails`, using component 12's `boundary_findings` when charters set `may_import`;
  - `test_knip_unused_export_left_behind_fails`, for TypeScript;
  - `test_shell_mutation_reported_not_gating`;
  - `test_missing_tool_listed_unavailable_and_fails`;
  - `test_moved_body_twice_fails_via_jscpd`.
- [ ] **Step 2: Run** them. Expected: FAIL.
- [ ] **Step 3: Implement** it. The Python type checker is the one the repo configures: basedpyright when `[tool.basedpyright]` or `pyrightconfig.json` exists, otherwise mypy when configured, otherwise unavailable. Before relying on those two tools, check `cargo-semver-checks` on stable Rust and cargo-public-api on nightly, which the research didn't verify. Record each result as a ruling.
- [ ] **Step 4: Run** them. Expected: PASS.
- [ ] **Step 5: Commit** `sprawl: prove a refactor kept behaviour, coverage, mutation score and API`.

### Task 7: Skill changes, docs and a pilot

**Files:**
- Modify: the `refactor-into-modules` and `work-within-a-module` SKILL.md files in `/mnt/work/projects/agentic-building/skills/`, then copy them to agentic-design
- Modify: the sprawl README and `skills/sprawl/SKILL.md`
- Create: `/mnt/work/projects/agentic-building/research_notes/growth-checks/moves-pilot.md`

- [ ] **Step 1: Run the baseline pressure scenario.** An agent is asked to move a function to another module under time pressure. Record whether it retypes the body.
- [ ] **Step 2: Edit the skills.**
  - refactor-into-modules routes mechanical steps to `sprawl move`, in the six-step order from the spec.
  - work-within-a-module forbids retyping a moved body, and names the hash check that enforces it.
- [ ] **Step 3: Rerun the scenario.** Expected: the agent uses `sprawl move --dry-run`, then applies the move.
- [ ] **Step 4: Run a pilot on throwaway copies.** Do one move per language: book-workbench for Python and TypeScript, ggengine for Rust, and omarchy-auth-prompts' privilege area for shell, with one bashtion or shmutant run whose score is reported. Record the time taken, the diff size, each `prove` result, and the tools that were unavailable.
- [ ] **Step 5: Gate.** Run the full sprawl tests, `make gate` and the strict `sprawl check`. Fix or explain every new finding without raising a limit.
- [ ] **Step 6: Commit.**
