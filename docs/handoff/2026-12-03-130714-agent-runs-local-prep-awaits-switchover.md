---
kind: handoff
status: "active"
created: "2026-12-03T13:07:14Z"
created_at: "2026-12-03T13:07:14Z"
owner: "ntwest"
branch: "main"
scope: "agent-practices-review"
worktree: "/mnt/work/projects/agent-practice-building"
base_commit: "116df3f8ede6c88211d16bc9844c0f02cf8cdd51"
supersedes: "2026-12-03-123917-agent-runs-move-to-agent-practice-runs.md"
handoff_reason: "user_requested"
host: "codex"
---

# Handoff: Agent Runs is ready locally and awaits switchover approval

## Goal

Finish roadmap phase 2b by moving the installed Agent Runs plugin to `sengine-team/agent-practice-runs`. Local preparation is complete. Start the per-machine switchover only after the owner approves it and the run list is clear. Push only when the owner explicitly asks.

## Done

- Cloned the empty private destination to `/mnt/work/projects/agent-practice-runs` and wrote its implementation plan before extracting the plugin.
- Extracted 74 history commits from agent-plugins master at `9de24aa`. The initial `plugin/` tree at `544ea0b` matches all 119 source files byte for byte.
- Added the family marketplace layout, installer, command link, and CI gate. Copied ADR 0002, the redesign plan, and the remote-workers request. Carried the Sprawl charters and baseline by translating their path prefixes. The historical ceiling sign-off expires on 2026-12-24. The moved modules fit the ceiling with their existing charters.
- The source suite and `just ci` at `4e40cf5` both passed all 561 tests, with zero failures or skips. Final commit `3f97e00` changes only the three bundled skill instructions. Its isolated installer test, strict Agent Practice Docs check, and strict Sprawl check passed. Sprawl reported zero failures and 27 warnings. Docs reports one inherited status mismatch in the imported redesign plan.

## Not yet done

- Obtain owner approval. On omarchy-main the list still marked 89 records as running and one as paused. At the earlier check, 82 running records and the paused record were past their deadlines. The owner handles those records.
- Repeat the full gate when the machine is quieter before switching. The rerun at `3f97e00` had 559 passes and two failures in the existing 200 ms hook latency tests. The same two tests failed on unchanged source under load.
- Switch each machine and host, verify a run through start, binding, events, and end, then clean up agent-plugins. The five phase 2 fixes and the remote-workers request remain later work.

## Failed approaches

- A mise Bash shim bypassed the smoke test's substitute Codex command and briefly registered the new marketplace and plugin in the live Codex config. Both entries and the new cache were removed. The original provider was verified enabled. The corrected test limits its PATH to scratch substitutes and system tools and passed.
- Repeating the latency tests under heavy load, including one attempt pinned to faster cores, still produced intermittent failures. Test thresholds remain unchanged.

## Key decisions

- The package keeps the `agent-runs` plugin ID, skill names, commands, state location, and all twelve observe defaults.
- The new installer uses a committed snapshot under the family host-providers directory. The three bundled skills use the installed command on PATH and retain the plugin-relative fallback for shells without it.
- Leave the original provider source available for rollback until all machines pass. The new machine pool belongs to the remote-workers request, including its future `[machines]` configuration.

## Current state

- Agent Practice Runs is clean on local `main` at `3f97e00`. Its GitHub repository still has no branches.
- agent-plugins is clean on `master` at `9de24aa`. The source plugin and the remote-workers request remain there until switchover verification.
- No machine was switched over. No repository was pushed in this session.

## Pointers

- `docs/superpowers/plans/2026-12-02-what-to-build-next.md` — the roadmap, especially phase 2b.
- `docs/_archive/handoff/2026-12-03-123917-agent-runs-move-to-agent-practice-runs.md` — earlier roadmap and family work.
- `/mnt/work/projects/agent-practice-runs/docs/superpowers/plans/2026-12-03-extract-agent-runs.md` — local preparation, switchover, verification, and rollback.
- `/mnt/work/projects/agent-practice-runs/install.sh` — single-host installer.
- `/mnt/work/projects/agent-practice-runs/docs/feature-requests/2026-12-03-agent-runs-remote-workers.md` — follow-up request.

## Resume steps

1. Confirm both checkout heads and review the implementation plan's switchover section. When host load is lower, rerun `just ci` in Agent Practice Runs.
2. Recheck the installed or source `agent-runs list`. Ask the owner to resolve running or paused records and authorize the switchover. Wait for explicit push authorization if a remote branch is needed.
3. Start with omarchy-main once approved. Back up the Grok hook config, identify each installed host, and verify the new provider on that host before moving to the next machine. The owner answers the Codex hook approval prompts.
4. After all four machines pass, verify the new-only consumer commands and complete the roadmap cleanup in agent-plugins. Retain the historical plans and ADRs.

## Setup & warnings

- Do not resume or end runs you did not start. Legion and basement have no `just` or `agent-quota` on their noninteractive SSH PATH.
- Keep the 2026-12-24 phase deadline visible. The owner decides on any renewal.
