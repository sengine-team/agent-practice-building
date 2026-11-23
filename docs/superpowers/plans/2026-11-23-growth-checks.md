# growth-checks Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A `growth-check` command and an opt-in Stop hook that compare a repo with its committed baseline. Each run lowers the baseline when the code improves and reports any regression: in observe mode it only reports, and in enforce mode it blocks.

**Architecture:** The plugin is new, in `/mnt/work/projects/agent-plugins/marketplace/plugins/growth-checks/`, and is pure standard-library Python 3.13+. Each measurement source is its own module and returns plain data. `measure.py` combines them. `compare.py` judges a measurement against a baseline. `cli.py` and the hook are thin shells around those modules. External tools run as subprocesses, and tests replace each tool with a fixture script through an environment variable.

**Tech Stack:** Python 3.13+ standard library (`tomllib`, `subprocess`, `json`, `fcntl`, `pathlib.PurePosixPath.full_match`), lizard 1.26.1 through `uvx`, jscpd 5.4.3 through `npx --yes`, grimp 3.20 through `uv run --with`, dependency-cruiser 18.9.0 with `typescript@6` through `npx --yes`, pytest, ruff and basedpyright strict through the marketplace gate.

**Spec:** [/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/01-growth-check-core.md](/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/01-growth-check-core.md), with the shared rules in [/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/README.md](/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/README.md) and the coverage table in [/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/coverage.md](/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/coverage.md).

## Global Constraints

- All paths are under `/mnt/work/projects/agent-plugins/` unless they are absolute.
- Plugin root: `marketplace/plugins/growth-checks/`. Version `0.1.0` in both `.claude-plugin/plugin.json` and `.codex-plugin/plugin.json`.
- The runtime uses the standard library only. No third-party imports in `scripts/`.
- The tools are pinned by version and not by hash: `uvx lizard==1.26.1`, `npx --yes jscpd@5.4.3`, `grimp==3.20` and `dependency-cruiser@18.9.0` with `typescript@6`. We write no parsers. Each source module only runs a tool and maps its output.
- The environment variables `GROWTH_CHECK_LIZARD`, `GROWTH_CHECK_JSCPD`, `GROWTH_CHECK_GRIMP` and `GROWTH_CHECK_DEPCRUISE` override each tool's command. Each holds a shell-split command line.
- Config file: `growth.toml` at the repo root. Baseline: `.growth/baseline.json`. The baseline is JSON with `indent=2` and `sort_keys=True` and ends with a trailing newline.
- Modes are `observe` and `enforce`, and `observe` is the default.
- `growth-check check` exits 0 for a pass or for observe mode, 1 for a regression in enforce mode, and 2 for a configuration or usage error.
- The hook opts in through the untracked marker `.claude/growth-checks-gate.local`. If that marker is tracked, the hook refuses to run.
- `check` runs only `fast` sources, within a 20 s budget. `check --full` also runs `full` sources, and the weekly portfolio and the repo's `growth-full` recipe call it. The Stop hook always runs plain `check`.
- Hook state lives at `~/.local/state/growth-checks/<repo-name>-<sha1(root)[:8]>/`. Hook time cap: 30 s.
- The plugin is in `DEFAULT_PLUGIN_OPT_OUTS`, with the reason "Pilot: observe mode until the owner reviews reports".
- Writing in user-facing text and docs follows the readability rule in `~/.claude/CLAUDE.md`.
- This plan makes no changes to book-workbench or omarchy-auth-prompts. The pilot in Task 10 works on copies.
- Land this plan's registry edits before the agent-runs plan's. Both plans touch the same registry files.
- Measured files are tracked files plus untracked files that are not ignored: `git ls-files -co --exclude-standard -z`. A listed file that is missing on disk is skipped.
- Any source file that no module claims counts toward the built-in module `unassigned`. `init` gives `unassigned` a budget of its current size, which is usually 0.
- `check` writes improvements back to the baseline every time it runs: it drops ids that are gone and lowers values. Pass `--no-update` to skip this. Nothing else can raise a baseline value except `accept`.
- `accept` requires a reason of at least 5 words, which must differ from every reason already in the baseline.
- `check` compares `growth.toml` and `.growth/baseline.json` with `HEAD`. It reports a `config-change` warning for every added, removed or changed key path in `growth.toml`, and for every baseline entry that is new or raised. The Stop hook summary lists these warnings, so the owner sees them.
- Hook files are thin entry points. Each one adds `<plugin root>/scripts` to `sys.path` and calls a function in `scripts/growth_check/`. All logic lives under `scripts/`, so basedpyright checks it.
- Every message that tells the agent to run a command uses the absolute path `<plugin root>/scripts/growth-check`, because the command is not on `PATH`.
- Registering the plugin touches all of these:
  - `components.toml`
  - `tests/test_components.py`
  - `scripts/install_marketplace.py` (`DEFAULT_PLUGIN_OPT_OUTS`)
  - `scripts/discovery_smoke.py` (`EXPECTED_COMPONENTS`)
  - `scripts/tests/test_discovery_docs.py`
  - `scripts/build_marketplace.py` (`PLUGIN_ROOT_RESOURCES`, `("README.md",)`)

## Review Focus

- **A tool that is missing or offline**, such as `uvx` failing without network. The check must report a `tool-unavailable` warning for that source and keep the other sources. It must never pass silently as clean, and never crash. The test goes in Task 3 and Task 4.
- **A repo with no upstream, or a detached HEAD.** The unpushed-commit check must fall back to `git rev-list --count HEAD --not --remotes`, and must not error. The test goes in Task 6.
- **Paths with spaces or non-ASCII characters.** File lists pass through NUL-separated `git ls-files -z` and a list file, never shell strings. The test goes in Task 2.
- **A file moved or split by a refactor.** Complex functions and clone pairs follow the move. Git's rename map (`git diff -M --name-status HEAD` plus staged changes) rewrites baseline paths before comparing. A function that vanishes from one file and appears with the same name and an equal or lower CCN in exactly one other file carries its entry over. The test goes in Task 7.
- **An agent working around the baseline.** It might edit `growth.toml` or the baseline by hand, accept a regression with a short reason, or add a new folder outside every module. Each of these shows up as a `config-change` warning or as `unassigned` growth. The tests go in Tasks 2 and 7.
- **A hook run that goes past 30 s.** The hook records `timeout` in the report log and lets the stop proceed. The test goes in Task 9.

---

### Task 1: Plugin skeleton, registration and config loading

**Files:**
- Create: `marketplace/plugins/growth-checks/.claude-plugin/plugin.json`
- Create: `marketplace/plugins/growth-checks/.codex-plugin/plugin.json`
- Create: `marketplace/plugins/growth-checks/pyproject.toml`, copied from `session-audit/pyproject.toml`
- Create: `marketplace/plugins/growth-checks/python-conventions.toml`, copied from `session-audit`
- Create: `marketplace/plugins/growth-checks/scripts/growth_check/__init__.py`
- Create: `marketplace/plugins/growth-checks/scripts/growth_check/config.py`
- Modify: `components.toml`, adding a `[[plugin]]` for growth-checks with the test `["uv","run","pytest","-q","marketplace/plugins/growth-checks/tests"]`
- Modify: `tests/test_components.py:35-50`, appending `"growth-checks"` after `"agentic-design"`
- Modify: `scripts/install_marketplace.py:158`, adding the `DEFAULT_PLUGIN_OPT_OUTS` entry
- Modify: `scripts/discovery_smoke.py:21`, adding `"growth-checks": {"skills": ["growth-checks"], "agents": []}`
- Modify: `scripts/tests/test_discovery_docs.py:106`, so that its expected set matches
- Modify: `scripts/build_marketplace.py:22`, adding `"growth-checks": ("README.md",)`
- Test: `marketplace/plugins/growth-checks/tests/test_config.py`

**Interfaces:**
- Produces, in `config.py`:
  - `Mode = Literal["observe", "enforce"]`
  - `@dataclass(frozen=True) class Module: name: str; paths: tuple[str, ...]; budget_lines: int; reason: str`
  - `@dataclass(frozen=True) class Rejected: name: str; paths: tuple[str, ...]; decision: str`
  - `@dataclass(frozen=True) class Boundary: name: str; command: tuple[str, ...]`
  - `@dataclass(frozen=True) class Hygiene: require_files: tuple[str, ...]; pytest_timeout: bool; max_unpushed_commits: int | None`
  - `@dataclass(frozen=True) class Config: mode: Mode; source: tuple[str, ...]; tests: tuple[str, ...]; modules: tuple[Module, ...]; cyclomatic_limit: int; warn_lines: int; dup_min_lines: int; rejected: tuple[Rejected, ...]; boundaries: tuple[Boundary, ...]; hygiene: Hygiene`
  - `class ConfigError(Exception)`
  - `def load_config(root: Path) -> Config`. It reads `root / "growth.toml"`.
  - Defaults: `cyclomatic_limit=15`, `warn_lines=800`, `dup_min_lines=12`, `mode="observe"`, `source=("**",)`, `tests=()`, no modules, and `Hygiene((), False, None)`.

- [ ] **Step 1: Write the failing tests**

```python
def test_defaults_when_only_growth_table(tmp_path):
    (tmp_path / "growth.toml").write_text('[growth]\n')
    cfg = load_config(tmp_path)
    assert cfg.mode == "observe" and cfg.cyclomatic_limit == 15
    assert cfg.warn_lines == 800 and cfg.dup_min_lines == 12 and cfg.modules == ()

def test_module_needs_budget_and_reason(tmp_path):
    (tmp_path / "growth.toml").write_text('[growth]\n[[module]]\nname="a"\npaths=["a/**"]\n')
    with pytest.raises(ConfigError, match="budget_lines"):
        load_config(tmp_path)

def test_unknown_mode_rejected(tmp_path):
    (tmp_path / "growth.toml").write_text('[growth]\nmode="loud"\n')
    with pytest.raises(ConfigError, match="mode"):
        load_config(tmp_path)

def test_duplicate_module_names_rejected(tmp_path): ...   # two [[module]] name="a" -> ConfigError("duplicate module")

def test_missing_file_is_config_error(tmp_path):
    with pytest.raises(ConfigError, match="growth.toml"):
        load_config(tmp_path)
```

- [ ] **Step 2: Run the tests and confirm they fail.** Run `uv run pytest -q marketplace/plugins/growth-checks/tests/test_config.py`. Expected: they FAIL with an import error.
- [ ] **Step 3: Implement `load_config`.** Use `tomllib`. Reject unknown top-level tables with a `ConfigError` that names the table.
- [ ] **Step 4: Write both manifests.** Copy the shape of `session-audit`'s manifests. Set `"skills": "./skills/"`. The Codex manifest gets `"hooks": "./hooks/codex/hooks.json"` and an `interface` block with `displayName` "Growth Checks".
- [ ] **Step 5: Run the tests and the component tests.** Run `uv run pytest -q marketplace/plugins/growth-checks/tests tests/test_components.py`. Expected: PASS.
- [ ] **Step 6: Commit** with the message `growth-checks: add plugin skeleton and growth.toml loading`.

### Task 2: Tracked files, line counts and modules

**Files:**
- Create: `scripts/growth_check/files.py`, `scripts/growth_check/lines.py`
- Test: `tests/test_lines.py`, plus `tests/conftest.py` with a `git_repo(tmp_path, files: dict[str, str]) -> Path` fixture that runs `git init`, writes the files and commits them

**Interfaces:**
- Consumes: `Config` and `Module` from Task 1.
- Produces:
  - `def tracked_files(root: Path, cfg: Config, include_tests: bool = False) -> list[str]`. With `include_tests=True`, it returns files that match `cfg.tests`. Plans 1b and 4 need those. Repo-relative POSIX paths from `git ls-files -co --exclude-standard -z`, filtered to `cfg.source`, excluding `cfg.tests` and any path missing on disk, and sorted.
  - `def matches(path: str, globs: tuple[str, ...]) -> bool`. Uses `PurePosixPath(path).full_match`.
  - `def count_lines(root: Path, paths: list[str]) -> dict[str, int]`. Counts non-blank lines, decoding as UTF-8 with `errors="replace"`. Binary files, detected by a NUL byte in the first 8 KiB, count 0.
  - `def module_of(cfg: Config, path: str) -> str`. Returns the first module that matches the path, or `"unassigned"`.
  - `def module_lines(cfg: Config, counts: dict[str, int]) -> dict[str, int]`. Each file counts toward `module_of(path)`. Every configured module, and `unassigned`, appears in the result, even at 0.
  - `def large_files(counts: dict[str, int], warn_lines: int) -> dict[str, int]`

- [ ] **Step 1: Write the failing tests.**
  - `test_counts_non_blank_lines`: `"a.py": "x\n\n y\n"` counts 2.
  - `test_first_matching_module_wins`: a file under both `a/**` and `**` goes to `a`.
  - `test_tests_globs_excluded`.
  - `test_path_with_space_and_unicode`: the file `"src/é x.py"` is counted.
  - `test_untracked_new_file_counted`.
  - `test_ignored_file_skipped`.
  - `test_deleted_but_indexed_file_skipped`.
  - `test_file_outside_modules_goes_to_unassigned`.
  - `test_binary_counts_zero`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement** `files.py` and `lines.py`.
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `growth-checks: count tracked lines per module`.

### Task 3: Function complexity through lizard

**Files:**
- Create: `scripts/growth_check/tools.py`, `scripts/growth_check/functions.py`
- Create: `tests/fixtures/lizard.csv`. Capture it by running `uvx lizard==1.26.1 --csv` on a three-file sample of Python, TS and C++ with one function over 15, then commit the output.
- Create: `tests/fixtures/fake_tool.py`. It prints the file named by `FAKE_TOOL_OUTPUT`, or copies it into `--output <dir>/jscpd-report.json` when it is given `--output`. It exits with `FAKE_TOOL_EXIT`, default 0.
- Test: `tests/test_functions.py`

**Interfaces:**
- Produces, in `tools.py`:
  - `@dataclass(frozen=True) class ToolResult: ok: bool; stdout: str; error: str`
  - `def run_tool(env_var: str, default: tuple[str, ...], args: list[str], cwd: Path, timeout: float) -> ToolResult`. It uses `shlex.split(os.environ[env_var])` when that variable is set, otherwise `default`. A missing executable, a timeout or a non-zero exit gives `ok=False` with a one-line error.
- Produces, in `functions.py`:
  - `@dataclass(frozen=True) class FunctionMetric: path: str; name: str; ccn: int; nloc: int; line: int; end_line: int`. Read `end_line` from lizard's `end` column. Later plans use `line` and `end_line` to find the function enclosing a match.
  - `def enclosing(funcs: list[FunctionMetric], path: str, line: int) -> str`. Returns the innermost function's name, or `<module>`.
  - `def run_lizard(root: Path, paths: list[str]) -> list[FunctionMetric] | ToolResult`. It writes the paths to a temporary list file and runs `uvx lizard==1.26.1 --csv -f <list>`. It returns the failed `ToolResult` on error.
  - `def parse_lizard_csv(text: str) -> list[FunctionMetric]`. Map lizard's CSV columns by name, from its header row when present, otherwise by the positions in the fixture.
  - `def function_id(m: FunctionMetric) -> str`. Returns `f"{m.path}::{m.name}"`. When the same id appears more than once in one file, suffix `#2`, `#3` in line order.
- Lizard misreads C++20 `requires` and `decltype` as function names (baseline.md). `parse_lizard_csv` drops functions named `requires`, `decltype`, `noexcept` or `static_assert`.

- [ ] **Step 1: Write the failing tests.**
  - `test_parse_fixture`: the fixture function over 15 is present with its CCN.
  - `test_cpp_keywords_dropped`.
  - `test_overloads_get_suffix`.
  - `test_tool_missing_returns_failed_result`: `GROWTH_CHECK_LIZARD="/nonexistent"` gives `ok is False` and `"not found"` in the error.
  - `test_tool_nonzero_exit_is_failure`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement** `tools.py` and `functions.py`.
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `growth-checks: measure function complexity with lizard`.

### Task 4: Copied blocks through jscpd

**Files:**
- Create: `scripts/growth_check/duplication.py`
- Create: `tests/fixtures/jscpd-report.json`. Capture it from `npx --yes jscpd@5.4.3 --silent --reporters json --output <tmp> --min-lines 5` run on two files that share a 6-line block.
- Test: `tests/test_duplication.py`

**Interfaces:**
- Consumes: `run_tool` and `ToolResult` from Task 3.
- Produces:
  - `def run_jscpd(root: Path, paths: list[str], min_lines: int) -> dict[str, int] | ToolResult`. It maps `pair_id` to the total copied lines.
  - `def pair_id(a: str, b: str) -> str`. Returns `" <> ".join(sorted((a, b)))`.
  - jscpd gets the tracked source paths through its `--pattern`-free path arguments. A clone inside one file uses the pair `path <> path`.

- [ ] **Step 1: Write the failing tests.**
  - `test_parse_fixture_pair_and_lines`.
  - `test_same_pair_summed`: two clones between A and B add up.
  - `test_pair_id_order_independent`.
  - `test_jscpd_unavailable_returns_failed_result`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement** `duplication.py`. Run jscpd with `--output` set to a `tempfile.TemporaryDirectory()` and read `jscpd-report.json` from it.
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `growth-checks: measure copied blocks with jscpd`.

### Task 5: The import graph between modules, from grimp and dependency-cruiser

This task writes no parser. It reads the graph that grimp builds for Python and that dependency-cruiser builds for TypeScript. Trial timings are in `research_notes/Growth checks/existing-tools-and-skills.md`: 0.06 s and about 3 s on book-workbench.

**Files:**
- Create: `scripts/growth_check/graph.py`
- Create: `tools/grimp_dump.py`. It lives outside `scripts/`, because it imports grimp and the gate environment does not have it, so basedpyright's `scripts` scope must not include it. ruff still lints it, and `tools/` ships with the plugin. This small script runs under `uv run --no-project --with grimp==3.20 python`. It builds the graph for each top-level package and prints `{"edges": [[importer_path, imported_path], ...]}`. Paths are repo-relative and come from each module's `__file__`-style location, which grimp resolves through `sys.path` set to the repo's source roots.
- Create: `tests/fixtures/grimp-edges.json` and `tests/fixtures/depcruise.json`. Capture each from a three-module sample repo.
- Test: `tests/test_graph.py`

**Interfaces:**
- Consumes: `Config`, `module_of` and `run_tool` from Tasks 1 to 3.
- Produces:
  - `@dataclass(frozen=True) class FileEdge: importer: str; imported: str`. Both are repo-relative paths.
  - `def python_file_edges(root: Path, cfg: Config, include_tests: bool = False) -> list[FileEdge] | ToolResult`. With `include_tests=True`, it also returns edges from test files.
    - It finds source roots: `src/` when it exists, otherwise the repo root.
    - It finds top-level packages: folders under a source root that hold `__init__.py`.
    - It runs `grimp_dump.py` through `run_tool("GROWTH_CHECK_GRIMP", ...)`.
    - A repo with no Python packages returns `[]`.
  - `def ts_file_edges(root: Path, cfg: Config) -> list[FileEdge] | ToolResult`.
    - For each folder that holds a `tsconfig.json` or `tsconfig.app.json` above a tracked `.ts` or `.tsx` file, it runs `npx --yes -p dependency-cruiser@18.9.0 -p typescript@6 depcruise --no-config --ts-config <tsconfig> --output-type json <src dir>` through `run_tool("GROWTH_CHECK_DEPCRUISE", ...)`.
    - It keeps dependencies whose `dependencyTypes` include `local`, and whose `resolved` path is not under `node_modules`.
    - If a tsconfig folder has tracked `.ts` files but dependency-cruiser reports 0 modules, it returns a failed `ToolResult` with "TypeScript compiler not found". dependency-cruiser fails silently that way.
  - `def module_edges(edges: list[FileEdge], cfg: Config) -> set[str]`. Returns `f"{module_of(importer)} -> {module_of(imported)} : {imported}"` for each edge whose two modules differ, with `unassigned` included. Plan 3 reuses the raw `FileEdge` list.

- [ ] **Step 1: Write the failing tests.**
  - `test_python_fixture_gives_cross_module_edge`.
  - `test_same_module_edge_ignored`.
  - `test_ts_fixture_keeps_local_drops_npm`.
  - `test_zero_modules_with_ts_files_is_tool_failure`.
  - `test_unassigned_module_takes_part`.
  - `test_grimp_unavailable_returns_failed_result`.
  - `test_real_grimp_on_sample_repo`. Mark it `slow`: it runs the real `uv run --with grimp`, and it is skipped when `uv` is not on `PATH`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement** `graph.py` and `tools/grimp_dump.py`.
- [ ] **Step 4: Run the tests and confirm they pass**, including the slow one once.
- [ ] **Step 5: Commit** with the message `growth-checks: read the import graph from grimp and dependency-cruiser`.

### Task 6: Rejected features, boundary commands and hygiene

**Files:**
- Create: `scripts/growth_check/repo_checks.py`
- Test: `tests/test_repo_checks.py`

**Interfaces:**
- Produces:
  - `def rejected_present(root: Path, cfg: Config) -> dict[str, list[str]]`. Maps each rejected name to the tracked paths that still match it. Names with no matches are left out.
  - `def run_boundaries(root: Path, cfg: Config, timeout: float = 60) -> dict[str, str]`. Maps each name to `"pass"`, `"fail"` or `"error: <reason>"`.
  - `def hygiene_failures(root: Path, cfg: Config) -> list[str]`. It returns item strings, for example:
    - `"missing AGENTS.md"`
    - `"pytest has no timeout"`
    - `"42 unpushed commits (limit 30)"`
  - The pytest timeout check passes when `pyproject.toml` lists `pytest-timeout` anywhere, or its `[tool.pytest.ini_options]` sets `timeout` or has `--timeout` in `addopts`, or `pytest.ini` does the same. The check is skipped when the repo has no `test_*.py` and no pytest configuration.
  - Unpushed commits are counted with `git rev-list --count @{upstream}..HEAD`. If that fails, the count falls back to `git rev-list --count HEAD --not --remotes`.

- [ ] **Step 1: Write the failing tests.**
  - `test_rejected_path_reported`.
  - `test_boundary_fail_and_error`, using `["false"]` and `["/nonexistent"]`.
  - `test_missing_required_file`.
  - `test_pytest_timeout_detected_in_addopts`.
  - `test_unpushed_without_upstream_uses_remotes_fallback`: a repo with no remote and 3 commits gives `"3 unpushed commits (limit 2)"` when the limit is 2.
  - `test_detached_head_does_not_raise`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement** `repo_checks.py`.
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `growth-checks: check rejected paths, boundaries and hygiene`.

### Task 7: Sources, measurement, the sectioned baseline and comparison

Every later plan builds on this task. Later plans add **sources**, which measure something, and **sections**, which are the ratcheted lists in the baseline. They never change `compare`, `improve`, `accept` or `follow_moves`.

**Files:**
- Create: `scripts/growth_check/sources.py`, `measure.py`, `baseline.py` and `compare.py`
- Test: `tests/test_compare.py` and `tests/test_sources.py`

**Interfaces:**
- Consumes: everything from Tasks 2 to 6.
- Produces, in `sources.py`:
  - `Cost = Literal["fast", "full"]`
  - `@dataclass(frozen=True) class Source: name: str; cost: Cost; run: Callable[[Path, Config, SharedInputs], SourceResult | ToolResult]`
  - `@dataclass class SharedInputs`. It holds what several sources reuse, so nothing is computed twice:
    - `files: list[str]`
    - `test_files: list[str]`
    - `functions: list[FunctionMetric] | None`
    - `edges: list[FileEdge] | None`
    - `matches: list[Match] | None`, filled by plan 3's single ast-grep scan
  - `@dataclass(frozen=True) class SourceResult`. Its fields:
    - `counts: dict[str, dict[str, int]]`, which maps section names to identities and values
    - `extra: dict[str, object]`, for fields that are not ratcheted
  - `REGISTRY: list[Source]`. Plan 1 registers four sources:
    - `lizard`, fast, giving section `functions`
    - `jscpd`, fast, giving section `clones`
    - `graph`, fast, giving section `edges` with each value 1
    - `repo-checks`, fast, giving extras `rejected`, `boundaries` and `hygiene`

    Module lines and large files are computed in `measure` itself.
  - `def run_sources(root, cfg, full: bool, budget_s: float) -> tuple[dict[str, dict[str, int]], dict[str, object], dict[str, str]]`:
    - It runs every `fast` source, plus `full` sources when `full` is true.
    - Independent sources run in parallel through `concurrent.futures.ThreadPoolExecutor`, since each one waits on a subprocess.
    - Each source gets its own time slice of `budget_s` × 0.8. A source that overruns is recorded in `unavailable` as `"timeout"`, and the other results are kept.
  - `def section_severity(section: str, cfg: Config) -> Severity`. It defaults to `fail` for `functions`, `clones` and `edges`, and to `warn` for any section a later plan registers, until `growth.toml` `[sections.<name>] severity` says otherwise.
- Produces, in `measure.py`:
  - `@dataclass(frozen=True) class Measurement`, with these fields:
    - `module_lines: dict[str, int]`
    - `counts: dict[str, dict[str, int]]`
    - `extra: dict[str, object]`
    - `large_files: dict[str, int]`
    - `unavailable: dict[str, str]`, keyed by source name
    - `sections_by_source: dict[str, list[str]]`
  - `def measure(root: Path, cfg: Config, full: bool = False) -> Measurement`
  - `def measurement_to_json(m: Measurement) -> dict[str, object]`
- Produces, in `baseline.py`:
  - `@dataclass class Entry: value: int; reason: str | None = None; accepted: str | None = None`
  - `@dataclass class Baseline: sections: dict[str, dict[str, Entry]]`. Edges always have the value 1.
  - `load_baseline` and `save_baseline` write `{"version": 1, "sections": {...}}`, sorted. A missing file gives an empty baseline.
- Produces, in `compare.py`:
  - `Severity = Literal["fail", "warn"]`
  - `@dataclass(frozen=True) class Finding: kind: str; identity: str; detail: str; severity: Severity`. For ratcheted findings, `kind` is the section name.
  - `def compare(m, b, cfg) -> list[Finding]`. It checks two things:
    - **Every section.** An identity missing from the baseline, or a value above it, gives a finding at `section_severity`.
    - **These non-ratcheted checks:**

      | Kind | Severity | When |
      |---|---|---|
      | `module-budget` | fail | over budget |
      | `module-budget` | warn | at or above 90% of the budget |
      | `rejected` | fail | a listed path exists |
      | `boundary` | fail | the command did not pass |
      | `hygiene` | fail | an item is missing |
      | `large-file` | warn | the file is over `warn_lines` |
      | `tool-unavailable` | warn | a source failed or overran |

    Sections from an unavailable source are not judged, and their baseline entries are kept. Findings are sorted by severity, then kind, then identity.
  - `def improve(b, m) -> Baseline` works on every section. It drops identities that are gone and lowers raised values. It never adds or raises anything, and it skips sections whose source was unavailable.
  - `def accept(b, m, section, identity, reason, today) -> Baseline`. The rules for reasons are unchanged.
  - **The identity rule:** every identity starts with `path::name`. A section may add a sub-key after `#`, for example `a.py::f#2`.
  - `def follow_moves(b, m, renames) -> Baseline` works on every section. It rewrites the path through `renames`. Then, for an identity that has disappeared, it moves the entry to the one identity in the same section that has the same `name` and sub-key and an equal or lower value.
  - `def git_renames(root) -> dict[str, str]` is unchanged.
  - `def config_changes(root) -> list[Finding]` works on any key:
    - It flattens `growth.toml` at `HEAD` and in the working tree into key paths, for example `module.proofs.budget_lines` or `smells.placeholder.severity`.
    - It returns one `config-change` warning for each added, removed or changed key path, showing the old and new values.
    - It does the same for baseline entries that are new or raised compared with `HEAD`.

    Later plans never need to extend it.

- [ ] **Step 1: Write the failing tests.** Build each `Measurement` directly.

```python
def test_new_identity_in_any_section_uses_section_severity(): ...
def test_known_same_value_passes_higher_fails(): ...
def test_improve_drops_and_lowers_never_raises_across_sections(): ...
def test_git_rename_carries_entries_in_every_section(): ...
def test_split_file_followed_by_unique_name_and_subkey(): ...    # "big.py::f#placeholder" -> "part.py::f#placeholder"
def test_ambiguous_name_not_followed(): ...
def test_accept_rejects_short_and_repeated_reason(): ...
def test_config_change_reports_any_changed_key_path(git_repo): ...  # e.g. a new [smells.x] table
def test_module_budget_warn_at_90_and_fail_over_100(): ...
def test_unavailable_source_keeps_its_sections(): ...
def test_slow_source_times_out_alone(): ...                      # one fake source sleeps; others still reported
def test_full_sources_skipped_unless_full(): ...
def test_baseline_roundtrip_is_sorted_and_stable(tmp_path): ...
```

- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement** the four modules. `measure` fills `SharedInputs` once, then calls `run_sources`.
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `growth-checks: sources, a sectioned baseline that only drops, and comparison`.

### Task 8: The `growth-check` command

**Files:**
- Create: `scripts/growth_check/cli.py`, `scripts/growth_check/report.py`
- Create: `scripts/growth-check`, a Bash shim: `exec python3 -I "$(dirname "$(readlink -f "$0")")/growth_check_main.py" "$@"`
- Create: `scripts/growth_check_main.py`. It puts its own folder on `sys.path` and calls `cli.main()`.
- Test: `tests/test_cli.py`

**Interfaces:**
- Produces:
  - `def main(argv: list[str] | None = None) -> int`
  - The subcommands are `init`, `check [--format text|json] [--root PATH] [--no-update] [--full]`, `update`, `accept SECTION IDENTITY --reason TEXT` and `measure --json`.
  - `check` runs these steps in order:
    1. `follow_moves`
    2. `compare`, then add `config_changes`
    3. Unless `--no-update` is given, `improve` and save the baseline.

    `update` runs `follow_moves` and then `improve`, with no compare.
  - `def render_text(findings: list[Finding], mode: Mode) -> str`. One line per finding, as `FAIL function a.py::f: cyclomatic 20 (baseline none, limit 15)`. The last line is `N fail, M warn (observe: not blocking)`.
  - `def render_json(findings, m) -> str`. Contains `{"findings": [...], "measurement": {...}}`.
- `init` also prints, and never writes, two snippets for the owner to add: a `growth` recipe for the repo's justfile, which runs `<plugin root>/scripts/growth-check check`, and a prek or pre-commit `local` hook entry that runs the same recipe. The repo's own check process becomes the place where the check lives.
- `init` writes `growth.toml` with one `[[module]]` per top-level folder that holds tracked source files. Each `budget_lines` is `ceil(current * 1.10)`, and each `reason` is `"Set by growth-check init <date>: current size plus 10%. Owner to review."`. It then writes the baseline from a measurement. It refuses with exit 2 if `growth.toml` already exists.

- [ ] **Step 1: Write the failing tests.** Use the `git_repo` fixture with fake tools.
  - `test_init_then_check_passes`, which exits 0.
  - `test_init_refuses_existing_config`, which exits 2.
  - `test_enforce_regression_exits_1`.
  - `test_observe_regression_exits_0_and_prints_fail`.
  - `test_update_never_raises`: add a complex function, run `update`, and confirm `check` still fails.
  - `test_full_flag_runs_full_sources`.
  - `test_check_tightens_baseline_after_improvement`: simplify a baselined function, run `check`, and confirm the baseline value is lower.
  - `test_accept_records_reason_in_baseline`.
  - `test_json_format_parses`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement** `cli.py`, `report.py`, the shim and the entry file.
- [ ] **Step 4: Run the tests and confirm they pass.** Then run the plugin gate: `cd marketplace/plugins/growth-checks && uv run --project ../../.. --no-sync ruff check scripts tests && uv run --project ../../.. --no-sync basedpyright scripts`. Expected: no errors.
- [ ] **Step 5: Commit** with the message `growth-checks: add the growth-check command`.

### Task 9: Stop hook for Claude, Codex and Grok, plus the skill and README

**Files:**
- Create: `hooks/hooks.json`, a Claude Stop hook running `GROWTH_CHECKS_HOOK_HOST=claude python3 -I "${CLAUDE_PLUGIN_ROOT}/hooks/common/stop_hook.py"`
- Create: `hooks/codex/hooks.json`, with `GROWTH_CHECKS_HOOK_HOST=codex` and `"timeout": 45`
- Create: `hooks/grok/growth-checks-gate.json`, with `__PLUGIN_ROOT__` and `GROWTH_CHECKS_HOOK_HOST=grok`
- Modify: `marketplace/shared/hooks/manifest.toml`, adding `[plugins.growth-checks]` tokens and a `growth-checks` output to the `install_grok_hooks.sh.tmpl` entry only. Read `docs/architecture/shared-hook-layer.md` first. If the template needs language-gate tokens that make no sense here, stop and report rather than writing an installer by hand. Run `make hooks`. Do not hand-edit the rendered `hooks/grok/install_grok_hooks.sh`.
- Create: `hooks/common/stop_hook.py`, a thin entry that adds `../../scripts` to `sys.path` and calls `growth_check.hook.main()`
- Create: `scripts/growth_check/hook.py`, which holds all the hook logic
- Create: `skills/growth-checks/SKILL.md`. The description is: "Use when a repo has growth.toml, when growth-check reports a regression, or when setting up growth limits for a repo." The body covers each command, what each finding kind means, and that `accept` needs a real reason the owner would agree with. It also shows how a repo that uses agent-verify calls `growth-check check` from its just recipe.
- Create: `README.md`, with front matter and an "Agent Index" section in the same shape as `session-audit/README.md`.
- Test: `tests/test_stop_hook.py`

**Interfaces:**
- Consumes: `cli.main` through a subprocess with `--format json`.
- Produces: `def handle(event: dict[str, object], host: str, now: float) -> tuple[int, str]`, returning the exit code and the stdout JSON. The behaviour:
  1. Find the repo root with `git -C <cwd> rev-parse --show-toplevel`. Outside a repo, exit 0 with empty output.
  2. If the marker is missing, exit 0 with empty output. If the marker is tracked, exit 0 with `{"systemMessage": "growth-checks: refusing tracked opt-in marker"}`.
  3. Compute a tree hash from `git status --porcelain=v1 -z`, `git diff HEAD`, and the contents of every untracked file that is not ignored. Keep `blocks: dict[tree_hash, int]` in state.
  4. If the hash equals `last_tree_hash` and `blocks[hash]` is 0, exit 0 with empty output.
  5. If the repo's justfile has a `growth` recipe, run `just growth --format json`. Otherwise run `<plugin root>/scripts/growth-check check --format json`. The repo's recipe is the source of truth, and the hook only triggers it. Either way, use a 30 s timeout, which `GROWTH_CHECKS_HOOK_TIMEOUT` can lower. On timeout, append `{"result":"timeout"}` to `reports.jsonl` and exit 0.
  6. Append the report to `reports.jsonl` and save the tree hash.
  7. In observe mode, or when nothing fails, print `{"systemMessage": "growth-checks: N fail, M warn. See <reports.jsonl path>"}` whenever there are findings. List every `config-change` warning in that message.
  8. In enforce mode with failures and `blocks[hash] == 0`, set `blocks[hash] = 1` and print `{"decision": "block", "reason": "<render_text output>\nFix each FAIL, or run <plugin root>/scripts/growth-check accept <section> <identity> --reason '<at least 5 words>' if the owner would agree."}`.
  9. In enforce mode with failures and `blocks[hash] >= 1`, exit 0 and record `"unresolved"` in the log with the list of failures. This rule does not depend on `stop_hook_active`, because Grok may not send that field.

- [ ] **Step 1: Write the failing tests.**
  - `test_no_marker_is_silent`.
  - `test_tracked_marker_refused`.
  - `test_unchanged_tree_skips_second_run`.
  - `test_observe_prints_system_message_never_blocks`.
  - `test_enforce_blocks_once_then_allows_and_logs_unresolved`. This test sends no `stop_hook_active` field.
  - `test_untracked_edit_changes_tree_hash`.
  - `test_repo_growth_recipe_preferred_over_plugin_command`.
  - `test_entry_file_runs_under_python_dash_I`: run `python3 -I hooks/common/stop_hook.py` as a subprocess and confirm the import works.
  - `test_timeout_logged_and_allows`, using a fake `growth-check` that sleeps, with the timeout lowered through `GROWTH_CHECKS_HOOK_TIMEOUT=1`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement** `stop_hook.py` and the three hook files. Write `SKILL.md` and `README.md` to the readability rule.
- [ ] **Step 4: Run the plugin checks.** Run `make plugin-check && uv run pytest -q marketplace/plugins/growth-checks/tests`. Expected: PASS, and the built `dist/` contains `growth-checks/hooks/`.
- [ ] **Step 5: Commit** with the message `growth-checks: add the opt-in Stop hook, skill and README`.

### Task 10: Pilot on copies of book-workbench and omarchy-auth-prompts

**Files:**
- Create: `/mnt/work/projects/agentic-building/research_notes/Growth checks/pilot.md`

- [ ] **Step 1: Make throwaway clones.** Run `git clone --local` of each repo into `/mnt/scratch/growth-checks-pilot/<repo>`, and write a `.expires` file in each, dated 7 days ahead.
- [ ] **Step 2: Measure each clone.** In each clone, run `growth-check init` and then `growth-check check`. Record the runtime of each source, the modules `init` chose, and the findings.
- [ ] **Step 3: Check against the baseline.** Compare the counts with `/mnt/work/projects/agentic-building/research_notes/Growth checks/baseline.md`. Functions over 15 should fall between the >10 and >20 baseline counts. Duplication pairs should include the largest clone listed there.
- [ ] **Step 4: Test a regression.** In the book-workbench clone, add a copy of a 20-line function under a different name. Confirm `check` reports one `function` FAIL and one `clone` FAIL. Then revert the change.
- [ ] **Step 5: Write `pilot.md`.** Lead with whether the numbers match, then list the runtimes and the module budgets `init` proposed, which are for the owner to set. Commit it in agentic-building with the message `Record the growth-checks pilot on copies`.
- [ ] **Step 6: Wait for the owner.** Do not add `growth.toml` or the marker to the real repos. Report to the owner and wait for their budgets and their go-ahead.
