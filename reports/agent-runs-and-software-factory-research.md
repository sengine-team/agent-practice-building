---
kind: report
status: active
last_verified: 2026-12-02
---

# How agent-runs compares with the software factory research

agent-runs covers the middle of a software factory well, but not its two ends. It watches runs, pauses stuck ones, splits a plan across workers and merges their branches. Those parts match what the [software factory research](../research_notes/software-factories/README.md) of 2026-12-02 found elsewhere.

Nothing turns what the owner wants into work at the front. At the back, a run keeps its limits, sessions and a report, but no outcome, cost or list of commits. Most factories in the case studies that describe their intake start from a written request or seed, and several judge each run by its outcome and cost.

This report reads the agent-runs README and the `orchestrate-run` skill as they stood on agent-plugins `master` at `42316f9` on 2026-12-02. It sets each part of agent-runs beside the practice it matches, names the gap, and names the phase of the [roadmap](../docs/superpowers/plans/2026-12-02-what-to-build-next.md) that fixes it. The front end, turning wants into requests, has no phase yet. The [intake plan](../docs/superpowers/plans/2026-12-02-owner-intake-and-run-loop.md) adds one.

## agent-runs is factory harness, not agent harness

The boundary paper, [arXiv 2611.06946](https://arxiv.org/abs/2611.06946), sorts each mechanism into a layer. Its rule C2 puts a mechanism in the factory layer, above any one agent session, when it does one of three things:

- it coordinates two or more runs;
- it hands state to a later run;
- it is updated from other runs' outcomes.

agent-runs does all three. Its claims, ledger and merge queue coordinate workers. Its run record and report hand state to the next session. Under decision 32, the owner sets its rule modes after reading two weeks of other runs' would-pause events.

So agent-runs belongs with Symphony, Sortie, Gas Town and NEEDLE in the [orchestration notes](../research_notes/software-factories/orchestration-and-operations.md), not with in-session stuck detectors. The flaws that the [enforce readiness report](enforce-readiness-2026-12-01.md) found are therefore factory-layer control gaps too. They fall in two groups, and roadmap phase 2 fixes both:

- progress detection has four flaws, starting with reading only `HEAD`;
- `gate-rate` puts every worktree of a repository under one limit.

## Each part of agent-runs beside the research

| agent-runs part | What the research found | How close | Gap | Roadmap phase |
| --- | --- | --- | --- | --- |
| `declare.py`, `adopt.py`: a run has a deadline, an agent cap and stuck rules; loops, Codex goals and overnight contracts become runs | continuous-claude refuses to start without `--max-runs`, `--max-cost` or `--max-duration`. Claude's `--max-budget-usd` caps one headless run. | Close on time and agents | No cost cap | 4 |
| `progress.py`: progress is a new code commit or a new line in a progress file | Symphony judges a stall by elapsed time alone. | Partial | Four flaws: reads only `HEAD`; misses sessions started outside a repository; judges on data up to 30 seconds old; never credits a coordinator with its workers' commits. They explain 13 of the 34 false `no-progress` alarms. The other 21 came from work not yet committed, such as long test runs, and from waits of 45 minutes or more on a shared CI lock or on workers. Commits that touch only `docs/` never count as progress either. | 2 fixes the four flaws; the rest needs a new rule design |
| `decide.py`: `no-progress`, `gate-repeat`, `repeat-call`, `ping-pong`, `no-tool-turns` and seven more rules | OpenHands' StuckDetector matches repeated action and observation, repeated action and error, monologue, and alternating A and B. Stripe stops after two CI rounds. DoorDash stops after three rounds with no progress. | Close on patterns | Every rule is in observe mode. One hand reading of the 110 would-pause events from 2026-11-24 to 2026-12-01 found only 9 right pauses. The owner has not spot-checked that reading. | 2, then 4 |
| `gate-rate` | Fixed caps per unit of work, as above | Flawed | One limit for every worktree of a repository made 36 false alarms on one healthy parallel run | 2 |
| `run.json`, `report.md`, `events.jsonl` | Vercel labels each run success, flawed, blocked or manual. Uber tracks cost per merged pull request and revert rate. Shopify keeps a durable session log. The boundary paper records each incident's origin, control gap and fix layer separately. | Partial | No outcome, cost, commits or reverts per run. Transcripts are not linked to runs. The would-pause triage recorded no origin, gap or fix layer. | 3 |
| Pause, report and `notify`, with nothing killed | Symphony kills a stalled worker and retries with backoff. Its spec says a run "MUST NOT stall indefinitely waiting for user input." | Different by choice | A run paused overnight waits until the owner wakes, with no timeout or automatic resume. That is the cost of asking instead of retrying. The owner weighs it in the enforce decision. | 4 |
| orchestrate-run's `## Units` table, skeleton unit first, `depends_on` | Kiro runs independent tasks in parallel waves from a dependency graph. Stripe's Blueprints put fixed steps between agent steps. | Close | Gates live in prose skills, not in a graph with checkpoints | none |
| `claims.py` and `ledger.py`: 20-minute leases; a ledger of claims, spawns, merges, blocks and collisions | NEEDLE claims work atomically from a shared store. DoorDash keeps a decisions file that later reviewers read. | Close | Reviewers are not told to read the ledger | none |
| `integrate.py` and `collide.py`: a merge queue into `run/<id>/integration`, blocking units that leave their modules, conflict or fail a check | claude-code-merge-queue serializes merges from parallel worktrees. Abdo and Brom, [arXiv 2611.05094](https://arxiv.org/abs/2611.05094), found the weak point of a gated workflow was the orchestrator, "which runs and judges its own checks". | Close on merging | Each check is a fixed command from the plan, run by code. But when the plan has no `check` column, the orchestrating agent writes one, and the owner's request to run the plan approves it unseen. So the orchestrator can choose its own checks. | none yet |
| `spawn.py`: one worktree and one herdr pane per unit | Claude Squad and Conductor do the same. The Agent Sandbox Taxonomy does not count a worktree as isolation. | Close | Workers share the host, keys and network. The owner accepts this for a single-person factory. | left out |
| `config.py`: a broken value is skipped and logged as `config-error` | Symphony keeps the last good config when a reload is invalid | Close | None | none |
| No intake | Symphony, Sortie and Cyrus poll a tracker. Nx asks a cheap classifier whether an agent can do each issue alone. Spotify, Warp and Ramp have an agent gather details and ask when the request is unclear. | None | Units come only from a plan someone already wrote. Nothing turns the owner's wants into requests. | none yet |
| No scope check | Spotify's judge compares the diff with the original prompt and vetoes about a quarter of sessions | None | Nothing compares a run's diff with what was asked | 7 |

## What the research warns against

The research gives four warnings that apply to agent-runs directly.

- **Orchestration can crowd out delivery.** LaunchDarkly found that chasing full autonomy spent time on orchestration instead of delivery. orchestrate-run already has units, claims, spawns, a merge queue and drain. Add to it only when a run record shows the need.
- **Too much autonomy fails expensively.** Users of Gas Town reported a burn rate of $100 an hour and merges of failing tests, in sources the research did not check line by line. Dex Horthy's failure modes are outages from unreviewed merges, falling maintainability and large pull requests. His fix is to keep people reviewing small vertical slices.
- **A repeated signal is not always a stuck run.** OpenHands' issue [#7082](https://github.com/OpenHands/software-agent-sdk/issues/7082) flagged repeated polls of a still-running command as stuck. Our `repeat-call` rule made the same mistake in 18 events. `gate-rate` had a different cause, one limit shared by parallel workers, in 36. The `no-progress` and `deadline` false alarms had other causes too. Test each rule against real runs before enforcing it.
- **An orchestrator should not choose its own checks.** Abdo and Brom found the orchestrator was the weak point. Our orchestrator can write the checks the integrator then runs.

## The missing front end: intake

The factories in the [case studies](../research_notes/software-factories/case-studies.md) that describe their intake start from a request. StrongDM starts from a "seed" of a few sentences. OpenAI's engineers and product managers define the problem and the outcome. Spotify has an interactive agent gather details and write the coding agent's prompt. Nx and Cloudflare move issues through labels. The [specs and steering notes](../research_notes/software-factories/specs-and-steering.md) add two findings from 21 practitioner interviews:

- agents drafted most specs, and people gave intent and reviewed;
- most people did not read the specs in full, which the authors call "verification debt".

Here, work starts from a plan the owner and an agent write together in one session. The owner's wants are spread across plans, handoffs and the hand-written [open items report](open-items-2026-12-01.md). None of the nine family repositories has a feature request filed. Agent Practice Docs already defines one in `docs/feature-requests/`. It has request states from `Proposed` to `Shipped` and a section for acceptance criteria.

The fix is an intake step that works with the owner on what each tool should do and writes the result as feature requests. A request then feeds a plan's units or one declared run. Its acceptance criteria give later steps something to check:

- the scope check in phase 7 compares the diff with the criteria;
- the skill evals in phase 6 run the criteria as scenarios;
- the run record in phase 3 names the request it served.

## What this changes in the roadmap

The roadmap left out "intake from issues to pull requests", citing LaunchDarkly. The intake proposed here is different: an agent interviews the owner and writes feature requests in git. It polls no tracker and reads no issue text. So it replaces that exclusion rather than reversing it. Phase 2 keeps priority, because its ceiling sign-off expires on 2026-12-24.

In order:

1. **Phase 2 goes first, unchanged.**
2. **Add intake as a new phase, beside phase 2.** Its first steps change no agent-runs code, so they do not compete with the split. The [intake plan](../docs/superpowers/plans/2026-12-02-owner-intake-and-run-loop.md) gives its steps and the owner decisions it needs.
3. **Phase 3's run record names the request it served** and records each incident's origin, control gap and fix layer, as the boundary paper does.
4. **Phase 4 adds a cost cap** beside the attempt caps, if phase 3 finds a cost source for every worker. `total_cost_usd` and `--max-budget-usd` cover only headless `claude -p` runs. Workers that `spawn` starts are interactive herdr panes, and Codex and Grok workers need a source of their own.
5. **Phase 7's scope check compares the diff with the request's acceptance criteria**, not only with the prompt.
6. **The owner approves a run's checks before the first worker starts.** When orchestrate-run fills in a missing `check` column, or takes checks from a request's acceptance criteria, it shows them to the owner first. File this as an agent-plugins feature request; it needs no roadmap phase.
