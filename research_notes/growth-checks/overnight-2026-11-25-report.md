# Overnight report, 2026-11-24 evening to 2026-11-25 morning

**Everything you asked for last night is done, and nothing needed you.** These items passed, and the rest of this report shows the evidence for each:

- agent-plugins is released and installed twice, the second time with writing-docs calling docgraph's engine.
- docgraph 0.12.0 is released and installed.
- book-workbench got two full rounds of real refactoring, all merged into its `refactor/cleanup` branch.

Two extra roadmap items were added at 03:20, because the main work finished early. Neither is merged:

- the redesign proposal for `agent_runs`;
- component 12, boundary rules generated from charters.

book-workbench's `master` was not touched or pushed, as agreed. Your decisions are listed first below.

## What needs you this morning

1. **book-workbench: fast-forward `master` to `refactor/cleanup`.** `refactor/cleanup` is at `4ec77b1`. It holds the cleanup's close and both overnight rounds. Every round is its own merge commit, so any one can be reverted alone. On a clean clone, 3,037 Python tests and 2,254 frontend tests pass, every check is clean, and sprawl shows no new failures.
2. **book-workbench's `editorial` split needs your approval of its charters.**
   - **The modules:** `editorial_checks`, `review_paging` and `annotations`. Their purpose sentences are yours to write.
   - **Pending until you approve:** 14 crossing imports, recorded as dated exceptions under decision 47, and 13 narrow import-linter ignores. All are listed in book-workbench's `docs/adr/0001-split-editorial-into-three-domains.md`.
3. **Also for you on book-workbench:**
   - **Move `editorial/wiring.py` into `composition`?** It's a proposal. sprawl counts that move as 22 new imports, because it moves into a module that already exists.
   - **`editorial`'s size:** it still has 5,955 lines, over the 4,000 ceiling. Approve a fourth module for reading order, or sign off the ceiling.
   - **Keep a real `sprawl.toml` in observe mode?** The gate tonight worked around a catch-all module with scratch charters.
   - **An engine bug is still open:** `approve_note_layer` can't succeed through the engine bridge.
   - **A second bug, found by the end-to-end lane and older than tonight:** a second Prep decision can hang at "Saving this action…".
4. **`agent_runs` redesign:** read and decide. It's agent-plugins branch `agent-runs-redesign`, `915466e`: a plan plus decision record 0002, status proposed. It splits `agent_runs`, at 8,491 source lines, into seven modules of 134 to 2,298 lines each, all under the 2,500 soft target. It moves no code. It has five questions for you. Its ceiling sign-off expires 2026-12-24.
5. **Component 12, boundary rules:** review the `boundary-rules` branch at `5066f1e`. It's built and gated, and not merged. Six decisions are listed in its section below.
6. **Restart long-running sessions** to load the new plugins and docgraph 0.12.0. This one is included. Sessions started before the installs still run the old code.
7. **Two deployment loose ends:**
   - shared-devtools' committed docgraph pin still says 0.11.1. The installer ran from a staged copy with 0.12.0.
   - The agent-plugins lock's default list leaves out `outlook` and `agentic-design`, which agent-plugins itself lists.
8. **A docgraph defect to fix later:** its sandbox sees only `/mnt/work`. So `docgraph writing prepare` reports success for a session folder outside it, but the folder never appears for the caller. writing-docs works around it. The docgraph session was asked to record it as an issue in docgraph-mcp.

## The releases

| Release | Source | Release | Deployment | Runtime |
|---|---|---|---|---|
| agent-plugins, first | master `7a0f076`, pushed to origin as a fast-forward from `445534d`, no force | release contract: archive `18e00d85…`, manifest `f62d1bf2…`; no tag, as the repo pins commits | shared-devtools `e0e4eae`, lock file only, pushed; sprawl and agent-runs added to the default install | installed on Claude, Codex and Grok; bytes match the pin; both plugins in observe mode; agent-runs logged events from a fresh session |
| docgraph 0.12.0 | docgraph-mcp master `bd6475a`, tag `v0.12.0`, pushed as a fast-forward | wheel `95b90d5b…`, on the GitHub release and in `/mnt/tools/docgraph-cpu/`; `make ci` passed, 1,876 tests | native host runtime `0.12.0-9db7784cc2d7`; 0.11.4 kept for rollback | new docgraph connections get 0.12.0 |
| agent-plugins, second | master `9b3a89d`, merged and gated in a scratch worktree first, then pushed | archive `677239ee…`, manifest `4f8fbd94…` | shared-devtools `53d75b3`, lock file only, pushed | installed on all three hosts; writing-docs detects docgraph 0.12.0's engine on every host |

**The first release's cleanup.** It moves agent-plugins' test temp files to `/mnt/scratch` by default, and fixes the fragile gate-discovery test in all four plugins that carry it.

**The second release.** writing-docs now calls docgraph's `writing check`, `prepare` and `verify-edit`. Without docgraph 0.12.0 it falls back to its own scan, marked unverified. The vendored standard is gone, and the change removed 3,986 lines.

## book-workbench

All work is on `refactor/cleanup`, which went from `b8c730f` to `4ec77b1`. Each target is its own merge commit.

**Round 1, the targets you set.** The two targets marked as retargeted had already moved on in today's code, and the coordinator adjusted them:

| Target | Result |
|---|---|
| Cleanup close | merged at `b6a332e` |
| Backend functions, retargeted: none was still over 50 | the six worst outside `editorial`, 33 to 38, now 5 to 13 |
| `editorial` split | three modules split off, 4,979 limit lines moved; `wiring.py` kept in place |
| Frontend functions, retargeted: the 161 component was split earlier | eight functions at 53 to 58, now under 25 |

**Round 2, from a fresh audit with the installed sprawl:**

- Python: 17 functions under 25 and 4 copies shared;
- one frontend lane: 27 functions under 25 and 2 copies shared;
- the other frontend lane, art and API: 17 functions under 25 and 5 copies shared;
- the end-to-end journeys run. Two were fixed, because the mark card had moved to the Inspector.

**For the night:**

| Measure | Before | After |
|---|---|---|
| Functions over complexity 25 | 77 | 2, both in end-to-end scripts |
| Functions over 50 | 8 | 0 |
| Worst function | 58 | 28 |
| Copied lines | 687 | 351 |

book-workbench used 54 of its 80 subagents. Its full report is `/mnt/scratch/overnight-2026-11-25/bw-report.md`.

## Roadmap work added at 03:20

- **`agent_runs` redesign proposal**, by lane B: see item 4 above. The proposal changed once during the night. A simulation showed that a six-module design would leave two modules "refactor due", which fails in enforce mode.
- **Component 12, boundary rules,** by lane A, on branch `boundary-rules`. It adds:
  - charter fields;
  - an import check in four languages;
  - generated rule files for import-linter, dependency-cruiser, cargo-deny and shellcheck;
  - a hook that refuses hand edits to those files;
  - the shell scanner `sprawl sh-scan`;
  - the skill and docs changes.

  It was piloted on clones of book-workbench, ggengine and omarchy-auth-prompts. All 1,549 sprawl tests pass. The final gate on `5066f1e` passed at 05:35 with every command exiting 0, and no limit was raised. The branch is now at `5066f1e`.

  - **The pilots:**
    - book-workbench's 18 false overlap failures fell to 0, and import-linter now keeps all 18 generated contracts.
    - omarchy-auth-prompts shows 14 shell boundary findings.
    - ggengine still catches the violation planted to test it.
  - **Six decisions for you,** in `/mnt/scratch/overnight-2026-11-25/c12-report.md`:
    1. whether and when to merge it;
    2. limits for three new modules with almost no room left, `edgecheck`, `rulegen` and `shscan`;
    3. whether the 77 decision-53 exceptions move into charter `exceptions`;
    4. the rule that a more specific module listed first wins;
    5. whether `sprawl init` should include `Cargo.toml`;
    6. whether the edit hook should also deny `cp`, `mv` and `sed -i`.

## What went wrong, and what I did

- **`/tmp` ran out of inodes at about 22:30.** `/tmp/pytest-of-ntw` held 617,593 of them, and every session's commands failed. I deleted that folder, which you had approved for the same folder twice the day before, and nothing else. book-workbench's coordinator had stopped its lanes rather than delete anything, which was right. agent-plugins' test runs now keep their temp files off `/tmp` for good.
- **Two calls I made for book-workbench:**
  - I suggested keeping `wiring.py` in place, so the `editorial` split could merge without accepting imports on your behalf.
  - I pointed the coordinator to your exception policy, decisions 47 and 53. It then correctly recorded the 14 exceptions as pending your charter approval rather than accepted.
- **Lane B reported its proposal before committing it.** I caught the missing commit and held the row open until `915466e` existed.
- **A safety prompt appeared in lane B's tab** for an unguarded `rm` in scratch. I let it time out unanswered, then had lane B redo the cleanup with guarded paths.

## Limits and usage

- **Time:** 22:00 on 2026-11-24 to about 06:15 on 2026-11-25 EST.
- **Paid calls:** none.
- **Subagents:** book-workbench used 54 of 80. The other sessions stayed well under the 150 total cap; their exact counts are in each report.
- **Fix rounds:** no task needed more than 3.
- **Token use:** unknown.
- **The record:** the contract, inventory and progress log are in `/mnt/scratch/overnight-2026-11-25/`.
