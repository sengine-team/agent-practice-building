---
kind: report
status: active
last_verified: 2026-12-01
---

# What the observe-only logs say before the enforce decision

Nothing in the logs yet supports turning on enforcement. The sprawl Stop hook timed out or failed on most turns in the two largest repositories, so it judged little there. The agent-runs rules logged 110 pauses they would have made, but no one has yet checked which of them were right.

Decision 32, recorded on 2026-11-24 in commit `f8bac40`, keeps every agent-runs rule in observe mode for two weeks, then has the owner decide all of them together. No start date is recorded, so 2026-12-08 is an estimate. The code checks have their own two-week watch for false blocks, step 7 of the [rollout plan](../docs/superpowers/specs/growth-and-agent-runs/rollout-plan.md). This report counts what each hook logged from 2026-11-25 to 2026-12-01. It reads the logs only and judges no event.

## The sprawl Stop hook mostly ran out of time in large repositories

Each repository's Stop hook writes one line per run to `reports.jsonl` under `/home/ntw/.local/state/sprawl/<repo>-<hash>/` for the old plugin, and `/home/ntw/.local/state/agent-practice-sprawl/<repo>-<hash>/` for the new one.

| Repository | Runs | Judged | Timed out | Error | Most frequent failures when judged |
| --- | --- | --- | --- | --- | --- |
| se-llm | 190 | 9 | 80 | 101 | clones 378, functions 249, edges 199 |
| book-workbench, old plugin | 88 | 13 | 69 | 6 | functions 48, module-budget 20, clones 18 |
| book-workbench, new plugin | 5 | 0 | 5 | 0 | none |
| omarchy-auth-prompts, old plugin | 16 | 16 | 0 | 0 | plan 138, hygiene 33, module-ceiling 32 |
| omarchy-auth-prompts, new plugin | 2 | 2 | 0 | 0 | plan 24, module-ceiling 3, hygiene 1 |
| remote-approval | 6 | 6 | 0 | 0 | none |
| auth-cards, old plugin | 3 | 3 | 0 | 0 | functions 3 |
| auth-cards, new plugin | 1 | 1 | 0 | 0 | functions 1, module-budget 1 |

Failure counts add up every failure in every judged run, so one long-standing failure counts once per run.

Three problems follow from the table:

- **The 30-second limit is too short for se-llm and book-workbench.** In those two repositories 154 of 283 runs timed out. A timed-out run lets the stop continue, so enforce mode would block nothing there, and would protect nothing either. Measure how long `check` takes in each, then raise the limit or make the hook run only the fast sources.
- **A migration that keeps the old marker makes the old hook fail.** All 101 errors in se-llm come from the old Codex plugin, `~/.codex/plugins/cache/sprawl-local/sprawl/0.1.0`, reporting "no sprawl.toml". se-llm added `agent-practice-sprawl.toml` at 2026-11-30 23:59 UTC, and the errors ran from 03:20 to 11:11 UTC on 2026-12-01. They stopped once only the new marker, `.claude/agent-practice-sprawl-gate.local`, was left. Six errors in book-workbench have the same cause. Every migration should move the untracked opt-in marker when it renames the config, as the cut-over guide says.
- **Plan lint dominates omarchy-auth-prompts.** 162 of the failures there are `plan` findings. Before plan lint blocks, check whether those plans should have the complexity budget and library search sections, or whether the plan globs catch documents that are not plans.

## agent-runs would have paused 110 times

`/home/ntw/.local/state/agent-runs/events.jsonl` holds 922 events from 2026-11-25 to 2026-12-01. 110 of them are `would-pause`, a rule that fired while in observe mode.

| Rule | Would-pause events |
| --- | --- |
| no-progress | 38 |
| gate-rate | 36 |
| repeat-call | 18 |
| undeclared-idle | 9 |
| deadline | 9 |

They cluster on two days: 42 on 2026-11-30 and 43 on 2026-12-01, the two nights of long unattended runs. No `gate-repeat`, `no-tool-turns`, `agents-per-item`, `max-agents`, `ping-pong` or `reread` event was logged, so the logs say nothing yet about those six rules.

Two known effects inflate the `no-progress` count. A commit that only changes files under `docs/` or `.superpowers/` is not progress, so documentation work with no progress file looks idle. And the rule's start time resets on an owner prompt, so an unattended run with real but slow progress fires it. Each of the 38 events needs checking against the commits made in its run before `no-progress` blocks.

The log also holds 364 `state-reset` events, one for each of 364 different sessions. `runs.py` logs one whenever a session's record is missing, corrupt or from an older version, and starts it from the defaults. One per session fits a version change and is harmless.

## What to check before the enforce decision

1. For each of the 110 would-pause events, decide whether a pause would have been right. Use the run's commits and its report, and record the false alarms per rule.
2. Measure `agent-practice-sprawl check` time in se-llm and book-workbench, then set the hook limit from that.
3. Remove the old sprawl plugin from Codex where the repository has migrated.
4. Settle the false-alarm rate that moves a rule to enforce. The research sources leave it open, as [the research gaps](verification-research-gaps.md) record.
