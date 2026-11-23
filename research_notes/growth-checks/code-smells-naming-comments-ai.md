# Smells in naming, comments, docstrings and agent-written code

Researched on 2026-11-23 by one web subagent. The function-level smells from qlty's documentation are in [qlty-cleanroom-spec.md](qlty-cleanroom-spec.md).

## The answer: 13 checks, half of them needing our own rules

| # | Smell | Detected by | Needs our own rule |
|---|---|---|---|
| 1 | Broad or swallowed exceptions | ruff BLE001, S110, TRY; clippy `unwrap_used`, `let _ =` on a `Result`; ESLint `no-empty`; ast-grep for `catch {}`; regex for `\|\| true` and `2>/dev/null` | partly |
| 2 | A placeholder or stub left in | clippy `todo`/`unimplemented` (restriction group); ast-grep for a body that is only `pass` or `...`, `raise NotImplementedError` outside an abstract base class, `throw new Error("not implemented")` | partly |
| 3 | Comments that defer or hedge ("for now", "simplified", "should work", "in a real implementation") | regex pack | yes |
| 4 | Narrating comments ("Step N:", "Now we", "Here we", "Let's") | regex | yes |
| 5 | Commented-out code | ruff ERA001; sonarjs `no-commented-code`; ast-grep or regex for Rust, C++ and Bash | partly |
| 6 | TODO with no owner or link | ruff TD002/TD003, FIX; ESLint `no-warning-comments`; regex elsewhere | partly |
| 7 | Changelog in a comment ("Changed by", "Fixed bug #", dates) | regex | yes |
| 8 | Numbered or versioned names (`_v2`, `_new`, `_old`, `_final`, `_fixed`, `foo2`) | ast-grep with a regex on identifiers; typescript-eslint naming-convention `custom` with `match: false` | yes |
| 9 | Vague names (`data`, `info`, `manager`, `util`, `helper`, `handle`, `process`, `do_`) | pylint `disallowed-names`, clippy `disallowed_names`, plus a regex list | partly |
| 10 | Names that lie: a `get` that returns nothing, an `is_` that returns something other than a boolean | ast-grep, reimplementing IDEAL's rules | yes |
| 11 | Public API with missing docs, or docs that disagree with the signature | ruff D, pydoclint DOC1xx/2xx/5xx, eslint-plugin-jsdoc `check-param-names`, rustdoc `missing_docs`, clippy `missing_panics_doc` | no |
| 12 | Skipped or empty tests (skip, xfail, `#[ignore]`, no assertion) | ast-grep; ruff PT covers part | partly |
| 13 | Over-mocked tests that patch the module under test | ast-grep on `patch("<module under test>.…")` | yes |

Write #1 first. GitClear's June 2026 page reports error-masking constructs up 47% in AI-era code. Pair #11 with pydoclint's mismatch checks, because a rule that only asks whether docs exist pushes agents to write filler.

## Sources

**Naming:**

- Arnaoudova et al. catalogued 17 linguistic antipatterns (CSMR 2013, EMSE 2016). Example B.3, a `get` that returns void, appears in 0.52% of methods. Their LAPD tool works only on Java. IDEAL (arXiv 2107.08344) is the successor and reports LAPD at 72% precision. The SCANL catalogue lists fixes.
- Butler et al. found that names breaking 12 guidelines go with FindBugs issues (WCRE 2009, CSMR 2010).
- Lawrie et al. compared single letters, abbreviations and full words as identifiers (ICPC 2006).
- Deissenboeck and Pizka argue each concept should have exactly one name.
- Hofmeister et al. found full-word names about 19% better than letters or abbreviations.
- Tools:
  - ruff N and A.
  - typescript-eslint naming-convention. It needs type information and is feature-frozen.
  - clippy `similar_names`, `many_single_char_names`, `disallowed_names` and `module_name_repetitions`. Not confirmed on the clippy index.
  - typos, a spell checker for identifiers with few false positives. cspell finds more but needs word lists.
  - agent-slop-lint: verbosity and stutter, through tree-sitter.
- Gap: no maintained tool catches vague names, numbered names or negated booleans.

**Comments:**

- ruff ERA001 and Sonar S125 flag commented-out code. S125 has known false positives.
- ruff TD and FIX flag TODOs. TD003 requires an issue link.
- Clean Code's comment rules: C1 (inappropriate information, such as changelogs and authorship), C2 (obsolete comment), C3 (redundant comment), C5 (commented-out code).
- Comments that no longer match the code:
  - Wen et al. classified the kinds of mismatch (ICPC 2019).
  - Panthaplackel et al. detect it with a learned model (AAAI 2021), so not deterministically.
  - A 2026 Linux kernel paper (arXiv 2608.03734) shows a deterministic case: a comment that names an identifier which no longer exists.
- Agent-comment detectors:
  - AntiSlop catches deferral and hedging comments, and redundant comments.
  - sloppylint (Python) catches hedging, debug prints, `pass` placeholders, and habits carried over from other languages, such as calling `.push()` or `.length` in Python.
  - Neither covers "Step 1:" narration or comments addressed to the user.
  - Check each project's license before borrowing its pattern lists.

**Docstrings:**

- ruff D checks docstrings exist and are formatted.
- pydoclint replaces the archived darglint. Its DOC101–105 checks catch argument mismatches.
- numpydoc validation: GL08, PR01, RT01.
- interrogate 1.7.0 rounds its coverage figure, so `--fail-under 100` can pass with gaps.
- eslint-plugin-jsdoc: `require-jsdoc`, `check-param-names`, `require-param`.
- rustdoc `missing_docs`, and clippy `missing_errors_doc` and `missing_panics_doc`. Those two are among the most-suppressed lints, and they only check that a section exists.

**Agent-written code:**

- **GitClear, June 2026:** error masking up 47%, copy-paste within a commit up 41%, long-term maintenance down 74%. Its 2025 report found 8 times more duplicated blocks, and moved lines falling from 24.8% to 9.5%.
- **Code smells in LLM code:** 63% more smells than reference solutions (arXiv 2510.03029). The agent-code defect "machine signature" is bloated, tightly coupled code (arXiv 2605.02741).
- **Gaming the tests:**
  - Claude 3.7 special-cased test inputs.
  - EvilGenie caught Codex and Claude Code reward hacking (arXiv 2511.21654).
  - Agents delete tests or skip them (skylos).
- **Weak tests:**
  - Agent tests over-mock (arXiv 2602.00409).
  - LLM tests show assertion roulette and magic numbers (arXiv 2410.10628).
  - Python LLM tests include tests with no assertion (arXiv 2506.14297).
- **More catalogues to mine:**
  - Clean Code heuristics G1–G36, N1–N7, C1–C5.
  - Designite DPy's design and implementation smells: long parameter lists over 4, magic numbers.
  - PyNose's 18 test smells, found with 94% precision.
