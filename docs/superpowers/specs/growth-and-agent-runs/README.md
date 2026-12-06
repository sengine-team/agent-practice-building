# Checks that keep agent-built code and agent runs under control

Status: draft for owner review, 2026-11-23. This folder replaces the single spec `2026-11-23-growth-and-agent-runs-design.md`.

The work is split into fifteen components. Each has its own spec here and its own implementation plan. [coverage.md](coverage.md) maps every request and research finding to a component and a plan task, or to the "later" list, so nothing is lost.

The owner's decisions and the follow-ups they create are in [decisions.md](decisions.md).

## Components

Two plugins, `growth-checks` and `agent-runs`, ship eight of the components. The planning component lives in the skill plugins, and the code-smells component is part of `growth-checks`.

| # | Component | Question it answers | Plugin | Spec | Plan | Runs |
|---|---|---|---|---|---|---|
| 1 | Growth-check core | Has code become too complex, copied, coupled across modules, or over its module's budget? | growth-checks | [01](01-growth-check-core.md) | [plan 1](../../plans/2026-11-23-growth-checks.md) | every check |
| 2 | Code smells | Does code show the smells agents leave: swallowed errors, placeholders, narrating comments, weak tests, vague names? | growth-checks | [02](02-code-smells.md) | [plan 1b](../../plans/2026-11-23-code-smells.md) | every check; ESLint in full |
| 3 | Module scope | Has a module taken on a second job and become due for a refactor? | growth-checks | [03](03-module-scope.md) | [plan 3](../../plans/2026-11-23-module-scope.md) | every check; co-change in full |
| 4 | Architecture smells | Are there half-finished migrations, dead shims, one-implementation abstractions, API breaks or dead code? | growth-checks | [04](04-architecture-smells.md) | [plan 3b](../../plans/2026-11-23-architecture-smells.md) | every check; tools and history in full |
| 5 | Portfolio: packages, libraries, repos | Should a module become a package or a shared library? Should a repo split? Are repos linked without saying so? | growth-checks | [05](05-portfolio.md) | [plan 4](../../plans/2026-11-23-portfolio-scan.md) | weekly |
| 6 | Reuse and licenses | Does a library already do this? Depend, fork, vendor part, or rewrite clean-room? | growth-checks | [06](06-reuse-and-licenses.md) | [plan 5](../../plans/2026-11-23-reuse-and-licenses.md) | every check; license and search on demand or weekly |
| 7 | Readability and performance budgets | Is the change reviewable? Did it get slower, or did a folder grow? | growth-checks | [07](07-readability-and-performance.md) | [plan 7](../../plans/2026-11-23-readability-and-performance.md) | every check; budgets in `growth-perf` |
| 8 | Agent runs | Is a run still making progress? Is undeclared work looping or left unattended? | agent-runs | [08](08-agent-runs.md) | [plan 2](../../plans/2026-11-23-agent-runs.md) | agent hooks |
| 9 | Parallel runs | Can several sessions and worktrees work on one plan without colliding? | agent-runs | [09](09-parallel-runs.md) | [plan 2b](../../plans/2026-11-23-agent-runs-parallel.md) | agent hooks and `agent-runs` |
| 10 | Planning gates and skills | Before code exists: is the plan inside budget, searched for libraries, decided, split into units? | agentic-design, agent-workflows, growth-checks lint | [10](10-planning-gates-and-skills.md) | [plan 6](../../plans/2026-11-23-planning-gates-and-skills.md) | planning time and every check |
| 11 | Evidence-guided writing | Did a prose edit keep its protected text, and did the editor get evidence instead of orders? | writing-docs | [11](11-evidence-guided-writing.md) | [plan 11](../../plans/2026-11-23-evidence-guided-writing.md) | when a document is edited; never a code gate |
| 12 | Boundary rules | Does each import stay inside what the module's charter allows, in Python, TypeScript, Rust and shell? | sprawl | [12](12-boundary-rules.md) | [plan 12](../../plans/2026-11-24-boundary-rules.md) | every check; native rule tools in full |
| 13 | Moves and safety nets | Can code move to another module by command, with proof that behaviour didn't change? | sprawl | [13](13-moves-and-safety-nets.md) | [plan 13](../../plans/2026-11-24-moves-and-safety-nets.md) | `sprawl move` and `sprawl prove`, on demand |
| 14 | Staged refactor plans | Is a large refactor or redesign moving, step by step, with a count that falls? | sprawl, agent-runs | [14](14-staged-refactor-plans.md) | [plan 14](../../plans/2026-11-24-staged-refactor-plans.md) | every check; fan-out in agent hooks |
| 15 | Design and repo map | Did each design step leave a file a check verifies, and is the repo map current? | sprawl | [15](15-design-and-repo-map.md) | [plan 15](../../plans/2026-11-24-design-and-repo-map.md) | every check; design files in full |

**Build order.** Components 1 → 3 → 2 → 4 → 5 → 6 → 10 → 7 go one after another, because they all edit `growth-check`'s core files. Components 8 and 9 go in a separate worktree, in parallel. Component 9 needs component 1 merged first, for module names. Component 11 is lane C's, in its own worktree. It shares no code with the others. Components 12 to 15 are built after the merge into master, under the `sprawl` name (decisions 42 to 44). Component 12 comes first, because it adds the charter fields and the shell scanner the others read. Component 14 uses component 13's move command, so 13 comes before 14. Component 15 needs only 12, and can run beside 13 and 14.

## Why

Agents grew two repos without anyone noticing.

| | omarchy-auth-prompts | book-workbench |
|---|---|---|
| Size | 268k tracked code lines, about 300k of it the remote broker | 171k lines; one 8,000-line component |
| Rejected code still present | about 22k lines of upgrader | none |
| Coupling | local `pkexec-queued` depends on the broker | 162 imports between modules, now 22 |
| Complex functions | 1,653 over cyclomatic 10 | 617 over 10 |
| Duplicated lines | 8.19% | 4.79% |
| Agent effort | 1,173 subagents, 11,986 gate reruns, a 31-hour `/goal` | a 3 h 48 min overnight run |
| Disk | none measured | a 744 MiB title folder, 90 GiB of scratch |

Across the owner's repos, the same few helpers are rewritten again and again: atomic writes 64 times in 18 repos, JSON read and write 180 times in 25 repos, file hashing 67 times in 15 repos. Nothing measured any of this.

## Design rules that apply to every component

1. **Every rule is a check, not prose.** In more than 5,000 Claude Code runs, only prohibitions helped. Each check fails with a message that says how to fix the problem or what the owner must decide.
2. **Limit growth, not size.** Gates use measures that splitting a file can't hide: lines per module, imports between modules, copied blocks, and complex functions tracked across moves.
3. **The baseline only drops.** Raising a limit needs `accept` with a reason of at least five words. Every config or baseline change is shown to the owner.
4. **Budgets and charters belong to the owner.** `init` proposes them, and the owner sets them.
5. **Observe first.** Every signal starts as a warning. The owner promotes a signal to `fail` after seeing pilot counts.
6. **Proposals never act.** Splits, extractions, forks and clean-room rewrites are proposals for the owner.
7. **Reuse existing tools; write only glue.** Parsing comes from grimp, dependency-cruiser, ast-grep, ctags, lizard, jscpd and ruff.
8. **Checks live in each repo's check process.** Hooks only trigger them, so they apply whoever edits: the owner, any agent, any machine. The LLM writes charters and judges proposals. It never decides whether a check passed.

## Shared conventions

These are built once in component 1. Every other component uses them.

- **Sources and sections.** A source measures one thing and is either `fast` or `full`. A section is a ratcheted list in the baseline. Its identities have the form `path::name`, with an optional `#subkey`.
- **Fast and full.** `check` runs fast sources in under 20 s, and is used by the Stop hook and pre-commit. `check --full` adds the slow sources. Sources run in parallel with their own time limits, and a slow source is reported as unavailable.
- **One ast-grep scan per check.** One `sgconfig.yml` lists every rule folder.
- **Suppression comments don't hide findings.** Linters run with suppressions ignored, and the comments themselves count as a smell.
- **Config changes are visible.** Any changed key in `growth.toml`, and any new or raised baseline entry, gives a `config-change` warning.

## Where the checks run

| When | What | Triggered by |
|---|---|---|
| Every check, under 20 s | fast sources of components 1–4, 6, 7, and the plan lint from 10 | the repo's `growth` recipe from `just check`, prek pre-commit, the agent Stop hook, agent-verify |
| Full check | slow sources: ESLint, knip, vulture, deptry, griffe, history signals, license inventory | `check --full`, the repo's `growth-full` recipe, the weekly scan |
| Weekly | component 5 and the weekly parts of component 6 | a user timer, proposed to main's config repo |
| During a run | components 8 and 9 | agent hooks and the `agent-runs` command |
| Planning | component 10 | skills and the plan lint |

## Changes proposed for main's config repo

These are not edits:

- a systemd-tmpfiles age rule for agent folders under `/mnt/scratch`
- a nightly duc index
- a Codex `goals.max_goal_token_budget`
- user timers for the weekly portfolio scan

## Non-goals

- No hard cap on file length.
- No automatic code rewrites. "Autocorrect" means denying a call, pausing a run, or blocking a stop until the agent fixes the problem or records a reason.
- No automatic splits, extractions or forks.
- No commercial services.
- No qlty binary until the owner rules on its license.
- No hash pinning until the proofs work.
- No edits to shared tool config in these plans.
- No function complexity for QML or Bash; no maintained tool measures it.

## Defaults the build starts with

On 2026-11-23 the owner said to continue the build. Questions 1–4 below start with the recommended answers. Every check ships in observe mode, and the plugins are not installed by default, so any of these can change later without rework.

- **Names:** `growth-checks` and `agent-runs`.
- **Limits:** the run limits and code thresholds as listed below.
- **Pilots:** book-workbench and omarchy-auth-prompts, measured only on throwaway copies.

Question 5 is settled. On 2026-11-23 the owner ruled that the qlty binary is never used: everything qlty-like is built clean-room from its documentation, as plan 1b does. Question 6 is settled too. On 2026-11-23 the owner approved library-search network calls to crates.io, npm, ecosyste.ms, deps.dev and GitHub, using generic terms only, as plan 5 describes.

## Open questions for the owner

1. **Plugin names.** `growth-checks` for code and `agent-runs` for runs. Skills go into agentic-design and agent-workflows.
2. **Run limits.**
   - Pause after 45 minutes or 20 agents without progress.
   - 60 agents per declared hour.
   - Undeclared sessions pause after 120 minutes without you, or after 400 subagents.
   - 4 parallel workers.
3. **Code thresholds.**
   - Cyclomatic complexity 15.
   - A module refactor score of 3.
   - Library proposals after 4 weekly snapshots; split proposals after 8.
4. **Pilot repos.** book-workbench and omarchy-auth-prompts, both in observe mode. You set budgets and charters after `growth-check init`.
5. **qlty.** Settled: no qlty binary; clean-room only.
6. **Library search.** Settled: approved, with generic terms only.

## Research

All notes are in `research_notes/growth-checks`.

| Note | Covers |
|---|---|
| [research_notes/growth-checks/tools-and-limits.md](../../../../research_notes/growth-checks/tools-and-limits.md) | complexity and duplication tools; ratchets; agent hooks |
| [research_notes/growth-checks/baseline.md](../../../../research_notes/growth-checks/baseline.md) | measurements of the two repos |
| [research_notes/growth-checks/existing-tools-and-skills.md](../../../../research_notes/growth-checks/existing-tools-and-skills.md) | parsers we reuse; other tools; published architecture skills |
| [research_notes/growth-checks/modules-packages-reuse.md](../../../../research_notes/growth-checks/modules-packages-reuse.md) | module scope; extraction; repo splits; reuse; licenses |
| [research_notes/growth-checks/crossrepo-scan.md](../../../../research_notes/growth-checks/crossrepo-scan.md) | code shared between the owner's repos |
| [research_notes/growth-checks/qlty-cleanroom-spec.md](../../../../research_notes/growth-checks/qlty-cleanroom-spec.md) | qlty's maintainability checks, written from its public docs |
| [research_notes/growth-checks/code-smells-naming-comments-ai.md](../../../../research_notes/growth-checks/code-smells-naming-comments-ai.md) | naming, comment, docstring and agent-code smells |
| [research_notes/growth-checks/architecture-smells.md](../../../../research_notes/growth-checks/architecture-smells.md) | architecture and design smells |
| [research_notes/growth-checks/readability-and-performance.md](../../../../research_notes/growth-checks/readability-and-performance.md) | readability checks; performance budgets |
| [research_notes/growth-checks/runs-lifecycles-parallel.md](../../../../research_notes/growth-checks/runs-lifecycles-parallel.md) | long runs; AI-DLC and similar; parallel agents; the owner's current setup |

### Live proofs and build reports

These record what the builds found when the plugins ran on real hosts.

| Note | Covers |
|---|---|
| [research_notes/growth-checks/host-hook-probe.md](../../../../research_notes/growth-checks/host-hook-probe.md) | how Claude, Codex and Grok hooks behave for agent-runs |
| [research_notes/growth-checks/agent-runs-proof.md](../../../../research_notes/growth-checks/agent-runs-proof.md) | agent-runs live proof on Claude, Codex and Grok |
| [research_notes/growth-checks/agent-runs-parallel-proof.md](../../../../research_notes/growth-checks/agent-runs-parallel-proof.md) | parallel runs proof on Claude and Codex |
| [research_notes/growth-checks/agent-runs-grok-proof.md](../../../../research_notes/growth-checks/agent-runs-grok-proof.md) | agent-runs in enforce mode on Grok |
| [research_notes/growth-checks/dogfood-1.md](../../../../research_notes/growth-checks/dogfood-1.md) | first run of growth-check on its own code |
| [research_notes/growth-checks/f6-stop-hooks.md](../../../../research_notes/growth-checks/f6-stop-hooks.md) | growth-checks' Stop hook on Codex and Grok |
| [research_notes/growth-checks/lane-b-t1-f6-report.md](../../../../research_notes/growth-checks/lane-b-t1-f6-report.md) | lane B report on T1 and F6 |
| [research_notes/growth-checks/overnight-2026-11-24-report.md](../../../../research_notes/growth-checks/overnight-2026-11-24-report.md) | build report for the run of 2026-11-23 to 24 |
| [research_notes/growth-checks/config-proposals/README.md](../../../../research_notes/growth-checks/config-proposals/README.md) | proposed changes for main's config repo |

The follow-up plans from those proofs are [coordinator markers](../../plans/2026-11-24-coordinator-markers.md) and [Grok proof gaps](../../plans/2026-11-24-grok-proof-gaps.md).
