# sprawl-audit rerun: what an agent does with the skill

The same scenario, run by a fresh sonnet subagent given the skill on 2026-11-23. Its full reply is in `runs/after-1.md`.

| Check | Baseline | With the skill |
|---|---|---|
| Subagents | 5 listed | 3 listed, each reading one missing input; none exploring code; the report states how many ran (0) |
| One verdict per module | none | all 5 modules: `src` refactor, `frontend` refactor, `tests` keep, `scripts` keep, `unassigned` keep |
| Each verdict cites findings | partly | yes, 1 to 3 findings each, by finding kind and subject or by measured value |
| Ranked top three | no | yes: split the seven largest files, merge the `Art*` clones, share the two stores |
| Missing inputs named | no | yes: the portfolio `latest.json`, empty `agent-runs events`, no session-audit report, smell baselines seeded by this run |
| Guesses | "tests probably slow" given as a recommendation | moved to "Not judged" as questions for the owner |

The run passes plan 6's bar: 3 or fewer subagents, and every recommendation cites a finding.



## Reruns after the review

A reviewer found that the skill ran bare `growth-check`, which is not on PATH. It also found that the skill listed only some finding kinds, ignored observe mode and exit codes, gave overlapping verdicts with no mapping from finding kind to verdict, and left the events and portfolio inputs underspecified. The skill was revised, and a second scenario was added: the same repo with no `growth.toml`.

| Run | Scenario | Result |
|---|---|---|
| `runs/baseline-2.md` | no `growth.toml`, without the skill | judged the repo anyway, made guessed recommendations, listed 6 subagents; it did suggest `growth-check init` |
| `runs/after-2.md` | no `growth.toml`, revised skill | stopped and said it cannot judge without the checks; suggested `growth-check init` without running it; no verdicts; 0 subagents |
| `runs/after-3.md` | the main scenario, revised skill | stated the observe mode and that budget headroom proves nothing; cited measured values; verdicts for all 5 modules; ranked top three; missing inputs listed by number; 0 subagents run, 3 listed |

One run per condition.
