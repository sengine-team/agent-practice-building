---
kind: plan
status: active
date: 2026-12-09
last_verified: 2026-12-09
---
# Overnight gardening: agent-practice-building

The [hygiene-only plan](2026-12-09-overnight-gardening-hygiene.md) replaced this plan after the
`building-recipes` unit closed without changes.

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
| building-recipes | Turn the repeated ad hoc steps from the garden digest into just recipes: ./install.sh (11 runs) and systemctl --user daemon-reload (3 runs), plus the recurring python3 -c inspections (3 runs) if they share a purpose. Add recipes only; do not run the install or daemon-reload. Document them in one line each. Evidence: just --list shows them and just ci passes. | unassigned | - | yes | `just ci` |
| building-hygiene | Docs hygiene: run agent-practice-docs check and fix its failures; retire stale handoff and plan docs per doc-retirer; fix broken links; trim AGENTS.md and CLAUDE.md bloat with prune-agent-prose; fix any open Sprawl fail. Evidence: agent-practice-docs check and agent-practice-sprawl check output. | unassigned | building-recipes | no | `just ci` |

## Complexity budget

| Item | Budget | Planned | Over by | Reason |
|---|---|---|---|---|
| New modules or packages | 0 | 0 | 0 | |
| New external services or daemons | 0 | 0 | 0 | |
| New protocols or wire formats | 0 | 0 | 0 | |
| New abstraction layers or wrappers around a framework | 0 | 0 | 0 | |
| New lines, estimated | 40 | 30 | 0 | justfile recipes |

## Library search

not needed: justfile recipes and docs cleanup only
