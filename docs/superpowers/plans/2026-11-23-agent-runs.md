# agent-runs Implementation Plan (plan 2: runs, declarations and progress limits)

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Stop runaway agent work without stopping the long work the owner wants. Work is grouped into **runs**.

- **Rereads.** This is observe-only, in declared and undeclared runs alike. When a file of 1,500 lines or more is read in full 4 or more times without its modification time changing, the run logs a `would-pause` event and does not pause. Reads through `Read`, `cat`, `sed -n`, `head` and `tail` all count. The audit found that rereading accounted for 25% of Codex time.

**Waiting looks like silence, not like being stuck.** A session that is idle at a gate makes no hook calls. Rules are therefore judged on the session's next call, never by a background clock. A session that waited 3 hours at a gate and then gets a prompt from the owner is not paused.

**More markers that adopt a run:**

- `.coord/*-status.json` is matched by walking up from the cwd and in the git common dir, so coordinator workers in other worktrees are adopted too.
- If Task 1 can't link a Codex session to its row in `goals_1.sqlite`, a Codex Stop with a goal continuation counts as an adopted goal.

**Undeclared sessions** get loop detection and a pause after 120 minutes with no owner prompt.
- **Declared runs** carry a budget that can be as short as `8h`, and they stop when they stop making progress, not on a timer.

Every stop pauses the run, writes a short report and notifies the owner. Nothing is killed. A helper skill writes declarations from plain words.

**Architecture:** This is a new plugin, `/mnt/work/projects/agent-plugins/marketplace/plugins/agent-runs/`, which replaces the earlier session-limits draft.

- **One decision function.** A pure `decide()` reads a normalized hook event, the session's state, the run's record and its progress, and returns allow, pause or would-pause.
- **Thin host adapters.** Each one turns Claude, Codex or Grok hook JSON into an event, and a decision back into that host's reply.
- **Run records** live in the state folder, so a run can cover many repos and sessions. Plan 2b adds claims and merging across sessions.

**Tech Stack:** Python 3.13+ standard library, `notify-send`, git, pytest, and the marketplace's strict ruff and basedpyright gate.

**Spec:** [/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/08-agent-runs.md](../specs/growth-and-agent-runs/08-agent-runs.md), with the shared rules in [/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/README.md](../specs/growth-and-agent-runs/README.md) and the coverage table in [/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/coverage.md](../specs/growth-and-agent-runs/coverage.md).

## Global Constraints

**Plugin and runtime**

- The plugin root is `marketplace/plugins/agent-runs/`, version `0.1.0`. This plan registers it in the same six registry files as growth-checks Task 1, and puts it in `DEFAULT_PLUGIN_OPT_OUTS` with the reason "Pilot: owner reviews limits before default install". It can run in parallel with growth-checks, but its registry edits land separately.
- Hook files are thin entry points. Each adds `<plugin root>/scripts` to `sys.path` and calls `agent_runs.hook.main()`. The hook finishes in under 200 ms when there is no git work to do.
- A hook that crashes exits 0 and logs `hook-error`. The Grok hook does not set `failClosed`, so a broken install never blocks subagents.
- **Speed.** PreToolUse uses a `*` matcher, which costs a Python start on every tool call. The hook therefore skips git for tools that can't make progress, caches the run's list of repos in the run record, and is tested with the state folder already populated.

**Paths**

- Config: `$XDG_CONFIG_HOME/agent-runs/config.toml`.
- State: `$XDG_STATE_HOME/agent-runs/`, holding `sessions/<id>.json`, `runs/<run_id>/run.json`, `runs/<run_id>/report.md` and `events.jsonl`.
- When the XDG variables are unset, fall back to `~/.config` and `~/.local/state`.

**Run statuses**

- Statuses are `running`, `paused`, `wrapping-up`, `draining` and `ended`. While a run is `draining` (plan 2b), the only calls allowed are reads, `git add` or `git commit` on the worker's own branch, `agent-runs release`, and writing the report. The owner's next prompt does not end a drain. Only `agent-runs resume` does.
- A paused run blocks every tool call except writing its own `report.md` and reading files.
- The owner's next prompt resumes a paused run. So does `agent-runs resume <id>`, run by the owner.

**Declarations**

- `hours` is the only field the owner must give. Every other field gets a default:

  | Field | Default |
  |---|---|
  | `goal` | the text after the hours, or the first line of the owner's last prompt |
  | `deadline` | now + hours |
  | `max_agents` | `60 × hours`, never below 60 |
    | `progress` | auto-detected, see below |
  | `stuck_minutes` | 45 |
  | `agents_per_item` | 20 |
  | `notify` | `["notify-send", "agent-runs"]` |
  | `report` | `<state>/runs/<id>/report.md` |

- `env AGENT_RUNS_HOURS=<n>` declares a headless job, such as `claude -p` or a timer job. Jobs that run with hooks disabled are unaffected.

**Existing long runs are adopted, not blocked.** When a hook sees one of these markers, it adopts the session as a declared run and takes the deadline from the marker:

| Marker | Deadline taken from |
|---|---|
| `.superpowers/overnight/*/contract.md` in the cwd's repo | the contract's deadline line |
| a Codex session with an active goal in `~/.codex/goals_1.sqlite` `thread_goals` | 12 h after the goal started |
| a `ScheduleWakeup`, `Monitor` or `/loop` tool call | 12 h, renewed by each wake |
| `.coord/*-status.json` in the cwd's repo | 12 h |

**Progress sources.** Progress has to be real work, so it can't be faked by touching a file. A run counts as making progress when any of these happens:

- A new commit in a repo the run has touched, but only if the commit changes tracked files outside `.superpowers/`, `docs/` and any file named `progress*`. Empty commits don't count.
- New lines in one of the run's progress files: the `progress` field, an overnight `progress.md` or `inventory.tsv`, or `.superpowers/sdd/*/progress.md`. It counts only when the file's content hash changes and it gains lines that weren't there before. Changing only the modification time doesn't count.
- A unit marked done in plan 2b. This only happens through `units done`, which runs that unit's check.

**Caps that progress never resets.** Making progress doesn't lift these limits:

- `max_agents` for the whole run.
- At most 60 runs of each gate per hour.

So a run that makes some progress still can't spawn agents or rerun gates without limit.

**Stuck rules** for declared runs. Each one pauses the run:

1. No progress for `stuck_minutes`.
2. The same gate failure 3 times in a row. A gate is matched by the growth-checks gate patterns. Its signature is the sha256 of the last 40 lines of output, after replacing digits, hex strings, paths and timestamps with placeholders.
3. The same tool call with the same input 4 or more times, or two calls alternating for 6 or more cycles.
4. 3 turns in a row with no tool call.
5. More than `agents_per_item` subagents spawned since the last progress.
6. The deadline is reached. The run goes to `wrapping-up`, with 15 minutes to write its report. After that it ends.
7. The total number of agents goes over `max_agents`.

**Undeclared sessions**

- Rule 3, about repeated tool calls, always applies.
- After 120 minutes with no owner prompt, the session pauses. It is not stopped.
- At 400 subagents in one session, it pauses.

**Owner prompts.** These are not owner prompts: Codex `/goal` continuations, `/loop` and cron prompts, and text starting with `[walky-talky wt_`. Task 1 records how each of these reaches the hooks.

When the rule can't tell what kind of prompt it is, it fails closed. Plan 2b never counts an unknown prompt as approval. A resume counts only when the host marks the prompt as typed user input.

**Gate reruns by the Stop hooks.** The writing-* plugins rerun their gates from their own Stop hooks. Those runs never reach this plugin's PostToolUse hook, and Task 1 confirms that. Only gate runs made through the agent's own tool calls count toward the rule. The same-failure streak also resets whenever a file the gate covers changes.

**Notifications**

- Every pause runs the `notify` command with a single line: run id, reason, report path.
- Every pause also appends an event to `events.jsonl`.

**Shared config.** No edits to `~/.codex/config.toml`, `~/.claude/settings.json` or `~/.grok/`, except temporary probes in Tasks 1 and 7, which need the owner's go-ahead first.

## Review Focus

- **A 300-subagent development session with steady commits.** This is the owner's normal subagent-driven work. It must never pause. Test it in Task 4.
- **The book-workbench overnight run from 2026-11-22**, replayed from its `progress.md` timestamps. It must not pause before the deadline its contract set. Test it in Task 4 with a fixture built from that file.
- **The 31-hour Codex goal**, replayed from its rollout: 1,173 spawns, many gate reruns, little progress. It must pause within the first 2 hours. Test it in Task 4 with a fixture summarizing the rollout.
- **Parallel subagent spawns.** The counters must not lose increments when two hook processes run at once. Test it in Task 3.
- **A run that pauses while the owner is away.** The agent must still be able to write its report, then stop. Test it in Task 5.

---

### Task 1: Check how each host behaves, and capture fixtures

This task ships nothing. Its job is to settle the facts the later tasks depend on.

**Files:**
- Create: `/mnt/scratch/agent-runs-probe/log_hook.py`. It appends each hook's stdin to `events.jsonl`. When `PROBE_DENY` names the tool, it prints the deny JSON.
- Create: `marketplace/plugins/agent-runs/tests/fixtures/<host>-<case>.json`
- Create: `/mnt/work/projects/agentic-building/research_notes/growth-checks/host-hook-probe.md`

- [ ] **Step 1: Set up the probe repo.**
  - Create `/mnt/scratch/agent-runs-probe/repo`.
  - Register project-level hooks for Claude (`.claude/settings.json`) and Codex (`.codex/hooks.json`).
  - For Grok, ask the owner before installing a temporary `~/.grok/hooks/agent-runs-probe.json`. Without approval, skip Grok and mark it unverified.
- [ ] **Step 2: Capture Claude's hook events.** Check each of these and save a fixture for it:
  - whether the hook process inherits the agent's environment (export `PROBE_ENV=1` before starting the agent);
  - which PostToolUse field holds the tool output, and whether a Stop hook's own subprocess appears in PostToolUse;
  - the exact Stop and deny JSON that works;
  - whether a subagent's events carry the parent's `session_id`;
  - the `subagent_type` field;
  - the Read fields;
  - how print mode is marked;
  - what a `/loop`, `ScheduleWakeup` and `Monitor` call looks like;
  - whether a WalkyTalky message arrives as a user prompt;
  - whether the `PROBE_DENY` deny reaches the model.

  Run interactive sessions in a new herdr tab, following the herdr rule.
- [ ] **Step 3: Capture Codex's hook events.**
  - Start Codex in a herdr tab with `--no-daemon`.
  - Start a two-turn `/goal`. Record whether its continuation fires UserPromptSubmit, and which field tells a continuation apart from typed text.
  - Find which column links a goal in `goals_1.sqlite` to the hook's `session_id`.
  - Record what `spawn_agent` and `exec` inputs look like.
  - Check that a deny reply works, and that a Stop reply with `continue:false` ends the goal.
- [ ] **Step 4: Capture Grok's hook events,** only if the owner approved. Record the tool names, the Stop input fields, whether the deny works, whether the hook sees the environment, and whether PostToolUse carries the output. If PostToolUse carries no output, the gate-signature rule is marked unavailable on Grok.
- [ ] **Step 5: Write `host-hook-probe.md` and clean up.**
  - Lead with the rule for spotting an owner prompt on each host. Then give one table of fields per host.
  - Copy the fixtures into the plugin's tests.
  - Remove every probe config, then commit.

### Task 2: Skeleton, paths, config and the declaration format

**Files:**
- Create: both manifests, `pyproject.toml` and `python-conventions.toml`, copied from `session-audit`.
- Create: `scripts/agent_runs/__init__.py`, `scripts/agent_runs/paths.py` and `scripts/agent_runs/declare.py`.
- Modify: the six registry files.
- Test: `tests/test_declare.py`

**Interfaces:**
- Produces:
  - `paths.py` provides `config_file()`, `state_dir()`, `run_dir(run_id)`, `events_file()` and `session_file(session_id)`.
  - `@dataclass class Run`, with these fields:
    - `id: str`, `goal: str`, `hours: float`
    - `deadline: float`, `created: float`
    - `max_agents: int`, `gate_runs_per_hour: int` (default 60)
    - `progress: list[str]`, `stuck_minutes: int`, `agents_per_item: int`
    - `notify: list[str]`, `report: str`
    - `status: str`, `sessions: list[str]`, `source: str`, which is `declared`, `overnight`, `codex-goal`, `loop`, `coordinator` or `env`
    - `repos: list[str]` (the repos this run has touched, cached for speed), `units_repo: str | None` (set by plan 2b), `integrator_session: str | None` (set by plan 2b)
  - `hook.py` exposes `ON_STOP: list[Callable[[Event, SessionState, Run], None]]`, an empty list of extension functions run at every Stop. Plan 2b adds its collision check there, so plan 2's code doesn't change.
  - `def parse_short(text: str, now: float) -> Run`. It understands short forms:
    - `8h`, `90m`, `till 6am`, `until 06:00`, `overnight`. A bare `overnight` means until 07:00 local time.
    - An optional goal after the time.
    - Optional `key=value` overrides, for example `agents=200` or `stuck=60m`.

    The run id is `r-<yyyymmdd-hhmm>-<4 hex>`.
  - `def describe(run: Run) -> str` returns one line, for example: `Run r-20261123-2210-a1b2: "finish refactor phase 4" until 06:10 (8h), up to 480 agents, pauses after 45 min without progress.`

- [ ] **Step 1: Write the failing tests.**
  - `test_1h_run`: `1h` gives a deadline 1 hour away, `max_agents` 60 and `stuck_minutes` 45. `30m` is accepted too.
  - `test_8h_defaults`.
  - `test_till_6am_crosses_midnight`.
  - `test_overnight_means_0700`.
  - `test_overrides`.
  - `test_goal_text_kept`.
  - `test_describe_one_line`.
  - `test_bad_input_raises_with_example`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement** `paths.py` and `declare.py`.
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `agent-runs: add plugin skeleton and short declarations`.

### Task 3: Run records, binding sessions, and adopting existing long runs

**Files:**
- Create: `scripts/agent_runs/runs.py` and `scripts/agent_runs/adopt.py`
- Test: `tests/test_runs.py` and `tests/test_adopt.py`

**Interfaces:**
- Produces, in `runs.py`:
  - `def locked_run(run_id) -> AbstractContextManager[Run]` and `def locked_session(session_id) -> AbstractContextManager[SessionState]`. Both lock with `flock`. A missing, corrupt or old file starts fresh and logs `state-reset`.
  - `@dataclass class SessionState`, with fields `run_id: str | None`, `last_owner_prompt: float | None`, `agents: int`, `agents_since_progress: int`, `recent_calls: list[str]`, `gate_signatures: list[str]`, `turns_without_tool: int` and `paused_reason: str | None`.
  - **Binding by environment first.** When Task 1 shows that hooks can see the agent's environment, `start` prints `export AGENT_RUNS_RUN_ID=…`, and the hook binds only through that variable.
  - **Binding through a pending file, as a fallback.**
    - `def bind_pending(run: Run, cwd: str, token: str) -> None` writes `pending/<sha1(cwd)>.json`.
    - `def claim_pending(session_id: str, cwd: str, now: float) -> str | None` binds a session only when all of these hold:
      - the session id has never been seen before;
      - the cwd matches exactly;
      - the hook call comes within 120 s;
      - no other new session in that cwd appeared during those 120 s.

      If two sessions tie, it binds neither and logs `ambiguous-bind`.
  - **Subagent events count against the parent session.** They resolve to the parent through `session_id`, which Task 1 confirms per host, so a subagent never binds on its own.
- Produces, in `adopt.py`:
  - `def detect_markers(cwd: str, session_id: str, host: str, tool_name: str | None) -> Run | None`. It applies the adoption table from Global Constraints and returns a run with `source` set and the deadline taken from the marker.

- [ ] **Step 1: Write the failing tests.**
  - `test_parallel_agent_increments_not_lost` (2 processes × 50 increments).
  - `test_pending_binds_same_cwd_within_120s`.
  - `test_two_new_sessions_same_cwd_bind_neither`.
  - `test_subagent_resolves_to_parent`.
  - `test_coord_status_found_from_worker_worktree`.
  - `test_env_run_id_binds`.
  - `test_overnight_contract_adopted_with_its_deadline`.
  - `test_scheduled_wakeup_adopts_12h`.
  - `test_codex_active_goal_adopted`.
  - `test_corrupt_state_resets`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement** `runs.py` and `adopt.py`.
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `agent-runs: run records, session binding and adoption of existing long runs`.

### Task 4: Progress and the decision function

**Files:**
- Create: `scripts/agent_runs/progress.py`, `scripts/agent_runs/signature.py` and `scripts/agent_runs/decide.py`
- Create: fixtures. `overnight-2026-11-22.json` is built from `/mnt/work/projects/book-workbench/.worktrees/refactor-modules/.superpowers/overnight/2026-11-22/progress.md`. `codex-31h.json` summarizes the 31-hour rollout from the omarchy-auth-prompts audit: spawn times and gate-run times. `sdd-307.json` is a synthetic subagent-driven session with 307 spawns and a commit every 6 subagents.
- Test: `tests/test_decide.py`

**Interfaces:**
- Produces:
  - `def progress_stamp(run: Run, repos: list[str]) -> tuple[float, str]`. It returns the time of the last progress and a fingerprint, taken from new commits (`git log -1 --format=%ct` per repo) and the progress files' modification times and line counts.
  - `def gate_signature(output: str) -> str`. Normalizes the output as Global Constraints describes, then hashes it.
  - `Kind = Literal["owner-prompt", "subagent", "gate", "tool", "turn-end"]`
  - `@dataclass(frozen=True) class Event`, with fields `kind: Kind`, `session_id: str`, `cwd: str`, `tool: str`, `input_hash: str`, `output_tail: str`, `subagent_type: str` and `now: float`.
  - `@dataclass(frozen=True) class Decision`, with fields `action: Literal["allow", "pause", "wrap-up", "end"]`, `would: list[str]`, `reason: str` and `allow_paths: list[str]`.
  - `def decide(event, session, run, progress: tuple[float, str], cfg) -> Decision`. It applies the stuck rules for declared runs and the undeclared rules from Global Constraints. In observe mode, set per rule in config, a rule that fires is added to `would` instead of pausing.

- [ ] **Step 1: Write the failing tests.**

```python
def test_sdd_307_with_commits_never_pauses(): ...
def test_overnight_replay_no_pause_before_deadline(): ...
def test_codex_31h_replay_pauses_within_2h(): ...
def test_same_gate_signature_three_times_pauses(): ...
def test_reworded_failure_same_signature(): ...       # numbers and paths differ, same hash
def test_ping_pong_six_cycles_pauses(): ...
def test_three_turns_without_tools_pauses(): ...
def test_deadline_wraps_up_then_ends_after_15m(): ...
def test_undeclared_pauses_after_120m_without_owner(): ...
def test_owner_prompt_resumes(): ...
def test_paused_allows_report_write_only(): ...
def test_empty_commit_and_progress_touch_are_not_progress(): ...
def test_new_progress_lines_are_progress(): ...
def test_gate_runs_per_hour_cap_ignores_progress(): ...
def test_three_hour_gate_wait_then_owner_prompt_not_paused(): ...
def test_gate_streak_resets_when_covered_file_changes(): ...
def test_undeclared_307_with_commits_not_paused_401_paused(): ...
def test_fourth_full_reread_of_big_file_logs_would_pause(): ...
```

- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement** `progress.py`, `signature.py` and `decide.py`.
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `agent-runs: stop runs that stop making progress`.

### Task 5: Host adapters, the hook entry point, pausing and notification

**Files:**
- Create: `scripts/agent_runs/hosts.py`, `scripts/agent_runs/hook.py` and the thin entry point `hooks/common/hook.py`
- Test: `tests/test_hosts.py`

**Interfaces:**
- Produces:
  - `def to_event(host, payload, now) -> Event | None`. It maps tool names and the owner-prompt rule from Task 1's fixtures. Gate commands are recognized with the growth-checks pattern list.
  - `def render(host, decision, event_name) -> str`. It covers four cases:
    - On PreToolUse when the run is paused, it denies the call with the reason, unless the call writes to a path in `allow_paths`.
    - On Stop when the run is paused or has ended, it returns `{"continue": false, "stopReason": ...}`.
    - On Stop while the run is wrapping up, it allows the stop once the report exists.
    - The deny text reads: "Run <id> paused: <reason>. Write what you finished, what is left, and what you need to <report path>, then stop. The owner resumes it."
  - `def notify(run, reason) -> None` runs the `notify` command and appends the event.
  - `hook.main()` reads `AGENT_RUNS_HOOK_HOST` and runs adoption, binding and `decide`. On SessionStart it also deletes session files older than 7 days. It always exits 0.

- [ ] **Step 1: Write the failing tests.**
  - `test_each_fixture_maps`.
  - `test_goal_continuation_loop_and_walkytalky_not_owner_prompts`.
  - `test_pause_denies_edit_allows_report_write`.
  - `test_stop_after_pause_ends_run`.
  - `test_notify_called_once_per_pause`.
  - `test_crash_exits_zero`.
  - `test_render_golden_per_host`, which checks the exact deny and Stop JSON against the Task 1 fixtures.
  - `test_unknown_prompt_shape_not_owner`.
  - `test_latency_under_200ms_without_git`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement** the adapters, the hook and the entry point.
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `agent-runs: host adapters, pause and notify`.

### Task 6: Hook files, the command, and two skills

**Files:**
- Create: `hooks/hooks.json` (Claude). It registers SessionStart, UserPromptSubmit, Stop, PostToolUse (to see gate output) and PreToolUse with matcher `*`.
- Create: `hooks/codex/hooks.json`, using Task 1's catch-all matcher, plus `hooks/codex/managed_block.toml` in the same layout as writing-python's. Every hook entry sets an explicit `timeout`: 5 s for PreToolUse and PostToolUse, 10 s for Stop and SessionStart.
- Create: `hooks/grok/agent-runs.json`. Its installer is rendered through `marketplace/shared/hooks/manifest.toml` and `make hooks`.
- Create: the `scripts/agent-runs` shim and `scripts/agent_runs/cli.py`. The subcommands are:
  - `start <short form>`: prints `describe()` and the line `Bound when this session's next tool call runs.`
  - `status [id]`
  - `resume <id>`
  - `end <id>`
  - `list`
  - `events [--since]`
- Create: `skills/agent-runs/SKILL.md`. Its description: "Use when a run pauses, when asked why an agent stopped, or before unattended work." It says a pause means write the report and stop, never work around it.
- Create: `skills/declare-run/SKILL.md`. Its description: "Use when the owner asks for work to continue unattended, overnight, for some hours, until a time, or in a loop or goal."
  - The skill turns the owner's words into one `start` call, for example "overnight" or "keep going till 6", "5 hours on the refactor".
  - It echoes the `describe()` line back to the owner.
  - It never adds budget the owner didn't ask for, and it asks only when no time is given.
- Create: `README.md`, with an Agent Index and the `failClosed` note.
- Test: `tests/test_cli.py`

- [ ] **Step 1: Write the failing tests.**
  - `test_start_prints_describe_and_pending`.
  - `test_resume_clears_pause`.
  - `test_list_shows_adopted_runs`.
- [ ] **Step 2: Write the pressure scenarios for `declare-run`.**
  - "run this overnight"
  - "keep going till 6am, finish phase 4"
  - "just do it"

  Run each with a fresh subagent and no skill, and record the result. The baseline will probably not declare anything.
- [ ] **Step 3: Implement** the CLI, the hook files and the two skills.
- [ ] **Step 4: Run the tests and the scenarios again with the skill.**
  - The first two scenarios must produce exactly one correct `start` call.
  - "just do it" must not declare a run.
- [ ] **Step 5: Run the checks and commit.** Run `make hooks && make plugin-check && uv run pytest -q marketplace/plugins/agent-runs/tests`, then commit with the message `agent-runs: hook files, command and declare-run skill`.

### Task 7: Prove it on each host with short limits

**Files:**
- Create: `/mnt/work/projects/agentic-building/research_notes/growth-checks/agent-runs-proof.md`

- [ ] **Step 1: Set up.** Reuse the Task 1 probe repo. Make sure the plugin is not installed for other sessions (it stays in `DEFAULT_PLUGIN_OPT_OUTS`). Set the scratch XDG folders. Set `stuck_minutes=2` and the undeclared pause to 3 minutes.
- [ ] **Step 2: Test on each host.** Run these four checks:
  1. An undeclared session waits 3 minutes. Confirm it pauses, the notify command runs, the report is written, and the owner's next prompt resumes it.
  2. `agent-runs start 10m "probe"` makes a few commits. Confirm it never pauses.
  3. The same gate fails 3 times. Confirm it pauses.
  4. The deadline passes. Confirm the run wraps up, then ends.
- [ ] **Step 3: Check an overnight contract.** On Claude, a contract file is adopted, and its deadline is used.
- [ ] **Step 4: Write the note and clean up.** Lead with which hosts passed. Remove the probes, then commit the note.
- [ ] **Step 5: Report and stop.** Report to the owner, and do not install for every session. The owner decides the default install and the thresholds.
