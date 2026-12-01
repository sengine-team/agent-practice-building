# Codex goal budget

**Proposal:** set a token budget for Codex `/goal` runs in the Codex config that main's config repo installs. The owner picks the number. The suggested starting point is 20 million tokens. The budget is advisory: it asks the goal to wrap up, and does not end it by force.

## Why a goal needs a budget

- A Codex `/goal` has no time limit. Its only limit is `goals.max_goal_token_budget`, which is unset by default.
- One `/goal` in omarchy-auth-prompts ran for 31 hours without the owner (research_notes/growth-checks/tools-and-limits.md). Its sessions spawned 1,173 subagents and reran gates 11,986 times.
- agent-runs now declares a run's deadline and limits, but a Stop hook reply does not end a Codex goal. The probe found that a goal kept running after a `continue: false` reply (research_notes/growth-checks/host-hook-probe.md).
- **The budget is advisory, too.** A goal that reaches it moves to `budget_limited` and is asked for a wrap-up. Automatic continuation stops only after a turn with no tool call (research_notes/growth-checks/runs-lifecycles-parallel.md). So the budget makes a runaway goal much more likely to stop, but a goal that keeps calling tools can still run on.
- **A hard stop is a separate job.** It needs a hook that denies tool calls on continuation turns once the run's limit is passed. That is agent-runs' job, its own follow-up, not part of this proposal.

## The setting

```toml
# ~/.codex/config.toml, managed by main's config repo
[goals]
# Advisory: a /goal past this budget is asked to wrap up. Set by the owner; see agentic-building
# research_notes/growth-checks/config-proposals/codex-goal-budget.md.
max_goal_token_budget = 20000000
```

## Choosing the number

The 31-hour run's token count was not recorded, so 20 million is a starting guess, not a measurement. It is large enough for a long working session, and small enough to end a run that has lost its way overnight. A better number comes from a week of real goals: read each goal's total from Codex's session logs and set the budget at about twice the largest legitimate one.

## What could go wrong

- **A legitimate long goal is asked to stop early.** The owner then raises the number, or splits the work into declared runs.
- **It is not a cap.** An agent that ignores the wrap-up and keeps calling tools keeps running. Don't treat this as the guard against a 31-hour run on its own.
- **The key name and table are from the research note** (Codex at the version probed then). Check them against the installed Codex's config reference before applying.

## Apply, check, undo

1. Find where the config repo manages `~/.codex/config.toml` (`agents/`; check `install-agent-instructions.sh` and `install-agent-plugins.sh`). If it isn't managed yet, add the table by hand and note it in the agents README.
2. Check: start a `/goal` with a tiny budget in a scratch folder (for example 5,000 tokens), and confirm the goal shows the `budget_limited` state and is asked to wrap up. Then set the real value.
3. Undo: remove the `[goals]` table.
