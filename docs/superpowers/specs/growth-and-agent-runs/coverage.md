# Coverage: every request and finding, and where it lives

Each owner request from the 2026-11-23 planning session, and each problem or idea the research turned up, maps to a component and a plan task. Items with no task are on the **Later** list or the **Not covered** list, with the reason. Component numbers are those in [README.md](README.md).

The overnight build of 2026-11-23 to 24 changed some rows. Plans 3b, 4 and plan 6's lints are now built, plan 5 is built and in review, and the config-repo proposals, the sprawl audit and the rollout plan are written. Those rows name the new branch commits and files; nothing proposed for the owner has been applied. The follow-ups and their codes are in [decisions.md](decisions.md).

## Owner requests

| # | Request | Component | Plan and task |
|---|---|---|---|
| 1 | Deterministic checkers and skills that raise alarms and correct agent designs that get out of control | all | all |
| 2 | Proper measurement, such as cyclomatic complexity | 1, 2 | plan 1 Task 3; plan 1b Tasks 2, 5 |
| 3 | Use agent-plugins and shared-devtools | 1, 8 | plan 1 Task 1, plan 2 Task 2: the plugins go in agent-plugins; shared-devtools only pins releases |
| 4 | Modules that take on new responsibilities must get refactored | 3 | plan 3 Tasks 1–6; first sprawl audit on copies of book-workbench and omarchy-auth-prompts, `research_notes/growth-checks/sprawl-audit-2026-11-24.md` (R3) |
| 5 | When to split repos and move reusable modules into a library | 5 | plan 4 Tasks 4–6: built on `portfolio-scan`; first read-only run in `research_notes/growth-checks/portfolio-first-run.md` (C1, overnight) |
| 6 | "Repo" includes a monorepo holding library modules | 5 | plan 4 Task 4: promote to a package inside the repo |
| 7 | Scan for existing libraries; fork one, or extract part of one | 6, 10 | plan 5 Tasks 2, 4: built on `portfolio-scan`, in whole-branch review (C2, overnight); plan 6 Task 3 (scope-budget) |
| 8 | Fork, vendor or clean-room, depending on the license | 6 | plan 5 Tasks 3, 6: license check and clean-room skill built (`633a046`, `bea8fb5`); qlty attestation in `research_notes/growth-checks/qlty-cleanroom-check.md` (C2, overnight) |
| 9 | Use existing AST tools instead of writing our own | 1, 3 | plan 1 Tasks 3–5; plan 3 Task 2 |
| 10 | Other existing tooling; published architecture skills | 1, 10 | README "Shared conventions"; plan 6 Tasks 3–6 |
| 11 | Use qlty's docs for a clean-room version | 2, 6 | plan 1b; plan 5 Task 6 |
| 12 | Build the checks into the application's build and check, not only hooks | 1 | plan 1 Tasks 8, 9: `growth` recipe and prek entry; the hook runs the recipe |
| 13 | Smells from naming conventions, comments and docstrings | 2 | plan 1b Tasks 1–4 |
| 14 | Architecture smells | 4 | plan 3b: built and piloted, growth-checks `c9028fc`..`c2d7a6a`; report `/mnt/scratch/growth-checks-pilot/plan-3b-pilot.md` (A1) |
| 15 | Tooling for readable code that still performs | 7 | plan 7 |
| 16 | Session limits must not break long-running processes and workflows | 8 | plan 2: run-based limits, adoption, pause instead of kill; which rules to enforce first is proposed in `research_notes/growth-checks/agent-runs-enforcement-proposal.md` (R2) |
| 17 | Learn from AI-DLC and similar efforts | 9, 10 | plan 2b Task 1 (units, approval, skeleton); plan 6 Task 1 (plan lint, built: growth-checks `0da6eeb`, A2) |
| 18 | A budget can be just hours, with a helper skill that writes the declaration | 8 | plan 2 Tasks 2, 6 (`declare-run`) |
| 19 | Orchestrate multiple sessions, cross-workspace agents and worktree agents | 9 | plan 2b Tasks 2–5 |
| 20 | Declared runs as short as 1 hour | 8 | plan 2 Task 2, `test_1h_run` |
| 21 | Break the design into components and keep everything captured | all | this folder; how to merge, release and enable it all is in [rollout-plan.md](rollout-plan.md) (R4) |
| 22 | Carry the evidence-guided writing work into agentic-building, keep the checker advisory and apart from code gates (decision 20) | 11 | plan 11 Tasks 1–7; `references/checking-writing.md` |

## Problems found in the two repos and the audits

| Finding | Component | Plan and task |
|---|---|---|
| A 300k-line broker that went past its goal | 1, 10 | plan 1 module budgets; plan 6 complexity budget |
| A 22k-line upgrader that was rejected but kept | 1, 10 | plan 1 Task 6 `[[rejected]]`; plan 6 Task 2 ADR lint |
| Local `pkexec-queued` depends on the broker | 1, 3 | plan 1 module-edge ratchet; plan 3 charter consumers |
| `pam_rssh` would have covered much of the broker | 6, 10 | plan 5 Task 4; plan 6 Task 3 |
| Two hand-written JSON parsers; six copies of `wait_for_descriptor` | 1, 6 | plan 1 Task 4 (copies); plan 5 Task 1 (reimplementation) |
| 1,653 functions over cyclomatic complexity 10 | 1, 2 | plan 1 Task 3; plan 1b |
| 8.19% duplicated lines | 1 | plan 1 Task 4 |
| 162 imports between modules | 1, 3 | plan 1 Task 5; plan 3 |
| An 8,000-line component; flat folders of 31 files | 1, 3 | plan 1 large-file warning; plan 3 prefix groups |
| 1,173 subagents, 11,986 gate reruns, a 31-hour goal | 8 | plan 2 Task 4: progress rules and a replay test |
| 25% of time spent rereading huge files | 8 | plan 2: observe-only reread signal |
| No AGENTS.md; pytest with no timeout, which hangs | 1 | plan 1 Task 6 hygiene |
| 108 unpushed commits | 1 | plan 1 Task 6 hygiene |
| Four handoffs that contradict each other | — | Not covered: docgraph's handoff tools already handle this |
| Churn from hash-pin lock files | — | Not covered: follows the owner's rule to prove things before pinning hashes |
| The preview hashes the 744 MiB title folder on every request | 7 | plan 7 Tasks 3, 4: work-budget test and bytes budget |
| A 744 MiB title folder | 7 | plan 7 `bytes` budget |
| 90 GiB of scratch, with no cleanup | README | Proposal for main's config repo, drafted and not applied: `research_notes/growth-checks/config-proposals/scratch-age-rule.md` and `nightly-duc-index.md` (R5) |
| HTML and PDF read their inputs in different ways | 4 | plan 3b repeated literals: partial. A shared resolved-input contract is a design decision for book-workbench, not a check. |
| Atomic-write, JSON and hash helpers rewritten in 15–25 repos | 5, 6 | plan 4 Task 3: the first run confirms them, `portfolio-first-run.md`; plan 5 Task 1: built (`fddbd88`) |
| se-llm-skills still holds 57k lines that moved to se-llm | 5 | plan 4 Task 2 stale copy: confirmed by the first run, `portfolio-first-run.md` |
| knowledge-semantic and the YubiKey scripts copied into two repos | 5 | plan 4 Task 2: drift alert and watching; the first run confirms the knowledge-semantic copy, `portfolio-first-run.md` |
| Links between repos through `sys.path` and symlinks | 5 | plan 4 Task 5: partial in the first run; it finds part of the links into local-generation-services and misses vid-invocation's and face-photo-fit's imports, `portfolio-first-run.md` |
| `review-policy.json` allows 2 reviewers, and nothing enforces it | 8 | Later: a cap on reviewers per run |
| Codex has no goal budget | README | Proposal for main's config repo, drafted and not applied: `research_notes/growth-checks/config-proposals/codex-goal-budget.md`; advisory, not a hard stop (R5) |

## Research ideas

| Idea | Component | Plan and task, or status |
|---|---|---|
| Ratchet baselines that only shrink | 1 | plan 1 Task 7 |
| Limit growth, not size, so files aren't split by line count | 1 | plan 1 |
| Rules work as prohibitions backed by checks | all, 10 | plan 6 skills |
| Spec Kit gates: 3 or fewer projects, complexity tracking | 10 | plan 6 Task 1: plan lint built (A2) |
| Deletion test; hotspot targeting; "one adapter is a hypothetical seam" | 10 | plan 6 Task 6 |
| ADR lifecycle | 10 | plan 6 Tasks 2, 4: decision-record lint built, growth-checks `b22e8f1` (A2) |
| Designite feature concentration (clusters) | 3 | plan 3 Task 3 |
| Mo/Cai/Kazman unstable interface and crossing | 4 | plan 3b Task 3 |
| HIST divergent change | 4 | plan 3b Task 3 |
| Ousterhout's pass-through and information leakage | 4 | plan 3b Tasks 2, 4 |
| Martin's package principles | 5 | plan 4 Task 4 |
| Rule of three | 5 | plan 4 Tasks 2, 3 |
| Co-change split rule | 5 | plan 4 Task 5 |
| Library search through deps.dev and Scorecard | 6 | plan 5 Task 4: `growth-check library-search` built (`de77bfa`); one live search, "retry backoff", returned 5 candidates (C2, overnight) |
| License table and clean-room procedure | 6 | plan 5 Tasks 3, 6 |
| Weekly ScanCode and osv-scanner runs | 6 | plan 5 Task 5: built (`9cc3c22`, `ab6bb60`); osv-scanner runs offline, and was not installed when Task 5 was built |
| Stuck detection in the style of OpenHands | 8 | plan 2 Task 4 |
| Gate failure signatures | 8 | plan 2 Task 4 |
| Run contracts that pause and notify | 8 | plan 2 Tasks 4, 5 |
| Adopting existing long runs (overnight, goals, loops) | 8 | plan 2 Task 3 |
| AI-DLC units of work and approval gate | 9 | plan 2b Task 1 |
| Walking skeleton | 9 | plan 2b Task 1 |
| A feature list where only the status may change | 9 | plan 2b Task 1 |
| No `[NEEDS CLARIFICATION]` markers left | 10 | plan 6 Task 1 |
| ExecPlan sections | 10 | plan 6 Task 1 |
| Leases and claims | 9 | plan 2b Task 2 |
| Integrator merge queue | 9 | plan 2b Task 4 |
| 3–5 workers | 9 | plan 2b: `max_workers` 4 |
| Drain and fleet stop | 9 | plan 2b Task 5 |
| git-sizer | 5 | plan 4 Task 5: runs through `mise x aqua:github/git-sizer@1.5.0` (`857651a`); the first run measured 101 repos |
| systemd-tmpfiles, duc | README | proposals for main's config repo, drafted and not applied: `research_notes/growth-checks/config-proposals/` (R5) |
| prek | 1 | plan 1 Task 8 prints a prek entry |

## Later

These were cut so the plans don't build more than they need. Each waits for evidence from the pilot.

| Item | Component | Why it waits |
|---|---|---|
| Lying getters and predicates; mocking the unit under test | 2 | Many false positives in Rust and in idiomatic patching |
| Shared lint thresholds in the language baselines (ruff C901 and PLR09, ESLint `complexity`, clippy `cognitive_complexity`) | 2 | Changes every repo at once |
| Process graph: cycles between daemons, shared state files | 4 | Paths built at runtime make it guesswork |
| Ambiguous interfaces; ratchets on config, env-var and flag reads | 4 | Not proven |
| hadolint, squawk, syncpack | 4 | Only a few repos have those files |
| Merge-back proposals; the wrong-abstraction rule | 5 | No pilot evidence yet |
| Fork drift | 6 | No forks in use yet |
| Fan-out and call depth; allocation and bundle budgets | 7 | Least proven; they fit the existing budget kinds if needed |
| A cap on reviewer subagents per run | 8 | Needs data from run events first |
| Trials of CodeScene MCP and fallow | 1 | Paid, or still young |
| gitleaks, cargo-deny, pytest-testmon | 1 | Useful additions, but not about growth; propose them separately |
| The checker's corpus false positives, 3 partly covered templates, optional NLP measures | 11 | Backlog of the checker; plan 11 wires and measures what exists first. Overnight, its 14 unresolved Git-shaped strings were settled: 6 are no longer flagged and 8 are marked as real commits in other repos. Its findings on the pdomain repos fell from 3,876 to 2,099 (R1) |
| Rollout of the edit-for-readability wiring | 11 | Needs plan 11's reader check and the owner's decision; the rollout plan lists the merge as an owner decision |

## Not covered, on purpose

- **Readability scores from a model.** Not deterministic; LLM scorers rate code as more readable than people do.
- **Wall-clock gates.** Too noisy; time only warns.
- **Automatic splits, forks or extractions.** Proposals only.
- **The qlty binary.** Waits for the owner's ruling on its license.
