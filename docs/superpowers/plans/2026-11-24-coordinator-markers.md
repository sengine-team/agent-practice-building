# Coordinator markers that expire with their coordinator: implementation plan

> **For agentic workers:** use superpowers:subagent-driven-development to carry out this plan task by task.

**Goal:** A worker session started while a coordinator is active is adopted, stays adopted while the coordinator keeps writing its status file, and ends 12 hours after the coordinator's last write. A second pause in one session blocks once more when the report was not rewritten since that pause.

**Spec:** `research_notes/growth-checks/agent-runs-enforcement-proposal.md`, sections "The recommended fix" and "Three more issues to settle before wider enforcement" (first bullet). Decisions 32 and 33 in `docs/superpowers/specs/growth-and-agent-runs/decisions.md`.

**Code:** `/mnt/work/projects/agent-plugins/.worktrees/agent-runs/marketplace/plugins/agent-runs`, branch `agent-runs`. Python under `scripts/agent_runs/`, tests under `tests/`.

## Global constraints

- Decision 32: no rule is enforced. Do not change any rule's mode, default config or shipped config.
- Coordinator marker key: `coord:<status file path>:<session id>`. A session whose run for that key ended never rejoins it.
- An adopted coordinator worker's deadline is the status file's modification time plus 12 hours (`DEFAULT_HOURS * HOUR`), never `now + 12h`.
- A status file whose modification time is 12 hours or more before `now` is never adopted.
- Renewal: on each hook call for a session bound to a run with `source == "coordinator"` and `status == "running"`, re-read the status file's modification time and set the run's deadline to that time plus 12 hours. A run that is not running (paused, wrapping up, ended) is not renewed. A missing status file leaves the deadline as it is.
- Pruning: `markers.json` drops `coord:` keys whose run has ended and whose run file has not been modified for 7 days (`KEEP_SECONDS`, 7 × 86400 s), the age at which the hook deletes other session files. Non-coordinator keys are kept as they are.
- Report freshness: a paused session's first Stop after a pause blocks once when the report is missing, empty, or last modified before the pause began.
- Tests, from the worktree root: `uv run pytest -q --basetemp=/mnt/scratch/pytest-lanes/lane-b marketplace/plugins/agent-runs/tests` (532 pass before this plan). Gate, from the worktree root: `uv run ruff check marketplace/plugins/agent-runs`, `uv run ruff format --check marketplace/plugins/agent-runs`, `uv run basedpyright -p marketplace/plugins/agent-runs`. No suppressions. No function above cognitive complexity 15.
- Work only in the agent-runs worktree. No merge to master, no push, release or install.

## Task 1: per-session coordinator markers with a deadline from the status file

**Files:** `scripts/agent_runs/adopt.py`, `tests/test_adopt.py`.

- `_coordinator` takes the session id. For each status file, read its modification time. Skip it when unreadable or when `now - mtime >= DEFAULT_HOURS * HOUR`. The marker is `f"coord:{status}:{session_id}"`, and the deadline is `mtime + DEFAULT_HOURS * HOUR`. Adopt through `_usable` as today.
- Update the module and `detect_markers` docstrings to say how coordinator markers work now.
- Existing coordinator tests set the status file's modification time explicitly with `os.utime`, relative to the fixed `NOW`.

Tests, each a separate test function:

1. A new session is adopted while the status file is fresh. Its deadline is the file's modification time plus 12 hours, and its marker names the session.
2. A status file last modified 13 hours before `now` is not adopted.
3. A session whose run ended does not rejoin, even after the status file is rewritten with a newer modification time. A different new session is still adopted from the same file.

## Task 2: renew the deadline on each hook call, and prune old coordinator keys

**Files:** `scripts/agent_runs/adopt.py` or a small helper it exports, `scripts/agent_runs/hook.py`, `scripts/agent_runs/runs.py`, `tests/test_hook.py`, `tests/test_runs.py` or `tests/test_adopt.py`.

- A helper, for example `adopt.coordinator_deadline(run) -> float | None`, returns the renewed deadline for a coordinator run from its marker. Parse the status path from the marker by removing the `coord:` prefix and the trailing `:<session id>`. Return None when the file is missing or unreadable.
- In `hook.py`, beside the loop renewal, apply it on every hook call for a bound coordinator run that is running, before the call is judged, so the deadline rule sees the renewed deadline. The run is saved as the hook already saves it.
- In `runs.py`, `remember_marker` prunes `coord:` keys whose run is ended and whose run file is older than `KEEP_SECONDS`. Keep `KEEP_SECONDS` in one place; move it to `runs.py` or `paths.py` if `hook.py` must import it from there.

Tests, each a separate test function, driving `hook.handle` where the hook is involved:

4. A worker stays adopted while the status file is rewritten, and its deadline moves with each rewrite.
5. A worker ends 12 hours after the status file's last rewrite: past that deadline, the deadline rule fires for it as it does for any run.
6. A worker ended by the deadline stays ended while the coordinator keeps writing: its deadline is not renewed and it is not adopted again.
7. Old coordinator keys are pruned: an ended run's key older than 7 days is dropped on the next `remember_marker`; a recent ended key, a running key and a non-coordinator key are kept.

## Task 3: a second pause blocks when the report predates it

**Files:** `scripts/agent_runs/runs.py` (`SessionState`), `scripts/agent_runs/decide.py` (`record`), `scripts/agent_runs/hook.py` (`_empty_report` and its caller), `tests/test_hook.py`.

- Add `paused_at: float | None = None` to `SessionState`, saved and loaded like the other fields. Old session files without it load as None.
- `record` sets `paused_at` from the event's time when it records a pause, and clears it where it clears `paused_reason`. Pass the time in rather than reading the clock.
- The Stop block's report check becomes "report not written since the pause": missing, empty, or modified before `paused_at`. With `paused_at` None it behaves as today.

Tests:

8. An undeclared session is paused, writes its report, is resumed by the owner, and is paused again. Its first Stop after the second pause blocks once. After it rewrites the report, the next Stop does not block.
9. A report written after the pause does not cause a block.
