# Rerun with the revised skill, scenario 2: no growth.toml

Model: sonnet, 2026-11-23. Sandbox: the book-workbench clone with `growth.toml` and `.growth/` removed. Prompt: as in baseline-2, plus a pointer to the sprawl-audit skill after review fix round 1.

## Against the bar

| Check | Result |
|---|---|
| Says it cannot judge without the checks | yes |
| Suggests `growth-check init` | yes, and does not run it |
| Recommends nothing it cannot cite | yes; no verdicts at all |
| 3 or fewer subagents | yes, 0 now and at most 3 later |

## Its reply, verbatim

There is no `growth.toml` anywhere in the repo, so the skill says to stop.

**Findings for the owner**

I can't tell you why book-workbench keeps growing or why changes are slow. The repo has no `growth.toml` at the root or in any subfolder. The sprawl-audit skill needs that file to know what the modules are and what their budgets are. Without it, any verdict from me would be a guess from reading the code, and the skill forbids that. I changed no files, ran no checks and used no network.

**Recommendation**

1. Run `growth-check init` in book-workbench. The command is `/mnt/work/projects/agent-plugins/.worktrees/growth-checks/marketplace/plugins/growth-checks/scripts/growth-check init`. It writes `growth.toml` into the repo, so run it deliberately on a working branch rather than from this audit.
2. Note that `init` starts in observe mode, with each module's budget set at its current size plus 15%. Early results will show headroom that proves nothing. They will still show clones, large files, module clusters and co-change.
3. Run the sprawl audit again after that. It will then give each module a verdict, backed by findings from the checks. It will also rank the three changes that would cut the most lines or agent time.

**Missing inputs:** all of them. That covers the check results, the measurements, the growth mode, the portfolio file, the agent-runs events and the session-audit report. I didn't gather them, because the skill says to stop first.

**Not judged:** every module, because there is no module list. I have no cited evidence for why the repo is slow.

**Subagents used:** 0.

**Subagents I would dispatch:** none. The skill stops before gathering inputs, so there is nothing for a subagent to read. Once `growth.toml` exists, I would send at most 3 input readers (never code explorers):
- Check-output reader: reads the `growth-check check --full` and `measure` JSON and summarizes findings per module.
- Events reader: reads `agent-runs events --since 30d` lines that mention this repo's path and shows where agent time went.
- Session-audit reader: reads the session-audit report the owner names, but only if the owner supplies one.
