# Architecture and design smells to add

Researched on 2026-11-23 by one web subagent. Thresholds marked "proposal" have no published source.

## The answer: 14 additions, six aimed at agent leftovers

The six that target what agents leave behind are items 1–4, 8 and 9. Items 5–7 combine the import structure with git history. Items 10–14 use existing tools.

| # | Smell | Rule | Data | Threshold | False positives |
|---|---|---|---|---|---|
| 1 | A "v2" beside the old version | Sibling names that differ only by `_v2`, `new_`, `legacy`, `old_`, `_compat` or `2`, where both copies still have production callers | Import graph, git | Proposal: alive more than 30 days, or the old copy's callers not falling over 10 commits | Low–medium. Versioned public APIs are deliberate. |
| 2 | Shim and re-export modules never removed | 90% or more of statements are re-exports, or the module carries a "compat" or "deprecated" marker | ast-grep, import graph | 0 importers means delete it; otherwise a proposal on its age | Low, except deliberate public `__init__` and `index` files |
| 3 | Abstraction with one implementation | A Protocol, ABC, interface, trait or pure-virtual base with exactly 1 non-test implementer | ast-grep | Exactly 1. PyExamine's "fewer than 4" is too aggressive. | Medium. Allow declared seams. |
| 4 | Pass-through method or middle-man class | A body that is one call forwarding the same arguments; a class where more than 50% of methods only delegate | ast-grep | Class ratio 0.5 (PyExamine) | Medium. Facades and decorators do this on purpose. |
| 5 | Unstable interface | A file with more than 10 structural dependents, more than 10 of which changed with it more than 2 times | Import graph plus git | Mo, Cai and Kazman, TSE 2019 | Low–medium |
| 6 | Crossing | A file with fan-in and fan-out both above 4, counting only dependencies that changed with it more than 2 times | Import graph plus git | TSE 2019 | Low |
| 7 | Divergent change and shotgun surgery | A file whose commits form 3 or more separate change clusters; a change that pulls in 3 or more other classes | git | 3 (HIST, ASE 2013 and TSE 2015); static detectors missed 93–100% of these | Medium on short histories |
| 8 | One decision repeated in many places | The same path, port, socket name, env-var name, file-format key or magic string written as a literal in 2 or more modules or processes | ast-grep | Proposal: 2 or more | Medium. Needs an allowlist. |
| 9 | Process-level smells | A graph built from subprocess calls, URLs and sockets, and systemd `ExecStart` lines, checked for: cycles between processes; 2 or more processes writing the same state file; components joined both by an import and by a subprocess or event channel | ast-grep, unit files | Any. Taibi rates hardcoded endpoints at a median harm of 8 out of 10, and shared persistence at 6–6.5. | Medium. Runtime-built paths are guessed. |
| 10 | Ambiguous interface | A public entry that takes `dict`, `Any`, `**kwargs`, `unknown` or JSON, then branches on a string key | ast-grep | Proposal: none | Medium. Declared routers are allowed. |
| 11 | Public API breaks | Detected by `griffe check` (Python), cargo-semver-checks, api-extractor, `buf breaking`, oasdiff and Spectral | Tools | Any break without a version bump in a package that others consume | Low |
| 12 | Dead code at module level | knip, vulture, deptry, cargo-machete, dependency-cruiser orphans; Piranha for stale feature flags | Tools | Ratchet the count | Medium for dynamic entry points |
| 13 | Async and concurrency | ruff `ASYNC`, clippy `await_holding_lock`, typescript-eslint `no-floating-promises` | Tools | Any | Low |
| 14 | Config, flag and build sprawl | Ratchet the env vars, CLI flags and config keys each module reads; flag toggles used in only one branch. Lint with hadolint, GLITCH, squawk, and syncpack or sherif. | ast-grep, tools | Ratchet | Low–medium |

## Smells we have already, or that aren't worth adding

- **Concern overload:** it is built on topic models that later work found to be flawed.
- **Arcan's unstable dependency:** the published rule is above 30% unstable dependencies, and our check on stable dependencies covers it.
- **Hub-like dependencies and cycles:** we have these.
- **Modularity violations:** our co-change check covers them.
- **Feature envy, data clumps, message chains, refused bequest:** these work at class level and are rare in our languages.

## How strong the evidence is

Peer-reviewed evidence on agent-specific smells is thin and correlational:

- **GitClear:** cloned lines rose from 8.3% to 12.3%, refactoring fell below 10%, and function connectivity fell by 35%.
- **Two arXiv studies of pull requests written by agents** (2607.21832 and 2601.20109) report redundant code and churn.
- **The practitioner essay "Agentic drift"** describes the same idea being implemented more than once.

## Sources

- Mo, Cai and Kazman, TSE 2019: https://www.cs.drexel.edu/~yc349/papers/2019/tse2019.pdf
- HIST: https://fpalomba.github.io/pdf/Journals/J1.pdf
- Taibi's microservice smell taxonomy: https://arxiv.org/pdf/1908.04101
- Ousterhout's red flags: https://yingang.github.io/aposd2e-zh/en/summary.html
- PyExamine: https://github.com/KarthikShivasankar/python_smells_detector
- Sharma's configuration smells: https://www.tusharma.in/preprints/ConfigurationSmells_preprint.pdf
- GLITCH: https://github.com/sr-lab/GLITCH
- Mneme on legacy copying: https://mnemehq.com/insights/why-ai-coding-agents-copy-legacy-architecture/
- griffe: https://mkdocstrings.github.io/griffe/guide/users/checking/
- `buf breaking`: https://buf.build/docs/breaking/usage/
