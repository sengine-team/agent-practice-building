# Component 8: agent runs

**Job:** stop runaway agent work without stopping the long work the owner wants. Limits apply to runs, not sessions, and a run stops when it stops making progress. Every stop is a pause: the agent writes a short report, the owner gets a notice, and the owner's next prompt resumes the run.

**Plan:** [plan 2](../../plans/2026-11-23-agent-runs.md). **Plugin:** `agent-runs`, in `/mnt/work/projects/agent-plugins/marketplace/plugins/agent-runs/`, running on Claude, Codex and Grok. **Needs:** nothing. It can be built alongside component 1.

## Why limits apply to runs

The owner's normal work runs long and uses many agents:

- One development session used 307 subagents over 3 days.
- 28 Codex goals ran longer than 2 hours.
- The overnight run used 43 subagents over 5 hours.

A fixed cap would break all of these. The failure to catch was different: a 31-hour goal that used 1,173 subagents and reran its gate 11,986 times without making progress.

## Declaring a run

- **The command:** `agent-runs start 1h "fix the preview cache"`. The length can also be `30m`, `8h`, `till 6am` or `overnight`. Only the length is required.
- **Defaults:**
  - up to 60 agents per hour, never fewer than 60;
  - a pause after 45 minutes without progress;
  - a pause after 20 agents without progress;
  - a desktop notice;
  - a report file.
- **The `declare-run` skill** turns the owner's words ("run this overnight", "keep going till 6") into one `start` call and echoes back one sentence describing the run. It never adds budget the owner didn't ask for.
- **Existing long work is adopted automatically.** Each source below keeps its own deadline:
  - overnight contracts;
  - Codex goals;
  - `/loop`, `ScheduleWakeup` and `Monitor`;
  - coordinator status files.
- **Headless jobs** declare a run with `AGENT_RUNS_HOURS`.

## Progress and pauses

A run counts as making progress when there are new commits, when its progress files change, or when it finishes a unit.

| Rule | Applies to |
|---|---|
| No progress for 45 minutes | declared runs |
| The same gate fails 3 times, matched on a hash of the normalized output | declared runs |
| The same call 4 times, or two calls alternating for 6 cycles | everything |
| 3 turns with no tool call | declared runs |
| More than 20 agents spawned without progress | declared runs |
| The total number of agents exceeds the budget | declared runs |
| The deadline passes: wrap up, write the report, end | declared runs |
| 120 minutes without an owner prompt, or 400 subagents | undeclared sessions |
| The same large file reread in full 4 times | everything; logged as observe-only |

These do not count as owner prompts: goal continuations, `/loop` and cron prompts, and WalkyTalky messages.

## Tests built from real runs

- The 307-subagent session must never pause.
- The 2026-11-22 overnight run must not pause before its deadline.
- The 31-hour goal must pause within 2 hours.

## Later

A cap on reviewer subagents per run. `review-policy.json` allows 2 per review, and nothing enforces that yet.

## Research

[research_notes/growth-checks/runs-lifecycles-parallel.md](../../../../research_notes/growth-checks/runs-lifecycles-parallel.md): OpenHands StuckDetector, Codex and Grok goal budgets, Claude workflow caps, and the survey of the owner's current setup.
