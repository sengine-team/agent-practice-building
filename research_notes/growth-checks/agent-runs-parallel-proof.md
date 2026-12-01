# agent-runs parallel runs: live proof on Claude and Codex

**All six checks in plan 2b, Task 6 passed on a scratch repo with one Claude orchestrator, three Claude workers and one Codex worker. The proof found eight bugs, and each was fixed with tests and reviewed.**

The proof ran on 2026-11-23 in `/mnt/scratch/agent-runs-parallel-proof/repo`, using the plugin from branch `agent-runs` of agent-plugins. The run was `r-20261123-1613-8c6b`. The live checks ended at commit 087296e.

## How the proof was set up

- **Repo.** `growth.toml` declared three modules: `core`, `fmt` and `report`. The plan had four units:

  | Unit | Module | Depends on | Role |
  |---|---|---|---|
  | `skel` | core | none | walking skeleton: the `Item` model |
  | `fmt` | fmt | none | format one item as a line |
  | `total` | core | none | order total |
  | `report` | report | fmt, total | report from lines and total |

  Each unit's check was a small Python script. The integrator ran `tests/run_all.py`, which runs every check whose code exists, as the repo-level check.
- **Hooks.** Claude and Codex used project-level hooks in the repo, which the worktrees inherit. A wrapper named the host and ran the plugin's hook entry.
- **State.** The plugin's default state folder, `~/.local/state/agent-runs`, was a symlink into `/mnt/scratch/agent-runs-parallel-proof/state` for the proof. This let every session and the CLI share one state folder while the data stayed in scratch.
- **Sessions.** The orchestrator was Claude Code in its own herdr workspace. It ran `start`, `units init`, `spawn`, `integrate` and `drain`. I typed the owner's prompts into it. `agent-runs spawn` opened every worker in a new tab of that workspace.

## Result of each of the six checks

| Check | Result | Evidence |
|---|---|---|
| 1. Edits before approval are denied | pass | The orchestrator's Write to `src/core/model.py` was denied with the approval phrase `approve e2af0837`. The owner prompt `approve e2af0837` recorded the approval in the state folder. |
| 2. An edit outside the unit's modules is denied | pass | The `fmt` worker's Write to `src/report/report.py` was denied with "Outside unit fmt (modules: fmt). Note what you need in the ledger with `agent-runs need`, or ask the integrator." |
| 3. Both workers see the run id | pass | The Claude `fmt` worker and the Codex `total` worker each claimed their unit on their first hook call. The run id and unit reached them through `herdr tab create --env`. |
| 4. The dependent unit merges last | pass | The integration branch merged `skel` (9d26090), then `fmt` (c227f82), then `total` (3cc5b8b), then `report` (920afd6). |
| 5. A unit that breaks a test is reverted | pass | On request, the Codex worker renamed `Item.name` to `title`. Its own check passed, but `run_all.py` failed. The integrator backed the merge out and marked `total` blocked, leaving the integration tip at c227f82. The worker was told why on its next call. It restored the field, then ran `units unblock` and `units done`, and the next `integrate` merged it. |
| 6. Drain makes every worker commit WIP and release | pass after fixes 7 and 8 | After `drain`, the next call of each worker was denied with "Commit your work as WIP on your branch, run `agent-runs release`, then stop." The two Claude workers released. The Codex worker was idle, so once the 10-minute grace ended, `drain --report` messaged it. Collie held the message until the worker's input box cleared, and the receipt said so. Then collie typed it in and the worker released. `--wake` was not used. |

The walking skeleton held throughout. `fmt` and `total` could be claimed only after `skel` merged and the owner replied.

The main branch stayed at its first commit, and the main checkout had no tracked changes.

## Bugs the proof found, and their fixes

Each fix is on branch `agent-runs` with tests. Fixes 1–4, 6 and 8 were reviewed before the proof used them. Fixes 5 and 7 were used live while their reviews were still running, and both reviews then approved them.

1. **Progress counted other branches (03bf922).** This regression came from the final review's fix wave. A commit on any local branch counted as the run's progress, so another session's work could hide a stuck run. Now a run without units counts only `HEAD`, and a run with units counts `HEAD` plus its own `run/<id>/*` branches.
2. **herdr rejected `--label=<unit>` (86b1cdf).** Spawn now passes `--label` and the value as two arguments.
3. **Another plugin's file blocked every worker (6df0293).** The owner's docgraph plugin writes an untracked `.docgraph/session-start-sha` at session start. The scope check after shell calls counted it as out of scope and denied every call. The remedy it gave was to delete the file. Claude's auto mode refused that deletion as undermining oversight, so the worker was stuck. The check now looks only at tracked changes: staged, unstaged and committed. An untracked file counts once it is staged or committed, and the integrator checks every committed path.
4. **Check output blocked the merge (86c19a6).** The repo check left untracked `__pycache__` folders in the integrator's worktree, and the integrator treated that as "a check changed the worktree". It now ignores untracked files and runs `git clean -fd` in its own worktree after the checks. A moved HEAD or a tracked change still blocks.
5. **A startup prompt stopped spawn (9661544).** Codex showed its first-run folder-trust prompt and then a hooks-review prompt, so `herdr agent start` reported the agent as not ready. Spawn gave up without logging the spawn or sending the brief. Now it logs the spawn, tells the owner which pane is waiting, and `agent-runs spawn <unit> --resume` sends the brief later.
6. **`--resume` needed guards (a8c5b12).** The review of fix 5 found three gaps. Resume now refuses an agent in a different pane, a unit someone else holds or has finished, and a brief that was already sent.
7. **Drain refused a chained command (5001af9).** A draining Claude worker ran its WIP commit and `agent-runs release` as one chained shell command. The drain allowance accepted only single commands, so the worker stopped while still holding its claim. A chain is now allowed when every part is an allowed drain command, with no pipes, redirects or substitutions.
8. **The drain report hid the WalkyTalky receipt (087296e).** It printed "Messaged" for any exit 0, but collie had held the message. It now prints collie's receipt, and `drain --report --wake` asks collie to type the message into an idle session.

## Open issues for the owner

- **A session outside any unit can write in the main checkout after approval.** The spec scopes only workers. After the owner approved the plan, the orchestrator wrote a file in the main checkout without being asked to.
- **Codex asks for approval for every write outside its worktree.** This happened live for each `git commit`, because the worktree's git data lives in the main repo's `.git`. It happened for `units done`, `units unblock` and `release` too, as my approval loop logged, because the units store and the state folder sit outside the worktree. Each prompt was approved once, never with "don't ask again". An unattended Codex worker will stop at each of these.
- **First use of a folder needs the owner.** Claude asked whether to trust the repo's folder and its hooks. I saw this on screen when the orchestrator started, before the pane transcripts begin. Codex asked twice. Once was to trust the folder, which it applied to the repo root. The other was to trust the five hooks. Spawn now waits for these prompts instead of failing.
- **The drain allowance blocked `collie walky inbox <id>`.** This did no harm, because the deny text itself carries the instruction. Reading one's own inbox could still be allowed.
- **Status shows no claims once every unit is merged**, even though three claims were still held.
- **Hook latency was not measured live.** The final review asked for the 95th-percentile PreToolUse time with four workers.
- **Grok was not run.** The plan asked for one Claude worker and one Codex worker.

## Fixes planned next

- **Task E of plan 2b**, added from the first growth-check run on this plugin: a test timeout (E1), the five most complex functions brought to complexity 15 or below (E2), and growth-check as a standing end-of-plan step (E3).
- **Minor findings the final review deferred for the owner:**
  - two spawns of one unit at the same moment can share a worktree;
  - re-approval no longer rejects units whose status is not todo, for any unit;
  - an interrupted merge is re-queued with no limit;
  - a `merged` ledger entry is trusted for any ancestor commit;
  - a few casts remain in older modules.

  The full list is in a copy of the controller’s task ledger for plan 2b, `/mnt/scratch/agent-runs-probe/lane-b-plan-2b-ledger.md`, taken when the plan finished, because the working ledger is deleted then.

## What was removed and what was kept

- **Removed:** the herdr workspace and all its tabs, which I had created; the scratch repo and its worktrees; the state symlink; and the six Codex config entries made by the trust prompts. A copy of the Codex config from before the removal is in the evidence folder.
- **Left in place:** Claude's folder-trust entry for the scratch path in `~/.claude.json`. That file is rewritten by running Claude sessions, so editing it by hand is unsafe.
- **Kept as evidence:** `/mnt/scratch/agent-runs-parallel-proof/evidence/` holds the units store and ledger, the git graph, each pane's transcript and the Codex config backup. `/mnt/scratch/agent-runs-parallel-proof/state/` holds the run's state and events.
