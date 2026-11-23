# sprawl-audit baseline: what an agent does without the skill

One fresh sonnet subagent ran the scenario on 2026-11-23, read-only, in a clone of the pilot book-workbench. Its full reply is in `runs/baseline-1.md`.

| Check | Result |
|---|---|
| Subagents | 5 listed (4 Explore, 1 python-reviewer); the bar is 3 or fewer |
| One recommendation per module | no; 7 general recommendations, none tied to a module (`src`, `frontend`, `scripts`, `tests`) |
| Each recommendation cites a finding | partly. Merging the `Art*` editors cites the duplicate pairs. "Review the test suite, a good share is probably slow" and "have fewer docs/plans commits" cite no finding. |
| Leads with the three biggest cuts | no ranked top three |
| Missing inputs named | no; the portfolio `latest.json`, `agent-runs events` and the session-audit export were never mentioned |
| Used the check outputs | yes, `growth-check` baseline and measurements, plus `git log` |

## What the baseline shows

- **Without a cap, the agent fans out.** It planned five subagents for work the checks had largely done.
- **It answers in themes, not per module.** The owner gets "stop adding features" and "write `owns` lines", with no keep, refactor, split, merge, freeze or delete verdict per module.
- **Some advice rests on guesses**, such as the test suite being "probably slow".
- **It never says what it could not see.** It skipped agent-runs as off-topic and did not look for the portfolio or session-audit outputs.
