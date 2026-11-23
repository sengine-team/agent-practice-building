# qlty maintainability features: clean-room behavioural spec

## Provenance

Written from public documentation only; qlty source not consulted.

- Date read: 2026-11-23.
- Docs version: the CLI reference pages state "This reference documents Qlty CLI v0.671.0".
- No qlty GitHub repository file, plugin definition, test fixture or code snippet was opened.
  The git-hooks page links to hook files on GitHub. That link was not followed.
- Pages were fetched as Markdown (the `.md` form that docs.qlty.sh serves) or through a page reader.

URLs read, in order:

1. https://docs.qlty.sh/ (navigation only)
2. https://docs.qlty.sh/llms.txt (page index)
3. https://docs.qlty.sh/code-smells.md
4. https://docs.qlty.sh/complexity.md
5. https://docs.qlty.sh/duplication.md
6. https://docs.qlty.sh/cloud/maintainability/metrics.md
7. https://docs.qlty.sh/cli/commands/metrics.md
8. https://docs.qlty.sh/cli/commands/smells.md
9. https://docs.qlty.sh/cli/commands/check.md
10. https://docs.qlty.sh/cli/ignoring-issues.md
11. https://docs.qlty.sh/cli/silencing-issues.md
12. https://docs.qlty.sh/cli/analysis-configuration.md
13. https://docs.qlty.sh/cli/excluding-files.md
14. https://docs.qlty.sh/cli/qlty-toml.md
15. https://docs.qlty.sh/cloud/gates.md
16. https://docs.qlty.sh/cloud/continuous-quality.md
17. https://docs.qlty.sh/languages.md
18. https://docs.qlty.sh/cli/faq.md
19. https://docs.qlty.sh/cli/coding-with-ai-agents.md
20. https://docs.qlty.sh/cloud/projects/code.md
21. https://docs.qlty.sh/cloud/projects/issues.md
22. https://docs.qlty.sh/cloud/triaging-issues.md
23. https://docs.qlty.sh/cli/global-options.md
24. https://docs.qlty.sh/cli/git-hooks.md
25. https://docs.qlty.sh/cli/ci.md
26. https://docs.qlty.sh/migration/comparison.md
27. https://docs.qlty.sh/cli/commands/slop-one.md
28. https://docs.qlty.sh/cli/shared-analysis-configuration.md
29. https://docs.qlty.sh/api-reference/metrics/get-file-metrics.md
30. https://docs.qlty.sh/languages/python.md
31. https://docs.qlty.sh/languages/javascript.md
32. https://docs.qlty.sh/languages/ruby.md
33. https://docs.qlty.sh/languages/golang.md
34. https://docs.qlty.sh/languages/rust.md
35. https://docs.qlty.sh/languages/java.md
36. https://docs.qlty.sh/cloud/automated-code-review.md
37. https://docs.qlty.sh/cloud/projects/pull-requests.md
38. https://docs.qlty.sh/changelog.md
39. https://docs.qlty.sh/cli/internals.md
40. https://docs.qlty.sh/cli/quickstart.md
41. https://docs.qlty.sh/cloud/faq.md
42. https://docs.qlty.sh/cli-vs-cloud.md
43. https://docs.qlty.sh/what-is-qlty.md (downloaded, nothing relevant)
44. https://docs.qlty.sh/api-reference/metrics/get-project-metrics.md (downloaded, schemas taken from item 45)
45. https://api.qlty.sh/openapi.json (public API schema: `MetricKey`, `Metric`, `MiniIssue`, issue filters)
46. https://docs.qlty.sh/cloud/analysis-frequency.md
47. Web search on qlty.sh for "maintainability code smells complexity duplication". It returned only docs pages, no blog posts.
48. https://docs.qlty.sh/cloud/projects/overview.md

## 1. Smells (maintainability checks)

### 1.1 Common behaviour

- There are eight checks. They are grouped into two issue categories: `structure` and `duplication`.
- By default they run on every file in a "fully supported" language. Those languages are C/C++, C#, Go,
  Java, JavaScript, Kotlin, PHP, Python, Ruby, Rust, Scala, Swift, TypeScript and VB.NET.
- Each check has a default threshold. Each check can be disabled, or have its threshold changed, globally
  or per language.
- The analysis is qlty's own code. It parses source with Tree-sitter, at least for duplication.
- Test files are excluded by default. `qlty smells --include-tests` includes them. Which files count as
  tests comes from `test_patterns` globs. Rust also uses `test_syntax_patterns`, Tree-sitter queries that
  match a `mod test` item or a function with a `#[test]` attribute, so in-file test code is detected too.
- Each smell issue carries an `effort`, an estimate in minutes of the time to fix it. Effort feeds
  technical debt (section 4). The docs do not give the effort per smell.
- Issue levels are `high`, `medium` and `low`. The docs do not say which level each smell gets.

### 1.2 The checks

Config key, documented definition and default threshold for each check. "Threshold" is the documented
maximum allowed; a value above it is flagged. For duplication the threshold is a minimum line count.

| Config key | Docs name | What is counted | Default |
| - | - | - | - |
| `function_parameters` | Many function parameters | Number of parameters in a function or method definition | 5 |
| `return_statements` | Many return statements | Number of return statements in a function or method | 6 |
| `nested_control_flow` | Deeply nested control flow | Nesting depth of control structures such as `if` or `case` | 5 |
| `boolean_logic` | Complex boolean logic | Number of boolean operators (such as `and` or `or`) in a single expression | 5 |
| `function_complexity` | High function complexity | Cognitive complexity of one function | 15 |
| `file_complexity` | High file complexity | Complexity of one file. The table text says "Maximum allowed complexity for a single file". The smells page describes it as "Excessive lines of code within a single file" | 50 |
| `identical_code` | Identical code | Syntactically identical code, possibly formatted differently. Threshold is the minimum number of duplicated lines to flag | 12 |
| `similar_code` | Similar code | Same structure, but literals such as variable names differ. Threshold is the minimum number of duplicated lines to flag | 12 |

Example from the docs: a 7-parameter JavaScript function is shown as bad and a 3-parameter one as good.

### 1.3 Cognitive complexity, as documented

qlty uses "Complexity" to mean cognitive complexity. It points to G. Ann Campbell's SonarSource white
paper, "Cognitive Complexity: A new way of measuring understandability", for the full rules. It states
three principles:

1. Shorthand that collapses several statements into one adds complexity. Example: Ruby `a && a.admin?`
   adds complexity, but `a&.admin?` (safe navigation) adds none.
2. Each break in linear flow adds complexity. Breaks are loops, conditionals, catch or rescue,
   switch or case, sequences of logical operators (for example `a || b && c || d`), recursion, and
   jumps to labels.
3. Nesting a flow break inside another adds more. Conditionals, loops and try/catch blocks count as
   nesting.

A switch with several flat cases is easy to read. It therefore scores low on cognitive complexity
but high on cyclomatic complexity.

File complexity in Cloud is "total cognitive complexity across all functions" (API metric `CMPLX`).
That is the likely meaning of the `file_complexity` threshold too. See Gaps.

### 1.4 Duplication, as documented

qlty documents a six-step algorithm:

1. Parse each source file into an abstract syntax tree (AST).
2. Fingerprint nodes recursively. A fingerprint keeps node type and descendants. It drops literal
   information such as variable names.
3. Index all nodes by fingerprint.
4. A fingerprint that matches more than one node is a duplication.
5. Drop matches nested inside other matches, so only the largest match is reported.
6. Drop duplication on small sections of code.

Duplication is found across the whole repository, not only within a file.

Settings that apply to both duplication smells, under `[smells.duplication]`:

| Key | Meaning | Default |
| - | - | - |
| `nodes_threshold` | Minimum number of AST child nodes for a node to take part in detection | 50 |
| `filter_patterns` | Patterns to exclude from duplication checks. The docs call them globs, but the example is a Tree-sitter query, `"(use_declaration _)"` for Rust | none |

`enabled` and `threshold` for duplication live under `smells.identical_code` and `smells.similar_code`,
not under `smells.duplication`.

`qlty smells --no-duplication` skips the duplication checks.

### 1.5 Configuration keys

Config lives in `.qlty/qlty.toml`, and `config_version = "0"` is required.

```toml
[smells]
mode = "comment"            # block | comment (default) | monitor | disabled

[smells.return_statements]
enabled = false

[smells.function_parameters]
threshold = 6

[smells.duplication]
nodes_threshold = 30
filter_patterns = ["..."]

[language.rust.smells]      # per-language override, same keys
function_parameters.threshold = 6
duplication.nodes_threshold = 40
```

- Per-language settings override the global ones.
- Two pages disagree on the per-language table name. `qlty-toml` uses `[language.<name>.smells]`.
  `analysis-configuration` shows `[language.python.checks]` with `function_parameters.threshold = 7`.
- The analysis-configuration page also sets the mode with a top-level `[checks] mode = "comment"`.
  The `qlty-toml` reference uses `smells.mode`.
- Modes control Cloud behaviour. `block` may fail the quality gate. `comment` posts pull request
  comments but never fails the gate. `monitor` records issues without posting to GitHub. `disabled`
  turns detection off.
- Configuration layers, from lowest to highest precedence: `plugin.toml` in sources, then `source.toml`
  at the root of a source, then the project `qlty.toml`. The last setting wins. Smell thresholds can be
  shared through a custom source. `qlty config show` prints the merged config as YAML.

## 2. Metrics

### 2.1 `qlty metrics` CLI

```
qlty metrics [OPTIONS] [PATHS]...
```

It computes "classes count, complexity, lines of code, and cohesion" for supported languages.

| Option | Behaviour |
| - | - |
| `PATHS` | Files to analyse |
| `-a, --all` | All files, not only changed files |
| `-d, --dirs` | Print per-directory stats |
| `--functions` | Print per-function stats |
| `--max-depth N` | Directory depth to print. Also turns on per-directory output |
| `--sort COL` | Sort by `name`, `classes`, `functions`, `fields`, `lines`, `loc`, `complexity` or `lcom` |
| `--limit N` | Maximum rows to print |
| `--exclude-tests` | Exclude tests. Tests are included by default here, unlike in `smells` |
| `--upstream REF` | Upstream base ref to compare against |
| `--quiet` | Only show results |

The sort keys imply these per-file columns: name, classes, functions, fields, lines, loc, complexity
and lcom. The docs give no other column list and no machine-readable output format for `metrics`.

Documented examples:

- `qlty metrics --all --max-depth 2` summarises by directory.
- `qlty metrics --all --sort complexity --limit 10` lists the 10 most complex files.
- `qlty metrics --functions path/file.tsx` shows per-function metrics for one file.

### 2.2 Metric definitions

| Metric | Documented definition |
| - | - |
| lines | Total lines in a file, including comments and blanks. Inferred from "Size ... counting comments and blank lines" |
| loc | Executable lines: total lines minus comment lines and blank lines |
| complexity | Cognitive complexity. For a file, the total across all functions |
| cyclomatic | McCabe: the count of linearly independent paths. A function with no branches scores 1, and each branch adds 1. The language pages list cyclomatic as supported. The docs do not say which output shows it |
| classes, functions, fields | Counts. No further definition is given |
| lcom | "Cohesion", the lack of cohesion of methods. No formula is given |
| duplication % | Duplicated lines divided by total lines of code. Example: 10 duplicated lines in a 100-line file is 10% |

### 2.3 Cloud metric keys

These come from the public API `MetricKey` enum. They show which metrics are kept at project,
component and file level:

- `CMPLX`: total cognitive complexity across all functions
- `DUP`: percentage of duplicated lines
- `MNT`: maintainability rating, a letter grade
- `SIZE`: size class, one of XS, S, M, L or XL
- `ISS`: total issues
- `TDR`: technical debt ratio
- `FILES`: number of files
- `LOC`: lines of code
- Others: security (`SEC`, `SECI*`) and coverage (`COV`, `LCOV`, `COVLINES`, `MISSLINES`)

Each metric has `key`, `name`, `category`, `inverted` and `valueType`. The `category` is one of
maintainability, reliability, security, size, coverage or quality. `inverted: true` means higher is
worse. The `valueType` is one of number, percentage, grade, size, duration or count.

## 3. Scope, baselines, suppression and reporting

### 3.1 Changed-only by default

- `qlty smells`, `qlty metrics` and `qlty check` analyse only changed files unless you pass `--all` or
  explicit paths.
- `--upstream REF` sets the base ref to compare against, for example `origin/main`.
- `--upstream-from-pre-push` reads the commits being pushed from a pre-push hook's stdin. It is
  documented on `qlty check` (in hook examples) and on `slop-one`.
- The docs do not say how the upstream is chosen when no `--upstream` is given.
- "Changed" is documented at file level only. The Cloud docs say PR analysis "identif[ies] newly
  introduced issues". The docs do not say whether that is decided per line, by issue fingerprint, or by
  comparing against an analysis of the upstream.
- The plugin key `skip_upstream` ("whether the plugin should run against the upstream") shows that qlty
  can run analysis on the upstream revision too, which suggests new issues are found by diffing two
  analyses. The "Upstream Analysis" internals section reads "coming soon".
- Cloud describes its model as Continuous Quality. Existing issues are tolerated, and only *new* issues
  in a PR are highlighted.

### 3.2 Exclusion and suppression

- `.gitignore`d files are always excluded.
- `exclude_patterns` (globs) removes files from all static analysis.
- `test_patterns` (globs) marks test files. Smells skip them by default.
- `[[exclude]]` with `plugins` and `file_patterns` stops plugins from running on matching files.
  Entries are evaluated in order, and the first match applies.
- `[[triage]]` has a `match` part with `plugins`, `rules`, `levels` and `file_patterns`. All listed
  conditions must match. Its `set` part has `level`, `category`, `mode` and `ignored`. Entries are
  evaluated in order, and the first match applies.
- Ignored issues are dropped during analysis. The CLI does not report them, and they are not uploaded.
- Cloud can also ignore one issue, a check everywhere, or a check by path glob. A single ignored issue
  is tracked by a fingerprint, and the docs say fingerprints can change and then need re-ignoring.

Inline directive `qlty-ignore`. It works in any comment syntax:

- Grammar: `rule-specifier = [prefix] tool-name [(":" / "/") rule-name]`. Tool and rule names match
  `[a-zA-Z0-9_-]+`.
- Several specifiers may be separated by commas or spaces. Adjacent directive lines add together.
- A directive applies to the next non-comment, non-blank line. A same-line trailing directive applies
  to its own line.
- With no prefix, the directive covers the next line plus all following lines indented deeper than it,
  which the docs call an "implicit region".
- `>` limits it to the next line only.
- `+rule` starts a region that lasts until `-rule` or end of file. A `+rule` at the top of a file
  silences the whole file.
- `-rule` ends a region. As a same-line directive it un-silences that one line inside a region.
- Long form: `qlty-ignore(eslint:camelcase): reason text`.
- The docs do not give the rule names for qlty's own smells, which inline directives would need.

### 3.3 Reporting

- `qlty smells` prints a text list of issues with code snippets. `--no-snippets` hides the snippets.
- `--sarif` gives SARIF output. It exists on `smells` and `check`, not on `metrics`.
- `--quiet` shows only results.
- `qlty metrics` prints a table. Its exact layout is not specified.
- `qlty check` has `--level` (default `note`) and `--fail-level` (default `fmt`). Both take `note`,
  `fmt`, `low`, `medium` or `high`. It also has `--no-fail` and `--summary`. Exit codes signal pass or
  fail. The docs do not say whether `smells` sets a failing exit code.
- Cloud PR review posts at most 50 line comments, plus a summary comment grouped by check that is
  updated on each push. A commit status "Qlty Gate" considers new issues, vulnerabilities and file
  maintainability.
- Issue record (API `MiniIssue`): `id`, `fingerprint`, `tool`, `ruleKey`, `message`, `category`,
  `level`, `status` (open or ignored), optional `documentationUrl`, and `location` with `path`,
  `startLine` and `endLine`.

## 4. Ratings and grades

### 4.1 Technical debt

- Technical debt is the sum of `effort` over the structure and duplication issues in a unit
  (project, directory or file).
- Cloud shows it as a duration, for example "2h 30m". This was added on 2025-12-01.

### 4.2 Technical debt ratio and project grade

- The technical debt ratio (TDR) is technical debt divided by the estimated effort to write the code
  from scratch.
- The rewrite estimate uses Basic COCOMO, in person-months. The docs do not give the COCOMO mode,
  coefficients, or the conversion from person-months to minutes.
- Example: 3 weeks of debt against 30 weeks of build effort gives a TDR of 10%.

Project maintainability grade from TDR:

| TDR | Grade |
| - | - |
| < 5% | A |
| 5% to 10% | B |
| 10% to 20% | C |
| 20% to 50% | D |
| ≥ 50% | F |

### 4.3 File and directory grades

- File and directory grades come from "a logarithmic function based on the total Technical Debt".
- The function and its cut-offs are not documented.
- Cloud summarises a project as files per grade, A through F.

### 4.4 Size class

Size is based on lines of code. The size rating text says it counts comments and blanks, which
conflicts with the LOC definition in section 2.2.

| Lines | Size |
| - | - |
| < 1k | XS |
| < 10k | S |
| < 100k | M |
| ≤ 500k | L |
| > 500k | XL |

The 100k to 500k step is irregular. The docs give it as shown.

### 4.5 Hotspots

- The maintainability hotspot list ranks files by remediation effort, highest first.
- A churn view combines maintainability issues with how often each file changes. The docs give no
  formula for it.

## 5. Gaps an implementer must decide

1. **Exact cognitive complexity rules.** The docs defer to the SonarSource paper. They do not say how
   qlty differs per language, beyond Ruby safe navigation adding nothing. Decide whether to follow the
   paper exactly. lizard does not compute cognitive complexity, so another tool or custom
   ast-grep/Tree-sitter rules are needed.
2. **What `file_complexity` measures.** One page says lines of code. The config table and API say
   complexity, meaning the sum of function cognitive complexity. A threshold of 50 fits the sum better.
3. **Threshold comparison.** "Maximum" suggests that only values above the threshold are flagged.
   For duplication, "minimum number of lines to be flagged" suggests `>=`. Neither is stated outright.
4. **Nesting depth counting.** It is not stated whether depth starts at 0 or 1, or which constructs
   count. The smells page names `if` and `case`. The complexity page names conditionals, loops and
   try/catch.
5. **Boolean logic counting.** "Operators in a single expression" leaves open whether nested
   sub-expressions or whole conditions count, and whether `not` or ternaries count.
6. **Parameter counting.** It is not stated whether `self`, `this`, `*args`, `**kwargs`, defaulted
   parameters, destructured parameters or type parameters count.
7. **Return counting.** It is not stated whether implicit returns (Ruby, Rust tail expressions), returns
   in nested lambdas, or `yield` count.
8. **Duplication.**
   - Whether "lines" means source lines spanned or non-blank lines.
   - How `nodes_threshold` (50 AST child nodes, counted as direct or as all descendants) combines with
     the 12-line threshold.
   - How identical and similar are told apart (exact text or token match against a structural
     fingerprint).
   - Whether matches within one file count.
   - How one issue is reported for N copies (one issue per location, or one with related locations).
   - jscpd works on tokens rather than ASTs, so its results will differ.
9. **`filter_patterns` syntax.** The docs call them globs, but the example is a Tree-sitter query.
10. **Effort per issue.** The minutes per smell type are not documented, and neither is any scaling
    with how far a value is over its threshold.
11. **Issue levels per smell.** Not documented.
12. **COCOMO parameters** and the person-month to minutes conversion for TDR.
13. **The logarithmic file and directory grade function** and its cut-offs.
14. **LOC versus "lines".** The size rating says it counts comments and blanks, but LOC excludes them.
    How comment lines are detected per language is also not given.
15. **LCOM variant.** LCOM1, LCOM4 or another variant is not given. It is also not stated what counts
    as a class or a field in non-OO languages such as Go structs, Rust impls or JS modules.
16. **Cyclomatic complexity.** It is listed as supported but appears in no documented CLI column or
    sort key. lizard can supply it.
17. **New-code-only semantics.** The docs do not say whether a smell counts as new when only one of
    its lines changed, when its fingerprint is new compared with an upstream run, or when its value
    rose. They also do not say how the default upstream is detected, or how a duplication between a
    changed file and an unchanged file is treated.
18. **Rule identifiers for qlty's own smells**, which `qlty-ignore`, `[[triage]] match.rules` and
    SARIF `ruleId` would need. They are not documented. Choose names such as `qlty:function-complexity`.
19. **Machine output for `metrics`.** No JSON or SARIF is documented. The column order and formatting
    of the text table are also unspecified.
20. **Exit status of `smells`** when issues are found. Not documented.
21. **Per-language table name.** The docs show both `language.<lang>.smells` and
    `language.<lang>.checks`, and both `[checks] mode` and `smells.mode`. Pick one and say whether the
    other is accepted.
22. **Function definition per language.** It is not stated whether lambdas, closures, nested functions
    or getters and setters count as functions for the function-level smells and the `functions` count.
