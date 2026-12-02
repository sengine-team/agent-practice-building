---
kind: research
status: active
last_verified: 2026-12-01
---

# Which uncovered verification patterns the Agent Practices repositories already use

Of the seven patterns that [the coverage gaps note](gaps-coverage.md) found missing from the research, the Agent Practices repositories use two in earnest: type checks as a grader, in four of the eight code repositories, and evals of skills, in this repository's pilot tests. They use none of the other five. The one gap worth fixing now is in Agent Practice Writing Code, whose gate type-checks none of its 236 Python files.

Checked on 2026-12-01, read-only, in agent-plugins, agent-practice-sprawl, agent-practice-docs, agent-practice-builds, agent-practice-architecture, agent-practice-diagramming, agent-practice-writing-code and agent-knowledge under `/mnt/work/projects`. Each check searched the tracked files with `git grep`, or read the repository's `justfile` or `Makefile`.

## Type checks as a grader: four repositories, and one large gap

A type check runs in the gate of agent-plugins (`Makefile`), Agent Practice Sprawl (`justfile`), Agent Practice Docs (`Makefile`) and Agent Knowledge. Agent Knowledge runs it through `knowledge-semantic/justfile` and `knowledge-mcp/justfile`, which `test-semantic` and `test-mcp` call with `lint typecheck test`.

Agent Practice Writing Code has no type check or Python lint in its gate. Its `ci` recipe runs `check` and `test`. `test` runs each plugin's `tests/run.bash` through `scripts/components.py`, and writing-python's `run.bash` runs only `uvx --with pytest-timeout pytest`. That repository holds 236 Python files, including the hook and gate code that tells agents to type-check theirs. Add a `typecheck` recipe with the strict configuration writing-python ships, `skills/writing-python/strict-config.toml`, and make `ci` run it.

Agent Practice Builds has 2 Python files and Agent Practice Architecture has 1, so a type check there would add little. Agent Practice Diagramming holds shell scripts, and its gate runs ShellCheck on them.

## Evals of the skills: this repository's pilot tests

Every skill change researched here was tested with and without the skill, against written scenarios. The scenario files and recorded runs are under `tests/`: `decision-records`, `design-module-boundaries`, `overnight-work`, `refactor-into-modules`, `scope-budget`, `sprawl-audit`, `pilot-runs` and `skill-pilot.md`. agent-plugins' adversarial-review plugin also has an eval corpus, `marketplace/plugins/adversarial-review/evals/`.

That matches the practice the coverage note describes: run the skill in clean agents against fixed cases and compare. Two parts are missing. The runs record pass or fail against a rubric, but not time or token use. And nothing re-runs them when a skill changes. Five of the rubrics now point at fixtures that still use growth-check names, as the [open items review](../../reports/open-items-2026-12-01.md) records.

## Patterns no repository uses

- **Mutation score.** No repository mentions mutmut, cargo-mutants, Stryker or Cosmic Ray, or measures a mutation score. The suites are judged by whether they pass, not by whether they would catch a planted fault.
- **Screenshot baselines.** No repository uses `toHaveScreenshot` or pixelmatch. The interface work studied here is in wireframes and PlantUML, so there is no rendered product to compare yet.
- **Canaries and feature flags.** The plugins have no partial rollout. `install.sh` registers a new version for every session of each host at once. The closest thing to a pinned release is the `host-providers/<product>/<commit>/` folder, which keeps each product at one commit until the next install. The Agent Practice Docs plugin runs from its development checkout's build folder, which is the opposite: every rebuild reaches every session.
- **Majority vote among generated programs.** The orchestrate-run skill allows best-of-N, 2 to 4 attempts at one unit, only when the owner asks. It does not say how to choose among the attempts, and nothing compares their behavior on test inputs.
- **Script injection into a trusted workflow.** Only Agent Practice Sprawl and Agent Practice Docs have GitHub workflows, one each. Neither substitutes `github.event.pull_request`, `github.event.issue`, `github.event.comment` or `github.head_ref` into a step, so this exposure does not exist today.

## What to do with this

Fix the type check gap in Agent Practice Writing Code first. It is the only one where the family breaks its own rule. Of the rest, only the skill evals bear on decisions due soon. Recording time and token use per run would let the with-skill and without-skill comparisons measure cost as well as correctness. The other four patterns have nothing to act on until a product needs them: a rendered interface, a staged rollout, or an untrusted workflow input.
