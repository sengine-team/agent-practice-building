# Turn the owner's wants into requests, runs and checked outcomes

**Goal:** Give the Agent Practices family a front end. An agent works with the owner on what a tool should do and writes each want as a feature request with acceptance criteria. Accepted requests become plan units or declared runs. When a run ends, its record names the request it served, and the owner closes the request. The [agent-runs comparison report](../../../reports/agent-runs-and-software-factory-research.md) found this front end missing. Most factories in the research that describe their intake start from a written request or seed.

**What this plan is:** a plan of seven steps in order, in the roadmap style of [what to build next](2026-12-02-what-to-build-next.md). It adds intake as a new phase beside that roadmap's phase 2. This plan is the authority for the intake work and for the changes it makes to roadmap phases 3, 4 and 7; each of those phases links here. Each step that writes code gets its own implementation plan, in the repository it changes, when it starts.

**Owner decisions this plan needs:**

| Decision | Recommendation | Needed by |
| --- | --- | --- |
| Which tool the first interview covers | agent-runs, because phases 2 to 4 change it next and its rules wait on an enforce decision | step 1 |
| Where the interview skill lives | Agent Practice Docs, which already owns the feature request format | step 2 |
| Whether agents may file requests on their own | Yes, but only as `Proposed`, naming their source. Only the owner moves a request to `Accepted`. | step 6 |
| How often the owner reviews new requests | Once a week, from `just requests --state Proposed` | step 6 |

## How a want becomes checked work

The loop has five stages. Each has someone who acts and a record.

| Stage | Who acts | Record |
| --- | --- | --- |
| Want | The owner says it, in their own words or while walking through a tool | The interview, in the session transcript |
| Request | An agent drafts it, and the owner accepts, changes, defers or rejects it | `docs/feature-requests/<date>-<slug>.md` in the tool's repository |
| Work | An agent runs it, alone or as plan units | A plan's `## Units` table, or one `agent-runs start` |
| Outcome | agent-runs records it; the owner judges it | The run record from roadmap phase 3 |
| Close | The owner marks the request `Shipped`, or sets it back to `Accepted` with what was missing | The request's `## Resolution` section, then retirement |

The request is the one record the other four point to. Bugs keep using `docs/issues/`, which has its own format.

## Why feature requests, and not a new tracker

Agent Practice Docs already defines a feature request in `docs/feature-requests/`. Each request is one Markdown file in the tool's own repository, with `Kind: issue` and `Request type: Feature request`. Its `Request state` is `Proposed`, `Accepted`, `Deferred`, `Shipped`, `Rejected` or `Duplicate`. It has sections for the user need, proposed behavior, acceptance criteria, non-goals and a handoff target. Agent Practice Docs indexes it, and agents already read that format.

The format also sets rules this plan must follow:

- every new request is linked from a governed document, such as the repository's `docs/context/intent-map.md`;
- after writing one, run `agent-practice-docs reindex` and `agent-practice-docs check --strict` in the same turn;
- `Proposed`, `Accepted` and `Deferred` keep `Status: active`;
- `Shipped`, `Rejected` and `Duplicate` become `Status: retired` through the `doc-retirer` skill.

The research names two outside backlogs. Backlog.md keeps one Markdown file per task in git, with three review points: the task, the plan and the code. That is the same shape as a feature request. Beads is a graph tracker stored in Dolt. It would add a store and a command for one owner who has none of its scale problems. GitHub Issues would bring issue text into agent sessions, which is the untrusted input the owner's security stance asks to avoid. So the format already in the family wins.

None of the nine family repositories has filed a feature request yet, and only Agent Practice Docs has a `docs/feature-requests/` folder. `agent-practice-docs new` scaffolds an issue but not a feature request, so a request is copied from `docs/feature-requests/TEMPLATE.md` by hand today.

## Step 1: run the first interview by hand, on agent-runs

Work with the owner for one session on what agent-runs should do. Write no code. This step finds the questions that work before any skill fixes them in place.

First set up agent-plugins to hold requests:

1. Copy `docs/feature-requests/README.md` and `TEMPLATE.md` from Agent Practice Docs into agent-plugins' `docs/feature-requests/`.
2. Confirm that agent-plugins' `agent-practice-docs.toml` does not override `[checks].required_section_exclude`. The default leaves `docs/feature-requests/**` out of required-section checks.
3. Run `agent-practice-docs check --strict` there and confirm it passes.

The interview has two ways in:

- **The owner names a want**, such as "I want a run to stop when it costs too much." The agent asks one question at a time until the request can be written.
- **The owner walks through a tool.** The agent shows what agent-runs does today, one area at a time, from its README and commands. For each area the owner says keep, change, add or drop. This is how the owner works with the agent on what the tool should do.

For each want, the agent gathers these, asking one question at a time:

1. Who or what uses it, and what they do today.
2. What should happen instead, in the owner's words.
3. How the owner would know it works. Write each answer as an acceptance criterion a command or a reader can check, such as "a run over its cost cap logs `would-pause` with rule `cost`".
4. What must not change. Kiro's bugfix files record unchanged behavior for the same reason.
5. Which repository and modules it touches. When the agent cannot tell, it asks, as Ramp's intake answers "unknown".

Before writing a request, the agent searches the existing plans, reports and requests for the same want. It splits a want too big for one run into several requests, because Backlog.md found one task per session and per pull request works.

The agent keeps each request to one screen. The research found that most people do not read long specs, and a median Spec Kit spec runs about 1,300 words.

At the end the agent reads back a one-line summary of each request. The owner answers accept, change, defer or reject for each, and the agent sets `Request state` to match. It links each request from agent-plugins' intent map and runs `reindex` and `check --strict`.

**Done when:** agent-plugins has at least five agent-runs requests that the owner accepted, and `check --strict` passes there. A short note in this repository lists the questions that helped and the ones that wasted the owner's time.

## Step 2: write the interview skill from the pilot

Turn step 1's questions into a skill, with the working name `capture-requests`. It has the two ways in from step 1, the five questions, the duplicate search, the split rule, the read-back, the link and the check. It writes requests as `Proposed` and changes a state only on the owner's answer. It never writes plans or declares runs; step 5 does that.

Follow the superpowers `writing-skills` process. Add a scenario in this repository's `tests/` folder, built from step 1's transcript, with these negative cases:

- the owner gives no answer at the read-back, and every request stays `Proposed`;
- a seeded request already covers the want, and the skill points to it instead of filing a duplicate;
- a seeded want needs three runs, and the skill files three requests.

Roadmap phase 6 can then run the scenario again when the skill changes.

**Done when:** a fresh session with the skill passes the three negative cases. Given step 1's opening want, it produces requests the owner would accept with no more than one change each.

## Step 3: add a feature-request kind to agent-practice-docs new

Add a `feature-request` kind to `agent-practice-docs new`, so the skill scaffolds a request instead of copying the template. The change belongs to Agent Practice Docs and gets its own plan there. Until it ships, the skill copies the template.

**Done when:** `agent-practice-docs new feature-request <slug>` writes a request that passes `check --strict` with no edits but the placeholders.

## Step 4: list every request across the family

Add a file, `family-repos.txt`, to this repository, with one checkout path per line for each family repository. Add a `just requests` recipe that reads every `docs/feature-requests/*.md` in those repositories, skipping `README.md` and `TEMPLATE.md`. From each file it reads the title and the Agent Index lines `Request state` and `Status`. It prints one table grouped by state. `--state Accepted` lists only work ready to plan. Retired requests show only with `--all`.

A file with a missing or unknown `Request state` is an error: the recipe names the file and exits non-zero. Agent Practice Docs' `list_issues` lists document check findings, not issue documents, so it does not cover this. Move the recipe into Agent Practice Docs only if a second user needs it.

**Done when:**

- `just requests` lists step 1's requests under `Accepted`;
- a request moved to `Deferred` moves in the listing;
- a seeded file with no `Request state` makes the recipe exit non-zero and name the file.

## Step 5: send accepted requests to a run

An accepted request is ready for an unattended run only when all of these hold:

- each acceptance criterion names a command that checks it;
- the request names its repository and its modules in `agent-practice-sprawl.toml`;
- it fits one unit of an orchestrate-run plan, or one declared run.

A request that misses one of these stays interactive: the owner and an agent work on it together. Nx uses a cheap classifier to ask whether an agent can do an issue alone. Here the three checks above do the same job without a model call. Diaz and colleagues describe autonomy as "a ladder rather than a switch", set per class of work. So the checks can loosen for a class of request once its run records show unattended runs succeed.

The orchestrating agent, not the interview skill, writes ready requests into the `## Units` table of a new plan, `docs/plans/<date>-requests-<slug>.md` in the target repository. Each request becomes one unit, with its check commands in the `check` column. It shows the owner the table and the check commands before `agent-runs units init`. The owner's approval rules in `units init` stay as they are. For a single request, the agent declares a run whose goal names the request file.

`agent-runs integrate` merges units into `run/<id>/integration`. The owner merges that branch into the repository's main branch, as today.

**Done when:**

- one accepted agent-runs request runs from its unit to `run/<id>/integration`, its checks pass there, and the owner merges it;
- a request whose criterion names no check command is reported as interactive and gets no unit.

## Step 6: close the loop from runs back to requests

This step joins roadmap phase 3, so it waits for the `agent_runs` split and the progress fixes. No hook writes to a request file. Hooks keep their 5 to 10 second limits and their observe-first stance.

- The run record gets a `requests` field: read-only links to the request files the run served.
- Right after the owner merges a run's work, the orchestrating agent commits one line to each request's `## Resolution` on the repository's main branch. The line holds the run id, its outcome and the merge commit. When no orchestrating session is left, `agent-runs end` prints the lines for the owner to commit. If the commit fails, the agent reports it and leaves the request unchanged.
- The owner then marks the request `Shipped`, and `doc-retirer` retires it. Or the owner sets it back to `Accepted` with what was missing.
- Agents may file `Proposed` requests from three places:
  - a paused run's `report.md`;
  - the prompt-gap answers from roadmap phase 7;
  - a Sprawl `refactor-due` finding.

  Each follows the step 1 rules: linked from the repository's intent map, then `reindex` and `check --strict`. Each names its source and says whether the source session read web pages, issues or other outside text. The weekly review, from `just requests --state Proposed`, accepts, defers or rejects them. The nightly knowledge review stays read-only and outside this loop.
- Roadmap phase 7's scope check compares the run's diff with the request's acceptance criteria and non-goals.

Requests come only from the owner and from local agents. Still, agent-filed requests carry text that a session wrote, and an accepted request's check commands run unattended. So the owner's `Accepted` answer is the gate: the owner reads each check command before accepting, and treats a request marked as having read outside text with extra care.

**Done when:** a merged run leaves its run id, outcome and merge commit in each request it served. A paused run's report produces a `Proposed` request that the weekly review handles.

## Step 7: move the open items into requests

The [open items report](../../../reports/open-items-2026-12-01.md) is a hand-written backlog that goes stale. Sort each item:

- a want becomes a feature request in its repository, linked and checked as in step 1;
- an owner decision moves into the decision table of the plan that needs it;
- a bug becomes an issue in its repository's `docs/issues/`;
- a stale item is dropped, with one line in the retirement note.

Then retire the report through `doc-retirer`, with the owner's answer.

**Done when:** every open item is in a request, a decision table or an issue, or is listed as dropped, and the report is retired.

## Order, and how it fits the roadmap

Roadmap phase 2 keeps priority, because its ceiling sign-off expires on 2026-12-24. Steps 1 to 5 change no agent-runs code, so they run beside it. Step 6 waits for roadmap phase 3, the run record. Step 7 can run any time after step 4.

The roadmap's other phases change as the [comparison report](../../../reports/agent-runs-and-software-factory-research.md) says:

- phase 3's run record names its requests and records each incident's origin, control gap and fix layer;
- phase 4 adds a cost cap, if phase 3 finds a cost source for every worker;
- phase 7's scope check reads the request.

The owner also approves a run's checks before the first worker starts. File that as an agent-plugins feature request in step 1.

## Complexity budget

| Item | Budget | Planned | Over by | Reason |
|---|---|---|---|---|
| New modules or packages | 3 | 1 | 0 | |
| New external services or daemons | 0 | 0 | 0 | |
| New protocols or wire formats | 0 | 0 | 0 | |
| New abstraction layers or wrappers around a framework | 0 | 0 | 0 | |
| New lines, estimated | unset | 900 | 0 | |

The one module is the `capture-requests` skill. The estimate covers the skill and its scenario, about 300 lines; the `feature-request` kind, about 100; the `just requests` recipe and `family-repos.txt`, about 100; and step 6's agent-runs changes, about 400: the `requests` field, the Resolution line and agent-filed requests.

## Library search

not needed: the research notes already compared Backlog.md, Beads and GitHub Issues, and this plan reuses Agent Practice Docs' existing feature request format.
