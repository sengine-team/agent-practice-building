# agent-runs: which rules to enforce first, coordinator markers, and Grok

Nothing in this proposal is applied. Every agent-runs rule ships in observe mode today, which logs `would-pause` and pauses nothing. The proposal was written overnight 2026-11-23 to 24 for the owner, for the roadmap task "agent-runs enforcement proposal" (R2).

## The proposal in three answers

1. **Enforce `gate-repeat` now, and `deadline` after the coordinator-marker fix.** Both paused correctly in live runs on Claude and Codex. `deadline` waits for the marker fix, because today it would end coordinator workers after 12 hours while their coordinator is still working. Keep every other rule in observe mode for two weeks, including the agent-count caps, and promote each one only if its `would-pause` lines were right.
2. **Fix coordinator markers before enforcing `deadline` or `undeclared-idle`.** The owner decides whether to approve this code change. Today a coordinator marker that was spent once stays spent forever. So after one coordinator run ends, every later worker in that repo runs undeclared, and would pause after 120 minutes once `undeclared-idle` is enforced. The fix: spend a marker per session rather than for everyone, and tie an adopted worker's deadline to how fresh the coordinator's status file is.
3. **Turn on enforcement for Grok only after one live enforce-mode proof, with the owner present.** Grok honours a Stop block. That was verified live, and agent-runs now blocks once on a Grok Stop (`d877649`). But no Grok session has run agent-runs in enforce mode, so a pause or a denied tool call on Grok is still unproven.

## Which rules to enforce first

The live proof on 2026-11-23 ran four checks on each host (research_notes/growth-checks/agent-runs-proof.md). Claude and Codex passed all four in enforce mode, after six bugs were fixed. Some passes ran on earlier code and were not re-run, as noted below. Grok ran in observe mode only.

### Enforce now, and after the marker fix

| Rule | When | What it pauses | Evidence |
|---|---|---|---|
| `gate-repeat` | now | the same gate failure 3 times in a row | passed live on Claude and Codex at `b11d48a`, after the fixes that made gate signatures stable. The final code, `c5bd7ca`, only tightens the paused report-write check and was not re-run live |
| `deadline` | after the marker fix | a declared run past its deadline: it wraps up, writes its report, then ends | passed live on Codex at `b11d48a`: it began wrapping up at 11:32:38 and ended 15 minutes later. The final `c5bd7ca` changes the report-write check that this step uses, and was not re-run live. The Claude pass ran on earlier code, before the block-once and paused-report fixes, and was not re-run |

To enforce `gate-repeat` now, add this to `~/.config/agent-runs/config.toml`:

```toml
mode = "observe"

[rules]
gate-repeat = "enforce"
```

After the marker fix, add `deadline = "enforce"`. Re-run the Claude deadline check on the final code first.

### Keep in observe mode for now

| Rule | Why it waits |
|---|---|
| `max-agents`, `undeclared-agents` | They count subagents against limits, but there is no data yet on normal sessions. `undeclared-agents` pauses at 400 subagents over a session's whole life, and an owner prompt doesn't reset the count. `max-agents` is `max(60, 60 × hours)` for a declared run, so an adopted run with an hour or less left gets 60. Reviews or workflows that spawn many subagents at once could reach these on legitimate work. The omarchy-auth-prompts sessions that started this work spawned 1,173 subagents across one 31-hour Codex `/goal`. Adopted as a 12-hour run, that goal would have had a `max-agents` limit of 720. Watch two weeks of `would-pause` lines before enforcing. |
| `undeclared-idle` | It passed live, but coordinator workers would pause wrongly until markers are fixed. See the next section. |
| `no-progress` | It never fired live. The proof shows only that it did not fire falsely on a run that committed every 70 seconds. |
| `repeat-call`, `ping-pong`, `no-tool-turns`, `agents-per-item`, `gate-rate` | They never fired live. Tests and replays cover them, but nobody has seen what they catch in real sessions. Also, any `Monitor`, `ScheduleWakeup` or `CronCreate` call clears every agent's repeat history, so `repeat-call` and `ping-pong` can miss repeats in looping runs. |
| `reread` | It always observes, by design. |

### How to promote a rule after two weeks

1. Read the `would-pause` lines for the rule in `~/.local/state/agent-runs/events.jsonl`.
2. For each one, decide whether a pause would have helped. A pause helps when the session was looping, stuck, or past what the owner wanted.
3. Promote the rule if most `would-pause` lines were right and none would have stopped work the owner wanted. Otherwise tune its limit first.

## How coordinator markers should expire

### The problem today

A worker session can be adopted into a long run by a marker. The markers are an overnight contract, a Codex goal, a loop tool call, or a coordinator's status file, `.coord/<name>-status.json`, in the folder or a parent. agent-runs records each adopted marker in `markers.json`. Once the run it became has ended, the marker counts as spent and is never adopted again. Contracts and Codex goals carry their own deadline in the marker. A coordinator marker is only the status file's path, so:

- After the first coordinator run in a repo ends, its status file is spent for good.
- Every later worker in that repo then runs undeclared, even while a coordinator is plainly active.
- With `undeclared-idle` enforced, those workers pause after 120 minutes without an owner prompt.

The plan 2 work recorded this problem and parked it (lane B's plan 2 report, Ruling S).

### The recommended fix

Four changes, for the owner to approve. Three are in `adopt.py` and `runs.py`, and one adds a renewal path to the hook:

- **Spend a coordinator marker per session.** Key it as `coord:<status file>:<session id>`. A session whose coordinator run ended never rejoins it. That keeps the protection the spent rule gives: a stray or detached session can't join an ended run. A new worker session, started while the coordinator is active, can still be adopted.
- **Tie the deadline to the status file, not to `now`.** An adopted coordinator worker's deadline becomes the status file's modification time plus 12 hours. It is not `now + 12h` on each adoption. A worker therefore ends 12 hours after its coordinator last wrote status. A worker that `deadline` ended stays ended, because its session's marker is spent.
- **Renew the deadline on each hook call.** Today `detect_markers` runs only for sessions with no run, and only loop runs renew their deadline. A new per-call step, in `hook.py` beside the loop renewal, re-reads the coordinator status file's modification time for a session adopted from it, and moves the deadline to that time plus 12 hours.
- **Ignore stale status files and prune the record.** A status file not modified in 12 hours is never adopted, so a finished or crashed coordinator's leftover file stops counting on its own. `markers.json` drops coordinator keys whose run ended more than 7 days ago, the same age at which the hook already deletes other session files. Without pruning, one key per worker session would accumulate forever.

Tests should cover:

- a new session is adopted while the status file is fresh;
- a 13-hour-old status file is not adopted;
- a session whose run ended does not rejoin, even while the file keeps changing;
- a worker stays adopted while the status file is rewritten, and its deadline moves with each rewrite;
- a worker ends 12 hours after the status file's last rewrite;
- a worker ended by `deadline` stays ended while the coordinator keeps writing;
- old coordinator keys are pruned.

### Alternatives considered

- **Expire every spent marker after 12 hours.** This is simpler, but it lets a session rejoin a run whose status file never changed. That is the case the spent rule exists for.
- **Key the marker on the status file's modification time.** Each rewrite would become a new marker. But a live coordinator rewrites its file every few minutes, so any detached or ended session would rejoin on its next call, with a fresh 12-hour deadline each time. That brings back the bug the spent rule prevents, and it defeats the `deadline` rule.
- **Have coordinators delete their status file when they finish.** This is fragile, because a crashed coordinator leaves the file behind, and agent-runs can't make other tools do it.

## Enforcing on Grok

### What is verified

- **Grok honours a Stop block.** A reply of `{"decision": "block", "reason": ...}` kept the turn going with the reason shown. growth-checks' live test showed this (research_notes/growth-checks/f6-stop-hooks.md).
- **agent-runs blocks once on a Grok Stop** after a new pause, as on Claude and Codex, so the paused agent can write its report (`d877649`).
- **Grok's shutdown Stop is ignored.** Grok fires Stop with `reason: "shutdown"` when a session closes, and agent-runs does not treat that as a turn end (`hosts.py`, tested in `test_grok_shutdown_stop_is_not_a_turn_end`).
- **Grok subagents are linked to their parent** through SubagentStart and a child map, so the agent-count caps count them.

### What is not verified

- No Grok session has run agent-runs in enforce mode. It is unproven whether Grok honours a PreToolUse deny during a pause, and whether a paused Grok agent writes its report and stops.
- The Grok hook never sets `failClosed`, so a broken install never blocks Grok. That is safe, but a broken hook then enforces nothing, and says nothing.

### The recommended steps

1. With the owner present, run one live proof in enforce mode on Grok. Use the same four checks and short limits as the 2026-11-23 proof, in a scratch repo, with a temporary hook that is removed afterwards.
2. If all four pass, enforce on Grok the same rules already enforced on Claude and Codex.
3. Until then, Grok stays in observe mode. Its `would-pause` lines still count as evidence for promoting rules.

## Three more issues to settle before wider enforcement

- **A second pause in one undeclared session may skip the block.** The block happens only when the report file is missing or empty, and an undeclared session reuses one report path. Fix: compare the report's modification time with the pause time, instead of checking whether the file exists.
- **Codex asks before every report write** outside the repo. An enforcing Codex run prompts on each write under the state folder. The owner either approves each, or allows writes to `~/.local/state/agent-runs/` in Codex's sandbox settings. The second option is a shared-config change for the owner.
- **A lost bind leaves a session unbound.** This is untested. It needs a test before `undeclared-idle` is enforced, because an unbound session is treated as undeclared.
