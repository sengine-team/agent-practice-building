---
kind: handoff
status: "active"
created: "2026-12-03T13:08:16Z"
created_at: "2026-12-03T13:08:16Z"
owner: "ntwest"
branch: "main"
scope: "agent-practice-building-claude"
worktree: "/mnt/work/projects/agent-practice-building"
base_commit: "116df3f8ede6c88211d16bc9844c0f02cf8cdd51"
supersedes: ""
handoff_reason: "user_requested"
host: "claude-code"
---

# Handoff: Claude session on owner intake, automatic runs and the agent-runs move

## Goal

This Claude Code session, 2026-12-02 to 2026-12-03, worked with the owner on what to build next for the Agent Practices family. It covered how agent-runs compares with the software factory research, how owner interviews turn into feature requests, what Steve Yegge's Wheelhouse essay teaches automatic runs, using Legion and basement as workers, and moving agent-runs into its own repository. The owner asked for this handoff so the session can be closed.

## Done

All committed and pushed except this handoff:

- `reports/agent-runs-and-software-factory-research.md`: agent-runs beside the factory research, with six roadmap changes.
- `docs/superpowers/plans/2026-12-02-owner-intake-and-run-loop.md`: the intake plan. Agent Practice Intake owns intake. Interviews cover one or many repositories, produce many requests, run in parallel and resume after a closed session.
- `reports/automatic-runs-lessons-from-wheelhouse.md`: five lessons for automatic runs, plus using Legion and basement. The essay is summarized in `research_notes/software-factories/orchestration-and-operations.md`.
- `docs/superpowers/plans/2026-12-02-what-to-build-next.md`: edits to phases 3, 4 and 7, and the new phase 2b, which moves agent-runs into `sengine-team/agent-practice-runs`.
- agent-plugins `master` at `6497c03`, pushed: the first `docs/feature-requests/` folder and the request for remote workers and Legion GPU units.
- agent-plugins: six orphaned files of unknown author moved to unmerged, pushed branches `wip/install-keep-previous-tree` and `wip/using-herdr-model-effort`.
- Created the empty private repository `sengine-team/agent-practice-runs`, with andyjwest invited at read access.
- Wrote and pushed the phase 2b handoff `docs/handoff/2026-12-03-123917-agent-runs-move-to-agent-practice-runs.md`, scope `agent-practices-review`, and started a Codex session, `runs-move` in pane `w9G:p13`, to carry it out.
- Cloned Beads read-only to `/mnt/work/projects/beads` at `c9d5848a9` and advised against using it as the issue format.
- Shared fact `legion-basement-worker-capacity-20261203`; local memory `automatic-not-overnight`.

## Not yet done

- Phase 2b is with the `runs-move` Codex session and its own handoff scope, `agent-practices-review`. That session's progress is not recorded here.
- The intake plan's step 2 list still has the stub paragraph before its last test-case bullet.
- Intake plan step 1, creating `sengine-team/agent-practice-intake`, has not started.
- Owner decisions still open: merging the two `wip/` branches in agent-plugins; basement's CPU cap; which git remote remote workers push to; whether Legion runs its own gpu-task-coordinator; whether a paused run may notify the owner's phone through Collie, and at what hours; whether to add the Beads findings and the defer and hash-id ideas to the intake plan.

## Failed approaches

- The readability editor's candidate failed verify twice when it moved a list item holding code spans. Telling it to keep code spans in order and not move list items across one another fixed it.
- Treating the machine pool as its own repository was wrong. The owner said it is agent-runs configuration.

## Key decisions

- Owner, 2026-12-03: agent-runs becomes a peer family repository, `sengine-team/agent-practice-runs`. The machine pool is agent-runs configuration.
- Owner, 2026-12-03: unattended work is an automatic run, not an overnight run.
- Owner, 2026-12-02: Agent Practice Intake owns intake. Agents file requests only as Proposed.
- Feature requests in git stay the issue format; Beads is not adopted.

## Current state

- agent-practice-building `main` at `116df3f`, pushed and clean before this handoff. This handoff's commit is local only.
- agent-plugins `master` at `6497c03`, pushed and clean.
- No uncommitted work from this session in any repository.

## Pointers

- `docs/superpowers/plans/2026-12-02-what-to-build-next.md`
- `docs/superpowers/plans/2026-12-02-owner-intake-and-run-loop.md`
- `reports/automatic-runs-lessons-from-wheelhouse.md`
- `reports/agent-runs-and-software-factory-research.md`
- `docs/handoff/2026-12-03-123917-agent-runs-move-to-agent-practice-runs.md`
- `/mnt/work/projects/agent-plugins/docs/feature-requests/2026-12-03-agent-runs-remote-workers.md`

## Resume steps

1. Check the `runs-move` session's state through its own handoff scope, `agent-practices-review`, before touching agent-runs.
2. Ask the owner the open decisions listed above, starting with the two `wip/` branches.
3. If the owner wants intake started, begin the intake plan's step 1 and fix the step 2 list order on the way.

## Setup & warnings

- After doc edits here, run `agent-practice-docs reindex` then `agent-practice-docs check --strict`, and `agent-practice-sprawl plan-lint --root .` for plans.
- Run new durable prose through the write-readably workflow; tell the editor to keep code spans in order.
- WalkyTalky to sessions in other herdr spaces needs `--outside`, used only at the owner's request.
