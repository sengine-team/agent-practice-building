# Long runs, lifecycle methods and parallel agents

Researched on 2026-11-23 by three web subagents and one local survey. Points marked "secondary" come from write-ups that the agents did not check against the vendor's own pages.

## What this changes in the design

- **Caps on sessions must not stop normal work.**
  - One subagent-driven session in series-engine ran 307 subagents over 3 days.
  - 14 Codex sessions spawned more than 60 agents; the most was about 661.
  - 28 Codex goals ran longer than 2 hours.
  - The last overnight run lasted 5 hours and used 43 subagents.

  Limits therefore belong to **runs**. A run stops on lack of progress, and pauses and notifies rather than killing anything.
- **Long work is declared.**
  - A declaration can be as short as a number of hours.
  - Existing markers already count as declarations: an overnight contract, a Codex goal, `/loop`, `ScheduleWakeup` or `Monitor`, and coordinator status files.
- **A run can span sessions and worktrees.** One record holds its budget and progress. Workers claim modules through leases, and one integrator merges.
- **AI-DLC and Anthropic add units of work.**
  - A machine-readable unit list says which files each unit may touch.
  - The agent may change only each unit's status.
  - No code is written until the owner approves the plan.
  - The first unit is a walking skeleton.

## The owner's long-running work today

| Mechanism | Typical run | Progress record |
|---|---|---|
| overnight-work skill (`/loop` plus `ScheduleWakeup` every 1,800 s, or a Codex goal) | about 5 h, 43 subagents | `.superpowers/overnight/<date>/`: `contract.md`, `inventory.tsv`, `progress.md`, `report.md` |
| Subagent-driven development | up to days; up to 307 subagents | `.superpowers/sdd/<plan>/progress.md` |
| Codex goals | 58 goals, 28 over 2 h, the longest 30.9 h; none has a token budget | `~/.codex/goals_1.sqlite` `thread_goals` |
| `/loop`, `ScheduleWakeup`, `Monitor` | hours | whatever the prompt names |
| image-pipelines coordinator and workers, render-runner | hours; workers wait at gates | `.coord/to-coordinator.log`, `*-status.json`, `ledger.jsonl` |
| Grok long-running background tasks | hours | `~/.grok/long-running-background-tasks/` |
| update-rollout and job-failure-debug agent tabs | open-ended | alert ids, receipts |
| Nightly review, auto-approve, agent-quota, vault secretary | minutes | They run with hooks disabled or under a budget, so no limit is needed. |

Existing budgets:

- the overnight contract's deadline, caps and blocked-after-3-failures rule;
- the vault secretary's USD budget and `--max-turns 1`;
- the run ledger's per-plate edit limit;
- render-runner's limit of 5 pending jobs;
- systemd `TimeoutStartSec` on every timer.

Neither CLI sets a subagent cap. No Workflow tool runs show up in any transcript.

## How others govern long runs

- **Anthropic harness** (verified): an initializer session writes `init.sh`, a progress file and a JSON feature list where every feature starts as `passes:false`. Each later session does one feature, verifies it, commits it, and changes only `passes`. JSON was chosen because models rewrite Markdown more readily.
- **Claude Code workflows** (verified): 16 agents run at once by default, set by `CLAUDE_CODE_WORKFLOW_MAX_CONCURRENT_AGENTS` (1–256). The hard limit is 1,000 agents per run. A "large workflow" warning appears above 25 agents or about 1.5M tokens. Size guidelines are small under 5, medium under 10, large under 50.
- **Claude Code subagents** (verified): 20 at once and a depth of 3. There is no total per session.
- **Claude Code /loop:** a loop expires after 7 days and a session holds at most 50. If a step neither reschedules nor stops, one fallback wakeup fires about 20 minutes later. If that one doesn't reschedule either, the loop ends.
- **Codex /goal** (verified): `goals.max_goal_token_budget` is advisory. A goal that hits it moves to `budget_limited` and is asked for a wrap-up. A turn with no tool call stops automatic continuation. There is no cap on total agents.
- **Grok /goal:** `--budget` caps tokens. A panel of reviewer subagents must agree before a goal finishes. The goal pauses after 3 continuations with no tool call.
- **Other agents** (secondary):
  - Devin has `max_acu_limit`.
  - OpenHands has `max_iterations`, and a StuckDetector that fires on any of these:
    - the same action and result 4 or more times;
    - the same error 3 or more times;
    - 3 or more agent messages in a row with no user input;
    - an A/B ping-pong lasting 6 or more cycles.

    An error worded differently each time slips past it.
  - SWE-agent submits automatically when it reaches its cost limit.
  - Copilot's cloud agent stops at 59 minutes.

**Signals that a declared run is stuck.** Any one of these pauses the run and notifies the owner:

1. No verified item finished, no new commit and no rise in passing tests for about 45 minutes.
2. The same gate failure 3 times in a row. Compare hashes of the normalized error text.
3. Repeated or ping-pong actions, using OpenHands's rules.
4. 3 continuations in a row with no tool call or no change to the code.
5. More than about 20 agents spawned per finished item.
6. Two rounds in a row that find nothing new.

## Lifecycle methods

- **AI-DLC** (awslabs/aidlc-workflows) has 5 phases and 33 stages. These are the parts worth borrowing:
  - Units of work, with a dependency graph and a story map.
  - A bolt: a slice of construction work lasting hours or days.
  - A walking skeleton approved by a human before any other unit starts.
  - A human gate on every stage, which needs a real message from the owner.
  - Hooks that block code generation until the plan is approved, refuse direct writes to the audit trail, freeze reviewed output, and cap automatic continuation at 2 interactive or 8 autonomous turns. AI-DLC's own docs say many of these checks fail open.
  - `aidlc-state.md` plus a plan with checkboxes, so a session can resume where the last one stopped.

  Its reported results come from AWS and its partners only.
- **Spec Kit:**
  - Constitution gates, such as at most 3 projects and using a framework directly.
  - A "Complexity Tracking" section in each plan.
  - Specs must have no `[NEEDS CLARIFICATION]` markers left.
- **Codex ExecPlan:** a plan with sections for progress, surprises, decision log and outcomes. A new session must be able to resume from the plan alone.
- **SASE (arXiv 2509.06216):** a work order with a budget. The agent hands back a "Consultation Request Pack" when stuck, and a "Merge-Readiness Pack" when done.
- **Fowler's critique of Kiro:** a small bug turned into 16 acceptance criteria, and the agents still duplicated existing classes. Keep the lifecycle light: bugfix, feature and initiative sizes, with BMAD's "and" test for splitting work.

## Parallel agents

- **Split along dependency lines in advance.** Shared hub files go to an integrator. In Co-Coder (arXiv 2606.00953), agent teams that coordinated themselves had the lowest pass rate, 54%.
- **Declare scopes and a merge order up front.** NP-Bench (arXiv 2610.07261) gave each worker a disjoint scope and merged producers before consumers. Clean merges rose from 1 in 9 scenarios to 9 in 9, conflicts fell from 13 to 0, and no agent edited outside its scope.
- **Give contested code an owner.** Merge conflicts fell from 65% of runs to 15% (arXiv 2611.00314).
- **A clean text merge is not enough.** Patches that each pass can still fail together (arXiv 2609.25396), so run the full check after every merge.
- **Claims and integration:**
  - Anthropic's C compiler experiment ran 16 agents, each claiming its task by committing a file under `current_tasks/`.
  - Gas Town's Refinery merges in batches through a queue and bisects when a batch fails.
- **Cost:** multi-agent runs use about 15× the tokens of chat. Run 3–5 coding workers at once; best-of-N should be 2–4 attempts. The human reviewer is the real bottleneck.
- **Primitives:**
  - Leases with a holder, a renewal time and a duration.
  - Claim files created with `O_EXCL` or committed to git.
  - An append-only ledger.
  - A drain flag that workers check at every turn. On drain, each worker commits a checkpoint and releases its claims. After a grace period comes a message, and only then a kill.
