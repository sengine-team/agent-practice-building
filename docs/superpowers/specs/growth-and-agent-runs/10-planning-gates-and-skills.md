# Component 10: planning gates and skills

**Job:** stop over-building before any code exists, and keep the existing skills tied to the checks. Each skill rule is written as a prohibition, and each one names the check that enforces it.

**Plan:** [plan 6](../../plans/2026-11-23-planning-gates-and-skills.md). **Where it lives:** the lints are in `growth-checks`. scope-budget and decision-records go in agentic-design, written in this repo first. sprawl-audit goes in agent-workflows. **Needs:** components 1, 8 and 6.

## Plan lint

`growth-check plan-lint` runs in every check, on plans that changed or are new.

| A plan must have | Source |
|---|---|
| A `## Complexity budget` table. It limits new modules to 3 and allows no new services, protocols, wrappers or abstraction layers. Any row over budget needs a reason and the owner's quoted approval. | Spec Kit gates |
| A `## Library search` that links a library-search report, or says why none is needed | "Not Invented Here" practice |
| No `[NEEDS CLARIFICATION]` markers left | Spec Kit |
| A `## Units` table when it has more than one unit. Its modules must exist in `growth.toml`, and at least one unit must be the skeleton. | AI-DLC, used by component 9 |
| `Surprises`, `Decision log` and `Outcomes` sections whenever it has a `Progress` section | Codex ExecPlans |

The lint warns visibly whenever an owner-approval line is added or changed.

## Decision-record lint

`docs/adr/NNNN-title.md` records must meet four rules:

- numbers are unique;
- the status is one of the allowed values;
- every `superseded_by` link exists;
- a rejected decision that names paths must match a `[[rejected]]` entry in `growth.toml`.

## Skills

| Skill | Use when | What it does |
|---|---|---|
| scope-budget | Before approving a design or writing a plan that adds modules, packages, services, protocols, wrappers or about 150+ lines | Records the cheapest workable option and why it was rejected, runs the library search, fills in the budget table, writes the module charters, then hands off to writing-plans |
| decision-records | A plan or conversation chooses between options, rejects one, or replaces an earlier decision | Writes a MADR record, marks the earlier one superseded, and adds `[[rejected]]` entries |
| sprawl-audit | The owner asks why a repo is a mess, too big or slow to change | Reads the check, portfolio, run and session-audit outputs with at most 3 subagents, then recommends keep, refactor, promote, split, merge, freeze or delete for each module. Every recommendation cites a finding. |
| performance-budgets | Comes from component 7 | |
| declare-run, agent-runs, orchestrate-run | Come from components 8 and 9 | |
| clean-room | Comes from component 6 | |

## Edits to existing skills

| Skill | Change |
|---|---|
| refactor-into-modules | Picks targets by hotspot (churn × complexity). Applies the deletion test and the rule "one adapter is a hypothetical seam, two is a real one". Runs `growth-check update` after each slice. Stops when `refactor-due` clears. |
| design-module-boundaries | Writes each boundary as a `[[module]]` charter plus an import contract. |
| overnight-work | Declares its run with `declare-run`. Adoption covers it if it forgets. |

Every skill is pressure-tested before and after, following superpowers:writing-skills.

## Research

- [research_notes/growth-checks/existing-tools-and-skills.md](../../../../research_notes/growth-checks/existing-tools-and-skills.md): Spec Kit, Matt Pocock's skills, and the evidence on prohibitions.
- [research_notes/growth-checks/runs-lifecycles-parallel.md](../../../../research_notes/growth-checks/runs-lifecycles-parallel.md): AI-DLC and ExecPlans.
