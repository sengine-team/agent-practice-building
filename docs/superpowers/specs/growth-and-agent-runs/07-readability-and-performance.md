# Component 7: readability and performance budgets

**Job:** keep changes small enough to review, and make sure code doesn't get slower or heavier as agents simplify it. Budgets count stable things: instructions, queries, files read, bytes. Wall-clock time only warns.

**Plan:** [plan 7](../../plans/2026-11-23-readability-and-performance.md). **Plugin:** `growth-checks`. **Needs:** components 1, 3, 2 and 4.

## Readability

| Check | Rule |
|---|---|
| Diff size against the merge base | Warns above 400 changed lines or 20 files, and fails above 1,000 lines. Lock files, generated files and vendored files don't count. |
| Performance lints | ruff `PERF`, `FURB` and `ASYNC`, added as smells in component 2's catalogue. All warn. |

The language gates in agent-plugins already cover formatting, nesting depth and the Rust and C++ performance lints.

No published readability model is deterministic or covers our languages. So readability is enforced through the smells in components 2 and 4 and this diff limit, not through a score.

## Performance budgets

`[[perf]]` entries in `growth.toml` are run by `growth-check perf`. That command goes in the repo's `growth-perf` recipe and the weekly scan, not the Stop hook.

| Kind | Measures | Tolerance |
|---|---|---|
| `instructions` | callgrind total instructions for a command | 2% |
| `count` | the JSON counts a command prints: queries, hash calls, files read | 0% |
| `bytes` | the total size of some globs, for a bundle or a data folder such as a book title folder | 0% |
| `wall` | hyperfine mean time | warns only |

Budgets ratchet down. Raising one needs `accept` with a reason.

## The performance-budgets skill

It gives the agent two rules:

- Don't refactor code on a request path without a count or instruction budget.
- Don't add a cache without a test that counts the work done per cache key.

It also shows the work-budget test pattern, which would have caught the preview hashing the 744 MiB title folder on every request, and the query-count pattern.

## Later

- Fan-out and call-depth ratchets.
- Allocation budgets (pytest-memray, dhat-rs) and bundle budgets (size-limit). These fit the `count` and `bytes` kinds when needed.

## Research

[research_notes/growth-checks/readability-and-performance.md](../../../../research_notes/growth-checks/readability-and-performance.md)
