# Code Smells Implementation Plan (plan 1b)

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Teach `growth-check` to measure and ratchet two groups of smells:

- **Function smells:** too many parameters, returns, nesting levels or boolean operators, plus cognitive complexity and file complexity. These come from the qlty clean-room spec.
- **Code smells common in agent-written code:**
  - swallowed exceptions and placeholders left in
  - hedging, narrating or changelog comments, and commented-out code
  - TODOs with no owner, and suppression comments
  - numbered and vague names
  - docs that disagree with the signature
  - skipped tests and tests without assertions

**Architecture:**

- **No new parsers.** Python smells come from ruff and pydoclint, run in isolated mode. TypeScript smells come from ESLint with sonarjs, using a temporary flat config. Every other language, and every smell those linters lack, comes from one ast-grep smell pack, which also matches comments by regex. Function metrics come from lizard and complexipy.
- **One catalogue.** `rules/smells/catalogue.toml` lists every smell with its source, tool, languages, threshold and severity.
- **Same ratchet as plan 1.** Findings are keyed by identity and use plan 1's ratchet.

**Tech Stack:**

- ruff 0.17.6 and pydoclint, both through `uvx`
- ESLint 10.15.0, eslint-plugin-sonarjs 4.2.2 and typescript-eslint 8.73.0, through `npx --yes`
- ast-grep 0.51.3
- lizard 1.26.1
- complexipy 9.0.0 through `uvx`

**Spec:** [/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/02-code-smells.md](../specs/growth-and-agent-runs/02-code-smells.md), with the shared rules in [/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/README.md](../specs/growth-and-agent-runs/README.md) and the coverage table in [/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/coverage.md](../specs/growth-and-agent-runs/coverage.md).

**Inputs the implementer may read:**

- [research_notes/growth-checks/qlty-cleanroom-spec.md](../../../research_notes/growth-checks/qlty-cleanroom-spec.md)
- [research_notes/growth-checks/code-smells-naming-comments-ai.md](../../../research_notes/growth-checks/code-smells-naming-comments-ai.md)

This is a clean-room task. Do not open qlty's source, AntiSlop, sloppylint or agent-slop-lint. Write every rule from these two notes.

## Global Constraints

- **Order:** plans 1 and 3 must be merged first. Paths are under `/mnt/work/projects/agent-plugins/marketplace/plugins/growth-checks/`.
- **Function-smell thresholds, from the qlty spec:**

  | Smell | Threshold |
  |---|---|
  | parameters | 5 |
  | returns | 6 |
  | nesting depth | 5 |
  | boolean operators in one expression | 5 |
  | cognitive complexity per function | 15 |
  | file complexity | 50 |

  A smell fires when the value is **greater than** its threshold. This settles one of the spec's open points.
- **File complexity is the sum of cyclomatic complexity over a file's functions**, as measured by lizard. That settles the spec's conflict between "lines" and "summed complexity".
- **Every smell starts as `warn`.** That includes the function smells. The owner raises a smell to `fail` with `[sections.smell-<id>] severity = "fail"` once the pilot counts look right. The catalogue's `suggested` field marks the smells meant for `fail`: swallowed exceptions, placeholders, tests without assertions, and the six function smells. Plan 1's generic `config_changes` reports any change.
- **Identity:** each smell has its own section, `smell-<id>`. Within it, identities are `<path>::<enclosing function>`, found with plan 1's `enclosing()`. Top-level code uses `<module>`. Each identity carries a count. Because the identity shape matches plan 1's rule, `follow_moves` carries smells across renames and file splits with no extra code.
- **Exempt files:** tests are exempt from comment and naming smells, but not from the test smells. Generated and vendored globs are exempt from all smells.
- **Linter isolation:** linters run with isolated config, so a repo's own lint config is never read or changed. Use `ruff check --isolated`, and pass ESLint a temporary `-c` config under a scratch directory.
- **Suppression comments don't count.** Run ruff with `--ignore-noqa` and ESLint with `--no-inline-config`. The ast-grep smell `suppression` counts these comments as their own smell: `# noqa`, `# type: ignore`, `# pyright: ignore`, `// eslint-disable`, `// @ts-ignore`, `// @ts-expect-error`, `#[allow(`, `// NOLINT`, `# lizard forgives` and `jscpd:ignore`. A new suppression is visible just like any other new smell.
- **Cost:** the Python, lizard and ast-grep sources are `fast`. ESLint is a `full` source, because it starts slowly through `npx`.
- **Test files:** the test smells read test files through `tracked_files(..., include_tests=True)` and plan 3's single ast-grep scan, which covers test files.
- **Clean room for the phrase lists:** write the comment phrase lists from scratch, from the categories in the research note. Do not copy any list from AntiSlop, sloppylint or agent-slop-lint, and do not open them. The few example phrases in the note are the most you may use.
- **Deferred:** lying getters, lying predicates and mock-the-unit-under-test go on the spec's later list. Cognitive complexity for Rust and C++ comes from the language gates (clippy, clang-tidy) and is not duplicated here.

## Review Focus

- **A repo with no `node_modules`.** ESLint with typescript-eslint must run without the repo's dependencies, so use the untyped rules only. Any rule that needs type information is skipped and listed as unavailable. Test it in Task 3.
- **Comment regexes matching string literals.** The regexes match only comment nodes (`kind: comment`), never strings. Test it in Task 4.
- **Abstract methods that only raise `NotImplementedError`.** They are not placeholders. The placeholder rule excludes methods inside classes that inherit `ABC` or `Protocol`, or that are decorated `@abstractmethod`. Test it in Task 4.
- **An agent silencing a smell with a suppression comment.** Running with `--ignore-noqa` and `--no-inline-config` means the comment does not hide the smell, and the `suppression` smell counts the comment itself. Test it in Task 4.
- **Thousands of existing smells on the first run.** `init` must baseline them all, and `check` must then pass. The run must finish within plan 1's 30 s hook budget on book-workbench. Test the timing in Task 6.

---

### Task 1: The smell catalogue and its config

**Files:**
- Create: `rules/smells/catalogue.toml` with one table per smell:
  - Fields: `id`, `title`, `source` (a citation from the two notes), `tool` (`ruff`, `pydoclint`, `eslint`, `ast-grep`, `lizard` or `complexipy`), `rule` (the tool's rule id), `languages`, `threshold` (optional), `severity` (always `warn` at first), `suggested` (`fail` or `warn`) and `fix` (one sentence telling the agent what to do).
  - Ids:
    - `swallowed-exception`, `placeholder`
    - `hedging-comment`, `narrating-comment`, `changelog-comment`, `commented-out-code`, `todo-without-owner`
    - `numbered-name`, `vague-name`, `suppression`
    - `doc-signature-mismatch`
    - `skipped-test`, `test-without-assertion`
    - `too-many-parameters`, `too-many-returns`, `deep-nesting`, `complex-boolean`, `cognitive-complexity`, `file-complexity`
- Create: `rules/smells/DECISIONS.md`. For each of the 22 gaps in the qlty spec, record the decision and why. Two of them come from Global Constraints. Keep each to one line.
- Modify: `scripts/growth_check/config.py` to read `[smells.<id>]` overrides.
- Test: `tests/test_smell_catalogue.py`

**Interfaces:**
- Produces:
  - `@dataclass(frozen=True) class Smell: id: str; tool: str; rule: str; languages: frozenset[str]; threshold: int | None; severity: Literal["fail","warn","off"]; fix: str`
  - `def load_catalogue(path: Path, cfg: Config) -> dict[str, Smell]`

- [ ] **Step 1: Write the failing tests.**
  - `test_every_smell_has_source_and_fix`.
  - `test_override_changes_severity_and_threshold`.
  - `test_unknown_override_id_is_config_error`.
  - `test_decisions_file_covers_22_gaps`. It counts the lines that start with `- Gap`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement the catalogue, the decisions file and the loader.**
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `growth-checks: add the smell catalogue`.

### Task 2: Python smells from ruff, pydoclint and complexipy

**Files:**
- Create: `scripts/growth_check/smells_python.py`
- Create: fixtures, which are recorded JSON outputs.
- Test: `tests/test_smells_python.py`

**Interfaces:**
- Produces: `def python_smells(root: Path, files: list[str], cat: dict[str, Smell], funcs: list[FunctionMetric]) -> dict[str, int] | ToolResult`. It runs three tools:
  1. `uvx ruff@0.17.6 check --isolated --select BLE001,S110,ERA001,TD002,TD003,FIX001,FIX002 --output-format json <files>`
  2. `uvx pydoclint --style=google --check-return-types=False --quiet <files>`, which feeds `doc-signature-mismatch` with codes DOC101 to DOC105
  3. `uvx complexipy==9.0.0 <files> --output-format json`, which feeds `cognitive-complexity` with threshold 15

  Each finding maps to its smell id through `rule` and goes to its enclosing function, giving the identity count.

- [ ] **Step 1: Write the failing tests.**
  - `test_bare_except_pass_is_swallowed_exception`.
  - `test_commented_code_found`.
  - `test_todo_without_link`.
  - `test_doc_param_mismatch`.
  - `test_cognitive_over_15_fires_at_16_not_15`.
  - `test_ruff_unavailable_reported`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `growth-checks: Python smells from ruff, pydoclint and complexipy`.

### Task 3: TypeScript smells from ESLint

**Files:**
- Create: `scripts/growth_check/smells_ts.py`
- Create: `rules/smells/eslint.config.template.mjs`, a flat config. It enables these rules:
  - `sonarjs/cognitive-complexity: ["error", 15]`
  - `sonarjs/no-commented-code`
  - `no-empty: ["error", {allowEmptyCatch: false}]`
  - `no-warning-comments: ["error", {terms: ["todo","fixme","hack","xxx"]}]`
  - `max-params: ["error", 5]`
  - `max-depth: ["error", 5]`

  It uses the typescript-eslint parser without `project`, so it needs no type information.
- Test: `tests/test_smells_ts.py`

**Interfaces:**
- Produces: `def ts_smells(root, files, cat, funcs) -> dict[str, int] | ToolResult`. It copies the template into a temporary directory and runs `npx --yes -p eslint@10.15.0 -p eslint-plugin-sonarjs@4.2.2 -p typescript-eslint@8.73.0 eslint --no-config-lookup -c <tmp>/eslint.config.mjs -f json <files>`.

- [ ] **Step 1: Write the failing tests**, using recorded output.
  - `test_empty_catch_is_swallowed_exception`.
  - `test_cognitive_rule_maps`.
  - `test_no_node_modules_still_runs`. Mark this one `slow`, because it runs the real ESLint.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `growth-checks: TypeScript smells from ESLint`.

### Task 4: The ast-grep smell pack, for every language

**Files:**
- Create: `rules/smells/ast-grep/`. Each rule's id is `smell-<catalogue id>`, with one file per language where the rule applies. The rules:
  - **Placeholder** (inside function bodies only, never class bodies; it skips `@overload`, `@abstractmethod`, and Protocol or ABC classes):
    - A function body that is only `pass` or `...`.
    - `raise NotImplementedError` outside an abstract class.
    - `throw new Error(/not implemented/i)`.
    - Rust `todo!()` and `unimplemented!()`.
    - C++ `// TODO` inside an otherwise empty body.
    - A Bash function whose body is only `:` or `true`.
  - **Swallowed exception:**
    - C++ `catch (...) {}`.
    - Bash `|| true` at the end of a command. This stays a `warn` with no `fail` suggestion, because it is idiomatic in scripts. Rust `let _ =` is left to clippy, because ast-grep cannot see types.
  - **Comment smells.** Each matches `kind: comment` with a regex:
    - hedging: `\b(for now|temporar(y|ily)|simplif(ied|y)|should work|hopefully|in a real (implementation|app)|quick (fix|hack))\b`
    - narrating: `^\s*(#|//)\s*(step \d+|now (we|let's)|here we|let's)\b`, case-insensitive
    - changelog: `\b(changed|fixed|added|modified) (by|on)\b|\bfix(ed)? (bug|issue) #?\d+|\b\d{4}-\d{2}-\d{2}\b.*\b(changed|fixed)`
  - **Numbered name:** a definition name matching `(_v\d+|_new|_old|_final|_fixed|_copy|_\d+)$`. It does not match `vec2`, `sha2` or `log2`.
  - **Vague name:** a function, class or module name that is exactly one of `data`, `info`, `manager`, `util`, `utils`, `helper`, `helpers`, `handle`, `process`, `do_it`, `stuff` or `thing`. Suffixes such as `WindowManager` are left alone.
  - **Skipped test:** `@pytest.mark.skip`, `@pytest.mark.xfail` without `strict=True`, `it.skip`, `test.skip` and `describe.skip`. It leaves out `skipif` and `#[ignore]`, which are usually deliberate.
  - **Test without assertion:** a `test_*` function, `#[test]` function, `TEST(...)` or `it(...)`/`test(...)` callback that contains none of these: `assert`, `expect(`, `pytest.raises`, `assert_*`, `self.assert*`, `.assert_called*`, `assert!`, `assert_eq!`, `assert_ne!`, `EXPECT_*`, `ASSERT_*`, or a call to a helper named `check_*` or `verify_*` defined in the same test file.
  - **Counts per function:** `return` statements, and boolean operators in one expression (`and`/`or`/`&&`/`||` within one expression node). These feed `too-many-returns` and `complex-boolean`.
- Create: `rules/smells/ast-grep/tests/`, with `ast-grep test` cases that each pass and fail every rule.
- Create: `scripts/growth_check/smells_astgrep.py`
- Test: `tests/test_smells_astgrep.py`

**Interfaces:**
- Produces: `def astgrep_smells(matches: list[Match], cat, funcs: list[FunctionMetric]) -> dict[str, dict[str, int]]`. It returns sections, filtering `SharedInputs.matches` by the `smell-` rule prefix. It never runs ast-grep itself.

- [ ] **Step 1: Write the rule tests** under `rules/smells/ast-grep/tests/`, plus these Python tests:
  - `test_abstractmethod_not_placeholder`.
  - `test_comment_regex_ignores_strings`.
  - `test_class_body_pass_not_placeholder`.
  - `test_overload_stub_not_placeholder`.
  - `test_strict_xfail_not_skipped`.
  - `test_assert_called_counts_as_assertion`.
  - `test_vec2_not_numbered_name`.
  - `test_noqa_counted_as_suppression`.
- [ ] **Step 2: Run `ast-grep test` and pytest, and confirm they fail.**
- [ ] **Step 3: Implement the rules and the module.**
- [ ] **Step 4: Run both and confirm they pass.**
- [ ] **Step 5: Commit** with the message `growth-checks: add the ast-grep smell pack`.

### Task 5: Function smells from lizard

**Files:**
- Modify: `scripts/growth_check/functions.py`. Read lizard's `PARAM` column. Add lizard's nesting-depth extension to the command: find its exact `-E` name in `uvx lizard==1.26.1 --help` and record it in `DECISIONS.md`.
- Test: `tests/test_function_smells.py`

**Interfaces:**
- Produces: `def function_smells(funcs: list[FunctionMetric], cat) -> dict[str, int]`. It covers `too-many-parameters`, `deep-nesting` and `file-complexity`. `FunctionMetric` gains `params: int` and `nesting: int | None`.

- [ ] **Step 1: Write the failing tests.**
  - `test_six_params_fires_five_does_not`.
  - `test_file_complexity_sums_ccn`.
  - `test_nesting_none_when_extension_missing`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `growth-checks: function smells from lizard`.

### Task 6: Wire into measure, compare and the report, then pilot

**Files:**
- Modify: `measure.py`, `compare.py`, `baseline.py` and `report.py`. Register the sources `smells-python` (fast), `smells-astgrep` (fast) and `smells-ts` (full). Each returns `smell-<id>` sections. `report.py` appends the catalogue's `fix` to each smell finding. Plan 1's generic ratchet does everything else.
- Modify: `/mnt/work/projects/agentic-building/research_notes/growth-checks/pilot.md`
- Test: `tests/test_smells_compare.py`

- [ ] **Step 1: Write the failing tests.**
  - `test_new_placeholder_fails_known_one_passes`.
  - `test_every_smell_warns_until_promoted`.
  - `test_split_file_carries_smells`.
  - `test_count_increase_on_same_identity_fails`.
  - `test_off_severity_skips`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the tests and confirm they pass, then run the plugin gate.**
- [ ] **Step 5: Pilot on the clones from plan 1.** Run `growth-check init` again on the pilot clones. Record the count of each smell and the runtime of each source. Confirm that `check` runs in under 30 s on book-workbench. In `pilot.md`, lead with the five most common smells in each repo.
- [ ] **Step 6: Commit** both repos.
- [ ] **Step 7: Hand off the copy check.** Plan 5 Task 6 runs the clean-room comparison against qlty's source.

### Task D: Fix what the checks found in this plugin, and make the checks a standing gate

Added on 2026-11-23 from the first run on our own code, `research_notes/growth-checks/dogfood-1.md`. Do this after Task 4 and before Task 5. Each item below is one task with its own review. Its id is the matching row in the follow-ups list in `specs/growth-and-agent-runs/decisions.md`.

- [ ] **D1. Find packages anywhere.**
  - In `graph.py`, treat any folder that holds `__init__.py` under the source globs as a package, including `<plugin>/scripts/<pkg>/`.
  - Add an optional `[graph] python_roots = [...]` setting that adds source roots.
  - Test on a fixture laid out like agent-plugins. The graph must find the edges between `growth_check` modules.
- [ ] **D2. Let `init` measure part of a monorepo, with smaller modules.**
  - Add `growth-check init --paths <glob>...`. It writes those globs as `source` and measures only them.
  - Have `init` propose subpackages as modules (for example `growth-checks/scripts/growth_check`), and `hooks/` as a module of its own, rather than one module per top-level folder.
  - Test both.
- [ ] **D3. One helper that runs tools.** Pull the repeated tool-running code out of `astgrep.py`, `duplication.py`, `graph.py` and `hook.py` into a single helper in `tools.py`. Afterwards the `clones` section for those files must be empty.
- [ ] **D4. A timeout for growth-checks' own tests.** Add a pytest timeout to the plugin's test command, using pytest-timeout or an equivalent, with a test that the setting is present.
- [ ] **D5. Make the checks a gate in agent-plugins.**
  - On branch `growth-checks`, run `growth-check init --paths 'marketplace/plugins/growth-checks/**' 'marketplace/plugins/agent-runs/**'` at the agent-plugins root.
  - Commit `growth.toml` and `.growth/`.
  - Set every section listed in decisions.md (D5) to `fail`. That is `functions`, `clones`, `smell-*` and the hygiene timeout check, so the gate blocks on them.
  - Add `growth-check check` to the test command `components.toml` lists for growth-checks, so `make test` fails on a regression in either plugin.
  - Keep the baseline honest. Commit it only after D1 to D4, and after lane B's E1 and E2 have been merged into this branch, so the gate doesn't lock in the problems we are fixing.
- [ ] **D6. Make this a standing step.** At the end of every plan, run `growth-check check --full --verbose` from the agent-plugins root, and put the output in the plan's report. Fix or `accept` each new finding, with the reason.
