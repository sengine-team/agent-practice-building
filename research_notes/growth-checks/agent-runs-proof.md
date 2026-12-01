# agent-runs live proof on Claude, Codex and Grok

**Claude and Codex passed all four checks in enforce mode, after the proof found and fixed six bugs. Grok, run in observe mode only, logged every rule it should have and denied nothing. Grok enforcement should wait, because Grok's pause at the end of a turn is unverified.**

The proof ran on 2026-11-23 for plan 2, Task 7, in the scratch repo `/mnt/scratch/agent-runs-probe/repo`. It used the plugin from branch `agent-runs` of agent-plugins. Setup:

- **Hooks per host.** Claude and Codex used project-level hooks in enforce mode. Grok used a temporary global hook in observe mode, because the owner approved a logging-only Grok hook.
- **Short limits.** An undeclared session paused after 3 minutes without an owner prompt. Declared runs lasted 10 minutes. Check 2 used `stuck=2m`.
- **One run per check.** Each result below comes from a single run.

## Results by host

The live checks ended at commit b11d48a; the final code is c5bd7ca, which only tightens the paused report-write check (fix 6). Checks marked "earlier code" ran before some of the fixes and were not re-run.

| Check | Claude | Codex | Grok (observe) |
|---|---|---|---|
| 1. Undeclared session idle 3 min: pause, notify, report, then the owner prompt resumes | pass (earlier code, before fix 1) | pass on the final code. The first run, on earlier code, paused but could not write its report (bug 1). | `would-pause undeclared-idle` logged |
| 2. A declared run committing about every 70 s never pauses | pass (earlier code) | pass (earlier code) | not run; observe mode would show nothing more |
| 3. The same gate failure 3 times pauses | pass after fixes 2–4 | pass after fixes 2–4 | `would-pause gate-repeat` logged after fixes 3 and 4 |
| 4. Deadline: wrap up, report, then end | pass (earlier code); ended 15 min after wrap-up began | pass after fix 2; wrap-up began 11:32:38, ended 11:47:38 | `would-pause deadline` logged |
| Overnight contract adopted with its deadline | pass: the deadline 13:30 came from the contract line | not run | not run |

## Bugs the proof found, and their fixes

All fixes are on branch `agent-runs` and have tests. Every fix was reviewed. The review of fix 1 found a critical hole, which fix 6 closed.

1. **A paused Codex agent could not write its report.** Codex writes files with a shell redirect, such as `printf '...' > report.md`, and the paused allowlist refused every redirect. Fix 17a3b42 allows `printf`, `echo` or `cat` with one redirect, or a `cat` heredoc, whose target is exactly the run's report path.
2. **A pause at the end of a turn left no report.** The Stop hook ended the turn before the agent could write anything. A probe showed that Codex honours a Stop reply of `{"decision": "block"}`. Fix b4bd3c1 blocks the first Stop after a new pause once, on Claude and Codex, so the agent writes the report and then stops. Grok still gets `continue: false`.
3. **The same failure got two different gate signatures.** A run of six or more digits became `<hex>` and a shorter run became `<n>`, so `in 0.029293 s` and `in 0.04217 s` differed. Codex check 3 first passed only because its timings happened to have the same width. Fix c9d1303 treats a run as hex only when it contains a letter a–f. One side effect is that an all-digit short SHA now normalizes as a number.
4. **`agent-runs start` never bound on Grok, and a stray session could join a run.** Grok's shell output starts with an `exit: 0` line before the run's description line. Separately, a Grok session started 77 s after Claude's `start` in the same folder claimed Claude's run through the pending file. Fix b4f6c8b skips the `exit:` line and retires the pending file once the declaring session binds.
5. **An ended run re-blocked every Stop, and two binding paths could race.** Fix b11d48a blocks only for paused runs, and binds exclusively under the run lock.
6. **Fix 1 let a paused agent run any command.** In an unquoted heredoc, a backslash at a line end hid a `$(` from the check or ended the heredoc early, so later lines ran as shell commands. The reviewer proved both in bash. The check also let through fd-numbered redirects such as `2>`, and `cat` with file arguments. Fix c5bd7ca accepts only quoted heredocs, refuses fd redirects, `~` targets, `..` and symlink targets, and lets `cat` write only from a quoted heredoc. A recheck found no new bypass. The exact Codex `printf` and quoted-heredoc writes seen live are still accepted, as unit tests show.

## Rules not exercised live

- `repeat-call`, `ping-pong`, `no-tool-turns`, `agents-per-item`, `max-agents`, `gate-rate` and `undeclared-agents` never fired live. Tests and the replays cover them.
- The `no-progress` rule never fired. Check 2 shows only that it did not fire falsely on a committing run.
- The loop rules were not exercised: adoption through `/loop`, `ScheduleWakeup` or `Monitor`, and wake renewal.

## Known open issues that bear on enforcing rules

- **Owner decision before enforcing `undeclared-idle`.** A spent coordinator marker never expires. After one coordinator run ends, later workers in that repo run undeclared, so they would pause after 120 minutes.
- **Grok at turn end.** Grok has no block-once fix, because its block reply is unverified. A Grok pause that lands at the end of a turn probably leaves no report.
- **A second pause in one session may skip the block.** The block happens only when the report file is missing or empty. An undeclared session reuses one report path, so its second pause sees the old report.
- **A loop tool clears repeat history.** Any `Monitor`, `ScheduleWakeup` or `CronCreate` call clears every agent's repeat-call history, including in declared runs.
- **A lost bind leaves the session unbound.** When the start-output bind loses a race on the rebind path, the session ends up unbound. This is untested.

## Codex approvals, Claude sleep, Codex resume and notify behavior

- **Codex's sandbox asks before each write outside the repo.** In the probes, these needed approval:
  - `agent-runs start`, once per run;
  - each report write: three `cat` heredoc writes in one session, one `printf` redirect in another;
  - `git add` and `git commit` in check 2, three of each.

  Each was approved once, never with "don't ask again", so no rule was saved under `~/.codex`. An enforcing Codex run will prompt on every report write under the state folder.
- **Claude's harness refuses a foreground `sleep`.** This was seen on screen. The agent ran the sleep in the background, and the pause landed on the turn that its `<task-notification>` started. That turn is not an owner prompt, so the pause held.
- **Codex tried `agent-runs resume` on its own.** It did this after the owner prompt had already resumed the run. I cancelled the approval prompt, so the command never ran. Whether the hook denies it during a pause was not tested live.
- **Notify ran once per pause.** A wrapper in front of `notify-send` logged each call to `/mnt/scratch/agent-runs-probe/proof/notify.log`.

## What was removed and what was kept after the proof

- **Grok hook.** `~/.grok/hooks/agent-runs-proof.json` was removed, and its absence was confirmed twice.
- **Probe hooks and tabs.** The project-level hook files in both scratch repos were removed. Every probe tab was closed.
- **Evidence kept.** State, events, approval logs and the notify log stay under `/mnt/scratch/agent-runs-probe/proof/`.
