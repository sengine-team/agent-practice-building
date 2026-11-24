# Grok proof gaps: wrap-up and end notices, and a fresh gate streak per run: implementation plan

> **For agentic workers:** use superpowers:subagent-driven-development to carry out this plan task by task.

**Goal:** The owner hears when a run starts wrapping up and when it ends, as they already do for a pause. A gate-failure streak from before a session joins a run no longer counts toward that run.

**Spec:** `research_notes/growth-checks/agent-runs-grok-proof.md`, section "Gaps found", items 1 and 2. The coordinator chose the reset for item 2.

**Code:** `/mnt/work/projects/agent-plugins/.worktrees/agent-runs/marketplace/plugins/agent-runs`, branch `agent-runs`, base `38554e2`.

## Global constraints

- No rule is enforced (decision 32). Do not change any rule's mode, default config or shipped config. Tests may enforce rules in their own temporary config, as existing tests do.
- Tests, from the worktree root: `uv run pytest -q --basetemp=/mnt/scratch/pytest-lanes/lane-b marketplace/plugins/agent-runs/tests` (549 pass before this plan). Gate, from the worktree root: `uv run ruff check marketplace/plugins/agent-runs`, `uv run ruff format --check marketplace/plugins/agent-runs`, `uv run basedpyright -p marketplace/plugins/agent-runs`. No suppressions. No function above cognitive complexity 15. Never run `uv` from the plugin folder.
- Work only in the agent-runs worktree. No merge to master, no push, release or install.

## Task 1: wrap-up and run end write an event and send a notice

**Files:** `scripts/agent_runs/notify.py`, `scripts/agent_runs/hook.py` (`_judge`), `tests/test_hook.py` and the notify tests.

- When the hook's `record` moves a run's status to `wrapping-up` or to `ended`, log one event and send one notice, the same way a pause does today through `notify`. Only on the change: a run already wrapping up or already ended logs and notifies nothing more.
- Event names: `wrap-up` and `end`. Each event carries `run`, `session`, `reason` and `report`, and the `end` event carries `by="deadline"` so it differs from the owner's `agent-runs end` event (`by="owner"`, in `cli.py`).
- The notice line uses the run's `notify` command, as a pause does: `Run <id> is wrapping up: <reason> Report: <report>` and `Run <id> ended: <reason> Report: <report>`. The pause line stays `Run <id> paused: …`.
- A failing notify command never stops the hook; it logs `notify-error` as today.
- `agent-runs end` by the owner keeps its existing event and sends no notice: the owner did it.

Tests:

1. A run past its deadline, with the deadline rule enforced, logs one `wrap-up` event and runs the notify command once with the wrapping-up line; further calls while wrapping up add neither.
2. Fifteen minutes later the run ends: one `end` event with `by="deadline"`, one notice with the ended line; further calls add neither.
3. The pause notice and `pause` event are unchanged.

## Task 2: a session that joins a new run starts with no gate-failure streak

**Files:** `scripts/agent_runs/hook.py` (`_bind`), `scripts/agent_runs/runs.py` (`bind_session`), `tests/test_hook.py`.

- When a session binds to a run other than the one it was bound to, including from no run, clear `session.gate_signatures`. Rebinding to the same run keeps the streak.
- Cover every binding path: `_bind` in the hook (adoption, `agent-runs start`, the environment variable, the rebind on start) and `runs.bind_session` (the pending claim).
- The run-wide gate-rate counter (`run.gate_times`) is untouched.

Tests:

4. A session fails the gate the same way 3 times before declaring a run, then declares it with `agent-runs start` and fails once more: the `gate-repeat` rule does not pause it. Two more identical failures do.
5. A session bound through the pending claim also starts with an empty streak.
6. A repeated bind to the same run keeps the streak.
