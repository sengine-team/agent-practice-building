---
kind: archive
status: retired
created_at: "2026-12-03T12:39:17Z"
owner: "ntwest"
branch: "main"
scope: "agent-practices-review"
worktree: "/mnt/work/projects/agent-practice-building"
base_commit: "466817fb37bc60c79d50cd083b08bf9776e45119"
supersedes: "2026-12-02-002111-open-items-review-and-family-pictures.md"
handoff_reason: "agent_switch"
host: "claude-code"
created: "2026-12-03T12:39:17Z"
last_verified: "2026-12-03"
---

# Handoff: move agent-runs into its own repository, sengine-team/agent-practice-runs

> **Retired — superseded by `docs/handoff/2026-12-03-130714-agent-runs-local-prep-awaits-switchover.md`.**

## Goal

Carry out roadmap phase 2b: move the agent-runs plugin out of agent-plugins into its own Agent Practices repository, `sengine-team/agent-practice-runs`, checked out at `/mnt/work/projects/agent-practice-runs`. The owner decided this on 2026-12-03, approved the name, and approved creating the repository. The owner also decided that the pool of machines that runs workers is agent-runs configuration, not a separate product.

The phase is specified in `docs/superpowers/plans/2026-12-02-what-to-build-next.md`, section "Phase 2b: move agent-runs into its own repository". Follow it as written. Write its implementation plan in the new repository first.

## Done

This session, 2026-12-02 to 2026-12-03, all pushed:

- Report comparing agent-runs with the software factory research: `reports/agent-runs-and-software-factory-research.md`.
- Intake plan for owner interviews that produce feature requests, with one or many repositories per interview, parallel interviews and pickup after a closed session: `docs/superpowers/plans/2026-12-02-owner-intake-and-run-loop.md`. Agent Practice Intake is approved as its owning repository but not yet created.
- Report on Steve Yegge's Wheelhouse essay, framed as automatic runs, not overnight runs: `reports/automatic-runs-lessons-from-wheelhouse.md`. The essay is in `research_notes/software-factories/orchestration-and-operations.md`.
- Roadmap updates in phases 3, 4 and 7, and the new phase 2b, with two rounds of review and a final readability pass.
- agent-plugins: first feature request folder, `docs/feature-requests/`, with the request for workers on Legion and basement and GPU units on Legion, `docs/feature-requests/2026-12-03-agent-runs-remote-workers.md`.
- agent-plugins master pushed at `6497c03`, including the merged agent_runs split at `42316f9`. This repository pushed at `466817f`.
- Six orphaned uncommitted files in agent-plugins, of unknown author, moved to two unmerged, pushed branches: `wip/install-keep-previous-tree` and `wip/using-herdr-model-effort`. Master is clean.
- Created the empty private repository `sengine-team/agent-practice-runs`, with andyjwest invited at read access.
- Beads cloned read-only to `/mnt/work/projects/beads` at `c9d5848a9`. Not installed. Recommendation given to the owner: do not adopt it as the issue format; copy some of its ideas.

## Not yet done

- Phase 2b itself: nothing has been copied into the new repository.
- The five progress and gate-rate fixes from phase 2. They now wait for phase 2b and land in the new repository.
- Intake plan step 1: creating `sengine-team/agent-practice-intake`.
- The known list-order defect in the intake plan's step 2: the stub paragraph sits before the last test-case bullet.
- Owner decisions still open: whether to merge the two `wip/` branches; basement's CPU cap; which git remote remote workers push to; whether Legion runs its own gpu-task-coordinator; whether a paused run may notify the owner's phone through Collie, and at what hours; whether to add the Beads findings to the intake plan.

## Failed approaches

- Twice the readability editor's candidate failed verify because it moved a list item that held code spans. Tell the editor to keep code spans in order and not to move list items across one another; it then passes.
- Filing the remote-workers request with "the machine pool" as a separate repository was wrong: the owner said it is agent-runs configuration.

## Key decisions

- agent-runs becomes a peer family repository, not a plugin in agent-plugins. Plugin id `agent-runs`, its skill names, its commands and `~/.local/state/agent-runs/` stay unchanged. All twelve rules stay in observe mode.
- Machines are a `[machines]` table in agent-runs config, added by the remote-workers request's own plan, not by phase 2b.
- The cutover happens only between runs, one machine at a time, covering Claude Code, Codex and Grok. Clean up agent-plugins only after every machine passes the start, events and end check.
- The phase must finish by 2026-12-24, when the sprawl ceiling sign-off expires, unless the owner renews it.
- Unattended work is called an automatic run, not an overnight run.

## Current state

- agent-practice-building: `main` at `466817f`, pushed, clean.
- agent-plugins: `master` at `6497c03`, pushed, clean. The agent-runs plugin is at `marketplace/plugins/agent-runs`.
- agent-practice-runs: empty repository on GitHub, no local checkout yet.
- The agent-plugins session `migration-and-run-fix` is idle in its own herdr workspace; it has no pending work in the files phase 2b touches.

## Pointers

- `docs/superpowers/plans/2026-12-02-what-to-build-next.md` — phase 2b is the work.
- `reports/automatic-runs-lessons-from-wheelhouse.md` — why remote workers and the machine pool.
- `/mnt/work/projects/agent-plugins/docs/feature-requests/2026-12-03-agent-runs-remote-workers.md` — moves to the new repository in phase 2b.
- `/mnt/work/projects/agent-plugins/marketplace/plugins/agent-runs/README.md` — commands, including `agent-runs end <id>`.
- `/mnt/work/projects/agent-plugins/docs/adr/0002-split-agent-runs-into-seven-modules.md` — the module split to carry over.
- `/mnt/work/projects/agent-practice-builds` and `/mnt/work/projects/agent-practice-diagramming` — the family layout to copy.
- `~/.grok/hooks/agent-runs-gate.json` and the `agent-runs@agent-plugins-local` keys in `~/.codex/config.toml` — the host hooks to re-point.

## Resume steps

1. Read the phase 2b section of the roadmap in full, and the agent-runs README.
2. Check the "Before starting" list: agent-plugins is clean; record the agent-runs pytest pass, fail and skip counts at `master`; `agent-runs list` shows no active or paused run.
3. Clone `sengine-team/agent-practice-runs` to `/mnt/work/projects/agent-practice-runs` and write the phase's implementation plan there, with `## Complexity budget` and `## Library search`. Run `agent-practice-sprawl plan-lint --root .`.
4. Extract the plugin folder with its history, set up the family layout, and get `just ci` and `agent-practice-sprawl check --strict` passing.
5. Ask the owner before the per-machine switchover: it touches installed hooks on four machines, and Codex will ask for hook approval again.
6. Commit in small steps. Push when the owner asks.

## Setup & warnings

- Use the `agent-practice-docs`, `agent-practice-sprawl` and `just` commands on `PATH`. In this repository, run `agent-practice-docs reindex` then `agent-practice-docs check --strict` after doc edits.
- Do not run `agent-runs resume` or `end` on runs you did not start; those are the owner's actions.
- Legion and basement have no `just` or `agent-quota`; do not plan remote steps that need them yet.
- Root commands use `pkexec-queued`, never `sudo`.
