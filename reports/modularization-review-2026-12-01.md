---
kind: report
status: active
last_verified: 2026-12-01
---

# Where the Agent Practices code needs splitting, 2026-12-01

One module needs splitting work now: agent-plugins' `agent_runs`, which passes its 4,000-line ceiling only under a sign-off that expires on 2026-12-24. Agent Practice Docs had two modules past the 2,500-line soft target when this review began, and another session split them the same evening. In the other repositories no module is over its budget, though several are near their limits. Two of them fail other checks: Agent Practice Diagramming is due a redesign of its `tests` budget, and Agent Knowledge has 53 unpushed commits against a limit of 30.

Each repository was checked read-only with `agent-practice-sprawl check --no-update`, version 0.2.0, on 2026-12-01. The baselines were not changed.

| Repository | Mode | Fail | Warn | What needs attention |
| --- | --- | --- | --- | --- |
| agent-plugins | enforce | 0 | 7 | `agent_runs` at 22,644 of 22,931 lines, source plus tests; ceiling sign-off ends 2026-12-24 |
| agent-practice-docs | observe | 7 | 132 | `index` 2,562 and `retrieval-trials` 3,488 source lines; `build_doc_payload` at complexity 26. Split the same evening; 6 fail and 151 warn at about 19:30 |
| agent-practice-diagramming | observe | 1 | 4 | `tests` limit raised twice within 30 days, so a redesign is due |
| agent-knowledge | observe | 1 | 13 | 53 unpushed commits, limit 30 |
| agent-practice-sprawl | observe | 0 | 6 | `command`, `readers` and `smells` between 90% and 100% of budget |
| agent-practice-writing-code | observe | 0 | 35 | `writing-python-skills` at 1,695 of 1,696 lines; 81 files uncommitted, so another session is working there |
| agent-practice-architecture | observe | 0 | 1 | none |
| agent-practice-builds | observe | 0 | 0 | none |

## Split agent_runs before 2026-12-24

The proposed split still fits, but it needs refreshing before the owner decides. ADR 0002 on agent-plugins branch `agent-runs-redesign`, commit `915466e`, splits `agent_runs` into seven modules by explicit file lists, without moving files. It was measured on 2026-11-25 at 8,491 source lines in 29 files.

Since then, three commits on master changed the scripts: 10 files, 520 lines added and 288 removed. They added one file, `sprawl_api.py`, with 178 lines, which no proposed module claims. The ADR also names `sprawl.toml`, but agent-plugins now uses `agent-practice-sprawl.toml`.

To refresh it:

1. Rebase `agent-runs-redesign` onto master.
2. Put `sprawl_api.py` in a module. It reads Agent Practice Sprawl configuration through the installed `agent-practice-sprawl` command, and `modules.py` uses it to look up module scopes. It belongs in the same module as `modules.py`.
3. Re-measure each module, recount the crossing imports, which numbered 47, and rewrite the limits against `agent-practice-sprawl.toml`.
4. Get the owner's answers to the five open questions.

A re-measure on 2026-12-01 shows the refresh is small. Non-blank lines per proposed module, as sprawl counts source, against the plan's figures:

| Proposed module | 2026-11-25 | 2026-12-01 |
| --- | --- | --- |
| `agent_runs.tools` | 134 | 134 |
| `agent_runs.base` | 986 | 990 |
| `agent_runs.rules` | 898 | 898 |
| `agent_runs.units` | 1,778 | 1,775, or 1,919 with `sprawl_api.py` |
| `agent_runs.workers` | 1,514 | 1,511 |
| `agent_runs.hook` | 2,298 | 2,325 |
| `agent_runs.cli` | 883 | 904 |

`sprawl_api.py` has 144 non-blank lines and imports nothing from `agent_runs`. Only `modules.py` imports it, so placing it in `agent_runs.units` adds no crossing import between the new modules. Every module stays under the 2,500-line soft target. The test files `test_modules.py` and `test_integrate.py` also import it, so the test map needs checking too. The limits, which count tests, still need a full `agent-practice-sprawl measure --json` on a clone with the new charters.

The ADR rejected renewing the sign-off, so a refreshed proposal is the only planned path.

`units.py` is the largest file, at 849 counted lines, over the 800-line warning. In the proposal it sits in `agent_runs.units`, which stays under the soft target, so the split itself does not require breaking it up.

## Agent Practice Docs split its large modules the same evening

Between 18:31 and 19:00 on 2026-12-01, another session split Agent Practice Docs along the lines this review first proposed. Commits `4488139` to `166f844`, now on its master:

- split `index` into `index` and `index-store`, which holds the SQLite store, chunks, vectors and hybrid ranking under `index/store/`;
- split the trial scripts into `retrieval-trials`, `retrieval-model-trials`, `retrieval-rerank-trials` and `runtime-trials`;
- chartered `install.sh`, `scripts/install-writing-docs.sh` and the WSL install test as an `installer` module, so `unassigned` is back within its limit;
- capped every charter's budget at 1,999 lines.

A re-check at about 19:30 shows no module past the 2,500-line soft target and no complexity failure in `build_doc_payload`. Six failures remain, all in observe mode:

- `index/store/backend.py` and `index/store/hybrid.py` share a new 21-line copied block. Extract it once.
- The `tests` module holds 41,155 lines against a budget of 38,951. Give each module its own `tests` key, so the split modules carry their tests.
- Two older plans, `docs/plans/2026-08-29-deferred-discovery-and-durable-semantic-indexing.md` and `docs/plans/2026-11-07-mcp-search-responsiveness.md`, lack the complexity budget and library search sections that plan lint requires. Add them, or move the plans out of the plan globs if they are finished.

## Smaller module decisions in the other repositories

- **Agent Practice Diagramming.** The `tests` budget was raised on 2026-11-29 and again on 2026-12-01. sprawl now reports `redesign-due`. Splitting the tests by the module they test, with each module's `tests` key, stops the shared limit from being raised each time. The alternative is an approval line, which only the owner can write.
- **Agent Knowledge.** 53 commits are unpushed, against a limit of 30. Pushing them clears the failure. Whether to push is the owner's call.
- **Agent Practice Sprawl.** `smells` is at 1,248 of 1,297 lines. Its next feature should come with a plan that names where the code goes.

## What to split in this research repository

There is little code here to split. sprawl sees only the benchmark and trial scripts under `research_notes/`, 485 lines against a budget of 558, and the test records. Two config items remain for the owner:

- **Write the `research_notes` charter.** Its `owns` is empty. Suggested wording: "Scratch code behind research results: benchmarks and trial scripts, kept to reproduce a recorded number."
- **List the 11 loose Python files.** They are one-off scripts in no package, so sprawl warns on every check that their imports go unchecked. Add `[graph] loose = ["research_notes/**/*.py"]` to say that on purpose.

The documents are where this repository needs splitting. [Agent verification patterns](agent-verification-patterns.md) is 2,465 lines, with four chapters of 470 to 680 lines: the loop, the oracle, the review and turning misses into rules. No other document links to a section inside it, so splitting it breaks no links.

**Proposal:** keep that report as a short summary with its conclusion and the gap downgrades. Move each chapter to its own report under `reports/agent-verification-patterns/`. A reader who asks about review gates then opens one 680-line chapter instead of the whole file.
