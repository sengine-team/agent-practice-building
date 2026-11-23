# Readability and performance checks

Researched on 2026-11-23 by one web subagent. Some details the agent recalled rather than checked, and these are marked "unverified".

## The answer: gate on deterministic counts, never on readability scores or wall-clock time

**No readability model is fit to gate code.**

- **The research models are Java only.** Buse & Weimer (2010), Posnett (2011) and Scalabrino (2018) ship together as one research jar (https://dibt.unimol.it/report/readability/, wrapped by CoRed). It has no license and was last updated in 2021.
- **LLM scorers are not deterministic.** CoReEval (arXiv 2510.16579) ran 1.4M evaluations. LLMs rated 65% of snippets readable where humans rated 44%.
- **Agent edits for readability can backfire.** Agent commits made "for readability" often worsened standard quality metrics (arXiv 2603.13723).
- **Cognitive complexity only weakly tracks understanding.** It correlates modestly with how well people understood code (Muñoz Barón et al., ESEM 2020). Lavazza et al. (JSS 2022) found it no better than older metrics.
- **Halstead and the maintainability index add nothing.** They overlap with the checks we already plan.

**Performance should be ratcheted on counts.** Instruction counts, allocation counts, query counts, bytes read and bundle bytes are stable enough to ratchet. Wall-clock time is too noisy to fail a check, so it only warns.

## Readability checks that are deterministic

| Check | Tool or command | Rule |
|---|---|---|
| Diff size | `git diff --shortstat base...HEAD`, excluding lock files and generated files | Warn above 400 changed lines or 20 files; fail above 1,000 lines |
| Nesting and guard clauses | ruff `PLR1702` (preview), `RET505`, `SIM102`; ESLint `max-depth`, `no-else-return`; clippy `excessive_nesting`; clang-tidy `readability-else-after-return` | Ratchet the count per file |
| Formatting | `ruff format --check`, `ruff check --select I`, `biome ci`, `cargo fmt --check`, `clang-format --dry-run -Werror`, `shfmt -d` | Fail on any difference |
| Module purpose and docs | A README in each package whose first line is `Purpose:`; ruff `D1`; `#![warn(missing_docs)]`; typedoc `--treatValidationWarningsAsErrors` | Ratchet the count of undocumented items |
| Fan-out and call depth | `pyan3 --dot`, dependency-cruiser JSON | Ratchet the maximum fan-out and the depth from each entry point. Start as a warning, because this is the least proven check. |

**Where the diff thresholds come from:**

- **Google's small-CL guidance:** about 100 lines is reasonable and 1,000 is usually too large. 200 lines spread over 50 files is also too large. See https://google.github.io/eng-practices/review/developer/small-cls.html.
- **SmartBear's study of one Cisco team in 2006:** reviewers found fewer defects per line above 200 lines, and almost none above 400. Review worked best at under 300 lines an hour.

**Tools for following code:**

- pyan3 was revived in 2026. Its license is GPL-2.0 (unverified).
- dependency-cruiser and madge both output graphs.
- code2flow has been dormant since 2023.
- LikeC4 is active.
- CodeTour is an editor extension, not a check.
- mkdocstrings, typedoc and rustdoc can each fail a build on missing docs.

## Performance checks

| Check | Tool | Rule |
|---|---|---|
| Instruction counts | Gungraun (formerly iai-callgrind, v0.20) for Rust; `valgrind --tool=callgrind` on a fixed script for Python and C++ | Fail on +2% over the baseline |
| Allocations | pytest-memray `--fail-on-increase` and `limit_memory`; dhat-rs `total_blocks` assertions | Ratchet |
| Performance lints | ruff `PERF`, `FURB`, `ASYNC`; `clippy::perf`; clang-tidy `performance-*`; react-hooks v7 recommended, which now carries the React Compiler rules | Zero new findings |
| Query counts | `django_assert_max_num_queries`, or a SQLAlchemy `before_cursor_execute` counter; django-zeal or nplus1 in tests (nplusone is unmaintained) | Lower `n` as fixes land |
| Repeated work | A counter around `open`/`read` or the hash function in a test: at most one full hash per cache key across N requests; optionally a bytes-read budget, cross-checked with `strace -f -c` | This test would have caught the 744 MiB preview |
| Bundle size | size-limit with `.size-limit.json` | Lower the limit after each cut |
| Wall-clock time | `hyperfine --export-json`; pytest-benchmark `--benchmark-compare-fail=min:15%` | Warn only |

**CodSpeed:**

- Its CLI is open source, and it is free for private repos with up to 5 users.
- Comparing runs needs a login.
- Its simulation mode officially supports only Ubuntu and Debian.

**No tool finds repeated work statically.** A test that counts the work done is the only reliable check.

**Unverified:** asv's regression flag, pyan3's license, and the exact ruff rule ids `PLR1702` and `RET505`.
