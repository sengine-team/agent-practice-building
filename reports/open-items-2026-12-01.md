---
kind: report
status: active
last_verified: 2026-12-01
---

# Open items on 2026-12-01

Two dates need the owner first. The `agent_runs` module's size sign-off expires on 2026-12-24, and the redesign that would retire it waits on five owner questions. Decision 32, recorded on 2026-11-24 in commit `f8bac40`, keeps every agent-runs rule in observe mode for two weeks and then has the owner decide all of them together. No start date is recorded, so 2026-12-08 is an estimate. The [enforce-readiness report](enforce-readiness-2026-12-01.md) counts what the hooks logged so far.

This review read the decision table, the rollout plan, every plan, the handoffs, the research gap notes, the pilot records and the 30 November night review. It then checked the uncertain items against git and the machine. Rows that later commits had already closed are now marked closed in the [decision table](../docs/superpowers/specs/growth-and-agent-runs/decisions.md), each with the commit or decision that closed it.

## Decisions waiting on the owner

| Item | Why it waits | Source |
| --- | --- | --- |
| Answer the five questions on the `agent_runs` redesign (seven modules, ADR 0002) | The redesign sits on agent-plugins branch `agent-runs-redesign` at `915466e`, not on master. The module's size sign-off expires on 2026-12-24. The proposal needs refreshing first: see the [modularization review](modularization-review-2026-12-01.md). | [Overnight report, 2026-11-25](../research_notes/growth-checks/overnight-2026-11-25-report.md) |
| Choose which rules move from observe to enforce | Decision 32 covers the agent-runs rules: two weeks of observe-only, then one decision on all of them, estimated for 2026-12-08. The code checks have their own two-week watch for false blocks, item 7 of step 2 in the rollout plan. The plan's step 4 names which checks to enforce first. The [enforce-readiness report](enforce-readiness-2026-12-01.md) found only 9 of 110 agent-runs would-pause events were right, so no rule is ready as it stands. | [Decision table](../docs/superpowers/specs/growth-and-agent-runs/decisions.md), [rollout plan](../docs/superpowers/specs/growth-and-agent-runs/rollout-plan.md) |
| Pick the canonical copy of the design skills: agentic-design or Agent Practice Architecture | Eight reference pages here still say to edit the agentic-design copy. The README recommends Agent Practice Architecture. Architecture's copy has no `owner-conventions.md`. | `references/README.md`, `references/ui-patterns.md` |
| Fix or retire agentic-design's `decision-records` skill | Its rejection guard goes in `agent-practice-sprawl.toml`, but its lint step still says to run the old `sprawl adr-lint`, which matches rejections against `sprawl.toml` or `growth.toml`. The night review saw the two commands give opposite verdicts on the same files. The same paragraph also says `agent-practice-sprawl check` runs the lint, which is correct. Checked on 2026-12-01 at agent-plugins `2a28f42`. | `agent-plugins/marketplace/plugins/agentic-design/skills/decision-records/SKILL.md:79` |
| Review this repo's sprawl budgets and write the `research_notes` charter | `agent-practice-sprawl init` set every budget to current size plus 15%. The `research_notes` module has an empty `owns`. | `agent-practice-sprawl.toml` |
| Decide whether the 77 decision-53 exceptions move into charter `exceptions` | Component 12 left this as its third decision. | [Coordinator handoff](../docs/handoff/2026-11-25-151702-growth-and-agent-runs-coordinator.md) |
| Decide whether the module charter proposals still apply | They were written for growth-check inside agent-plugins. Sprawl now lives in its own repository. | [Charter proposals](../research_notes/growth-checks/charter-proposals.md) |
| Go ahead, or not, on components 13 to 15 | Moves with safety nets, staged refactor plans and the repo map are planned, but no step is done. | `docs/superpowers/plans/2026-11-24-*.md` |
| Set the three local rules the research sources leave open | These are what network, secrets and data a check may touch; the false-alarm rate that moves a rule to enforce; and how a bypass is audited. The second feeds the enforce decision. | [Research gaps](verification-research-gaps.md) |
| Approve or reject the fifteen proposed operating rules | The note proposes local values, such as the round definition, time limits and the prune calendar. None are adopted. | [Operating gaps](../research_notes/agent-verification-patterns/gaps-operations.md) |
| Reap the merged lane worktrees in agent-plugins | About 30 branches still have worktrees, such as `boundary-rules*` and `sprawl-core-redesign`. Keep `agent-runs-redesign`. | `git -C /mnt/work/projects/agent-plugins branch` |
| Decide when to migrate the other repositories and retire the old tools | About 45 repositories under `/mnt/work/projects` still have `sprawl.toml`, and 13 have `docgraph.toml`. Asked in the 2026-12-01 session, the owner chose to migrate only this repository for now. The old `sprawl` 0.1.0 and `docgraph` commands, and the plugins `sprawl@sprawl-local`, `sprawl@agent-plugins-local` and `agentic-design@agent-plugins-local`, stay installed until the other repositories move. Codex still loads the old sprawl plugin from `~/.codex/plugins/cache/sprawl-local`. | Commit `3a88182` migrated this repository |
| Retire finished handoffs | See the last section. Agent Practice Docs requires the owner's answer before any retirement. | `handoffs/`, `docs/handoff/` |

## Work that can go ahead without the owner

### Sprawl and the code checks

- **Finish re-targeting the plans for components 13 to 15.** Each plan now opens with a note, added on 2026-12-01 in commit `727926a`. The note says to build in `/mnt/work/projects/agent-practice-sprawl`, read `sprawl.toml` as `agent-practice-sprawl.toml`, and write pilot notes under this repository's path. Their skill-editing steps still name the removed `skills/` folder here, and wait on the owner's choice of canonical skill copy.
- **Move the parked sprawl issues to agent-practice-sprawl.** These are: knip failing on pdomain-ui (N12); a package imported under another name reported as unused, such as Pillow as `PIL` (N13); and component 12's parked items. Those items are stale exceptions that mix languages, the fast sources running without charters, `rules-stale` running only in `--full`, and Rust needing `Cargo.toml` in the globs. Check first whether agent-plugins `8071925`, which follows import aliases, already covers N13.
- **Fix the weekly scan's drift and name-only noise (N14)** before anyone schedules it.
- **Roll sprawl out to the four pdomain repos.** Start with a read-only trial on clones, then observe mode.

### Agent runs

- **Cap reviewer subagents per run.** `review-policy.json` allows two, and nothing enforces it. This needs run-event data first.
- **Apply the nightly duc index**, which decision 36 approved. No duc timer exists on omarchy-main, checked on 2026-12-01. The scratch age rule is applied.

### Skills and pilots

- **Re-run the with-skills architecture test (decision 50).** No record after the eight fixes exists beyond the [2026-11-24 test](../research_notes/growth-checks/architecture-skill-test-2026-11-24.md).
- **Run the drawing two-client replay.** It should cover the saved camera, the revision-linked preview and a stale revision, against a scratch scene fixture. See [the skill pilots](../tests/skill-pilot.md).
- **Run the export case live.** The plan scored 4 of 4, but acceptance needs a running exporter and a deliberately lost response. See [the decision guide](design-decisions-from-local-cases.md).
- **Run the NVDA check** of focus and announcement with NVDA+Tab and Ctrl+L. This needs a Windows host with NVDA.
- **Settle or drop the module-design questions.** They ask who owns revision and undo, what a stale edit does, coordinate spaces and the preview revision. Source: `handoffs/skill-module-design.md`.

### Research gaps

- **Add a type check to Agent Practice Writing Code's gate.** Its gate runs only pytest over its 236 Python files. See [which uncovered patterns the repositories already use](../research_notes/agent-verification-patterns/local-coverage-2026-12-01.md).
- **Decide which of the seven uncovered patterns join the report.** They are type check as grader, mutation score, canary and feature flag, screenshot baseline, skill evals, majority vote among generated programs, and script injection. The notes flag type checking and canaries as changing how the four processes apply. Source: [coverage gaps](../research_notes/agent-verification-patterns/gaps-coverage.md).
- **Mark the five local settlements as local where they are used.** They are flake deletion, a second reviewer family, app-before-unit ranking, approved differences and where the review guide is read from.

### Docs tooling

- **Re-home the writing checker's leftovers.** Its engine moved into Agent Practice Docs. The items are N1, where `session prepare` scans without a repo, and N2, where the checker doesn't offer paths it can resolve as links. The sandbox defect is the third: `writing prepare` succeeds outside `/mnt/work`, but the caller never sees the folder. Check Agent Practice Docs' issues, then file or close each.

## Gaps found while drawing the family pictures

The [family pictures](../docs/diagrams/family/README.md) were drawn from the installed hook files and the agent-runs code. Drawing them turned up three gaps, and a check of each product's architecture pages turned up two more.

- **Two sprawl plugins run on every turn.** `sprawl@sprawl-local` 0.1.0 and `agent-practice-sprawl@agent-practice-sprawl-local` are both enabled in `~/.claude/settings.json`. Each registers a PreToolUse hook on edits and shell commands, and a Stop hook. Each Stop hook acts only in a repo with its own marker: `.claude/sprawl-gate.local` for the old one, `.claude/agent-practice-sprawl-gate.local` for the new one. Retiring the old plugin removes the duplicate starts. It waits on the other repositories' migration, which the owner deferred.
- **agent-runs does not count documentation commits as progress.** `progress.py` counts a commit only when it changes a tracked file outside `docs/`, `.superpowers/` and files named `progress*`. In a research repository like this one, a stretch of work that only touches `docs/` looks like no progress. The run then pauses after its stuck limit, 45 minutes by default. A progress file still counts: one named in the run's `progress` list, or one matching `PROGRESS_GLOBS` such as `.superpowers/overnight/*/progress.md`, moves the mark when it gains lines. A per-run setting for which commit paths count would fix the rest. File it in agent-plugins.
- **The live docs plugin is the development build.** The enabled plugin is `agent-practice-docs@agent-practice-docs-repo`, version `0.14.1+repo.813bfe5`. It loads from `/mnt/work/projects/agent-practice-docs/dist/claude-repo`, which git ignores and the checkout rebuilt at 18:30 on 2026-12-01. Earlier the same day it loaded 0.14.0 from the docgraph-host build folder. A failed or partial rebuild in that checkout changes the plugin in every session at once. Every other product loads from an installed folder. Confirm the owner meant to run the development build. If not, install a release the way the other products do.
- **Agent Practice Docs has no architecture pictures.** It is the largest product, with 26 chartered code modules after the split another session made on the evening of 2026-12-01. It has nine architecture pages under `docs/architecture/`, but one PlantUML picture, `machine-semantic-settings.puml`, and no context or container view. Every other product except Agent Knowledge has a context picture and most have a container view. A component picture from its charters is now in [the family pictures](../docs/diagrams/family/docs-components.svg). Draw the context and container views in that repository, following Agent Practice Sprawl's `docs/diagrams/`.
- **agent-plugins has no README.** Only 3 of its 17 plugins have one. agent-runs, its largest plugin, now has pictures here in [the family pictures](../docs/diagrams/family/README.md), but nothing in agent-plugins links to them.

## Records fixed on 2026-12-01

- **Decision table.** Eleven rows were closed with their evidence: N3, N4, N5, N6, N7, N8, N10, N11 and F12, plus the two plan 5 rows, R7 and C2. The "What is open now" block now points here.
- **Ignore markers.** The two pilot-run READMEs used the old docgraph ignore marker. They now use the Agent Practice Docs marker.
- **Benchmark output.** `target/` is now ignored, so the Rust benchmark builds stop showing as untracked.
- **Test rubrics.** Five rubrics give growth-check commands as expected behavior, and their scratch fixtures still carry `growth.toml`. Each now opens with a note on how to re-run it under Agent Practice Sprawl. The recorded runs stay as history.

## Retirement candidates for the owner

These handoffs describe finished work, but still read as current. None was retired, because Agent Practice Docs requires the owner's answer first.

| Handoff | Evidence it is finished |
| --- | --- |
| [`docs/handoff/2026-11-25-151702-growth-and-agent-runs-coordinator.md`](../docs/handoff/2026-11-25-151702-growth-and-agent-runs-coordinator.md) | It names branch `growth-checks-design`, which merged into main as `1cd8426`, and the old checkout path. This report replaces its open list. |
| [`handoffs/2026-11-24-release-agent-plugins.md`](../handoffs/2026-11-24-release-agent-plugins.md) | The coordinator handoff records the release. |
| [`handoffs/2026-11-24-release-docgraph.md`](../handoffs/2026-11-24-release-docgraph.md) | docgraph 0.12.0 was released, and the tool is now Agent Practice Docs. |
| [`handoffs/2026-11-24-language-choice-research.md`](../handoffs/2026-11-24-language-choice-research.md) | Commits `a5f8c11`, `6ae3b50` and `3746d43` hold the research. |
| [`handoffs/2026-11-24-architecture-skill-test.md`](../handoffs/2026-11-24-architecture-skill-test.md) | Commit `33064ca` records the test. |
| [`handoffs/2026-11-24-writing-research-in-docgraph-evaluation.md`](../handoffs/2026-11-24-writing-research-in-docgraph-evaluation.md) | The evaluation finished, and its gaps are listed above. |
| [`skill-flow-design.md`](../handoffs/skill-flow-design.md), [`skill-flow-verify.md`](../handoffs/skill-flow-verify.md), [`skill-module-design.md`](../handoffs/skill-module-design.md), [`skill-module-work.md`](../handoffs/skill-module-work.md) in `handoffs/` | The skills shipped. Keep only the drawing replay and the module-design questions open, as listed above. |

Old paths and names still appear in about 32 lines of the specs and research notes. Dated records keep them as history. The plans for components 13 to 15 are the only place where they still read as instructions.
