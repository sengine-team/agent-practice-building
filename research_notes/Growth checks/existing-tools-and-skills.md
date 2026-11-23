# Existing parsers, tools and published skills to use instead of writing our own

Researched on 2026-11-23 by three subagents. One of them also ran a timed trial on `/mnt/work/projects/book-workbench`. Its ast-grep rules and grimp script are in [/mnt/work/projects/agentic-building/research_notes/Growth checks/ast-trial](/mnt/work/projects/agentic-building/research_notes/Growth%20checks/ast-trial).

## Parsing: four tools cover every language, so we write no parser

Each language has a tool for each job:

| Job | Python | TS/TSX | Rust | C++ | Bash |
|---|---|---|---|---|---|
| Import graph | grimp | dependency-cruiser | ast-grep `use`/`mod`, plus `cargo metadata` | ast-grep `#include`; clang-scan-deps where a compile database exists | ast-grep `source` and `.` |
| Pattern rules | ast-grep | ast-grep | ast-grep | ast-grep | ast-grep |
| Public surface | ast-grep: `__all__`, route decorators, CLI subcommands | ast-grep `export`; dependents from dependency-cruiser | ast-grep `pub` | ast-grep | ast-grep |
| Definitions across repos | universal-ctags JSON | ctags with `--map-TypeScript=+.tsx` | ctags | ctags | ctags |

Trial timings on book-workbench:

| Tool | Version | Time | Result | Setup notes |
|---|---|---|---|---|
| grimp | 3.20, BSD-2 | 0.06 s | 253 modules, 990 edges | Needs `PYTHONPATH=src`. Has no JSON export, so a short script walks the graph. |
| dependency-cruiser | 18.9.0, MIT | about 3 s | about 480 modules, about 2,100 edges | Run it as `npx --yes -p dependency-cruiser -p typescript@6 depcruise --no-config --ts-config tsconfig.app.json --output-type json src`. Without TypeScript it silently returns 0 modules. TypeScript 7.0 is excluded. |
| ast-grep | 0.51.3, MIT | 0.12 s | four rules over the repo | Built-in Python, TS, TSX, Rust, C++ and Bash. Captured metavariables come out as JSON. A bare `$P.replace($B)` pattern also matches `str.replace`, so rules need constraints. |
| universal-ctags | nightly 2026.11.22, GPL-2.0, run as a binary | 0.21 s | 20,319 tags | TSX is skipped unless mapped. Mapping it adds noisy local constants. |
| tree-sitter-language-pack | 1.25.2, MIT | about 0.8 s | clean TSX symbols and imports | The fallback if ctags is too noisy. Downloads 27 MB of grammars on first use. |

Tools to skip:

- **madge:** stale, with poor JSON output.
- **Emerge:** last release was 2024-07.
- **stack-graphs:** archived in 2025-09.
- **SCIP indexers:** they need every project built.
- **Joern:** a heavy JVM tool.
- **CodeQL:** not free for private code.
- **Semgrep:** its registry rules are under a restrictive license. Opengrep is the LGPL fork, but neither beats ast-grep here.

## Other tools worth adding

| Tool | What it adds |
|---|---|
| git-sizer (MIT, v1.6.0) | Git history size and the largest blobs as JSON, for a nightly growth trend |
| systemd-tmpfiles age rules | Expire old scratch folders with no new tool. This replaces the planned scratch reaper. The rule belongs in main's config repo. |
| duc (LGPL-3.0) | An indexed disk database. A nightly diff gives growth per folder, which would have caught the 744 MiB title folder. |
| prek (MIT) or lefthook | A fast, parallel runner for every check, from git hooks and agent hooks |
| gitleaks (MIT) | Secret scanning before commit |
| cargo-deny (Apache-2.0) | Rust crate bans, duplicate versions, license allowlists and source rules |
| tach (MIT) | Python boundaries with declared public interfaces, the nearest existing check for a module gaining a job |
| pytest-timeout and pytest-testmon | Stop hung test runs; rerun only the tests a change affects |
| ccusage (MIT) | Token and cost use from local Claude and Codex logs |
| fallow (MIT, young) | One Rust graph over TS/JS: complexity, duplication, boundaries, cycles and dead code. Trial it against our tools first. |
| git-filter-repo `--analyze`, git-who | Largest paths ever committed; churn per path |
| fclones or rmlint | Duplicate files on disk |
| git-annex | Keep big data out of git on local drives |

Checked and not adopted:

| Tool | Why not |
|---|---|
| qlty | Could replace lizard and jscpd, but its BUSL license forbids use "to produce... an Artificial Intelligence Coding Service". The owner should decide before we use it. |
| MegaLinter, Trunk, Qodana, SonarQube, DeepSource | Too heavy, closed, or tied to a cloud service |
| Structurizr Lite | Archived |
| adr-tools, log4brains | Stale. A `docs/adr/` folder plus a lint is enough. |
| CodeScene MCP | Paid for a single user. Worth one trial on the two large repos. |

## Published architecture skills for agents

The evidence says rules work when a check backs them, and prose alone does little:

- **"Guardrails Beat Guidance"** (arXiv 2604.11088) ran more than 5,000 Claude Code runs. Every rule that helped on its own was a prohibition, and every rule that hurt was a positive instruction. Random rule files helped about as much as curated ones.
- **Context files** gave no significant gain in task success and raised cost by more than 20% (arXiv 2602.11988). Agents did use the tools those files named more often.
- **Böckeler's "sensors" article on martinfowler.com:** agents fixed dependency-cruiser layer violations from the error message. Coupling metrics on their own did not help the agent.

Ideas worth borrowing:

- **Spec Kit's planning gates:** at most three projects, no building for the future, and use the framework directly. Each exception is written down and justified in a complexity-tracking section.
- **Matt Pocock's `improve-codebase-architecture`:**
  - The deletion test: would removing a module spread its complexity across its callers?
  - Hotspot scoping: without a target, scan only the files that change often.
  - "One adapter is a hypothetical seam, two is a real one."
- **Fitness-check skills** from several small repos turn documented boundaries into import-linter or dependency-cruiser rules. Existing violations become a baseline that can only shrink, and each architecture rule names the check that enforces it.
- **Decision records:**
  - Notice when a decision is being made, write it in MADR format, and mark the record it replaces as superseded.
  - Validate the records with a check that returns an exit code.
- **Not Invented Here and skill-hunter:** search for an existing library, CLI, tool or MCP server before building. Write down why when building anyway.
- **Erode:** compares diffs with a LikeC4 or Structurizr model. It is early, and it is the only published check that compares the model with the code.

Tools that were skipped:

- **BMAD's architect agent:** too much process, and users report its v6 documents are worse than v4.
- **Kiro steering, Tessl, awesome-cursorrules, openai/skills:** they hold little that we can use.

No published skill says when to split a repo or extract a library.

**What this means for us:**

- Write each new rule as a prohibition, and pair it with a check that fails with a message telling the agent how to fix the problem.
- Add a planning gate before any code is written, a library search, and decision records.
- Pick refactoring targets by measured hotspots, not by ownership alone.
