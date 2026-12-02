---
kind: report
status: active
last_verified: 2026-12-01
---

# What the observe-only logs say before the enforce decision

Nothing in the logs yet supports turning on enforcement. The sprawl Stop hook timed out or failed on most turns in the two largest repositories, so it judged little there. The agent-runs rules logged 110 would-pause events, one per hook call that tripped a rule in observe mode, but no one has yet checked which of them were right.

Decision 32, recorded on 2026-11-24 in commit `f8bac40`, keeps every agent-runs rule in observe mode for two weeks, then has the owner decide all of them together. No start date is recorded, so 2026-12-08 is an estimate. The code checks have their own two-week watch for false blocks, item 7 of step 2 in the [rollout plan](../docs/superpowers/specs/growth-and-agent-runs/rollout-plan.md), and its step 4 names which checks to enforce first. This report counts what each hook logged from 2026-11-25 to 2026-12-01. It reads the logs only and judges no event.

## The sprawl Stop hook mostly ran out of time in large repositories

Each repository's Stop hook writes one line per run to `reports.jsonl` under `/home/ntw/.local/state/sprawl/<repo>-<hash>/` for the old plugin, and `/home/ntw/.local/state/agent-practice-sprawl/<repo>-<hash>/` for the new one.

| Repository | Runs | Judged | Timed out | Error | Most frequent failures when judged |
| --- | --- | --- | --- | --- | --- |
| se-llm | 190 | 9 | 80 | 101 | clones 378, functions 249, edges 199 |
| book-workbench, old plugin | 88 | 13 | 69 | 6 | functions 48, module-budget 20, clones 18 |
| book-workbench, new plugin | 5 | 0 | 5 | 0 | none |
| omarchy-auth-prompts, old plugin | 16 | 16 | 0 | 0 | plan 138, hygiene 33, module-ceiling 32 |
| omarchy-auth-prompts, new plugin | 2 | 2 | 0 | 0 | plan 24, module-ceiling 3, hygiene 1 |
| remote-approval, old plugin | 6 | 6 | 0 | 0 | none |
| remote-approval, new plugin | 1 | 1 | 0 | 0 | module-budget 1 |
| auth-cards, old plugin | 3 | 3 | 0 | 0 | functions 3 |
| auth-cards, new plugin | 1 | 1 | 0 | 0 | functions 1, module-budget 1 |

Failure counts add up every failure in every judged run, so one long-standing failure counts once per run.

Three problems follow from the table:

- **The check timed out on most turns in se-llm and book-workbench.** Both plugins stop the check after 30 seconds, `TIME_CAP` in each plugin's `hook.py`. In those two repositories 154 of 283 runs hit that limit, 149 of them under the old plugin. How long the check actually takes there was not measured. A timed-out run lets the stop continue, so enforce mode would block nothing there, and would protect nothing either. Measure `check` in each, then raise the limit or make the hook run only the fast sources.
- **The old hook kept running in se-llm after it migrated.** All 101 errors there come from the old Codex plugin, `~/.codex/plugins/cache/sprawl-local/sprawl/0.1.0`, reporting "no sprawl.toml". se-llm added `agent-practice-sprawl.toml` at 2026-11-30 23:59 UTC, and the errors ran from 03:20 to 11:11 UTC on 2026-12-01. The likely cause, inferred and not observed, is that the old opt-in marker stayed in place after the config was renamed. Today se-llm has only the new marker, `.claude/agent-practice-sprawl-gate.local`, but when the old one went is not recorded, and the new plugin has logged no run there yet. Six errors in book-workbench have the same message. Every migration should move the untracked opt-in marker when it renames the config, as the cut-over guide says.
- **Plan lint dominates omarchy-auth-prompts.** 162 of the failures there are `plan` findings. Before plan lint blocks, check whether those plans should have the complexity budget and library search sections, or whether the plan globs catch documents that are not plans.

## agent-runs would have paused 110 times

`/home/ntw/.local/state/agent-runs/events.jsonl` holds 922 events from 2026-11-24 to 2026-12-01, Eastern time. 110 of them are `would-pause`: one hook call on which a rule fired while in observe mode. A session that trips a rule again on later calls logs it again, so the distinct runs and sessions matter more than the event count.

| Rule | Events | Runs | Sessions | What enforce mode would do |
| --- | --- | --- | --- | --- |
| no-progress | 38 | 24 | 24 | pause |
| gate-rate | 36 | 1 | 36 | pause |
| repeat-call | 18 | 2 | 4 | pause |
| undeclared-idle | 9 | none, the sessions had no run | 8 | pause |
| deadline | 9 | 9 | 8 | wrap up, then end the run 15 minutes later |

By day, in Eastern time, the events fall 15 on 2026-11-27, 8 on 11-28, 2 on 11-29, 42 on 11-30 and 43 on 12-01. The `no-progress` events run from 2026-11-27 11:08 to 2026-12-01 05:28. All 36 `gate-rate` events come from one run, so they are one incident seen from 36 sessions, likely the workers of a parallel run. No event was logged for seven rules: `gate-repeat`, `no-tool-turns`, `agents-per-item`, `max-agents`, `ping-pong`, `reread` and `undeclared-agents`. The logs say nothing yet about those.

The `no-progress` count is inflated by what `progress.py` counts as progress. It counts a commit only when the commit changes a tracked file outside `docs/`, `.superpowers/` and files named `progress*`. It counts a progress file only when the file gains lines. A run whose real progress shows only as documentation commits, or as edits that do not grow a progress file, looks idle and fires the rule. Each of the 24 runs needs checking against its commits before `no-progress` blocks.

The log also holds 364 `state-reset` events, one for each of 364 different sessions, all with `what: session` and none marked newer. `runs.py` logs one whenever a session's record is missing, corrupt or from an older version, and starts it from the defaults. A session's first hook call finds no record, so the 364 are most likely new sessions starting, not a fault.

## What to check before the enforce decision

1. For each rule, decide whether a pause would have been right in each run or session it fired in: 24 runs for `no-progress`, one run for `gate-rate`, two runs and two undeclared sessions for `repeat-call`, eight sessions for `undeclared-idle` and nine runs for `deadline`. Use the run's commits and its report, and record the false alarms per rule.
2. Measure `agent-practice-sprawl check` time in se-llm and book-workbench, then set the hook limit from that.
3. Keep the old plugin's logs out of the decision. On 2026-12-01 all five repositories that logged under it, se-llm, book-workbench, omarchy-auth-prompts, remote-approval and auth-cards, have only the new marker, `.claude/agent-practice-sprawl-gate.local`. Their old logs describe the old plugin. Remove `sprawl@sprawl-local` from Codex and Claude Code when the owner retires the old tools.
4. Settle the false-alarm rate that moves a rule to enforce. The research sources leave it open, as [the research gaps](verification-research-gaps.md) record.
