# Design and refactoring tools: what the checks were missing

**Our research and build covered finding problems, not fixing them or designing around them.** Four research passes on 2026-11-24 filled the gap. They point to four new components:

- module boundaries enforced as generated rules;
- a mechanical move command with safety nets;
- staged refactor plans whose progress the checks can count;
- a design-before-code flow with a generated repo map.

Each one reuses tools that are maintained and freely licensed, and each leaves files a deterministic check can verify. Versions and dates were checked against PyPI, npm and GitHub on 2026-11-24.

## Why it matters

In both problem repos, agents rebuilt structure by hand and nothing kept design and code in step. Our checks now flag that result: the 137,932-line module, 22k lines of rejected upgrader code, 162 cross-module imports. But nothing yet helps an agent do the next refactor well. Before these passes, our notes mentioned none of Rope, LibCST, ts-morph, mutation testing, the Mikado method, strangler fig or dependency matrices, and named import-linter contracts without building them.

## 12. Boundary rules generated from charters

- **Tools:** import-linter 2.17 (BSD-2) for Python and dependency-cruiser 18.9 (MIT) for TypeScript. Both keep existing violations as named exceptions that fail when they go stale, so the list can only shrink.
- **Generated, never hand-written.** sprawl writes both configs from the charters. It fails if the files on disk differ, and a hook denies direct edits. Only a charter change can widen a rule, and charter changes are owner decisions.
- **New charter fields:**
  - `may_import`: the modules this one may import; everything else is denied;
  - `public`: the entry files other modules may import;
  - `external`: the third-party packages it may use;
  - `layer`: optional, for repos with real tiers;
  - `exceptions`: each with `import`, `reason` and `expires`.

  `consumers` must mirror the `may_import` lists, and a mismatch is a finding.
- **Failure messages** carry the charter's owns sentence and a fix hint, through import-linter's `broken_contract_guidance`.
- **Also borrowed:** fail when a charter's paths match no files, from ArchUnit.
- **Rejected as gates:**
  - tach: `tach sync` accepts violations instead of recording them;
  - Sheriff and Nx: they assume barrels or an Nx workspace;
  - jQAssistant: GPL and the JVM;
  - Erode: an LLM judges each diff, so results aren't repeatable, and it needs a cloud key. Its idea of proposing a model patch is kept.

## 13. Mechanical moves and safety nets

**The gap.** No maintained command-line tool moves a function to another module and fixes every import, in either language. Claude Code's built-in LSP tool only reads, so agents retype code. That is where dropped behavior and leftover copies come from.

**`sprawl move <file>::<symbol> <dest>`, with a `--dry-run` diff.**

- **Python:**
  1. rope 1.15 (LGPL, used as a library) moves the definition and updates the importers.
  2. LibCST 1.9 (MIT) `RenameCommand` catches leftover callers and re-exports.
  3. `ruff --fix` cleans up the imports.
- **TypeScript:**
  1. ts-morph 28 (MIT, bundles TypeScript 6) runs the compiler's "Move to file" refactor, plus `rename()` and `sourceFile.move()`.
  2. Organize imports and `eslint --fix` clean up.
  3. TypeScript 7's native language server has no move refactor yet, which is why ts-morph is used.
- **A check that the body was moved, not retyped:** the moved function's syntax-tree hash must match before and after.

**Pin behavior first, then prove it after.**

| Purpose | Python | TypeScript |
|---|---|---|
| Pin current behavior | syrupy 7.0, ApprovalTests 21.1, pytest-regressions | Vitest snapshots |
| Prove the tests would catch a break | mutmut 3.8, on the code being moved | StrykerJS 10.1 `--mutate` |
| Every moved line is tested | coverage.py with diff-cover 11 `--fail-under=100` | v8 coverage with diff-cover |
| Public API unchanged | `griffe check` (already used) | api-extractor 7.60 |
| No copy left behind | jscpd (already used) | jscpd, knip |

The skill's order:

1. Pin behavior with tests, with mutation testing at 80% or more of mutants killed on the code to move.
2. Record the API.
3. Run the move as a dry run, then apply it.
4. Repoint any leftover callers and clean up imports.
5. Prove it: snapshots unchanged and never updated during a refactor, diff-cover 100%, the same mutation score, an API diff, the type checker, the boundary rules and the copied-code check.
6. Commit the refactor on its own.

Optional for editor-style use: mcp-refactor-typescript 3.1 (MIT). Serena 2.1 is now GPL and moves only with its JetBrains backend.

## 14. Staged refactor plans that a checker can follow

Agents can carry a large refactor across sessions only when the plan lives in the repo, each step is one small commit that keeps main working, and progress is a count that falls.

- **Plan files:** `refactor/<name>/plan.md` in OpenAI's ExecPlan style, with Progress, Surprises, Decision log, validation commands and rollback for each step. Alongside it, `mikado.yaml` holds a goal-rooted graph. Each node records its catalog refactoring, mechanical or judgment, and how it is verified.
- **Choosing a pattern for each step:**
  - parallel change, which expands, migrates, then contracts, for signatures and schemas;
  - branch by abstraction for components;
  - strangler fig for whole subsystems;
  - a toggle with a removal date only when the new path must run on main.
- **Choosing what to refactor first:** rank by how often code changes times its complexity, Tornhill's hotspots, plus pairs of files that change together. Our history signals already hold most of the data.
- **Pilot before fanning out**, as in Anthropic's code-migration kit: do 2–3 steps by hand, write a rulebook, then fan out with capped agents and budget.
- **New checks:**

  | Check | What it fails on |
  |---|---|
  | migration progress | uses of an old symbol or module, or cross-module imports, go up; the count tightens as it falls, as betterer does |
  | shim and toggle register | a deprecated shim, adapter or toggle not in the register, or past its removal date |
  | Mikado graph lint | a node marked done with open children; a done step with no commit; open steps not falling for N sessions |
  | old-module freeze | a module being replaced grows |
  | tests before touch | a top-hotspot file changes with no test covering it at the parent commit |
  | structure versus behavior | a commit tagged as a refactor that changes test expectations |
  | dead path | a module with no callers, imports or routes; needs deletion or an owner-signed keep, the model behind Meta's SCARF |
  | fan-out budget | subagents or wall time per goal over the cap with no pilot record (agent-runs) |

## 15. Design before code, and a generated repo map

**Design flow.** Each step leaves one file and one check:

1. **Scope budget:** as today.
2. **Context map:** only when crossing domain boundaries. Context Mapper `.cml`, gated by `cm validate` (Apache-2.0, needs Java). Each bounded context must match a charter.
3. **C4 model:** LikeC4 1.61 (MIT), gated by `likec4 validate --json --max-warnings 0` and `format --check`. It is optional. The charters remain the model the code is checked against, and LikeC4 is for pictures.
4. **Risks and trade-offs in the decision record:**
   - an ATAM-lite table of scenario, quality attribute, priority and response measure;
   - risk-storming rows scored as probability times impact.

   The lint fails on a scenario without a response measure, or a red risk without a mitigation.
5. **Decision records in MADR 4.0 format:** the template our decision-record lint checks, which must list at least two options.
6. **Dependency-matrix snapshot:**
   - dependenpy 3.3 (MPL-2.0) for Python;
   - dependency-cruiser for TypeScript.

   A new cycle needs a decision record.

**Repo map.** sprawl generates `REPOMAP.md` and `repomap.json`, and the check fails when they are stale. They hold:

- for each module: its owns sentence, its size, the modules it imports and the modules that import it, and its top public symbols ranked the way Aider ranks them;
- the package-level matrix with cycles marked;
- the invariants taken from the boundary rules.

It stays under about 2k tokens. This follows matklad's ARCHITECTURE.md shape, but it is generated, so it cannot go stale. Before building, try codebase-memory-mcp 0.12 (MIT), whose `get_architecture` comes closest to this.

## Rust and shell scripts

The owner asked that all four components cover Rust and shell as well (decision 43). Two more research passes on 2026-11-24 found most of a kit for Rust, and much less for shell. Each language has two gaps we would fill ourselves.

### Rust

| Component | Kit | Gap |
|---|---|---|
| 12 boundaries | Split crates where charters draw hard lines, so `may_import` becomes the `[dependencies]` list. Generate cargo-deny 0.22 (MIT/Apache) bans and `wrappers` from the charters. Inside a crate, check cargo-modules 0.28 (MPL-2.0) module edges against `may_import`, and use `--acyclic` and `orphans --deny`. `pub(crate)` covers `public`, and `#[expect(lint, reason)]` fails when an exception goes stale. | Nothing on stable Rust forbids one sibling module from using another. cargo_pup needs nightly and compiler internals, so it's a trial at most. cargo-modules has no JSON output, so we parse its DOT. |
| 13 move and safety nets | `rust-analyzer ssr` repoints callers. Its CLI writes in place, so run it in a worktree and read the diff. Then `cargo fix` and `cargo check`. Safety nets: insta 1.49 snapshots with `--check`, cargo-mutants 27.1 `--in-diff`, cargo-llvm-cov with diff-cover, cargo-public-api 0.52 (needs nightly), cargo-semver-checks for library crates. | No tool moves an item to another module and fixes imports. rust-analyzer issue #2178 has been open since 2020. We write `sprawl move` for Rust: cut, paste, repoint with ssr, fix, check, and compare syntax-tree hashes. |
| 14 staged plans | `#[deprecated(since, note)]` warnings counted from `cargo check --message-format=json`, ratcheted down. Clippy `disallowed_methods` with a reason works as the register. Edition migration is the model: lint, then fix, then switch. | No expiry attribute, so removal dates stay in our register. |
| 15 maps | `cargo metadata` for the crate matrix, cargo-modules for the module matrix, `rust-analyzer scip` or ctags for ranked symbols | None beyond the DOT parsing |

### Shell scripts

In shell, a module is a sourced library file, and its interface is the functions it defines under one prefix, such as `priv_`. Sourcing runs the library in the caller's process, so these boundaries matter more than imports do.

| Component | Kit | Gap |
|---|---|---|
| 12 boundaries | shellcheck 0.11 with `-x`: every source path must resolve, and a computed path needs a `# shellcheck source=` directive | No tool maps sources or checks them against an allowed set. We write `sprawl sh-scan` in Python over `shfmt --to-json` (mvdan/sh 3.14, BSD-3, already installed). For each file it records sources, function definitions and calls. From that come the source graph, the `may_import` check, the shrinking exception list, the interface diff and the map. About a day of work. |
| 13 move and safety nets | ast-grep renames calls. bats with fixture files compared by `diff` stands in for snapshots. kcov's `cobertura.xml` feeds diff-cover `--fail-under=100`. | No tool moves a function between files. `sprawl move` for shell cuts the function's exact bytes using the parsed positions and fixes callers' `source` lines. Mutation testing exists only in new single-author tools: bashtion 0.2 and shmutant 0.5, both from November 2026. Pilot one on the privilege area and report the score, but don't gate on it. POSIX sh gets coverage only when run under bash. |
| 14 staged plans | A one-line shim per old function that warns with the caller's location, an old library file that sources the new one, and both listed in the register with removal dates. ast-grep `--json` counts real calls and skips comments and strings. | None beyond the scanner |
| 15 maps | ctags lists functions. The scanner adds sourced libraries and callers to `REPOMAP.md`. | Running another script, as opposed to sourcing it, resolves only when its path is a literal |

Sources for this section:

- **Rust:**
  - crates.io pages for each crate
  - github.com/EmbarkStudios/cargo-deny
  - github.com/regexident/cargo-modules
  - github.com/datadog/cargo-pup
  - github.com/rust-lang/rust-analyzer (issue #2178, `cli/ssr.rs`)
  - github.com/sourcefrog/cargo-mutants
  - github.com/mitsuhiko/insta
  - github.com/taiki-e/cargo-llvm-cov
  - github.com/cargo-public-api/cargo-public-api
  - github.com/obi1kenobi/cargo-semver-checks
- **Shell:**
  - github.com/koalaman/shellcheck
  - github.com/mvdan/sh
  - github.com/bash-lsp/bash-language-server
  - ast-grep.github.io languages reference
  - github.com/SimonKagstrom/kcov
  - github.com/noissefnoc/bashtion
  - github.com/BWBama85/shmutant
  - github.com/universal-ctags/ctags

**Not verified:**

- cargo-deny's `wrappers` syntax in 0.22, cargo-coupling's output, and whether cargo-semver-checks runs without nightly;
- none of the new shell tools was run.

## Changes to the existing skills

- **refactor-into-modules:**
  - add the plan files and the Mikado rule: try the change, write down what breaks, revert, repeat;
  - add hotspot ranking and pattern choice;
  - route mechanical steps to `sprawl move`;
  - add the removal-date register and a contract-and-delete phase.
- **design-module-boundaries:** write `may_import`, `public` and `exceptions` into the charter, with a numeric target for each cross-module edge that ratchets toward it. It also covers **redesign**, when a module's scope grows or shrinks, not only new designs:
  - **Triggers to start a redesign:**
    - module scope's refactor-due signal;
    - an `owns` sentence that no longer describes the code;
    - a new capability, or a consumer the charter doesn't list;
    - a module whose size limit has been raised more than once;
    - a sprawl-audit verdict of split or extract.

    Shrinking counts too: a module with almost no code or consumers left.
  - **Operations:** split into two or more modules, merge or inline into a neighbour, extract to a package or library (component 5), re-charter in place when only the `owns` sentence is stale, or retire.
  - **Output: a charter change proposal for the owner.** It holds the before and after charters, which files go to which new module, the rule diff that component 12 would generate, and the decision record. Charter changes stay owner decisions.
  - **Hand-off to refactor-into-modules:** the approved proposal becomes the plan's goal. The old module is frozen, so it may only shrink, and every import that crosses the new line becomes a dated exception, so the count can only fall.
  - **A check that a split finished:** the old charter is gone or re-chartered, and no file is left in two modules.
- **work-within-a-module:**
  - add a size cap per commit, structure-or-behavior tags and a link to the plan step;
  - never retype a moved body.

## Not adopted

| Tool | Reason |
|---|---|
| OpenRewrite | its Python and TypeScript modules use the Moderne Source Available License |
| Bowler | archived in 2025 |
| comby, GritQL CLI | stale |
| adr-tools, log4brains | stale or dormant |
| Structurizr Lite | archived; the merged `structurizr` CLI is a fallback to LikeC4 |
| IcePanel | its API is behind a paid plan |
| Arcan | the current version is commercial |
| Designite | covers Java and C# only |
| Sourcetrail fork | dropped Python |
| Cody | enterprise-only |
| Sonargraph, SonarQube architecture | commercial; the same model as our charters, kept as concepts only |

## Not verified

- Sheriff and jQAssistant baselines.
- Erode's license, which its repo states two ways.
- The Arcan and Designite release dates.
- The Fowler, Beck, Feathers and trunk-based-development links, which were cited from memory.

## Sources

The four reports' sources, grouped:

- **Boundaries:**
  - import-linter.readthedocs.io (contract types, release notes)
  - github.com/sverweij/dependency-cruiser
  - docs.gauge.sh (tach)
  - github.com/javierbrea/eslint-plugin-boundaries
  - sheriff-arch.github.io
  - github.com/erode-app/erode
  - docs.sonarsource.com architecture analysis
- **Refactoring tools:**
  - rope.readthedocs.io
  - github.com/Instagram/LibCST
  - github.com/dsherret/ts-morph
  - devblogs.microsoft.com (TypeScript 7.0)
  - docs.openrewrite.org licensing
  - github.com/oraios/serena
  - github.com/Stefan-Nitu/mcp-refactor-typescript
  - github.com/stryker-mutator/stryker-js
  - pypi.org for mutmut, syrupy, diff-cover and griffe
- **Methods:**
  - mikadomethod.info
  - martinfowler.com (strangler fig, branch by abstraction, parallel change, feature toggles)
  - refactoring.com/catalog
  - github.com/adamtornhill/code-maat
  - abseil.io software engineering book, chapter 22
  - arxiv.org/abs/2504.09691
  - github.com/anthropics/code-migration-kit-with-claude-code
  - developers.openai.com cookbook (ExecPlans)
  - engineering.fb.com SCARF
  - github.com/phenomnomnominal/betterer
- **Design and maps:**
  - contextmapper.org
  - likec4.dev
  - github.com/structurizr/structurizr
  - github.com/adr/madr
  - pawamoy.github.io/dependenpy
  - aider.chat/docs/repomap.html
  - github.com/DeusData/codebase-memory-mcp
  - matklad.github.io ARCHITECTURE.md
