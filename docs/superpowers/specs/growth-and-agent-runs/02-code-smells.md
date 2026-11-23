# Component 2: code smells

**Job:** track two kinds of smell, each in its own baseline section.

- The function smells from qlty, rebuilt clean-room from its public docs.
- The smells common in agent-written code.

Every smell starts as a warning. The owner promotes it after the pilot counts look right.

**Plan:** [plan 1b](../../plans/2026-11-23-code-smells.md). **Plugin:** `growth-checks`. **Needs:** components 1 and 3, because it uses the single ast-grep scan.

## Function smells, from the qlty clean-room spec

| Smell | Fires above | Measured by |
|---|---|---|
| Parameters | 5 | lizard |
| Returns | 6 | ast-grep |
| Nesting depth | 5 | lizard |
| Boolean operators in one expression | 5 | ast-grep |
| Cognitive complexity | 15 | complexipy for Python, sonarjs for TS; Rust and C++ stay in the language gates |
| File complexity, the sum of cyclomatic complexity | 50 | lizard |

The spec left 22 points open. Each decision is recorded in `rules/smells/DECISIONS.md`.

## Smells in agent-written code

| Smell | Suggested severity after the pilot | Detected by |
|---|---|---|
| Swallowed or overly broad exceptions | fail | ruff BLE001 and S110, ESLint `no-empty`, ast-grep; Bash `|| true` only warns |
| Placeholders left in function bodies | fail | ast-grep; clippy `todo!` |
| Tests with no assertion | fail | ast-grep |
| Skipped tests, excluding `skipif` and `#[ignore]` | warn | ast-grep |
| Hedging, narrating and changelog comments | warn | ast-grep, matching comments by regex |
| Commented-out code | warn | ruff ERA001, sonarjs, ast-grep |
| TODO with no owner or link | warn | ruff TD and FIX, ESLint `no-warning-comments` |
| Suppression comments: `noqa`, `type: ignore`, `eslint-disable`, `@ts-ignore`, `#[allow]`, `NOLINT`, `lizard forgives`, `jscpd:ignore` | warn | ast-grep |
| Numbered names (`_v2`, `_final`, `_1`) and vague names (`data`, `util`, `helper`) | warn | ast-grep |
| Docstring that disagrees with the signature | warn | pydoclint |

## Rules

- **Identities.** Each smell has its own section, `smell-<id>`, with identities `path::function`. Renames and file splits carry them along.
- **Isolated linters.** They run with `--isolated`, `--ignore-noqa` and `--no-inline-config`, so a repo's config and suppression comments never hide a smell.
- **Clean room.** The phrase lists are written from scratch. The implementer opens neither qlty's source nor AntiSlop, sloppylint or agent-slop-lint. Component 6 records an attestation of this.
- **Speed.** Python, lizard and ast-grep sources are fast. ESLint runs only in the full check.

## Later

These were cut from the plan:

- lying getters and lying predicates
- tests that mock the unit under test
- ruff C901 and PLR09 and ESLint `complexity` as shared lint thresholds in every repo

## Research

- [research_notes/growth-checks/qlty-cleanroom-spec.md](../../../../research_notes/growth-checks/qlty-cleanroom-spec.md)
- [research_notes/growth-checks/code-smells-naming-comments-ai.md](../../../../research_notes/growth-checks/code-smells-naming-comments-ai.md)
