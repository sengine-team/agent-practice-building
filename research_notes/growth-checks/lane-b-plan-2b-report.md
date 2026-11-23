# Lane B report: agent-runs parallel runs, plan 2b

**Plan 2b is done, Task E included. One declared run can now span parallel worker sessions, and the live proof passed all six checks on Claude and Codex workers. The commit that finishes E2 is `9749367`. Nothing was merged into master, pushed, released or installed.**

## Branch, commits and check results

- **Code.** Branch `agent-runs` in `/mnt/work/projects/agent-plugins/.worktrees/agent-runs`, head `87fb8fb`. Plan 2b is 30 commits on top of `1ce32f2`, the merge of `growth-checks` at `6468d92` into `agent-runs`. That merge kept both lanes' entries in every shared registry file.
- **Checks at the head.**
  - 530 agent-runs tests pass, and 337 growth-checks tests pass.
  - ruff, ruff format and basedpyright strict are clean, with no suppressions.
  - `make gate` and `make plugin-check` pass.
  - `make test` has 4 failures in `scripts/tests/test_writing_shell_delivery.py` for writing-posix-shell. The same 4 fail on `growth-checks` without this branch, so they are not from this work.
- **Notes in agentic-building**, on branch `growth-checks-design`:
  - `research_notes/growth-checks/agent-runs-parallel-proof.md` (`f17a5d6`), the live proof.
  - `docs/superpowers/specs/growth-and-agent-runs/decisions.md`: rows E1 (`67c0e41`), E2 (`09d6608`) and E3 (`925515f`) updated.
- **The task ledger** is copied to `/mnt/scratch/agent-runs-probe/lane-b-plan-2b-ledger.md`.

## What lane A needs from this branch

Lane A needs the whole `agent-runs` branch merged into `growth-checks`, not cherry-picked commits. The bullets below say which commits hold which part and why they cannot be taken separately.

- **E1 is `dffcc4e`.** It changes only the plugin's tests: a per-test timeout in `tests/conftest.py` and a new `tests/test_timeout.py`.
- **E2 is `66728f9`..`9749367`, five commits.** They change only agent-runs code: `hook.py`, `scope_gate.py`, `cli.py`, `claims.py` and `spawn.py`.
- **E3's fix commits, `9683aa6` and `87fb8fb`,** also change only agent-runs code. They are not needed for D5.
- **Neither E1 nor E2 can be taken alone.** The agent-runs plugin is not on the `growth-checks` branch at all, and E2 edits files that plan 2b created. Merge branch `agent-runs` at `9749367`, or at `87fb8fb` to include E3's fixes, into `growth-checks`. Do not cherry-pick. This branch already contains `growth-checks` up to `6468d92`, so the merge should conflict only where lane A changed the shared registry files after `6468d92`. Keep both lanes' entries there, as the earlier merge did.

## What plan 2b built

- **Units and approval (Task 1).** `agent-runs units init <plan>` turns the plan's `## Units` table into `units.json`. Until the owner types `approve <first 8 of the plan's sha>`, edits outside `docs/` and commits are denied. Only `status` may change after approval, and only `units done`, which runs the approved check, can mark a unit done.
- **Claims and scope (Task 2).** A worker claims its unit with a 20-minute lease, renewed on every hook call. The hook denies writes outside the unit's modules, both before an edit and after a shell call. Shared hub files belong to the integrator.
- **Spawn (Task 3).** `agent-runs spawn <unit>` makes the worktree and branch, opens a herdr tab with the run id in its environment, starts the agent and sends it its brief.
- **Integrator (Task 4).** `agent-runs integrate` merges finished units in dependency order and re-runs their approved checks and the repo's checks. A failing merge is backed out and its unit blocked. A collision check runs at every worker Stop.
- **Drain, status and a skill (Task 5).** `drain` makes every worker commit its work in progress and release its claim, and `drain --report` messages the stragglers. `status` shows the whole run on one screen. The `orchestrate-run` skill guides an agent through the flow.

## How it was built and checked

- **Tasks 1–5.** Each task had one implementer and one reviewer. Tasks 1, 2 and 4 each needed two fix rounds. Task 3 and Task 5 passed review first time.
- **Pressure test of the skill.** Without the skill, an agent asked to split a three-module plan across six agents chose three workers. It still skipped the units table, the skeleton, the approval and the integrator. With the skill, it did all four and used three workers.
- **Whole-branch review.** It found 7 Important issues and marked 10 minor items to fix before merge. The biggest problem was that the parts worked but the flow did not hold together. One fix wave closed all 17 items. Its re-review found one new regression, which became live fix 1.
- **Live proof (Task 6).** It found eight more bugs, and each was fixed and reviewed. The details are in the proof note.
- **Task E.** E1 added the test timeout. E2 brought seven functions from complexity 20–27 down to 2–14, with no test changed and 546 recorded hook replies identical before and after. E3 ran growth-check, described below.

## Live proof results

All six checks passed. The run had one Claude orchestrator, three Claude workers and one Codex worker. The full table is in `agent-runs-parallel-proof.md`.

1. Edits before approval are denied.
2. An edit outside the unit's modules is denied.
3. Both workers see the run id.
4. The dependent unit merges last.
5. A unit that breaks a test is backed out.
6. Drain makes every worker commit and release.

The eight bugs it found:
1. Progress counted every branch in the repo.
2. herdr rejected `--label=<unit>`.
3. Another plugin's untracked file blocked every worker.
4. Check output blocked the integrator.
5. A host's startup prompt stopped spawn.
6. `spawn --resume` lacked guards.
7. Drain refused a chained WIP commit and release.
8. The drain report hid the WalkyTalky receipt.

## growth-check on agent-runs (E3)

The plugin was copied into a repo of its own under `/mnt/scratch/agent-runs-probe/plan2b-growth/`, as in `dogfood-1.md`, because lane A's `init --paths` (D2) has not landed. The tool came from `growth-checks` at `9a0b23d`. The runs used `init`, then `check` and `measure`.

| Finding | First run, at `9749367` | Final run, at `87fb8fb` | What I did |
|---|---|---|---|
| `cli.py` over 800 lines | 816 lines | 388 lines | New this plan. Fixed in `9683aa6` by moving the parallel-run commands to `cli_parallel.py`. |
| A 9-line copy inside `claims.py` | present | none | Already in dogfood-1. Fixed in `87fb8fb`. |
| Functions over complexity 15 | 9 | 9 | All 9 were already in dogfood-1's list, and E2 handled the seven worst. The 9 are `cli._integrate`, now `cli_parallel.cmd_integrate`, at 17; `declare.parse_short` 16; `fleet._tell` 17; `hosts._scan_words` 16; `hosts.report_write_command` 21; `integrate.integrate` 17; `scope_gate._prefetch_claim` 18; `scope_gate._first_claim` 17; and `units.diff_units` 16. They are left for a later plan. |
| "pytest has no timeout" | fail | fail | Explained. E1's timeout is a fixture in the plugin's `conftest.py`, because pytest-timeout is not installed and adding it touches shared root files. growth-check's hygiene check looks only for pytest-timeout settings, so it cannot see this one. Lane A may want to detect it. |
| "missing AGENTS.md" | fail | fail | Expected. The plugin lives inside agent-plugins, whose AGENTS.md is at the repo root. |
| No charter for modules `hooks` and `scripts` | warn | warn | Expected. These are `init`'s coarse modules in the scratch copy, and their charters are the owner's to write. |
| One Python file outside any package | warn | warn | The file is `hooks/common/hook.py`, the hook entry, which is a script by design. |

Module sizes at the end are `scripts` 8,301 lines, `tests` 13,567 lines and `hooks` 101 lines.

## For the owner to decide

Eight items need a decision or a note from the owner.

1. **Writes in the main checkout.** After approval, a session outside any unit can write anywhere in the main checkout. The spec scopes only workers. During the proof, the orchestrator did it unasked.
2. **Codex approvals.** Codex's sandbox asks before every `git commit` in a worktree and every agent-runs command that writes the units store or the state folder. An unattended Codex worker will stop at each one.
3. **First use of a folder.** Claude and Codex each ask the owner to trust the folder and its hooks the first time. Spawn now waits for this and offers `spawn --resume`.
4. **Minor findings the final review deferred:**
   - two spawns of one unit at the same moment can share a worktree;
   - re-approval no longer rejects units whose status is not `todo`;
   - an interrupted merge is re-queued with no limit;
   - a `merged` ledger entry is trusted for any ancestor commit;
   - a few casts remain in older modules.

   The full list, with every task's deferred minor, is in the ledger copy.
5. **The gates stop mistakes, not a determined agent.** An agent running as the same user can rewrite the state folder with a shell command that builds the path at run time, which the text checks cannot see. The integrator's re-check of the approved checks and scope is the one guard it cannot get around.
6. **Two small gaps from the proof.** The drain gate denied a worker's `collie walky inbox <id>` read, which did no harm because the deny text carries the instruction. And `status` lists no live claims once every unit is merged, even while claims are still held.
7. **Two things were not tested.** Hook latency was not measured with four workers. Grok was not run in this plan.
8. **Merge order.** Merge `agent-runs` into `growth-checks` first, as described under "What lane A needs from this branch". The combined branch then goes to master as one.

## Rulings I made

Each ruling is listed with what it costs if it is wrong. R1–R15 bind the whole plan; the rest came up during tasks, the final review and the live proof.

- **R1.** Use `growth_check.lines.module_of`, since the plan's `growth_check.files` path does not exist. A contract test pins it. Cost: none.
- **R2.** agent-runs finds growth-checks as a sibling plugin. The hook allows writes when growth-checks is missing, and logs that; the integrator refuses to merge. Cost: no scope check before integration when growth-checks is not installed.
- **R3.** The approved copy of the units lives only in the state folder. Cost: none.
- **R4.** `claimable` takes the approval and skeleton state as an extra argument. Cost: its signature differs from the plan.
- **R5.** The `## Units` table has the columns `id | title | modules | depends_on | skeleton | check`, with an optional `## Integrator paths` list. Cost: component 10's lint may choose other columns.
- **R6.** The parallel-run gates always enforce in a run with units; plan 2's stuck rules keep their modes. Cost: no observe period for these gates.
- **R7.** A spawned session claims its unit on its first hook call, and spawn only checks that the unit can be claimed. Cost: none.
- **R8.** A claim stores the commit its branch started from. Cost: one extra field.
- **R9.** The integration branch starts from the repo's HEAD, and worker branches start from its tip. Cost: none known.
- **R10.** Merged units are ledger entries, and their status stays `done`. Cost: the merged state is read from the ledger.
- **R11.** Each merge runs the unit's approved check, then `growth-check check` when `growth.toml` exists; `--check` replaces the repo-level checks. Cost: repos with other recipes must pass `--check`.
- **R12.** `agent-runs integrate` records its calling session as the integrator. Cost: none known.
- **R13.** Before approval, shell commands other than `git commit` are not inspected. Cost: a `sed -i` before approval goes unnoticed outside a worktree.
- **R14.** In the proof, I closed only the herdr workspace and tabs I created, without waiting. Cost: none.
- **R15.** Spawn passes the run id and unit with `herdr tab create --env`, because `herdr agent start` has no env option. The proof confirmed the variables reach the hooks on Claude and Codex. Cost: depends on herdr keeping `--env`.
- **Task 1.** Stale done records were fixed in the loop, because they reopened a fixed guarantee. Cost: one small change.
- **Task 2:**
  - Shared hub files are writable only by the integrator, in every worktree. Cost: nobody edits them until someone runs `integrate`.
  - `release` keeps a `blocked` status as well as `done`, and five extra refusal reasons are accepted. Cost: none.
  - `hook.py` was not split during the task; the final review did it. Cost: a larger file for a while.
  - Grok workers claim only through the environment, so a manual `claim` or `release` on Grok is not supported. Cost: as stated.
  - Two low findings were fixed in the loop because they reopened a fixed guarantee. Cost: one small round.
- **Task 4:**
  - Before a reset, the integrator checks only its worktree and branch, then resets and runs `git clean -fd` in its own worktree. Cost: untracked files a check leaves there are deleted.
  - There is one integrator per run. `agent-runs integrator reset` works only from the owner's plain terminal. Cost: the owner resets it by hand.
- **Task 5.** I ran the skill's pressure test with fresh agents as dry runs, because implementers may not dispatch agents. Cost: dry runs, not live sessions.
- **The whole-branch review ran before the live proof**, as in plan 2. Cost: the live fixes got their own reviews, not a second whole-branch review.
- **Final review:**
  - The skeleton and dependency gates count a unit finished only once it is merged, not merely done. The plan says "done", but workers start from the integration tip, so a consumer needs its producer's code there. Cost: `integrate` must run between the skeleton and the rest.
  - `units unblock` puts a blocked unit back to `todo`, and any session may run it. Cost: an agent can retry its own blocked unit.
  - Reading the plan state changes nothing. A changed or missing plan holds edits but deletes no approval or done record. Cost: a stale approval file stays until the owner re-approves.
  - Spawn sends the unit brief as the agent's first prompt. The proof confirmed it arrives. Cost: none.
  - `hook.py` was split in the fix wave, before the live fixes. Cost: a refactor inside the fix wave.
  - The progress regression became live fix 1 with its own review, because no second fix wave is allowed. Cost: one extra reviewed commit.
- **Live proof:**
  - The scope check after shell calls looks only at tracked changes. Cost: an out-of-scope new file is caught only once staged or committed.
  - The integrator ignores untracked files and cleans its own worktree after checks. Cost: a check's stray untracked file is never flagged, but it cannot be merged either.
  - Spawn treats "not ready" as started and offers `--resume`. Cost: one extra owner step on a folder's first use.
  - Draining workers may chain allowed commands. Cost: a slightly wider allowance.
  - The drain report shows collie's receipt and offers `--wake`, which is not the default. Cost: an idle holder needs the owner to add `--wake`.
- **Task E:**
  - E1's timeout is a conftest fixture, not pytest-timeout, to avoid touching shared root files. Cost: POSIX only, and growth-check does not detect it.
  - E2 also covered `spawn` and `resume`, which grew in this plan. Cost: a slightly larger E2.
  - E3 fixed the one new finding and the old copy, and explained the rest. Cost: one more refactor.

## What I cleaned up and what remains

- I closed the herdr workspace I created and all its tabs.
- I removed the scratch repo and its worktrees, the state symlink, and the six Codex config entries made by the trust prompts.
- Claude's folder-trust entry for the scratch path is still in `~/.claude.json`. Running Claude sessions rewrite that file, so editing it by hand is unsafe.
- Evidence stays in `/mnt/scratch/agent-runs-parallel-proof/evidence/` and `/mnt/scratch/agent-runs-parallel-proof/state/`. growth-check output stays in `/mnt/scratch/agent-runs-probe/plan2b-growth/`.

## Not done

- Nothing was merged into master, pushed, released or installed.
