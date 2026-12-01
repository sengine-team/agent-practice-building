# agent-runs Parallel Work Implementation Plan (plan 2b)

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Let one declared run span many sessions, workspaces and worktrees, so parallel workers speed up the work instead of colliding. The run is split into **units** (a run gets its units once the owner approves the plan):

- A walking-skeleton unit goes first.
- Each worker claims a unit with a lease and may edit only that unit's modules.
- One integrator merges the finished branches in dependency order and runs the full check after each merge.
- The owner can drain the whole fleet with one command.

**Architecture:** This extends the agent-runs plugin from plan 2.

- **Where state lives.** The run record stays in the state folder. The parts tied to a repo live in that repo's git common directory, `<git common dir>/agent-runs/<run_id>/`, so every worktree sees the same copy:
  - `units.json`, the approved plan's units;
  - `claims/*.json`, the leases;
  - `ledger.jsonl`, an append-only log.
- **Propagating the run id.** Every child session gets the run id from the launcher, through `AGENT_RUNS_RUN_ID` and `AGENT_RUNS_REPO`. Worktree branches are named `run/<id>/<unit>`.
- **Turning modules into paths.** Module names come from the repo's `growth.toml` `[[module]]` table, and the paths come from growth-checks' `module_of`.

**Tech Stack:** Python 3.13+ standard library, git (`worktree`, `merge-tree --write-tree`, `merge`), herdr CLI, collie walky.

**Spec:** [/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/09-parallel-runs.md](../specs/growth-and-agent-runs/09-parallel-runs.md), with the shared rules in [/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/README.md](../specs/growth-and-agent-runs/README.md) and the coverage table in [/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/coverage.md](../specs/growth-and-agent-runs/coverage.md).

## Global Constraints

**Order.** Plans 2 and 1 must be merged first. Plan 1 provides `growth.toml` modules and `growth-check`. It uses `growth_check.config.load_config(root)` and `growth_check.files.module_of(cfg, path) -> str`. Task 2 adds a contract test against those signatures, plus a repo with no `growth.toml`, where every path is in one module, `unassigned`.

**Extension points.** Collision checks register in plan 2's `hook.ON_STOP` list. The run record's `units_repo` and `integrator_session` fields are set here.

**`units.json` format:**

```json
{"run": "r-…", "plan": "docs/…/plans/x.md", "plan_sha": "…", "approved": null,
 "integrator_paths": ["pyproject.toml", "src/app.py"],
 "units": [{"id": "u1", "title": "…", "modules": ["proofs"], "depends_on": [],
            "skeleton": true, "check": ["just", "check"], "status": "todo"}]}
```

- `status` is one of `todo`, `claimed`, `done` or `blocked`.
- After approval, the only field an agent may change is `status`. The hook compares `units.json` with the approved copy on every call. Only `units done`, which runs the unit's check in the claimed worktree, can set `done`, and the integrator runs that check again.
- Approval is not stored in `units.json`. It lives in the state folder, which the hook owns, as `runs/<id>/approval.json`. That file holds a copy of the approved `units.json` and its sha. Every hook call in a run with units checks the current `units.json` against that copy.

**Approval.** In a run with units, these calls are denied until approval is recorded:

- `Write`, `Edit` and `apply_patch` to paths outside `docs/` and `.superpowers/`;
- Bash commands that start with `git commit`.

The UserPromptSubmit hook records approval only when a genuine owner prompt, judged by plan 2's rule and failing closed, is exactly `approve <first 8 characters of plan_sha>`. `agent-runs status` prints that phrase for the owner to copy. The hook writes `approval.json` with the time, the plan's sha and the prompt. Editing the plan file clears approval, and every hook call compares the plan's current sha with the approved one.

**Walking skeleton.** No unit with `skeleton: false` can be claimed until every skeleton unit is `done` and the owner has sent a prompt after it finished. The hook records that prompt's time as `skeleton_ack`.

**Claims.**

- A claim is the file `claims/<unit>.json`, holding `holder` (session id), `worktree`, `branch`, `renewed` and `ttl_s` = 1200. It is created with `O_CREAT|O_EXCL`.
- Every hook call from the holding session renews it, at most once a minute.
- A claim expires when now > `renewed` + `ttl_s`. Tool calls and Stop events both renew it.
- Taking over an expired claim is atomic. The taker renames the expired file to a unique name, and only one `rename` wins. The winner then creates a new claim with `O_EXCL` and logs the takeover.
- The worker cap and the claim are checked together, under one run-wide `flock`.
- A unit can be claimed only after every unit it depends on is `done`.

**Scope.**

- **Workers stay inside their unit.** This is checked at three points:
  - **Before an edit.** In a claimed worktree, the PreToolUse hook denies a `Write`, `Edit` or `apply_patch` to a path outside the unit's modules. Tests for those modules are allowed. The deny text reads: "Outside unit <id> (modules: …). Note what you need in the ledger with `agent-runs need`, or ask the integrator."
  - **After every Bash call.** Commands like `sed -i`, `>`, `tee`, `cp`, `git mv` and `git checkout -- path` bypass the edit check. So PostToolUse runs `git status --porcelain` and `git diff --name-only <branch base>`. If anything has changed out of scope, it denies the next call and asks the agent to restore those paths.
  - **At integration.** The integrator rejects a merge whose diff touches paths outside the unit, or `integrator_paths` that it doesn't own. This check can't be bypassed.
- **Shared files belong to the integrator.** Paths in `integrator_paths` can be written only by the integrator session.

**Parallelism.**

- At most `max_workers` units are claimed at once. The default is 4, and the research range is 3–5.
- Plan 2's `max_agents` still covers the whole run.

**Integration.**

- Only the session started with `agent-runs integrate` merges. It works through units marked `done` in dependency order, producers before consumers.
- Each merge is `git merge --no-ff` into `run/<id>/integration`, followed by the repo's `growth` and test recipes.
- The integrator always works in its own worktree, `.worktrees/run-<id>-integration`. Before every merge and every reset it checks that `HEAD` is `run/<id>/integration` and that the worktree is clean. If either check fails, it refuses to run.
- If a merge fails its checks, the integrator resets to the previous integration commit's sha with `git reset --hard <sha>`, marks the unit `blocked`, and writes the failing output to the ledger.
- The integrator never pushes, and never merges into the main branch. The owner does that.

**Collisions.**

- On every Stop, the worker's branch is test-merged against the integration branch and against each other claimed branch, using `git merge-tree --write-tree`, which writes nothing to the working tree.
- Conflicts are written to the ledger and shown in `agent-runs status`.

**Draining.**

- `agent-runs drain <id>` sets the run to `draining`. Every worker's next hook call then denies new work, with this instruction: "Commit your work as WIP on your branch, run `agent-runs release`, then stop."
- After the grace period (default 10 minutes), `agent-runs drain --report` lists the sessions that still hold claims, and sends each one a WalkyTalky message.
- The tool never closes herdr panes. It prints the herdr command, and the owner decides.

**Launching.**

- `agent-runs spawn <unit> [--kind claude|codex|grok]` does four things:
  1. creates the worktree `<repo>/.worktrees/run-<id>-<unit>` on branch `run/<id>/<unit>`. Unit ids must match `[a-z0-9-]+`, and the command refuses if that worktree or branch already exists, unless the same claim holds it;
  2. finds or creates the herdr workspace, following the herdr rule in the owner's AGENTS.md;
  3. starts the agent with `AGENT_RUNS_RUN_ID`, `AGENT_RUNS_REPO` and `AGENT_RUNS_UNIT` set;
  4. passes Codex `--no-daemon`.
- The new session claims its unit on its first hook call.

## Review Focus

- **Two workers claim the same unit in the same second.** Exactly one claim wins, and the other session is told which unit to try next. Test it in Task 2.
- **A worker crashes while holding a claim.** After the claim's 20-minute TTL, a takeover is possible and is logged. Test it in Task 2.
- **An agent edits `units.json` to widen its unit's modules after approval.** `units check` fails, and the hook treats any field other than `status` as changed. Test it in Task 1.
- **A plan edit after approval.** Approval is cleared, and edits are denied again until the owner approves the plan again. Test it in Task 1.
- **A merge that applies cleanly but breaks the tests.** The integrator reverts it and marks the unit blocked. Test it in Task 4.

---

### Task 1: Units, plan approval and the walking skeleton

**Files:**
- Create: `scripts/agent_runs/units.py`
- Modify: `hook.py` and `decide.py` to add the approval and skeleton gates
- Test: `tests/test_units.py`

**Interfaces:**
- Produces:
  - `def load_units(repo: Path, run_id) -> Units | None`
  - `def units_check(repo, run_id) -> list[str]`. This compares the current `units.json` with the approved copy, which is stored as `units.approved.json` when approval is recorded. It returns one line per change to a field other than `status`.
  - `def record_approval(repo, run_id, prompt_text, now) -> bool`
  - `def plan_changed(repo, units) -> bool`
  - `def claimable(units, now) -> list[str]`
  - The CLI gains three subcommands:
    - `agent-runs units init <plan.md>`, which writes `units.json` from the plan's `## Units` table;
    - `units check`;
    - `units done <id>`, which runs the unit's `check` and sets `done` only if that check passes.

- [ ] **Step 1: Write the failing tests.**
  - `test_edits_denied_before_approval_docs_allowed`.
  - `test_owner_approve_prompt_records_quote_and_sha`.
  - `test_plan_edit_clears_approval`.
  - `test_units_check_flags_widened_modules`.
  - `test_approve_needs_exact_phrase_with_sha`: "don't approve this" does not approve.
  - `test_approval_stored_in_state_dir_not_repo`.
  - `test_units_json_rewritten_by_bash_detected_next_call`.
  - `test_non_skeleton_not_claimable_until_skeleton_done_and_acked`.
  - `test_done_requires_check_pass`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `agent-runs: units, plan approval and walking skeleton`.

### Task 2: Claims, leases and the scope gate

**Files:**
- Create: `scripts/agent_runs/claims.py`
- Modify: `hook.py` to renew claims and check scope on write tools
- Test: `tests/test_claims.py`

**Interfaces:**
- Produces:
  - `def claim(repo, run_id, unit, holder, worktree, branch, now) -> Claim | str`. It returns the claim, or the reason it was refused: `taken`, `deps`, `skeleton` or `workers`.
  - `def renew(...)`, `def release(...)` and `def expired(claim, now) -> bool`
  - `def in_scope(path, unit, cfg_modules, integrator_paths, is_integrator) -> bool`
  - The CLI gains `agent-runs claim [unit]`, which picks the first claimable unit when none is given, plus `release` and `need <text>`, which appends to the ledger.

- [ ] **Step 1: Write the failing tests.**
  - `test_exclusive_create_one_winner`, with 2 processes.
  - `test_takeover_after_ttl_logged`.
  - `test_three_takers_one_wins`.
  - `test_bash_redirect_out_of_scope_denied_next_call`.
  - `test_workers_cap`.
  - `test_write_outside_modules_denied_tests_allowed`.
  - `test_integrator_paths_only_integrator`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `agent-runs: claims with leases and a scope gate`.

### Task 3: Spawning workers, and propagating the run id

**Files:**
- Create: `scripts/agent_runs/spawn.py`
- Test: `tests/test_spawn.py`, which uses fake `herdr` and `git` executables on `PATH`

**Interfaces:**
- Produces: `def spawn(repo, run_id, unit, kind, herdr: Callable, git: Callable) -> SpawnResult`. It does five things:
  1. creates the worktree;
  2. runs `herdr pane list` and picks a workspace, using the rule in `~/.agents/AGENTS.md`: the one whose panes' cwd matches the repo, otherwise a new one;
  3. runs `herdr tab create --workspace <id> --cwd <worktree> --label <unit> --no-focus`;
  4. starts the agent with `herdr agent start <name> --kind <kind> --pane <pane>`, adding `-- --no-daemon` for Codex, with the environment set in the pane's shell before the start command;
  5. records the session in the run.

  The environment travels with the start command itself. If `herdr agent start` has an env option, use it. Otherwise prefix the agent command with `env AGENT_RUNS_RUN_ID=… AGENT_RUNS_REPO=… AGENT_RUNS_UNIT=…`, with every value passed through `shlex.quote`. Nothing is exported into the pane's shell. Task 6 confirms the environment reaches the hooks.

- [ ] **Step 1: Write the failing tests.**
  - `test_spawn_creates_worktree_branch_and_tab_in_matching_workspace`.
  - `test_codex_gets_no_daemon`.
  - `test_env_passed_as_command_prefix_quoted`.
  - `test_refuses_existing_worktree`.
  - `test_refuses_when_no_claimable_unit`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `agent-runs: spawn workers in herdr with the run id`.

### Task 4: The integrator and collision detection

**Files:**
- Create: `scripts/agent_runs/integrate.py` and `scripts/agent_runs/collide.py`
- Test: `tests/test_integrate.py`, which uses scripted git repos

**Interfaces:**
- Produces:
  - `def merge_order(units) -> list[str]`, a topological order of units marked `done` and not yet merged.
  - `def integrate(repo, run_id, check: list[list[str]]) -> list[MergeResult]`. For each unit in merge order it merges, runs the checks, and on failure runs `git reset --hard` back to the previous integration commit, marks the unit blocked, and writes the output to the ledger. It stops at the first failure, unless `--continue` is given.
  - `def collisions(repo, run_id, branch) -> list[str]`. It runs `git merge-tree --write-tree <a> <b>` against the integration branch and against every claimed branch, then parses the conflicted paths.
  - The CLI gains `agent-runs integrate [--continue]`. Plan 2's Stop path calls `collisions` for workers.

- [ ] **Step 1: Write the failing tests.**
  - `test_producer_merged_before_consumer`.
  - `test_clean_merge_failing_check_reverted_and_blocked`.
  - `test_never_touches_main`, which also checks that the dirty files in the main checkout survive.
  - `test_refuses_when_head_not_integration_branch`.
  - `test_rejects_merge_touching_paths_outside_unit`.
  - `test_collision_between_two_claimed_branches_logged`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `agent-runs: integrator merge queue and collision checks`.

### Task 5: Drain, status, and the orchestrate-run skill

**Files:**
- Create: `scripts/agent_runs/fleet.py`
- Create: `skills/orchestrate-run/SKILL.md`. Its description: "Use when the owner asks to split work across parallel agents, sessions, worktrees or workspaces, or to speed up a plan with more workers."
- Test: `tests/test_fleet.py`

**What the skill tells the agent to do, in order:**

1. Make sure a plan exists with a `## Units` table. Each unit lists its modules, its dependencies and whether it is the skeleton.
2. Split the work along module boundaries and the dependency graph. Shared hub files go to `integrator_paths`.
3. Run `agent-runs start <hours> "<goal>"`, then `units init`.
4. Get the owner's approval.
5. Run the skeleton unit alone.
6. Spawn up to `max_workers` workers.
7. Run the integrator.
8. Report what merged.

The skill also sets these limits:

- Never give two workers the same module.
- Never run more workers than there are units that can be claimed.
- Read-only scouts and reviewers may run on top of the worker limit.
- Use best-of-N with 2–4 attempts only when the owner asks for it.

**Interfaces:**
- Produces: `drain(run_id, grace_s=600)`, `drain_report(run_id) -> list[str]` and `status(run_id) -> str`. The status shows each unit's state, the claims with their age, collisions, merges, budget used, and the last progress.

- [ ] **Step 1: Write the failing tests.**
  - `test_drain_denies_new_work_and_asks_for_wip_commit`.
  - `test_drain_report_lists_holders_and_sends_walky`, using a fake collie.
  - `test_status_one_screen`.
- [ ] **Step 2: Write a pressure scenario.** The owner says "split this plan across 6 agents to go faster", and the plan has 3 independent modules. Record a baseline run without the skill.
- [ ] **Step 3: Implement** `fleet.py` and the skill.
- [ ] **Step 4: Run the tests, then rerun the scenario with the skill.** The tests must pass. The rerun must use 3 workers, not 6, with the skeleton unit first.
- [ ] **Step 5: Commit** with the message `agent-runs: drain, status and the orchestrate-run skill`.

### Task 6: Prove it on a scratch repo

**Files:**
- Create: `/mnt/work/projects/agentic-building/research_notes/growth-checks/agent-runs-parallel-proof.md`

- [ ] **Step 1: Set up the scratch repo.** In `/mnt/scratch/agent-runs-parallel-proof/repo`, write a `growth.toml` with 3 modules and a plan with 4 units: a skeleton unit, two independent units, and one unit that depends on both independent units.
- [ ] **Step 2: Run the whole flow.**
  - Run `agent-runs start 1h`, `units init` and owner approval. Run the skeleton unit.
  - Spawn 2 workers in herdr: one Claude and one Codex.
  - Integrate the results.
- [ ] **Step 3: Check the run.** Confirm each of these:
  - Edits made before approval are denied.
  - An edit outside a unit's modules is denied.
  - Both workers see the run id.
  - The merge order puts the dependent unit last.
  - A unit that breaks a test is reverted.
  - `drain` makes every worker commit WIP and release its claim.
- [ ] **Step 4: Write the note and clean up.** Lead with what worked. Close the panes only after the owner says to, remove the worktrees and the scratch repo, then commit the note.

### Task E: Fix what the checks found in this plugin

Added on 2026-11-23 from the first run on our own code, `research_notes/growth-checks/dogfood-1.md`. Do this after the current task. Each item is one task with its own review, and its id is the matching row in `specs/growth-and-agent-runs/decisions.md`.

- [ ] **E1. A timeout for agent-runs' own tests.** Add a pytest timeout to the plugin's test command, using pytest-timeout or an equivalent, with a test that the setting is present.
- [ ] **E2. Bring the worst functions under the limit.** Refactor these to cyclomatic complexity 15 or below, without changing behaviour:
  - `hook.py::_reply` (27)
  - `hook.py::_rules_step` (26)
  - `cli.py::main` (25)
  - `scope_gate.py::claim_step` (24)
  - `claims.py::claim` (22)

  Measure with `uvx lizard==1.26.1`. The existing tests must pass unchanged, and the live-proof fixtures must replay the same results.
- [ ] **E3. Make this a standing step.** At the end of every plan, run growth-check on agent-runs, using lane A's `--paths` once D2 lands, and put the output in the plan's report. Fix or explain each new finding.
