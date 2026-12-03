---
kind: archive
status: retired
created_at: "2026-12-02T00:21:11Z"
owner: "ntwest"
branch: "main"
scope: "agent-practices-review"
worktree: "/mnt/work/projects/agent-practice-building"
base_commit: "ccc9e0dd70e31ec1154d7a5e8533bb0e2c92acdf"
handoff_reason: "stopping"
host: "claude-code"
created: "2026-12-02T00:21:11Z"
last_verified: "2026-12-03"
---

# Handoff: open items review, sprawl review, family pictures and enforce readiness

> **Retired — superseded by `docs/handoff/2026-12-03-123917-agent-runs-move-to-agent-practice-runs.md`.**

## Goal

The owner asked, on 2026-12-01, for a four-hour unattended run: review all open items, run sprawl and say where the code needs splitting, draw better architecture, workflow and sequence pictures, and find more gaps. The run was declared as `r-20261201-1843-e0d4`, until 22:43 Eastern.

## Done

- Merged `growth-checks-design` and `run/20261127-sprawl` into `main`, removed the three worktrees, and pushed `main` at `6c3b186`. Then migrated this repository to `agent-practice-sprawl.toml` and dropped the docgraph leftovers, pushed at `3a88182`.
- Wrote the open items review, closed eleven stale rows in the decision table with their evidence, and fixed old ignore markers and rubric names.
- Ran read-only `agent-practice-sprawl check --no-update` on the eight code repositories and wrote the modularization review. It re-measures the proposed `agent_runs` split.
- Drew nine pictures in `docs/diagrams/family/`, each from installed hook files, charters or code.
- Counted what the observe-only hooks logged, and had every agent-runs would-pause event judged. Only 9 of 110 would have been right pauses.
- Checked which of seven outside verification patterns the family uses.
- Every new document had a substantive review. The final readability pass applied to all of them except the enforce-readiness report, whose verify step returned `indeterminate`. That candidate is kept in `.git/writing-sessions/r3-enforce-readiness-2026-12-01/`.

## Not yet done

- Commits after `3a88182` are on local `main` only. The owner did not ask for a push during the run.
- The agent-runs bugs the triage found are not filed. agent-plugins had another session's uncommitted changes, so nothing was written there.
- No handoff, plan or report was retired. Agent Practice Docs needs the owner's answer first. The candidates are listed in the open items review.
- The enforce-readiness report has a threshold proposal added after its last review.

## Failed approaches

- A readability candidate for the open items report was rejected by `verify` because the editor reworded a protected table cell. The second pass, with tables frozen, passed.
- An early draft claimed Agent Practice Docs' gate runs no type check. Its pre-commit runs basedpyright. Check `.pre-commit-config.yaml` before judging a gate from its Makefile.

## Key decisions

- The owner chose to migrate only this repository to Agent Practice Sprawl for now. About 45 other repositories still have `sprawl.toml`, and the old plugins stay installed.
- Retirement waits on the owner, as `AGENT-PRACTICE-DOCS.md` requires.

## Current state

- `main` at `ccc9e0d`, clean apart from this handoff.
- Agent Practice Docs split its large modules on the evening of 2026-12-01 in another session. The modularization review records it.
- Two dates: the `agent_runs` ceiling sign-off expires on 2026-12-24, and the agent-runs enforce decision is estimated for 2026-12-08.

## Pointers

- `reports/open-items-2026-12-01.md`
- `reports/modularization-review-2026-12-01.md`
- `reports/enforce-readiness-2026-12-01.md`
- `research_notes/agent-verification-patterns/local-coverage-2026-12-01.md`
- `docs/diagrams/family/README.md`
- `docs/superpowers/specs/growth-and-agent-runs/decisions.md`

## Resume steps

1. Read the open items review's "Decisions waiting on the owner" table and ask the owner about the first rows.
2. With the owner's go-ahead, file the agent-runs progress, gate-rate, repeat-call, undeclared-idle and deadline findings in agent-plugins' `docs/issues/`, using its `TEMPLATE.md`.
3. Run a focused recheck of the threshold proposal in the enforce-readiness report, then retry its readability pass.
4. Push `main` when the owner agrees.

## Setup & warnings

- The live Agent Practice Docs plugin loads from `/mnt/work/projects/agent-practice-docs/dist/claude-repo`, a build folder in its development checkout. A rebuild there changes the plugin in every session.
- PlantUML treats `~` as an escape character. Write home paths out in full in labels.
- agent-runs does not count commits under `docs/` as progress, so a run in this repository should commit outside `docs/` now and then, or name a progress file.
