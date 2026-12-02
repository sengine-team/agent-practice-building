---
kind: research
status: active
last_verified: 2026-12-01
---

# Which uncovered verification patterns the Agent Practices repositories already use

Of the seven patterns that [the coverage gaps note](gaps-coverage.md) found missing from the research, the Agent Practices repositories use two: type checks as a grader, though only two main gates run one and each covers part of the code, and evals of skills, in this repository's pilot tests. They use none of the other five. The largest gap is Agent Practice Writing Code, whose gate type-checks none of its 236 tracked Python files.

Checked on 2026-12-01, read-only, in agent-plugins, agent-practice-sprawl, agent-practice-docs, agent-practice-builds, agent-practice-architecture, agent-practice-diagramming, agent-practice-writing-code and agent-knowledge under `/mnt/work/projects`. Each check searched the tracked files with `git grep`, or read the repository's `justfile` or `Makefile`.

## Type checks as a grader: two gates run one, over part of the code

The type checks that exist cover different parts of each repository:

| Repository | Type check | What it covers | Run by the main gate? |
| --- | --- | --- | --- |
| Agent Practice Docs | `make typecheck`: `basedpyright` | the project's configured sources | no: `make ci` runs `pre-commit-check`, whose hooks run ruff but no type checker, then the tests and builds |
| Agent Knowledge | `typecheck` in `knowledge-semantic/justfile` and `knowledge-mcp/justfile` | those two Python projects | yes, `ci` runs `test-semantic` and `test-mcp` with `lint typecheck test` |
| Agent Practice Sprawl | `just typecheck`: `basedpyright scripts` | the library under `scripts/`, not `hooks/`, `tools/` or the tests | yes, `ci` runs it |
| agent-plugins | `make gate`: `ruff check scripts/` and `basedpyright scripts/`, plus adversarial-review's own gate | the build scripts and adversarial-review, not the other plugins' code | no, `test` does not call `gate` |
| Agent Practice Writing Code | none | none of its 236 tracked Python files | no |

Agent Practice Writing Code's `ci` recipe runs `check` and `test`. `test` runs each plugin's `tests/run.bash` through `scripts/components.py`, and writing-python's `run.bash` runs only `uvx --with pytest-timeout pytest`. Its Python includes the hook and gate code that tells agents to type-check theirs. Add a `typecheck` recipe with the strict configuration writing-python ships, `skills/writing-python/strict-config.toml`, and make `ci` run it.

agent-plugins and Agent Practice Docs are the next gaps. Each has a type-check target that its main gate does not call. In agent-plugins that target also covers only the build scripts and adversarial-review, so agent-runs and the writing-docs checker are type-checked by nothing.

Agent Practice Builds has 2 Python files and Agent Practice Architecture has 1, so a type check there would add little. Agent Practice Diagramming holds shell scripts, and its gate runs ShellCheck on them.

## Evals of the skills: this repository's pilot tests

Every skill change researched here was tested with and without the skill, against written scenarios. Six folders under `tests/` each hold a `scenarios.md` and a `runs/` folder of recorded runs: `decision-records`, `design-module-boundaries`, `overnight-work`, `refactor-into-modules`, `scope-budget` and `sprawl-audit`. Three of them, `decision-records`, `scope-budget` and `sprawl-audit`, also hold baseline and after summaries. `pilot-runs/` holds the archived prompts and outputs of the 2026-11-21 and 2026-11-22 pilots, which `skill-pilot.md` scores. agent-plugins' adversarial-review plugin also has an eval corpus, `marketplace/plugins/adversarial-review/evals/`.

That matches the practice the coverage note describes: run the skill in clean agents against fixed cases and compare. Two parts are missing. The runs record pass or fail against a rubric, but not time or token use. And nothing re-runs them when a skill changes. Five of the rubrics now point at fixtures that still use growth-check names, as the [open items review](../../reports/open-items-2026-12-01.md) records.

## Patterns no repository uses

- **Mutation score.** No repository mentions mutmut, cargo-mutants, Stryker or Cosmic Ray, or measures a mutation score. The suites are judged by whether they pass, not by whether they would catch a planted fault.
- **Screenshot baselines.** No repository uses `toHaveScreenshot` or pixelmatch. The interface work studied here is in wireframes and PlantUML, so there is no rendered product to compare yet.
- **Canaries and feature flags.** The plugins have no partial rollout. `install.sh` registers a new version for every session of each host at once. The closest thing to a pinned release is the `host-providers/<product>/<commit>/` folder, which keeps each product at one commit until the next install. The Agent Practice Docs plugin runs from its development checkout's build folder, which is the opposite: every rebuild reaches every session.
- **Majority vote among generated programs.** The orchestrate-run skill allows best-of-N, 2 to 4 attempts at one unit, only when the owner asks. It does not say how to choose among the attempts, and nothing compares their behavior on test inputs.
- **Script injection into a trusted workflow.** Only Agent Practice Sprawl and Agent Practice Docs have GitHub workflows, one each. Neither substitutes `github.event.pull_request`, `github.event.issue`, `github.event.comment` or `github.head_ref` into a step, so this exposure does not exist today.

## What to do with this

Fix the type check gap in Agent Practice Writing Code first, then call the existing type-check targets from the main gate in agent-plugins and Agent Practice Docs, extending agent-plugins' to its plugins. In both, the family skips the check its own plugins tell agents to run. Of the rest, only the skill evals bear on decisions due soon. Recording time and token use per run would let the with-skill and without-skill comparisons measure cost as well as correctness. The other four patterns have nothing to act on until a product needs them: a rendered interface, a staged rollout, or an untrusted workflow input.
