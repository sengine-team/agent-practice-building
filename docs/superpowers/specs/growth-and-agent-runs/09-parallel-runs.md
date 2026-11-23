# Component 9: parallel runs

**Job:** let one declared run span many sessions, workspaces and worktrees, so that parallel agents speed up coding without colliding or growing the codebase.

**Plan:** [plan 2b](../../plans/2026-11-23-agent-runs-parallel.md). **Plugin:** `agent-runs`. **Needs:** components 8 and 1, which provides module names.

## How a parallel run works

1. **The plan has a `## Units` table.** Each unit lists its modules, its dependencies, whether it is the skeleton, and its check. `agent-runs units init` turns the table into `units.json`. Component 10's plan lint checks the table.
2. **Approval comes before code.** Until the owner approves the plan in their own words, any edit outside `docs/` and any commit is denied. The approval is stored with the owner's quoted words and the plan's hash. Editing the plan clears the approval.
3. **The walking skeleton goes first.** No other unit can be claimed until the skeleton is done and the owner has replied after seeing it.
4. **Workers claim units with leases.** A lease is created exclusively, renews every minute while the worker is active, and can be taken over after 20 minutes. A unit can be claimed only once the units it depends on are done.
5. **Each worker edits only its unit's modules.** Edits elsewhere are denied, but tests for its own modules are allowed. Shared hub files belong to the integrator.
6. **`agent-runs spawn <unit>` starts a worker.** It creates a worktree on branch `run/<id>/<unit>`, opens a herdr tab following the herdr workspace rule, and starts Claude, Codex or Grok with the run id in its environment. Codex gets `--no-daemon`.
7. **One integrator merges.** It merges finished units in dependency order and runs the repo's `growth` and test recipes after each merge. A merge that fails is reverted and its unit marked blocked. It never touches main and never pushes.
8. **Collisions are found early.** At every stop, a worker's branch is test-merged against the integration branch and the other claimed branches, and conflicts go to the ledger.
9. **At most 4 workers at once.** Read-only scouts and reviewers don't count. Best-of-N (2–4) runs only when the owner asks for it.
10. **`drain` stops the fleet cleanly.** Workers commit their work in progress and release their claims. After 10 minutes, the sessions still holding claims are listed and messaged. Panes are never closed without the owner.

## Only `status` may change

After approval, an agent may change only a unit's `status` in `units.json`. `units check` flags any other edit, such as a unit quietly given more modules. A unit counts as done only when its check passes.

## The orchestrate-run skill

Use it when the owner asks to split work across agents. It keeps parallel work small:

- Split along module boundaries and the dependency graph.
- Never give two workers the same module.
- Never run more workers than there are units ready to claim.
- Report what merged at the end.

## Research

[research_notes/growth-checks/runs-lifecycles-parallel.md](../../../../research_notes/growth-checks/runs-lifecycles-parallel.md):

- NP-Bench: declared scopes with producers merged before consumers took clean integration from 1 of 9 to 9 of 9.
- Co-Coder: self-coordinating teams were the worst, at 54%.
- Anthropic's C compiler experiment used lease files.
- Gas Town's Refinery merge queue.
- Cost is about 15 times that of a single agent, which is why the run caps at 3–5 workers.
