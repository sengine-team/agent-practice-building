---
kind: report
status: active
last_verified: 2026-12-01
---

# What the observe-only logs say before the enforce decision

No rule looks ready to enforce as it stands. A read-only check of all 110 agent-runs would-pause events, judging each against its run's commits and transcripts, found only 9 that would have been right pauses. That is one analysis's reading, not a rule-based result, and the owner should spot-check it. Two flaws in agent-runs cause most of the false alarms. `gate-rate` counts every worktree of a repository against one limit, which accounts for 36 events. Progress detection reads only commits on `HEAD`, so commits in a run's other worktrees never count, which accounts for many of the 34 false `no-progress` events. The sprawl Stop hook timed out or failed on most turns in the two largest repositories, so it judged little there.

Decision 32, recorded on 2026-11-24 in commit `f8bac40`, keeps every agent-runs rule in observe mode for two weeks, then has the owner decide all of them together. No start date is recorded, so 2026-12-08 is an estimate. The code checks have their own two-week watch for false blocks, item 7 of step 2 in the [rollout plan](../docs/superpowers/specs/growth-and-agent-runs/rollout-plan.md), and its step 4 names which checks to enforce first. This report counts what each hook logged from 2026-11-25 to 2026-12-01, then checks each agent-runs event against the commits and transcripts of its run.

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

## Only 9 of the 110 would-pause events were right

Each event was judged by hand, read-only on 2026-12-01, against the commits in its run's repositories, using author time and the reflogs, and against the session transcripts. The counts below are that judgment, not the output of a rule.

| Rule | Events | Right pause | False alarm | Recommendation |
| --- | --- | --- | --- | --- |
| no-progress | 38 | 4 | 34 | enforce after the progress fixes below |
| gate-rate | 36 | 0 | 36 | keep observing |
| repeat-call | 18 | 0 | 18 | keep observing |
| undeclared-idle | 9 | 1, borderline | 8 | enforce after two fixes |
| deadline | 9 | 4 | 5 | enforce after one fix |

**no-progress missed real work in 34 of 38 events.** In 13, code commits existed in the window, and the detector did not see them:

- `progress.py` `_newest_code_commit` logs only `HEAD`, plus `run/<id>/*` for a run with units. `hook.py` `_with_repo` skips a worktree that shares a git directory with a listed repository, because its docstring assumes "one `git log` over all branches covers every worktree". The two disagree, so commits in a run's other worktrees never count. Example: run `r-20261130-2245-c248` committed `b399acb` at 03:45 and `6177f58` at 05:28 in new se-llm worktrees, and fired at 03:58 and 05:28.
- A session started outside a repository, such as `/mnt/work/projects`, gets an empty repository list, so none of its commits count. Run `r-20261127-1023-511e` is one example.
- The progress check refreshes only after a shell or write call finishes, or on a Stop, and at most every 30 seconds, so a session woken after idle is judged on a stale check.
- A coordinator's run never counts its workers' commits.

In 9 more, the work was real but not yet committed, such as long test runs. In 12, workers waited 45 minutes or more on a shared CI lock, or a coordinator waited on its workers.

**gate-rate fired 36 times on one healthy run.** All 36 came from `r-20261130-2226-0928`, a parallel run with 56 sessions. Its workers ran about 6 to 8 pytest runs each per hour, which is normal. The count is keyed to the main checkout, so all workers' worktrees shared one limit, and workers in other repositories were flagged too. Pausing would have stopped the whole run while it committed code. Key the count by worktree or session, count only real gate runs, and pause only the session involved.

**repeat-call fired only on legitimate waiting.** 13 events were `wait` calls polling a job or a CI lock: 10 from one integrator and 3 from one worker. One was a session waiting on its subagent. Four were one parallel command across seven repositories, whose identical nested calls looked like a loop. Leave wait and poll tools out of the rule.

**undeclared-idle fired mostly on sessions waking up.** Four sessions were woken by a WalkyTalky message after hours idle, two were resumed Codex sessions, and one was woken by a background monitor. In one more, an owner prompt at 12:59:08 did not reset the clock, and the rule fired six seconds later: that is a bug. Count only time the session was working, and make every owner prompt reset the clock.

**deadline was right in 4 of the 5 runs still working at their deadline.** In the fifth, `51e1` in agent-practice-sprawl, a fix committed at 08:25 would have been cut by the 08:15 hard end. The other four false alarms were the owner's prompts the next morning, landing in sessions still bound to runs whose deadline had passed. Enforced, those runs would have ended and refused the owner's new work. An owner prompt after a run ends should unbind the session.

Limits of this check: `docgraph-mcp`, `sprawl` and two worktrees no longer exist, so five events were judged from transcripts alone. The gate-rate count was rebuilt from transcripts, since `run.json` keeps only the last hour. Growth of progress files was not checked. The check scripts and per-event notes exist only in this session's scratch folder, which may be cleared, so the per-event judgments are not preserved beyond the examples here.

## What to check before the enforce decision

1. Fix agent-runs' progress detection first: read every branch of a run's repositories, take repositories from the paths a session touches, refresh the check before judging, and credit a coordinator with its workers' commits. Then observe `no-progress` again. File these in agent-plugins.
2. Measure `agent-practice-sprawl check` time in se-llm and book-workbench, then set the hook limit from that.
3. Keep the old plugin's logs out of the decision. On 2026-12-01 all five repositories that logged under it, se-llm, book-workbench, omarchy-auth-prompts, remote-approval and auth-cards, have only the new marker, `.claude/agent-practice-sprawl-gate.local`. Their old logs describe the old plugin. Remove `sprawl@sprawl-local` from Codex and Claude Code when the owner retires the old tools.
4. Settle the false-alarm rate that moves a rule to enforce. The research sources leave it open, as [the research gaps](verification-research-gaps.md) record. A proposal for the owner to accept, change or reject:
   - judge a rule only after at least 20 firings across at least 5 runs or sessions, so one busy run cannot decide it;
   - enforce it when at least 9 of 10 firings would have been right pauses;
   - never enforce a rule that would have refused an owner prompt, as `deadline` would have four times;
   - after a fix to a rule, observe it again for two weeks before judging it.

   Against this proposal, no rule qualifies today. `deadline` comes closest at 4 right of 9, and `no-progress` has 4 right of 38.
