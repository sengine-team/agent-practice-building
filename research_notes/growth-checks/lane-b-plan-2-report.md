# Lane B report: agent-runs plugin, plan 2

**Plan 2 is done. The agent-runs plugin is built, reviewed and proven live on Claude and Codex, and on Grok in observe mode only. Nothing was merged, pushed, released or installed.**

## Where it is

- **Code:** branch `agent-runs` in `/mnt/work/projects/agent-plugins/.worktrees/agent-runs`, 18 commits on top of master 445534d, head c5bd7ca. Plugin root: `marketplace/plugins/agent-runs/`.
- **Checks at the head:** 333 plugin tests pass. ruff, ruff format and basedpyright strict are clean, with no suppressions. `make plugin-check` passes. The shared registry tests give 41 passed and 9 skipped.
- **Install state:** the plugin is in `DEFAULT_PLUGIN_OPT_OUTS` with the reason "Pilot: owner reviews limits before default install". Every rule ships in observe mode.
- **Notes in agentic-building** (branch growth-checks-design, three commits):
  - `research_notes/growth-checks/host-hook-probe.md` (1f98f05)
  - `research_notes/growth-checks/agent-runs-proof.md` (c685ea9, 5d639bb)

## How it was built and checked

- **Tasks 1–6.** Each task went to one implementer and then one reviewer. Tasks 3, 4, 5 and 6 each needed one fix round.
- **Whole-branch review.** It found 3 critical issues, 7 important ones and 6 must-fix minor ones. One fix wave closed them, and the recheck confirmed all 16 were fixed.
- **Live proof (Task 7).** It found six more bugs, fixes 1–6, each reviewed. The worst came from the review of fix 1: a paused agent could run any command through an unquoted heredoc. Fix 6 closed it, along with a second bypass through a `#` comment. Two independent rechecks found no other bypass at c5bd7ca.
- **declare-run skill.** In the pressure test, the baseline without the skill ran extra calls and invented a goal. With the skill, each case made exactly one correct `start` call, and "just do it" declared nothing. An unseen prompt also passed after the skill's example table was reworded away from the test prompts.

## Live proof results

The full table is in `agent-runs-proof.md`.

- **Claude:** all four checks passed, plus the overnight contract, which was adopted with its deadline.
- **Codex:** all four checks passed. Check 1 was re-run on the final code.
- **Grok (observe):** each rule that should fire was logged as `would-pause`, and nothing was denied. Grok enforcement should wait, because Grok's pause at the end of a turn has no block-once fix and is unverified.

## Cleanup

- `~/.grok/hooks/agent-runs-proof.json` was removed; a check confirms it is gone.
- The project-level hook files in `/mnt/scratch/agent-runs-probe/repo` and `repo2` were removed.
- Every probe tab and all three probe workspaces were closed.
- Proof state and logs stay under `/mnt/scratch/agent-runs-probe/proof/`.
- The full controller ledger is copied to `/mnt/scratch/agent-runs-probe/lane-b-plan-2-ledger.md`.

## For the owner to decide

1. **Spent coordinator markers.** They never expire, so once `undeclared-idle` is enforced, coordinator workers would pause after 120 minutes. Decide this before enforcing that rule (Ruling S).
2. **Run limits** (README open question 2). The proof used short limits only. The densest synthetic parallel session peaked at 26 gate runs an hour per repo, under the cap of 60.
3. **Which rules to enforce.** Several rules never fired live; they are listed in the proof note.
4. **Merge order.** growth-checks lands first. Expect small conflicts in `components.toml` and the other registry files, `marketplace/shared/hooks/manifest.toml`, `PINNED_CODEX_HOOKS` in `scripts/validate_marketplace.py`, and `scripts/tests/test_render_hooks.py`. Keep both lanes' entries.

## Rulings I made

Each ruling is listed with what it costs if it is wrong.

- **A.** Tasks 2–6 were built while Task 1 waited for approval. Cost: adapter fixes after probing. In the end, Task 1 ran first.
- **B.** `ON_STOP` lives in `hook.py`, created in Task 5. Cost: none.
- **C.** A progress file counts only when its content hash changes and it gains lines. Cost: slightly more hashing.
- **D.** agent-runs keeps its own gate-command list rather than importing growth-checks. Cost: a later dedupe.
- **E.** There are three binding paths:
  - the `AGENT_RUNS_RUN_ID` environment variable;
  - the session whose own shell call ran `agent-runs start`;
  - a pending file for a new session in the same folder within 120 s.

  Cost: one extra path to remove later.
- **F.** Grok subagents link to their parent through a child map. Cost: small.
- **G.** The 31-hour replay's "within 2 h" is measured from the goal's first burst of work. The goal row sat idle 4.38 h before that. Cost: the test anchor may differ from your intent.
- **H.** A gate failure comes from the exit code where the host gives one. On Codex it comes from failure words. Cost: Codex may miss some failures.
- **I.** `decide()` is pure, and `observe()` updates the counters. The stuck clock starts from the latest of progress, an owner prompt and the run's start. Cost: none known.
- **J.** Every rule defaults to observe mode, and rereads are always observed. Cost: nothing pauses until you enforce a rule.
- **K, as revised after the final review.** An owner prompt resets the stuck clock and `agents_since_progress`, but not the gate streak. Cost: an attended runaway can spawn more than 20 agents per prompt.
- **L.** An owner prompt also clears call history and the no-tool turn count. Cost: a loop interrupted by the owner restarts its repeat count.
- **M.** Paused sessions skip `observe()`. While paused, reads are allowed, and so are writes to the report path. Would-pause entries are logged once until they clear. Progress is stamped at most every 30 s. Cost: Codex rereads are not observed.
- **N.** An owner prompt in a session bound to an ended run detaches the session. Cost: none known.
- **O.** The validator keeps a hard-coded pin of agent-runs' Codex hooks, matching growth-checks' approach. Cost: one more pin to keep in sync.
- **P.** The whole-branch review ran before Task 7. Cost: the live fixes got their own reviews, not a second whole-branch review.
- **Q.** The final fix wave keyed the gate cap per gate per repo, without changing the threshold of 60 an hour. Cost: the threshold stays your question.
- **R.** Grok ran in observe mode only, to honour "logging-only". Cost: Grok's pause and deny behaviour is unproven live.
- **S.** The spent coordinator marker was parked, not fixed, because no second fix wave is allowed and every rule ships in observe mode. Cost: coordinator workers pause after 120 minutes once `undeclared-idle` is enforced.

## Not done

- Plan 2b was not started.
- Nothing was merged, pushed, released or installed.
