# Reuse and Licenses Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Help agents reuse existing code before building their own. This plan delivers four things:

- A `library-search` command that writes a candidate report before a module is built.
- Checks in `growth-check` that find code we reimplemented, reliance on a library's internals, dependencies we barely use, and licenses that conflict with how the repo ships.
- Weekly checks for copied library files and known vulnerabilities.
- A written clean-room procedure for licenses that rule out copying.

**Architecture:**

- This plan extends the growth-checks plugin.
- Pattern facts come from ast-grep `purpose-*` and `internals-*` rules.
- License data comes from each ecosystem's own tool, normalized to SPDX and judged by one table in `rules/licenses.toml`.
- The registry and deps.dev queries live in `library_search.py`. Only generic search terms are sent.

**Tech Stack:**

- Python 3.13+ standard library (`urllib.request`, `json`)
- ast-grep 0.51.3
- pip-licenses, run with `uvx pip-licenses` inside the repo's environment
- `cargo metadata`
- license-checker-rseidelsohn, run with `npx --yes`
- osv-scanner
- ScanCode, run weekly through `uvx scancode-toolkit`

**Spec:** [/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/06-reuse-and-licenses.md](/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/06-reuse-and-licenses.md), with the shared rules in [/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/README.md](/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/README.md) and the coverage table in [/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/coverage.md](/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/coverage.md).

## Global Constraints

- **Build order:** plans 1, 3, 1b, 3b and 4 must merge first. Paths are under `/mnt/work/projects/agent-plugins/marketplace/plugins/growth-checks/` unless they are absolute.
- **New `growth.toml` keys:**
  - `[licenses] ship = "private" | "permissive" | "proprietary"`, with `private` as the default.
  - `[reuse] utilities = ["<module name>"]` names the one module allowed to hold shared helpers.
- **The license table** lives in `rules/licenses.toml`. Keys are SPDX ids or the families `permissive`, `weak-copyleft`, `strong-copyleft`, `network-copyleft`, `source-available` and `none`. Each key maps each `ship` value to `allow`, `vendor-with-notice`, `dynamic-link-only`, `clean-room` or `avoid`. Copy the values exactly from the spec's license table. BUSL counts as `source-available`.
- **Thresholds:**
  - Reliance on a library's internals: more than 3 sites for one dependency, counting only code outside tests.
  - Low use of a dependency: 2 or fewer imported symbols and 20 or more transitive dependencies.
- **Network access:**
  - Only `library-search` and the weekly fork-drift check use the network.
  - Each request goes out with `User-Agent: growth-checks-library-search` and carries no email or user name.
  - crates.io gets at most 1 request a second.
  - Network calls never run inside the Stop hook.
- **Owner approval:** Open question 6 in the spec must be answered yes before `library-search` makes live calls. Until then, tests use recorded responses only.

## Review Focus

- **A dependency whose license is an SPDX expression**, such as `MIT OR Apache-2.0` or `GPL-2.0-only WITH Classpath-exception-2.0`. `OR` picks the most permissive option, `AND` takes the strictest, and `WITH` is judged by its base license plus a list of known exceptions. Task 3 tests this.
- **A dependency that reports no license.** It counts as `none` and fails, unless `growth.toml` `[licenses.overrides]` records an SPDX id with a reason of at least 5 words. Task 3 tests this.
- **A purpose rule that matches the utilities module itself.** That match must not count as reimplementation. Task 1 tests this.
- **The offline case.** `library-search` without network writes a report that says which sources failed. It never writes an empty "no candidates" verdict. Task 4 tests this.
- **Monkeypatching in tests.** It is normal, so files matching `tests` globs are excluded from the internals count. Task 2 tests this.

---

### Task 1: Reimplementation rules

**Files:**
- Create: `rules/purpose/` (started in plan 4). Add one rule per language for each purpose:
  - `purpose-json-io`, `purpose-atomic-write`, `purpose-file-hash`, `purpose-backoff`, `purpose-argv-parse`, `purpose-path-contain`, `purpose-codec` (base64 or hex by hand), `purpose-toml-yaml-parse`, `purpose-date-parse`.
  - The trial rule `atomic-replace` also matched `str.replace`. Constrain it to `os.replace` and `os.rename`, or to `$P.replace` where `$P` was assigned from a `tempfile` call or a `with_suffix(".tmp")` call in the same function.
- Create: `scripts/growth_check/reuse.py`
- Modify: `compare.py`, adding the finding kind `reimplementation`, identity `<purpose>::<path>::<function>`, ratcheted like `function`.
- Test: `tests/test_reuse_rules.py`, plus fixtures for every rule in each language it supports.

**Interfaces:**
- Produces: `def reimplementations(matches: list[Match], cfg: Config, functions: list[FunctionMetric]) -> dict[str, int]`. It maps each identity to a count. Matches inside the `utilities` module, `vendor` globs or `tests` globs are ignored. Each match is attributed to the lizard function that encloses it.
- Detail text: "Hand-written <purpose>. Use the standard library or <utilities module>, or record why with accept." Each purpose names its standard-library function in `rules/purpose/README.md`. For example, atomic write maps to `tempfile.NamedTemporaryFile` plus `os.replace` in the utilities module.

- [ ] **Step 1: Write the failing tests.**
  - `test_each_purpose_rule_hits_fixture`.
  - `test_str_replace_not_atomic_write`.
  - `test_utilities_module_exempt`.
  - `test_new_reimplementation_fails_known_one_passes`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `growth-checks: flag hand-written helpers the standard library covers`.

### Task 2: Reliance on a library's internals, and low use of a dependency

**Files:**
- Create: `rules/internals/`:
  - `internals-monkeypatch` matches an assignment to an attribute of an imported third-party module, such as `requests.adapters.X = ...`, or `setattr($MOD, ...)`.
  - `internals-private` matches `$OBJ._name` where `$OBJ` comes from a third-party import.
  - "Third-party" means the module is not part of the repo's own packages, using the plan 1 graph, and is not standard library, judged by `sys.stdlib_module_names`.
- Modify: `scripts/growth_check/reuse.py`
- Test: `tests/test_reuse_internals.py`

**Interfaces:**
- Produces:
  - `def internals_by_dependency(matches, cfg) -> dict[str, int]`. Test files are excluded.
  - `def dependency_use(matches: list[Match], cfg) -> dict[str, set[str]]`. It maps each third-party top-level package to the set of names imported from it. It reads the `$$$NAMES` capture of plan 3's import rules, and counts a bare `import x` as one name, `x`.
  - `def transitive_count(root: Path, dep: str) -> int | None`. Python uses `uv tree --package <dep> --depth 99 --frozen`, Rust uses `cargo tree -p <dep> --prefix none`, and npm uses `npm ls <dep> --all --json`. Each counts unique entries. Without a lockfile it returns `None`.
  - The finding kinds, both `warn`, each written as a proposal:
    - `fork-or-upstream`: more than 3 internals sites for one dependency.
    - `vendor-or-clean-room`: 2 or fewer imported names and 20 or more transitive dependencies. Its detail names the license verdict from Task 3.

- [ ] **Step 1: Write the failing tests.**
  - `test_four_monkeypatches_propose_fork`.
  - `test_monkeypatch_in_tests_ignored`.
  - `test_one_symbol_heavy_dep_proposes_vendor`.
  - `test_no_lockfile_skips_transitive`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `growth-checks: propose forks and vendoring from dependency use`.

### Task 3: License inventory and policy

**Files:**
- Create: `rules/licenses.toml` and `scripts/growth_check/licenses.py`
- Modify: `config.py`, adding `[licenses]` and `[licenses.overrides]`.
- Modify: `compare.py`, adding the finding kind `license`, a `fail`, with identity `<ecosystem>:<package>`.
- Test: `tests/test_licenses.py`, using recorded tool outputs.

**Interfaces:**
- Produces:
  - `def inventory(root: Path) -> dict[str, str] | ToolResult`. It maps `ecosystem:package` to an SPDX expression:
    - Python: `uvx pip-licenses --format=json --python <repo venv python>` when `.venv` exists.
    - Rust: the `license` field from `cargo metadata --format-version 1`.
    - npm: `npx --yes license-checker-rseidelsohn --json --production`.
  - `def verdict(expr: str, ship: str, table: LicenseTable) -> Literal["allow","vendor-with-notice","dynamic-link-only","clean-room","avoid"]`
  - A finding fails when the verdict is `avoid`, or `clean-room` for a dependency the repo uses directly. `dynamic-link-only` gives a `warn` saying not to copy code from it.

- [ ] **Step 1: Write the failing tests.**
  - `test_or_expression_picks_permissive`.
  - `test_and_expression_takes_strictest`.
  - `test_gpl_in_permissive_ship_fails`.
  - `test_agpl_private_allows_fork_only_note`.
  - `test_unknown_license_fails_without_override`.
  - `test_override_needs_reason`.
  - `test_busl_is_clean_room`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `growth-checks: check dependency licenses against how the repo ships`.

### Task 4: The library-search command

**Files:**
- Create: `scripts/growth_check/library_search.py`, adding the subcommand `growth-check library-search`.
- Create: `tests/fixtures/search/`, holding recorded JSON responses from crates.io, npm, search.ecosyste.ms, GitHub and deps.dev.
- Test: `tests/test_library_search.py`

**Interfaces:**
- Produces:
  - `growth-check library-search --terms "<3-5 generic nouns>" --ecosystems pypi,npm,crates,github [--need "<one sentence>"] --out <path.md>`
  - `def query_sources(terms: str, ecosystems: list[str], fetch: Callable[[str], bytes]) -> list[Candidate]`. The endpoints:
    - `https://crates.io/api/v1/crates?q=<terms>&per_page=10`
    - `https://registry.npmjs.org/-/v1/search?text=<terms>&size=10`
    - `https://search.ecosyste.ms/api/v1/packages?q=<terms>&ecosystem=pypi` (confirm the exact path from its docs in step 3)
    - `https://api.github.com/search/repositories?q=<terms>&per_page=10`. GitHub is used only with `--ecosystems github`, which is opt-in, and without a token. Unauthenticated search is rate-limited, and the report says so.

    `fetch` is injected, so tests replay the fixtures.
  - `def enrich(c: Candidate, fetch) -> Candidate`. It calls `https://api.deps.dev/v3/systems/<sys>/packages/<name>` for the default version. From the version endpoint it reads `licenses` and `advisoryKeys`. From the project endpoint it reads the Scorecard `overallScore` and the `Maintained` check.
  - The report is Markdown:
    - the need, the terms, the date and the sources queried, including any that failed;
    - one row per candidate: name, URL, license and its verdict for this repo's `ship`, last release, Scorecard overall and Maintained, open advisories, dependents where known;
    - two fixed rows, "standard library" and "do nothing";
    - an empty "Verdict and reason" section for the agent to fill in.

    The command keeps the top 5 candidates by Scorecard, then by downloads.
  - Without network, the report lists the failed sources and the line "No verdict possible: sources unavailable."

- [ ] **Step 1: Write the failing tests.**
  - `test_fixture_replay_produces_five_rows_plus_two`.
  - `test_license_verdict_column_uses_ship`.
  - `test_offline_report_states_sources_unavailable`.
  - `test_user_agent_is_generic`.
  - `test_terms_rejected_if_private`. Search terms must be 1 to 5 words of letters, digits and spaces, with no `/`, `@` or `.`. Terms that equal a folder name under the portfolio roots are refused. `--need` text is never sent anywhere; it is written only into the local report.
  - `test_crates_rate_limited`, which uses a fake clock.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement.** Confirm each endpoint against its current docs, and record the doc URLs in a module docstring.
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `growth-checks: add the library-search candidate report`.

### Task 5: Weekly checks for copied library files and vulnerabilities

**Files:**
- Create: `scripts/growth_check/portfolio/supply.py`
- Modify: `scripts/growth_check/portfolio/report.py`, adding the proposal kinds `copied-library-file` and `vulnerability`.
- Test: `tests/portfolio/test_supply.py`

**Interfaces:**
- Produces:
  - `def copied_files(repo: Repo, cfg) -> list[CopiedFile] | ToolResult`.
    - It runs `uvx scancode-toolkit --copyright --license --json-pp - <tracked source files>` in batches of 500.
    - It flags files outside the `[growth] vendor` globs that carry a third-party license header or a copyright line, unless `growth.toml` `[reuse] own_copyright = [...]` lists that holder. Nothing leaves the machine.
  - `def vulnerabilities(repo: Repo) -> list[Advisory] | ToolResult`. It runs `osv-scanner scan source -r --format json <repo>`.

- [ ] **Step 1: Write the failing tests**, using recorded tool outputs.
  - `test_foreign_copyright_outside_vendor_flagged`.
  - `test_vendor_glob_exempt`.
  - `test_osv_findings_listed`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `growth-checks: weekly copied-file and vulnerability checks`.

### Task 6: The clean-room procedure, and a first use of it

**Files:**
- Create: `skills/clean-room/SKILL.md`. Its description is: "Use when a needed library's license rules out copying or vendoring, or when building from another project's documentation."
- Create: `/mnt/work/projects/agentic-building/research_notes/Growth checks/qlty-cleanroom-check.md`

- [ ] **Step 1: Write the skill.** It follows the readability rule and covers four steps:
  1. A spec-writer agent reads documentation and observed behaviour only, and records every URL it read.
  2. A separate implementer agent gets only the spec. Its prompt forbids fetching the upstream source.
  3. After implementing, it runs jscpd with `--min-lines 6` between our files and a scratch checkout of upstream, plus ScanCode on our files. Any match counts as copying, and the matching code is rewritten.
  4. The spec, the URL list and the comparison output go in a `clean-room/` record next to the code.

  The skill states that no model can prove it never saw the upstream code in training, which is why step 3 is required.
- [ ] **Step 2: Record the qlty clean room as the first use.** Plan 1b's code is mostly configuration of other tools, so comparing it with qlty's Rust source can't show anything. Instead, write `qlty-cleanroom-check.md` as an attestation. It lists the spec's sources, states that the spec writer and the implementer opened no qlty source, and includes ScanCode's output for plan 1b's files. No qlty checkout is made.
- [ ] **Step 3: Commit** the skill in agent-plugins and the note in agentic-building.
