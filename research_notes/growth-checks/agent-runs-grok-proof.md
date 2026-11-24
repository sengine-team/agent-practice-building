# agent-runs in enforce mode on Grok: live proof

**All four checks pass on Grok in enforce mode.** Grok honours agent-runs' blocked tool calls during a pause, writes its report and stops, and stops again when the run ends. Two gaps showed up: a deadline wrap-up and a run's end write no event and send no notice, and a failure streak from before a run was declared counts toward that run. The owner approved this proof on 2026-11-24 (decision 34).

## Setup

- **Plugin:** agent-runs from the rehearsal branch `rehearsal/2026-11-24` at `5fc5900`. Lane B was editing the `agent-runs` branch at the time, so the proof didn't use it.
- **Host:** Grok Build 1.0.92 with Grok 4.7, interactive in herdr, in always-approve mode.
- **Repo:** `/mnt/scratch/grok-runs-proof/repo`, with the failing `test-all.bash` gate from the 2026-11-23 proof.
- **Hook:** a temporary global Grok hook, built from the plugin's `hooks/grok/agent-runs-gate.json` with each command sent through a wrapper. The wrapper does nothing outside the scratch folder, and inside it sets scratch state and config folders, so the owner's real agent-runs config and state were never used.
- **Config:** `mode = "enforce"`, `idle_minutes = 3`.
- **Notices:** a `notify-send` wrapper logged each call to `logs/notify.log`.

## Results

| Check | Result |
|---|---|
| Same gate failure 3 times in a declared run | pass. At 04:51:16 the run paused and the next `./test-all.bash` was blocked with the reason. A notice went out, Grok wrote `runs/<run>/report.md` and stopped. |
| An owner prompt resumes | pass. A `resume` event, and Grok ran the next command normally. |
| Deadline | pass. The 12-minute run's deadline was 05:03:13. At 05:03:22 the hook blocked the next command and asked for the report. Grok rewrote the report and stopped. The run's status became `wrapping-up`. |
| Run end, 15 minutes after the wrap-up began | pass. At 05:18 the hook blocked `date` with "has ended", and Grok stopped. The status is `ended`. |
| Undeclared session idle 3 minutes | pass. A second Grok session ran `sleep 200`. It paused at 05:07:46 with "No owner prompt for 3 minutes", a notice went out, and Grok wrote `reports/<session>.md` and stopped. |

## Gaps found

1. **The wrap-up and the run end write no event and send no notice.** `events.jsonl` has `declare`, `pause` and `resume`, but nothing at 05:03 or 05:18, and `notify.log` has only the two pauses. The owner learns that a run ended only by looking at the session. For lane B.
2. **A failure streak from before the run counts toward it.** The session failed the gate 3 times before declaring the run, and the streak carried over. So the run paused after just one failure of its own. Either reset the streak when a session binds to a new run, or accept it, since it's the same session failing the same way. For lane B.
3. **Not an agent-runs gap:** Grok's own harness stops a command repeated 8 times with the same arguments. agent-runs' `repeat-call` rule correctly stayed quiet, because each output differed.

## Cleanup

The Grok hook `~/.grok/hooks/agent-runs-grok-proof.json` is removed, and the scratch folder's trust entry is removed from `~/.grok/trusted_folders.toml`, which matches its backup again. Both Grok sessions exited, and the herdr workspace is closed. Evidence stays in `/mnt/scratch/grok-runs-proof/`: the state folder with events, run records and reports, both pane transcripts, and the notice log.
