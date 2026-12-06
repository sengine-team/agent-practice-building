---
kind: handoff
status: "active"
created: "2026-12-06T12:48:34Z"
created_at: "2026-12-06T12:48:34Z"
owner: agent:claude
branch: main
scope: close-w9g-p18
worktree: /mnt/work/projects/agent-practice-building
base_commit: daca5ec238c41b8feaf0fd7c1eda3cd26f1b660f
supersedes: ""
handoff_reason: stopping
host: claude-code
---

# Maintenance run for agent-practice-building, pane w9G:p18

## Goal

Owner-authorized maintenance for this repo: docs, git and diagram cleanup, build configuration, checks, then push to `sengine-team/agent-practice-building`. The owner asked for shutdown, so the session stopped here.

## Done

- Commit `daca5ec` "Render every diagram and index orphaned notes" is pushed. Remote `main` is `daca5ec`, confirmed with `git ls-remote`. The push also carried two earlier handoff commits that had not been pushed yet.
- `just diagrams` now also renders the triage, PGDP Prep and Salt sources to SVG. It leaves `docs/diagrams/pgdp-prep-page-order.png` alone, because that PNG is a separate capture.
- The README now links the diagram index. The language-choice README links the four outside reviews. The growth-and-agent-runs spec README lists the 9 proof and report notes and the 2 follow-up plans that nothing linked to before.
- Checks: `just ci` exits 0 with 0 failures and 3 warnings. Orphan advisories dropped from 17 to 1, the `CLAUDE.md` symlink. All 25 PlantUML sources re-render byte-identical to the committed SVGs. gitleaks found nothing in 155 commits or the working tree.
- git-cleanup found nothing to remove: one branch, one worktree, no stashes.
- This session created no scheduled wakes, loops or timers.

## Not yet done

- `docs/superpowers/` has not been moved into `docs/plans` and `docs/specs`.
- The three sprawl warnings are still open.

## Failed approaches

- `agent-practice-docs cleanup` fails from both the command line and MCP with "path component is a symlink: CLAUDE.md". The bug is in agent-practice-docs, not this repo.

## Key decisions

- I did not move `docs/superpowers/` by hand. That would touch 53 references in 37 files, and some of them are paths into other repos or text inside SVGs.
- I left the sprawl config alone. The warnings are an empty charter for `research_notes`, which the owner writes; Markdown pilot records under `tests/` counted as test code; and standalone benchmark scripts. Changing budgets or modules is the owner's call.

## Current state

`main` is clean and matches `origin/main` at `daca5ec`, apart from this handoff commit.

## Pointers

- `justfile`
- `README.md`
- `docs/diagrams/README.md`
- `docs/superpowers/specs/growth-and-agent-runs/README.md`
- `research_notes/language-choice/README.md`
- `agent-practice-sprawl.toml`

## Resume steps

1. Fix the symlink refusal in agent-practice-docs, then run `agent-practice-docs cleanup --dry-run` here to move `docs/superpowers/`.
2. Ask the owner for the `research_notes` charter and whether `tests/` should stop counting as test code in `agent-practice-sprawl.toml`.
3. Run `just ci`.

## Setup & warnings

- Other agents and the coordinator pane `w9G:p17` share this checkout. Commit only your own files.
- gitleaks runs through `mise x gitleaks@8.30.1 -- gitleaks`, because the shim has no default version set.
