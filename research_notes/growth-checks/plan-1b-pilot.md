# Plan 1b pilot: code smells on the two clones and on our own plugins

Measured 2026-11-23 with growth-check on agent-plugins branch `growth-checks`. book-workbench ran at `7189b26`. omarchy-auth-prompts ran at `e3182d7`, which carries the pydoclint fix that clone needed. The self-run used `7476305`. All work was in throwaway clones under `/mnt/scratch/growth-checks-pilot/`, and nothing was pushed, merged to master or installed. Plan 1b Tasks 1 to 6 Step 5 are done, and so are D1 to D4. Work stopped here, as asked. D5 is unblocked but waits for your go-ahead on the smell fixes below.

## The answer: the smells run well inside the hook budget, and three of them need tuning before any is set to fail

- **Speed.** A fast `check` takes 6.0 to 6.5 s on book-workbench and 5.5 to 6.0 s on omarchy-auth-prompts, so both fit plan 1's 30 s Stop-hook budget. `check --full`, which adds ESLint, takes 8.3 s on book-workbench.
- **First run.** `init` baselines every existing smell. The next `check` reports no smell finding.
- **Real bug found and fixed.** On omarchy-auth-prompts, `init` first refused to write anything. pydoclint ran under uv's default Python 3.13 and could not parse 33 files that use Python 3.14 syntax (`except A, B:` without parentheses). pydoclint now runs under the repo's `requires-python` minimum (commit `e3182d7`).
- **False positives.** I read samples of each smell by hand. Swallowed exceptions, deep nesting and the function smells were real. Hedging comments, placeholders in test files, and numbered and vague names in C++ and protocol code were mostly not. Fixes are proposed below. Every smell is still a `warn`, so nothing blocks today.

## The five most common smells in each repo

Counts are places, from `growth-check measure --json` straight after `init`.

| book-workbench | Places | omarchy-auth-prompts | Places |
|---|---|---|---|
| file complexity | 199 | complex boolean | 873 |
| cognitive complexity | 156 | too many returns | 442 |
| too many parameters | 155 | too many parameters | 245 |
| complex boolean | 86 | cognitive complexity | 229 |
| too many returns | 75 | file complexity | 225 |

The other smells, book-workbench first and then omarchy-auth-prompts:

| Smell | book-workbench | omarchy-auth-prompts |
|---|---|---|
| swallowed exception | 25 | 70 |
| `\|\| true` in Bash | 0 | 64 |
| suppression comment | 0 | 28 |
| deep nesting | 2 | 26 |
| numbered name | 0 | 22 |
| placeholder | 7 | 10 |
| test without assertion | 7 | 10 |
| commented-out code | 0 | 9 |
| vague name | 1 | 9 |
| hedging comment | 0 | 7 |
| docstring disagrees with signature | 2 | 0 |
| changelog, narrating comment; skipped test; TODO without owner | 0 | 0 |

book-workbench's zeros for suppressions and TODOs are real. A search of its code finds no `noqa`, `type: ignore`, `eslint-disable` or TODO outside its agent docs.

## Runtime of each source

Fast `check --verbose`. The figures are from the first of three runs, and the three agree within 0.5 s.

| Source | book-workbench | omarchy-auth-prompts |
|---|---|---|
| smells-python (ruff, pydoclint, complexipy) | 5.82 s | 5.47 s |
| smells-astgrep | 3.41 s | 4.04 s |
| smells-functions (lizard) | 2.68 s | 2.24 s |
| smells-ts (ESLint, `--full` only) | 8.09 s | not run, no TS |
| scope | 5.82 s | 1.49 s |
| graph | 3.81 s | 0.03 s |
| lizard | 2.66 s | 2.22 s |
| jscpd | 1.88 s | 1.46 s |
| astgrep | 1.01 s | 1.37 s |

Sources run in parallel, so the wall time is close to the slowest source rather than the sum. `init` took 10.1 s on book-workbench and 6.0 s on omarchy-auth-prompts, with warm tool caches.

## What I read by hand, and the fixes I recommend before any smell is set to fail

- **Hedging comment.** I read 3 of omarchy-auth-prompts' 7 places, and all 3 were false. Each used "temporary" in a factual sense: "temporary test trees", "temporary state logging", "temporary mux name". Recommend dropping `temporar(y|ily)` from the hedging pattern.
- **Placeholder in test files.** 12 of the 17 places are in test files: book-workbench's 7 and 5 of omarchy-auth-prompts' 10. The ones I read were test doubles, such as `def serve(_sock, _config): pass` in book-workbench `tests/test_cli.py`. Recommend that placeholder not count in test files.
- **Numbered name.** omarchy-auth-prompts' 22 places are mostly versioned protocol functions such as `encode_challenge_v2` and `invocation_digest_v1`, which are deliberate. Two are a helper named `_fixed`, where the whole name is the suffix. Recommend leaving `_v\d+` out when a sibling with another version number exists, and never matching a name that is only the suffix.
- **Vague name.** All 9 omarchy-auth-prompts places are C++ methods named `handle` or `process` that implement a controller interface. The `@override` skip only exists for Python and TypeScript. Recommend skipping C++ methods marked `override`, and methods in general.
- **Test without assertion.** About half are real. One test only imports modules, which is a smoke test. Three book-workbench tests hand their checks to an `exercise_*` helper in another file. Keep the rule as is, and let owners `accept` the delegating ones.
- **Swallowed exception.** Real. These are broad `except Exception:` blocks that return a fallback, which the spec counts as overly broad.
- **Identities in test files are `<path>::<module>`,** because lizard reads only source files. A count still rises when a test smell is added, but the finding cannot name the test.

## Our own plugins (the standing step, D6)

I ran `init --paths 'marketplace/plugins/growth-checks/**' 'marketplace/plugins/agent-runs/**'` on a scratch clone of the merged branch, then `check --full --verbose`. Full output is in `/mnt/scratch/growth-checks-pilot/self-xWdi/`.

- **Result.** `check --full`: 0 fail, 7 warn. Six warns are `no-charter`, because the owner has not written module jobs yet. One is `graph-coverage`: 4 loose scripts, the hook and tool entry points. Each source finished in 1.1 s or less.
- **Modules `init` proposed:** `tests`, `agent-runs-hooks`, `agent_runs`, `growth-checks-hooks`, `growth-checks-rules`, `growth_check`, `growth-checks-tools`, `unassigned`.
- **Functions over complexity 15.** growth-checks had 7, of which 3 were added in this plan. All 7 are now 15 or below (commit `7476305`), so growth-checks has none. The 9 left are all in agent-runs. E2 brought its five worst to 15 or below, and these are the next ones. The worst is `hosts.py::report_write_command` at 21. D5's baseline will hold them.
- **Copies.** There are two, and I am leaving both. One is the shared Grok installer, 61 lines, which is rendered from one template, as dogfood-1 noted. The other is the import block shared by `smells_python.py` and `smells_ts.py`, 18 lines. It holds no logic, and both modules need the same helpers.
- **Smells in growth-checks.** Every one is a `warn` and is in the baseline.
  - Function smells: cognitive complexity 11, file complexity 13, too many parameters 5, too many returns 2. I left these for a later pass, because none is over the complexity limit.
  - Swallowed exception 3. `hook.py::main` and `sources.py::_outcome` catch broadly on purpose: a hook must never crash the agent, and a failed source must be reported as unavailable. The third is the test fixture `tests/fixtures/smells_python_sample/a.py`, which holds smells deliberately.
  - Vague name 1: `hook.py::handle`, the hook's entry point.
  - Docstring mismatch 1: the same fixture.
  - Recommend that D5 lists `marketplace/plugins/growth-checks/tests/fixtures/**` under `[growth] generated`, so fixtures written to contain smells are not measured.

## Before D5: the gate and what it is waiting for

- **Merge.** Lane B's branch `agent-runs` at `87fb8fb` is merged into `growth-checks` as `7189b26` (decision 14). It merged without conflicts, and both lanes' registry entries are kept.
- **Gate after the merge.** `make gate` and `make plugin-check` pass. In the component tests, growth-checks gives 524 passed and agent-runs 530 passed. growth-checks now gives 533 passed at `7476305`.
- **Failures that are not from either lane.** None of these files was changed by either branch.
  - `scripts/tests/test_writing_shell_delivery.py`: 4 failures in writing-posix-shell, as lane B reported.
  - writing-typescript: 26 failures in its runtime examples. mise says corepack is not provided by the active node@26.13.1.
  - Repo-wide `ruff check`: 24 errors. 21 are in `docs/measurements/2026-10-19-writing-cpp-research/aggregate.py` and 3 are in writing-python's tests.
- **D5 can start.** E1 (`dffcc4e`) and E2 (`9749367`) are both in this branch through the merge, and D1 to D4 are done.
- **Two more things for D5:**
  - The hygiene check for a pytest timeout reads only the repo-root `pyproject.toml` and `pytest.ini`. growth-checks keeps its timeout in its own `pyproject.toml`, and agent-runs has its own too. At the agent-plugins root this check would fail. D5 must teach it to read the scoped plugins' config before setting it to `fail`.
  - The three false-positive fixes above should land before `smell-*` is set to `fail` in agent-plugins.

## Clone state and the handoff

- **omarchy-auth-prompts:** plan 3's config was removed (`4cd43a0`), then re-initialised with smells (`a6ca875`).
- **book-workbench:** plan 3's config was removed (`81f0910`), then re-initialised with smells. `git status` is clean in both clones.
- **Raw outputs:** `/mnt/scratch/growth-checks-pilot/plan1b/`.
- **Plan 1b Step 7.** Plan 5 Task 6 runs the clean-room comparison against qlty's source. No implementer opened qlty, AntiSlop, sloppylint or agent-slop-lint. Every rule was written from `qlty-cleanroom-spec.md` and `code-smells-naming-comments-ai.md`. The ledger records the deviations from those notes, each with a ruling: rulings 1b-N to 1b-Q for the patterns and 1b-U for the function smells.
