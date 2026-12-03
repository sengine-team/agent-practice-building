# What to build next for the single-person factory

**Goal:** Choose and order the next work on the Agent Practices family, using the [software factory research](../../../research_notes/software-factories/README.md) of 2026-12-02. The family is one person's factory on one machine. It is not for release, and the owner accepts its security tradeoffs. So this plan ranks measuring and steering above sandboxing and team process.

**What this plan is:** a roadmap of eight phases in order. Each phase gets its own implementation plan, in the repository it changes, when it starts. This plan fixes the order, the reasons, and what each phase must deliver.

**Owner decisions recorded on 2026-12-02:**

- Agent Practice Docs holds knowledge for one repository: its documents, handoffs and memory. Agent Knowledge holds knowledge for the whole factory: facts, rules and proposals.
- Agent Knowledge joins the family as `agent-practice-shared-knowledge`.
- The family is a single-person factory, not for release.
- On 2026-12-03: agent-runs becomes its own Agent Practices repository, a peer of Docs, Sprawl and the others. The pool of machines that runs workers is agent-runs configuration, not a separate product.

**Owner decisions this plan needs:**

| Decision | Needed by |
| --- | --- |
| Go-ahead to transfer the GitHub repository for phase 1 | given and done on 2026-12-02 |
| Whether to push Agent Knowledge's 53 unpushed commits, over its hygiene limit of 30 | pushed on 2026-12-02 |
| Answers to the five open questions of ADR 0002, the `agent_runs` split | all approved on 2026-12-02 |
| Accept, change or reject the enforce threshold proposed in the enforce readiness report | start of phase 4 |
| Whether new rules go on probation, which changes "every proposal is approved automatically" | start of phase 5 |
| Move agent-runs into its own family repository | decided on 2026-12-03 |
| The new repository's name, proposed as `agent-practice-runs`, and the go-ahead to create it | start of phase 2b |
| Whether to move the `writing-docs` skills out of agent-plugins into `agent-practice-writing-docs` | any time; not part of this plan's order |

## The order, and why the move comes first

1. Move Agent Knowledge into the family.
2. Split `agent_runs` and fix its two progress bugs.
   - 2b. Move agent-runs out of agent-plugins into its own family repository. The five fixes and phases 3 and 4 wait for it.
3. Keep a record of every run.
4. Add loop caps that agent-runs can enforce.
5. Test the rules in shared knowledge.
6. Re-run the skill evals when a skill changes.
7. Add two cheap checks: scope and prompt gaps.
8. Run `just ci` in CI for each repository.

A new intake phase runs beside phase 2. The [intake plan](2026-12-02-owner-intake-and-run-loop.md) gives its steps, and the [agent-runs comparison report](../../../reports/agent-runs-and-software-factory-research.md) gives the reasons. Phase 2 keeps priority.

After phase 2b, automatic runs can also start workers on Legion and basement, and small GPU units on Legion. The machines and their limits are agent-runs configuration. The [automatic runs report](../../../reports/automatic-runs-lessons-from-wheelhouse.md) explains why, and the feature request `agent-plugins:docs/feature-requests/2026-12-03-agent-runs-remote-workers.md` holds the details. It moves to the new repository in phase 2b.

The move comes first because phase 5 and the prompt-gap half of phase 7 build inside Agent Knowledge. Building them first would mean moving that new work as well. The move renames the repository, the product and the family documents. It changes no commands.

Phase 2 has a date, so it does not wait on phase 1. The two change different repositories. If phase 1 is still blocked on 2026-12-09, start phase 2 anyway. `agent_runs` passes its 4,000-line ceiling only under a sign-off that expires on 2026-12-24. It is at 22,644 of its 22,931-line budget, counting source and tests. Phases 3 and 4 add code to agent-runs, so they wait for phase 2b, as do the five fixes in phase 2. All of them land in the new repository.

## Phase 1: move Agent Knowledge into the family

**Status on 2026-12-02: done.** The repository is `sengine-team/agent-practice-shared-knowledge`, checked out at `/mnt/work/projects/agent-practice-shared-knowledge`, with `main` pushed at `69b72e0`. `git worktree repair` relinked the 22 worktrees, including the installed runtimes under `~/.local/share/agent-knowledge/`. The other three machines hold full clones that never named the checkout path. `knowledge-remember search` works, and the three timers still run. The owner chose to share it read-only with andyjwest, as with the other family repositories.

Today the repository is `ntwest/agent-knowledge` on GitHub, checked out at `/mnt/work/projects/agent-knowledge`. It already follows the family's conventions: commit `f69ec8e` moved it to Agent Practice Docs, Agent Practice Sprawl and a justfile.

**Before starting:** on 2026-12-02 another session had uncommitted changes in that checkout. Start only when `git status` in `/mnt/work/projects/agent-knowledge` shows no changes to the justfiles, `agent-practice-sprawl.toml` or `docs/issues/`.

**Change:**

- Transfer the GitHub repository to `sengine-team` as `agent-practice-shared-knowledge`. GitHub redirects the old address. The transfer needs the owner's go-ahead.
- Rename the checkout folder, and update its remote and the family documents and pictures in this repository.
- Before renaming the folder, search for its old path, `/mnt/work/projects/agent-knowledge`, in `~/.config/systemd/user`, `~/.local/bin`, `~/.agents` and the machine configuration repositories, on all four machines. The timers run `~/.local/bin/knowledge-*`, not the checkout, but a link or script may still name it.
- Use the new product name in its README and documents.

**Keep unchanged:**

- the commands `knowledge-remember`, `knowledge-review` and the rest;
- the MCP tool names and the plugin id `agent-knowledge`, which agents and rules already name;
- the systemd timers for sync, auto-approval and the nightly review;
- the install path under `~/.local/share/agent-knowledge/`;
- the fact data in the private `machine-configuration-common` repository, which stays separate from the tool.

Renaming the plugin id and install path would change tool names on all four machines. Do that only in a later release, with a compatibility link.

**Done when:**

- the repository is in `sengine-team` under the new name;
- `just ci` in the renamed checkout shows no failure that was not there before the move;
- `knowledge-remember search` still works;
- the three timers still run, as `systemctl --user list-timers 'knowledge-*'` shows.

## Phase 2: split agent_runs and fix the progress bugs

**Status on 2026-12-02: the split is merged** on agent-plugins `master` at `42316f9`, not pushed. Each of the seven modules lists its `may_import`, and `agent-practice-sprawl check --strict` reports 0 failures. The five fixes below are not started.

ADR 0002, on agent-plugins branch `agent-runs-redesign` at commit `915466e`, splits `agent_runs` into seven modules. The [modularization review](../../../reports/modularization-review-2026-12-01.md) found it still fits after a refresh:

1. Rebase `agent-runs-redesign` onto master.
2. Put `sprawl_api.py` in the same module as `modules.py`.
3. Re-measure each module, recount the crossing imports, and rewrite the limits against `agent-practice-sprawl.toml`.
4. Get the owner's answers to the five open questions, by 2026-12-15.
5. Merge the split.

Then fix what the [enforce readiness report](../../../reports/enforce-readiness-2026-12-01.md) found wrong with progress detection and `gate-rate`:

- **Progress, every branch:** `progress.py` `_newest_code_commit` reads only `HEAD`, while `hook.py` `_with_repo` assumes every branch is read. So commits in a run's other worktrees never count.
- **Progress, no repository:** a session started outside a repository gets no repositories, so none of its commits count. Take repositories from the paths the session touches.
- **Progress, stale check:** the check refreshes only after some calls, at most every 30 seconds, so a session woken after idle is judged on old data. Refresh before judging.
- **Progress, coordinators:** a coordinator's run never counts its workers' commits.
- **Gate rate:** `gate-rate` counts every worktree of a repository against one limit. That alone made 36 false alarms on one healthy parallel run. Key the count by worktree or session, count only real gate runs, and pause only the session involved.

The report's other fixes, for `repeat-call`, `undeclared-idle`, `deadline` and the sprawl hook's time limit, wait for a later plan.

**Done when:** the split is merged before 2026-12-24, each of the five fixes above has a test built from the report's examples, and a fresh two-week watch starts.

## Phase 2b: move agent-runs into its own repository

**Why now:** the owner decided on 2026-12-03 that agent-runs is a peer product of the family, not one plugin among many in agent-plugins. The split is merged, and phases 3 and 4 and the five fixes all add code to agent-runs. Moving it before they start means moving only code that exists today, as phase 1 did for Agent Knowledge.

**What moves:** `marketplace/plugins/agent-runs` in agent-plugins, with its history, into a new repository proposed as `sengine-team/agent-practice-runs`, checked out at `/mnt/work/projects/agent-practice-runs`. On 2026-12-03, `git ls-files` counted 119 tracked files in that folder, 26,661 lines of every kind, and `git log --oneline -- <folder>` counted 72 commits. The 22,644 lines that sprawl counts are Python source and tests only. The owner confirms the name with the go-ahead to create the repository.

**Before starting:**

- Another session has uncommitted changes in agent-plugins, in the installer scripts, their tests and the using-herdr skill. Start only when they are committed or the owner says they do not touch agent-runs.
- Record the agent-runs test result at agent-plugins `master`: the pass, fail and skip counts from its pytest run. The new repository must match them.
- Do the cutover between runs. `agent-runs list` must show no active or paused run, or the owner ends them first.

**Create the repository:**

- Use the family layout of Agent Practice Builds and Agent Practice Diagramming: `plugin/`, `install.sh`, a justfile with `just ci`, `AGENT-PRACTICE-DOCS.md`, `agent-practice-docs.toml` and `agent-practice-sprawl.toml`. Keep the history with `git subtree split` or `git filter-repo` on the plugin folder.
- Carry the sprawl setup: the seven module charters, the `agent-runs-hooks` and `agent_runs.tools` modules, their limits and `may_import` lists, the ceiling sign-off that expires on 2026-12-24, and the matching `.agent-practice-sprawl/baseline.json` entries. The code is still over 4,000 lines, so it still needs the sign-off or a further split.
- Carry ADR 0002 and the agent-runs plans from agent-plugins' `docs/`.
- Carry the Grok hook installer as plain source. Its template, `marketplace/shared/hooks/install_grok_hooks.sh.tmpl`, renders only agent-runs' copy, so the new repository commits the rendered `hooks/grok/install_grok_hooks.sh` and edits it directly. It does not take the renderer.
- Move `docs/feature-requests/2026-12-03-agent-runs-remote-workers.md` from agent-plugins. Leave the `[machines]` config table to that request's own plan.

**Switch each machine over, one at a time:**

1. Find which hosts have agent-runs on that machine: `claude plugin list` for Claude Code, the `[plugins."agent-runs@agent-plugins-local"]` entry in `~/.codex/config.toml` for Codex, and `~/.grok/hooks/agent-runs-gate.json` for Grok.
2. For each host found, install the new copy through the family's host-providers folder, point the host at it, then remove the old copy. Grok's hook file names the old install folder by path for each event, so copy it, then rewrite it before removing the old folder. Codex keys its hook approvals as `agent-runs@agent-plugins-local:hooks/codex/hooks.json:<event>:0:0` for five events. It therefore asks for approval again under the new name, and the owner answers that prompt. Between installing and removing, both copies may fire. That is accepted, because no run is active.
3. Check each host before the next machine. Run `agent-runs start 10m "move check"` and note the run id it prints. Make one more tool call, since a run binds on the session's next call. `agent-runs events --since 10m` must show a `declare` event, and `agent-runs end <id>` must add an `end` event.

**Rollback** works only until agent-plugins is cleaned up. Reinstall agent-runs from the `agent-plugins-local` marketplace and restore Grok's hook file from the copy. Answer Codex's approval prompts again, then remove the new install. The state folder is shared, so no run record is lost. Clean up agent-plugins only after every machine passes step 3.

**Clean up agent-plugins:** remove the plugin folder and everything that names it. On 2026-12-03, `git grep -l "agent-runs\|agent_runs"` outside the plugin found these groups:

- the marketplace scripts: `scripts/build_marketplace.py`, `scripts/install_marketplace.py`, which lists runtime plugins, `scripts/validate_marketplace.py` and `scripts/discovery_smoke.py`;
- their tests: `scripts/tests/test_build_marketplace.py`, `test_install_runtime.py`, `test_discovery_docs.py`, `test_render_hooks.py` and `test_validate_marketplace.py`, and `tests/install/test_hosts.py`, `test_install_marketplace.py`, `test_ownership.py` and `test_stable_installation.py`, and `tests/test_components.py`;
- the shared hook layer, which has no other consumer: `marketplace/shared/hooks/`, `scripts/render_hooks.py` with its test, and `docs/architecture/shared-hook-layer.md`;
- the sprawl setup: the agent-runs modules in `agent-practice-sprawl.toml` and their entries in `.agent-practice-sprawl/baseline.json`;
- `components.toml`, `AGENTS.md`, `docs/context/current-state.md` and `docs/feature-requests/README.md`;
- the skills: `overnight-work` and `sprawl-audit` run `<agent-runs plugin root>/scripts/agent-runs`. The new installer links `agent-runs` into `~/.local/bin`, as the other family commands are, and both skills call it by that name.

History stays: `docs/plans/`, `docs/adr/` and `docs/handoff/` keep their mentions.

**Keep unchanged:**

- the plugin id `agent-runs` and its skill names, `agent-runs:declare-run`, `agent-runs:orchestrate-run` and `agent-runs:agent-runs`, which rules and skills already name;
- the commands and the state folder `~/.local/state/agent-runs/`;
- every rule's mode: all twelve stay in observe mode.

**Done when:**

- the move is finished by 2026-12-24, when the ceiling sign-off expires, or the owner has renewed the sign-off;
- `just ci` passes in the new checkout, and its agent-runs tests give the pass, fail and skip counts recorded before starting;
- `agent-practice-sprawl check --strict` in the new checkout reports 0 failures;
- on each machine, Claude Code, Codex and Grok load agent-runs from the new install, and the start, events and end check passes from each;
- on a machine with only the new install, `sprawl-audit` still reads `agent-runs events --since 30d`, and `overnight-work`'s declare step finds `agent-runs`;
- agent-plugins' `just ci` passes, and `git grep -l "agent-runs\|agent_runs"` finds nothing outside `docs/plans/`, `docs/adr/` and `docs/handoff/`.

## Phase 3: keep a record of every run

Write one record per declared run with these fields:

- start and end;
- an outcome label: success, flawed, blocked or manual;
- the commits it made;
- reverts found later;
- cost and tokens.

Take cost and tokens from the OpenTelemetry export that Claude Code and Codex already offer, or from `total_cost_usd` in `claude -p` JSON output. Confirm both sources work here before designing around them. Uber's and Vercel's run records in the [case studies](../../../research_notes/software-factories/case-studies.md) give a schema to start from.

Write the record when the run ends. For a run that crashed or was abandoned, write it at the next sweep with outcome `blocked` or `manual`. Fill in reverts later, when a later commit reverts one of the run's commits.

The [intake plan](2026-12-02-owner-intake-and-run-loop.md), step 6, adds two fields: `requests`, linking the feature requests the run served, and each incident's origin, control gap and fix layer.

The [automatic runs report](../../../reports/automatic-runs-lessons-from-wheelhouse.md) adds two more: how long each unit worked and waited for the gate and the merge queue, and each usage-limit stop as its own event.

**Done when:** every run started with `agent-runs start` has a record. A killed test run gets an outcome of `blocked` or `manual`. A weekly summary shows cost per merged change and the outcome mix.

## Phase 4: loop caps that agent-runs can enforce

Add fixed caps on repeated attempts, such as Stripe's limit of two CI rounds and DoorDash's stop after three rounds with no progress. Caps are simpler to trust than the judgment rules. Start them in observe mode. The [enforce readiness report](../../../reports/enforce-readiness-2026-12-01.md) proposes a threshold for enforcing a rule, which the owner has not yet accepted. Under decision 32 the owner judges the rules together after a two-week watch. Enforce a cap only under the threshold the owner accepts.

Add a cost cap beside the attempt caps if phase 3 finds a cost source for every worker, including interactive herdr workers and Codex and Grok. See the [agent-runs comparison report](../../../reports/agent-runs-and-software-factory-research.md) and the [intake plan](2026-12-02-owner-intake-and-run-loop.md).

Add a usage-limit pause reason that records the reset time, so a worker out of quota is not read as stuck. Let orchestrate-run restart its unit on another kind of agent chosen by `agent-quota pick`. The [automatic runs report](../../../reports/automatic-runs-lessons-from-wheelhouse.md) gives the reasons.

**Done when:** the caps log would-pause events, and the owner has a two-week count to judge them by.

## Phase 5: test the rules in shared knowledge

Today every proposed rule is approved within 5 minutes, and nothing checks whether it helps. In a study cited in the [specs and steering notes](../../../research_notes/software-factories/specs-and-steering.md), only 20.3% of rules taken from review comments ever led to a code change. The rate for our rules is not known. Add three things:

- **Probation:** a new rule is marked as on trial, with a review date. At that date it is kept, revised or retired. Probation needs the owner's decision, because it changes how automatic approval works.
- **Usage:** give each rule an id, and count the transcripts and run records that cite it, so unused rules show up.
- **Whole-set review:** once a week, the nightly review reads the whole rule set for conflicts and stale rules, not just new additions.

A replay test like Cortex's, which keeps a rule only if replayed tasks improve, comes later. It needs the run records from phase 3.

**Done when:** each rule has a status and a last-used date, and a weekly review report lists conflicts and unused rules.

## Phase 6: re-run the skill evals when a skill changes

The scenarios in this repository's `tests/` folder, `/mnt/work/projects/agent-practice-building/tests/`, are judged by hand once. Make them a regression check:

- run each scenario several times;
- score a pass rate;
- record time and tokens;
- run them again when a skill changes, through a `just` recipe that compares each skill's current commit with the commit of its last eval run.

A grader separate from the agent under test judges the output. Hidden scenarios and a significance test, as the [verification notes](../../../research_notes/software-factories/verification.md) describe, come after this works.

**Done when:** after one skill changes, the recipe finds that skill, re-runs its scenarios, and reports pass rate, time and tokens against the last run.

## Phase 7: two cheap checks

- **Scope check:** a reviewer that sees only the original prompt and the diff, and flags work beyond what was asked. Spotify's judge vetoes about 25% of sessions this way. It fits as a lens in adversarial-review. When a run served a feature request, the reviewer also reads the request's acceptance criteria and non-goals, as the [intake plan](2026-12-02-owner-intake-and-run-loop.md) describes. Run it on each unit before it merges, with a reviewer of another kind than the worker, as the [automatic runs report](../../../reports/automatic-runs-lessons-from-wheelhouse.md) proposes.
- **Prompt gaps:** at the end of a run, ask the agent what its prompt lacked, and feed useful answers to `knowledge-remember propose`.

**Done when:** both run on a declared run, and their findings show up in the run record.

## Phase 8: run just ci in CI

Only Agent Practice Sprawl and Agent Practice Docs have GitHub workflows. Every repository now has `just ci`. Add a workflow that runs it. Most recipes call family tools that are installed only on this machine, so design how CI installs them first.

**Done when:** each family repository runs `just ci` on push.

## What this plan leaves out, and why

- **Sandboxing unattended runs, and protecting secrets from them:** the owner accepts the risk for a single-person factory. Revisit it if a change lets an unattended run read issues or web pages, because that is how a run could be tricked into leaking keys.
- **Intake from issues to pull requests:** the [intake plan](2026-12-02-owner-intake-and-run-loop.md) replaces this with an owner interview that writes feature requests in git. It polls no tracker and reads no issue text. Polling an issue tracker stays left out: LaunchDarkly found that chasing full autonomy spent time on orchestration instead of delivery. Steering by hand works better for now.
- **Merge policy, service accounts and staged rollout of plugin updates:** these matter for teams and for releases.
- **Fakes of outside services, mutation tests and property tests:** useful, but they need phases 3 and 6 first to show whether they help.

## Complexity budget

| Item | Budget | Planned | Over by | Reason |
|---|---|---|---|---|
| New modules or packages | 3 | 2 | 0 | |
| New external services or daemons | 0 | 0 | 0 | |
| New protocols or wire formats | 0 | 0 | 0 | |
| New abstraction layers or wrappers around a framework | 0 | 0 | 0 | |
| New lines, estimated | unset | 2500 | 0 | |

The two planned modules are the run record in agent-runs and the skill eval runner. The line estimate covers all eight phases. Each phase's own plan sets its own budget.

## Library search

not needed: this roadmap builds nothing itself, and each phase plan runs its own search.

Phase 3's plan must look for an OpenTelemetry collector or exporter to reuse before writing a record store. Phase 6's plan must look for an existing eval runner before building one.
