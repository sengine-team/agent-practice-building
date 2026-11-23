# Portfolio Scan Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a weekly command, `growth-check portfolio`. It scans a list of repos and writes evidence-backed proposals:

- promote a module to a package
- extract a library shared between repos
- sync copies that have drifted apart
- remove stale copies
- declare links between repos that exist but aren't declared
- split repos
- alarm on history growth

It never acts on a proposal.

**Architecture:** This plan extends the growth-checks plugin.

- Each weekly run writes one dated snapshot JSON under the state folder.
- Rules that need a condition to hold for several weeks read the earlier snapshots.
- Tools: jscpd runs across repos through a folder of symlinks, universal-ctags lists definitions, ast-grep finds `sys.path` and symlink links, git-sizer measures history, and plan 3's `commit_file_sets` gives co-change.
- Proposals go to a Markdown report and a JSON file. The sprawl-audit skill reads both.

**Tech Stack:** Python 3.13+ standard library, jscpd 5.4.3, universal-ctags (a pinned nightly binary, with tree-sitter-language-pack as the fallback), ast-grep 0.51.3, git-sizer 1.6.0, git.

**Spec:** [/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/05-portfolio.md](/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/05-portfolio.md), with the shared rules in [/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/README.md](/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/README.md) and the coverage table in [/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/coverage.md](/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/coverage.md).

## Global Constraints

- **Prerequisites and paths.** Plans 1, 3, 1b and 3b must be merged first. Paths are under `/mnt/work/projects/agent-plugins/marketplace/plugins/growth-checks/` unless absolute.
- **The repo list.** The list is `$XDG_CONFIG_HOME/growth-checks/portfolio.toml`. It has two parts:
  - `roots`: folders to scan, such as `/mnt/work/projects`.
  - `exclude`: names to leave out. Corpora and data folders go here, using the same list the cross-repo scan used.
  - A repo is any git repo directly under a root that has commits in the last 60 days. Worktrees and clones that share a root commit count once, picking the most recently committed one.
- **Where results go.** Snapshots go to `$XDG_STATE_HOME/growth-checks/portfolio/<YYYY-MM-DD>.json`. The report goes to `.../portfolio/<YYYY-MM-DD>.md`, with `latest.md` and `latest.json` linked to it.
- **Thresholds**, all proposals to calibrate later:

  | Rule | Threshold |
  |---|---|
  | Library candidate | 3 or more repos, held for 4 snapshots in a row |
  | Drift | one copy changed in the last 30 days and another did not |
  | Stale copy | 500 lines or more, with one side untouched for 90 days |
  | Package candidate | pure, 2 or more consumers, instability at most `0.3` and lower than each consumer's, its own tests; held for 4 snapshots in a row |
  | Split | at most `0.10` of commits touch both groups, over 6 months, with 20 or more commits per side, held for 8 snapshots, and one divergence condition |
  | History alarm | git-sizer concern rises, or the repo grows more than `20%` in a week |

- **No changes to other repos.** The scan reads repos only. It never writes inside a scanned repo, so jscpd output goes to the state folder. The weekly timer is proposed to main's config repo, never installed by this plan.
- **Runtime.** Target under 5 minutes across 20 repos. Each tool gets its own timeout, and a tool that fails shows up as `tool-unavailable` in the report.

## Review Focus

- **A repo whose checkout is in the middle of a rebase or merge.** Read it from `HEAD`, skip its working tree, and note that in the report. The test is in Task 1.
- **Many worktrees of one repo.** They must count once. The cross-repo scan found 53 directories that are se-llm clones. The test is in Task 1.
- **A helper name that is common but not a match**, such as `main`, `run` or `load`. Name grouping uses an ignore list, and only purpose rules can confirm a group. The test is in Task 3.
- **A first run, with no earlier snapshots.** Streak rules report "1 of 4 weeks" and propose nothing. The test is in Task 6.
- **Symlink loops in the jscpd farm.** The farm holds only links to files, never links to folders. The test is in Task 2.

---

### Task 1: Find the repos and take a snapshot

**Files:**
- Create: `scripts/growth_check/portfolio/__init__.py`, `repos.py` and `snapshot.py`
- Test: `tests/portfolio/test_repos.py`

**Interfaces:**
- Produces:
  - `@dataclass(frozen=True) class Repo: path: Path; root_commit: str; head: str; last_commit: str; languages: frozenset[str]; toolchains: frozenset[str]`. A toolchain is one of `uv`, `cargo`, `npm`, `cmake` or `make`, read from the repo's marker files.
  - `def find_repos(cfg: PortfolioConfig, now: datetime) -> list[Repo]`
  - `def load_portfolio_config(path: Path) -> PortfolioConfig`
  - `def write_snapshot(state: Path, date: str, data: dict[str, object]) -> Path`
  - `def load_snapshots(state: Path, weeks: int) -> list[dict[str, object]]`, newest first.

- [ ] **Step 1: Write the failing tests.**
  - `test_inactive_repo_skipped`.
  - `test_worktrees_and_clones_count_once`.
  - `test_excluded_names_skipped`.
  - `test_repo_mid_rebase_read_from_head`.
  - `test_toolchains_detected`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `growth-checks: find portfolio repos and store weekly snapshots`.

### Task 2: Copied code across repos, drift and stale copies

**Files:**
- Create: `scripts/growth_check/portfolio/clones.py`
- Test: `tests/portfolio/test_clones.py`

**Interfaces:**
- Consumes: `run_tool` from plan 1, and `Repo`.
- Produces:
  - `def build_farm(repos: list[Repo], dest: Path) -> dict[str, tuple[str, str]]`. For each tracked source file at `HEAD`, it creates a file symlink `dest/<repo>/<path>`. It returns a map from farm path to `(repo, path)`.
  - `def cross_repo_groups(farm: Path, index: dict[str, tuple[str, str]], min_lines: int = 15) -> list[CloneGroup]`. It runs `jscpd --skip-local --follow-symlinks --reporters json --min-lines 15`. Clone pairs that share a fragment become one group.
  - `@dataclass(frozen=True) class CloneGroup: id: str; members: tuple[tuple[str, str, int, int], ...]; lines: int`. Each member is `(repo, path, start, end)`. `id` is the sha1 of the sorted members' `(repo, path)` pairs.
  - `def drift(group: CloneGroup, last_change: Callable[[str, str], datetime]) -> bool`. It is true when one member changed in the last 30 days and another did not. `last_change` comes from `git log -1 --format=%cI -- <path>`.
  - `def stale(group: CloneGroup, last_change) -> bool`. It is true when the group has 500 or more lines and one side is untouched for 90 days.

- [ ] **Step 1: Write the failing tests.** Use three scratch repos with a shared 20-line block.
  - `test_group_across_three_repos`.
  - `test_same_repo_clone_ignored`.
  - `test_drift_when_one_copy_edited`.
  - `test_stale_copy_detected`.
  - `test_farm_has_no_directory_links`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `growth-checks: find copied code, drift and stale copies across repos`.

### Task 3: Helper sprawl from definitions

**Files:**
- Create: `scripts/growth_check/portfolio/helpers.py` and `rules/purpose/`, which holds ast-grep rules shared with plan 5. Each rule's id starts `purpose-`, for example `purpose-atomic-write`, `purpose-json-io` and `purpose-file-hash`.
- Test: `tests/portfolio/test_helpers.py`

**Interfaces:**
- Produces:
  - It reuses `Definition` and `definitions()` from plan 3b Task 1, called once per repo on the files tracked at `HEAD`.
  - `def normalize(name: str) -> str`. Lowercase, with `_`, `-` and camel-case boundaries removed. For example, `writeJsonAtomic` and `write_json_atomic` both become `writejsonatomic`.
  - `def helper_groups(defs: list[Definition], purposes: list[Match], ignore: frozenset[str]) -> list[HelperGroup]`. Groups definitions by normalized name, and separately by purpose-rule id. It keeps groups that span 3 or more repos. A name group alone gets the label `name-only`. When a purpose rule also matches, it gets `confirmed`.
  - The default ignore list includes `main`, `run`, `load`, `save`, `init`, `setup`, `parse`, `test`, `get` and `set`.

- [ ] **Step 1: Write the failing tests.**
  - `test_three_repos_atomic_write_confirmed`.
  - `test_common_name_ignored`.
  - `test_camel_and_snake_match`.
  - `test_ctags_missing_falls_back_or_reports_unavailable`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `growth-checks: group helpers that repos keep rewriting`.

### Task 4: Package candidates inside a repo

**Files:**
- Create: `scripts/growth_check/portfolio/packages.py`
- Test: `tests/portfolio/test_packages.py`

**Interfaces:**
- Consumes: plan 1's `FileEdge`, `module_of` and `load_config`, and plan 3's `consumers`. It runs only on repos with a `growth.toml`.
- Produces:
  - `def module_graph(edges, cfg) -> dict[str, set[str]]`, mapping each module to the modules it imports.
  - `def instability(graph, module) -> float`. This is `Ce/(Ca+Ce)`, and it is 0 when both are 0.
  - `def is_pure(graph, module) -> bool`. It is true when the module imports no other module of the app. The standard library and third-party packages don't count.
  - `def has_own_tests(root: Path, cfg, module) -> bool`. It is true when some test file imports this module and no other module of the app. The edges come from `python_file_edges(..., include_tests=True)` and plan 1's TypeScript edges for test files.
  - `def package_candidates(...) -> list[Candidate]`. Each candidate meets all four rules from Global Constraints and carries evidence: the consumers, the instability of the module and of each consumer, and the test files.

- [ ] **Step 1: Write the failing tests.**
  - `test_pure_stable_two_consumers_with_tests_is_candidate`.
  - `test_imports_app_module_not_pure`.
  - `test_less_stable_than_consumer_rejected`.
  - `test_one_consumer_rejected`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `growth-checks: propose package candidates inside a repo`.

### Task 5: Repo placement and history growth

**Files:**
- Create: `scripts/growth_check/portfolio/placement.py`
- Create: `rules/links/`, ast-grep rules for `sys.path.insert` and `sys.path.append` with a literal path, and for `importlib` loading by file path
- Test: `tests/portfolio/test_placement.py`

**Interfaces:**
- Consumes: plan 3's `commit_file_sets`, `Repo`, and the `Module.risk` field.
- Produces:
  - `def split_candidates(repo: Repo, cfg, commits) -> list[SplitCandidate]`.
    - It groups modules by their top-level folder. Where the repo has packages, it groups by package instead.
    - For each pair of groups, the touching share is the number of commits that touch both, divided by the number that touch either.
    - It keeps pairs whose share is at most `0.10`, with 20 or more commits on each side, and with at least one divergence:
      - different toolchains in the two groups;
      - less than 20% of third-party dependencies shared, from each group's imports;
      - one side has `risk = "security"`.
  - `def undeclared_links(repo: Repo, all_repos: list[Repo]) -> list[Link]`. It finds `sys.path` and `importlib` rule matches whose literal path resolves into another repo, plus tracked symlinks (`git ls-files -s`, mode `120000`) whose target resolves into another repo.
  - `def history_size(repo: Repo) -> dict[str, object] | ToolResult`. It runs `git-sizer --json --no-progress`, then reads the total size and the maximum level of concern.

- [ ] **Step 1: Write the failing tests.**
  - `test_independent_groups_with_security_side_proposed`.
  - `test_coupled_groups_not_proposed`.
  - `test_sys_path_into_other_repo_reported`.
  - `test_symlink_into_other_repo_reported`.
  - `test_git_sizer_missing_reports_unavailable`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `growth-checks: propose repo splits and find undeclared links`.

### Task 6: Streaks, the report and the command

**Files:**
- Create: `scripts/growth_check/portfolio/report.py`
- Modify: `scripts/growth_check/cli.py`, adding `portfolio [--config PATH] [--date YYYY-MM-DD] [--format md|json]`
- Test: `tests/portfolio/test_report.py`

**Interfaces:**
- Produces:
  - `def streak(snapshots: list[dict[str, object]], key: str, ident: str) -> int`. The number of consecutive weekly snapshots, newest first, that contain `ident` under `key`.
  - `def proposals(current: dict[str, object], snapshots: list[dict[str, object]]) -> list[Proposal]`. These kinds need a streak:
    - `extract-library`: 4 weeks
    - `promote-package`: 4 weeks
    - `split-repo`: 8 weeks

    These kinds fire at once:
    - `sync-drift`
    - `remove-stale-copy`
    - `declare-link`
    - `history-growth`

    Any kind with a streak shorter than it needs is listed as "watching (n of N weeks)".
  - The Markdown report leads with the proposals, each naming its evidence and the command or skill to use next:
    - library and package proposals point to `refactor-into-modules` and the plan 5 library search;
    - splits point to `git filter-repo` or josh and need the owner's go-ahead.

    A "watching" section and a "tool unavailable" section follow.

- [ ] **Step 1: Write the failing tests.**
  - `test_first_run_only_watching`.
  - `test_fourth_consecutive_week_proposes_library`.
  - `test_gap_week_resets_streak`.
  - `test_drift_proposed_immediately`.
  - `test_report_leads_with_proposals`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the tests and confirm they pass.** Then run the plugin gate.
- [ ] **Step 5: Commit** with the message `growth-checks: add the weekly portfolio command and report`.

### Task 7: Run it against the live repos and compare with the cross-repo scan

**Files:**
- Create: `/mnt/work/projects/agentic-building/research_notes/Growth checks/portfolio-first-run.md`

- [ ] **Step 1: Run the scan.** Write a `portfolio.toml` in a scratch `XDG_CONFIG_HOME` with root `/mnt/work/projects` and the exclusion list from `crossrepo-scan.md`. Run `growth-check portfolio` once and record the total time and the time per tool.
- [ ] **Step 2: Check the results against `crossrepo-scan.md`.** These should be found:
  - The atomic-write, JSON and hash helpers, labelled `confirmed` in 15 to 25 repos.
  - The se-llm-skills copy, as a stale copy.
  - knowledge-semantic, as drift or a two-repo copy that is only being watched.
  - The `sys.path` links from vid-invocation and face-photo-fit.
- [ ] **Step 3: Write the first-run note.** Lead with what matched and what was missed. Write a draft systemd user timer for weekly runs in the note, as a proposal for main's config repo, and do not install it. Commit the note in agentic-building, then stop for the owner.
