---
kind: plan
status: active
date: 2026-12-09
last_verified: 2026-12-09
---
# Overnight gardening: agent-practice-building (hygiene only)

Replaces the [original gardening plan](2026-12-09-overnight-gardening.md) for run
r-20261209-2221-11d3. Its building-recipes unit is closed with no change: all 17 garden entries
for this repo came from agy session 6dd9cbef,
whose cwd was this repo but whose commands ran in agent-practice-ops. This repo has no install.sh
(retired in 6bf8071) and no systemd units, and agent-practice-ops already has `just install host`.

Repo: `/mnt/work/projects/agent-practice-building`, base `master`. Standing build order
h-20261210-0311-f6e8. The owner is asleep (h-20261210-0312-d65c): never ask the owner; pick the
recommended reversible option, record it, and flag risky items or choices made for the owner in a
`--severity decision` brief titled "Morning review: ..." naming the commit and the exact revert
command. Stop starting work at 02:30 EST. Run gates in the foreground, not in the background.

## Run policy

- max_workers: 1
- allow_proposed_research: no
- allow_proposed_up_to_rev: none
- hard_stops: push, tag, release, publish, pkexec, force-push, deleting unmerged branches, live service restarts

## Units

| id | title | modules | depends_on | skeleton | check |
| --- | --- | --- | --- | --- | --- |
| building-hygiene | Docs hygiene: run agent-practice-docs check and fix its failures; retire stale handoff and plan docs per doc-retirer, including the superseded 2026-12-09-overnight-gardening.md; fix broken links; trim AGENTS.md and CLAUDE.md bloat with prune-agent-prose. Report any open Sprawl fail outside module unassigned in a brief instead of fixing it. Evidence: agent-practice-docs check and agent-practice-sprawl check output. | unassigned | - | no | `just ci` |

## Complexity budget

| Item | Budget | Planned | Over by | Reason |
|---|---|---|---|---|
| New modules or packages | 0 | 0 | 0 | |
| New external services or daemons | 0 | 0 | 0 | |
| New protocols or wire formats | 0 | 0 | 0 | |
| New abstraction layers or wrappers around a framework | 0 | 0 | 0 | |
| New lines, estimated | 0 | 0 | 0 | docs cleanup only |

## Library search

not needed: Documentation cleanup adds no code or dependencies.
