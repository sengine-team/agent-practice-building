# Turn the owner's wants into requests, runs and checked outcomes

**Goal:** Give the Agent Practices family a front end. An agent works with the owner on what a tool should do and writes each want as a feature request with acceptance criteria. Accepted requests become plan units or declared runs. When a run ends, its record names the request it served, and the owner closes the request. The [agent-runs comparison report](../../../reports/agent-runs-and-software-factory-research.md) found this front end missing. Most factories in the research that describe their intake start from a written request or seed.

**What this plan is:** a plan of seven steps in order, in the roadmap style of [what to build next](2026-12-02-what-to-build-next.md). It adds intake as a new phase beside that roadmap's phase 2. This plan is the authority for the intake work and for the changes it makes to roadmap phases 3, 4 and 7; each of those phases links here. The new Agent Practice Intake repository owns the interview, the listing and the ready check; Agent Practice Docs keeps the request format. Each step that writes code gets its own implementation plan, in the repository it changes, when it starts.

**Owner decisions this plan needs:**

| Decision | Recommendation | Needed by |
| --- | --- | --- |
| Which tool the first interview covers | agent-runs, because phases 2 to 4 change it next and its rules wait on an enforce decision | step 1 |
| Where the interview skill lives | Decided on 2026-12-02: a new repository, Agent Practice Intake | done |
| Whether agents may file requests on their own | Yes, but only as `Proposed`, naming their source. Only the owner moves a request to `Accepted`. | step 6 |
| How often the owner reviews new requests | Once a week, from `just requests --state Proposed` | step 6 |

## How a want becomes checked work

The loop has five stages. Each has someone who acts and a record.

| Stage | Who acts | Record |
| --- | --- | --- |
| Want | The owner says it, in their own words or while walking through a tool or a workflow | An interview record in Agent Practice Intake's `docs/interviews/` |
| Request | An agent drafts it, and the owner accepts, changes, defers or rejects it | `docs/feature-requests/<date>-<slug>.md` in the tool's repository; for a want across several repositories, also a parent request in Agent Practice Intake |
| Work | An agent runs it, alone or as plan units | A plan's `## Units` table, or one `agent-runs start` |
| Outcome | agent-runs records it; the owner judges it | The run record from roadmap phase 3 |
| Close | The owner marks the request `Shipped`, or sets it back to `Accepted` with what was missing | The request's `## Resolution` section, then retirement |

The request is the one record the other four point to. Bugs keep using `docs/issues/`, which has its own format.

An interview is expected to produce many requests, not one. Each request is one small, checkable change, sized for one run, so a single want often becomes several requests and a walk-through can produce dozens. Many open requests are normal. Nothing caps how many are `Proposed`, `Accepted` or `Deferred`; `just requests` groups them by state and repository, and the weekly review works through the `Proposed` ones. Limits apply only to work in flight, through agent-runs' agent caps.

## Which repository owns which part

Intake works across the family, while Agent Practice Docs holds what belongs to one repository. So the work splits three ways:

- **Agent Practice Docs keeps the request format.** Each request is a file in its own repository, and Docs indexes and checks it. Step 3's `feature-request` kind belongs there.
- **Agent Practice Intake owns the rest of intake:** the interview skill, the list of family repositories, `just requests`, the ready check, the parent requests for wants that span several repositories, and turning accepted requests into a plan's units.
- **agent-runs keeps the run side:** the `requests` field in the run record, and the Resolution line written after the owner merges.

The repository is created at step 1 with documents only: the family repository list, the interview records and any parent requests. Records and links then never move. The skill and recipes come in steps 2 and 4.

## Cross-repository references use `repo:path`, not links

A relative Markdown link that leaves its repository dangles, and Agent Practice Docs' `check --strict` blocks on a new dangling link. So every reference from one family repository to another is plain text in the form `<repo>:<path>`, such as `agent-plugins:docs/feature-requests/2026-12-03-cost-cap.md`. `<repo>` is a name from `family-repos.txt` in Agent Practice Intake. Each line of that file holds a repository name and its checkout path. The recipes resolve each reference through that file and report one that points at no file. Links inside one repository stay normal links.

## One repository or many: every interview sets its scope first

Some wants concern one tool, such as "a paused run should say which rule fired". Others span several, such as "an overnight run should go from my request to a merged change and tell me what it cost", which touches Intake, agent-runs and Agent Practice Docs. The interview settles which kind it is before any other question.

1. **The agent proposes a scope.** From the want, it names the repositories whose behavior would change, using `family-repos.txt` and each repository's module charters in `agent-practice-sprawl.toml`.
2. **The owner confirms or corrects it.** The agent never widens the scope later without asking.
3. **The scope decides where requests go:**
   - **One repository:** each request goes in that repository's `docs/feature-requests/`.
   - **Several repositories:** one parent request goes in Agent Practice Intake's `docs/feature-requests/`. It holds the whole want, the acceptance criteria that only the combined change can meet, and the order the parts must land in. Each affected repository gets a child request with its own criteria. Each child names its parent in an Agent Index line, `Parent request: intake:<path>`. The parent lists its children in a `## Child requests` table with three columns: wave, a whole number; the child as `<repo>:<path>`; and the earlier waves it waits for, as a list of wave numbers or `-`. Waves start at 1 with no gaps, and several children may share a wave and run at the same time. A child waits for every child in each wave it names, and it may name only earlier waves. Each child's state is read from the child file, never copied into the table.

Walking through a tool gives a one-repository scope. Walking through a workflow, such as an overnight run from request to merge, usually gives several. In the middle of a one-repository interview, a want that needs another repository becomes its own several-repository want, and the agent says so.

Runs stay per repository, because orchestrate-run's units name modules from one repository's `agent-practice-sprawl.toml`. So a parent request never runs itself. Its children run separately, wave by wave. The parent is `Accepted` when the owner accepts it and all its children. It is `Shipped` when every child has shipped and the parent's own criteria pass. Each of those criteria names the repository it runs in. The orchestrating agent runs it in that repository's checkout from `family-repos.txt`, after `git pull --ff-only` on its main branch. A checkout with uncommitted changes makes the check fail, not pass.

## Every interview keeps a record, so it can stop and resume

An interview can run over several sessions, stop at a context limit, wait days for an owner answer, or end when the owner closes the session without warning. So the agent keeps one record per interview, `docs/interviews/<date>-<slug>.md` in Agent Practice Intake, and saves it after each owner answer, not at the end.

A record is a governed Agent Practice Docs document, an `issue` subtype like a feature request, with `Request type: Interview`. Agent Practice Intake's `agent-practice-docs.toml` sets `[checks].required_section_exclude` to both `docs/feature-requests/**` and `docs/interviews/**`, and its intent map links each record. A record keeps `Status: active` while open and after it closes, because it stays the true history of where its requests came from.

Its Agent Index carries four lines the recipes read:

- `Interview state:` `Open`, `Waiting on owner` or `Closed`;
- `Scope:` the way in, then the repository names the owner confirmed, such as `tool walk-through: agent-plugins` or `workflow walk-through: intake, agent-plugins, agent-practice-docs`. The way in is `named want`, `tool walk-through` or `workflow walk-through`;
- `Next step:` the one question or action the next session starts from;
- `Session:` the session working on the record and the time of its last save, or `-` when none is. The next section defines it.

Its body has five sections:

- `## Coverage`: for a walk-through, each area of the tool or workflow, marked keep, change, add, drop, out of scope or not yet covered.
- `## Wants`: each want heard, in the owner's words, with one of three ends: its request as `<repo>:<path>`; the same want in another record, as `intake:<record>#<want>`, when another interview already holds it; or "not yet written". A want not yet written keeps the answers gathered so far to the five questions, so a half-finished want is never lost. Request states are read from the request files, so the record never holds a stale copy.
- `## Open questions`: one bullet per question the owner has not answered, so nothing is asked twice and nothing is lost.
- `## Related interviews`: other records that share a want with this one, as `intake:<record>`.
- `## Log`: one dated line per session, with the questions asked, the answers given and the requests filed.

The agent commits the record after each answer, before it asks the next question. Closing the session at any point then loses at most the answer being typed, and nothing is ever left uncommitted for another session to sort out. Each save follows the Agent Practice Docs rule for a governed document: `reindex` and `check --strict` in the same turn, then a commit limited to the files this session wrote, after `git pull --rebase --autostash`. The index is in the ignored `.agent-practice-docs/` folder, so parallel `reindex` runs never conflict in git. When `check --strict` fails only on another session's file, the agent reports it and goes on; it fixes only its own files.

An interview closes when every want names a request in a state the owner chose, or a want in another record that does, when no open questions remain, and when every area of a walk-through is covered or marked out of scope. The record then stays as the history of where each request came from, and each request names it under `Evidence / Examples` as `intake:<path>`.

The log also measures the interview itself: how many questions it took, how many wants it found, and how many requests the owner accepted unchanged. Step 2 uses those counts to drop questions that waste the owner's time.

## Picking up an interview after a session closes

A new session picks up a stopped interview in three steps:

1. It lists open interviews and reads the record it resumes. Until step 4 adds `just interviews`, it lists `docs/interviews/` by hand.
2. It takes the record if it may, under the rules in the next section, and writes its own `Session:` line.
3. It reads back to the owner where the interview stopped: the scope, the half-finished want and its answers so far, and the open questions. Then it asks the `Next step` question. It never asks a question the record already answers.

## Several interviews can run at the same time

The owner may run several interviews at once, each in its own session, such as one walking through agent-runs and one on a workflow across the family. Each interview has its own record, so they do not share state. Four rules keep them from getting in each other's way.

**One session per interview.** The `Session:` line holds the session's WalkyTalky address, as `collie walky who` prints it with its `#token`, and the time of its last save. The session finds its own address in the row `collie walky who` marks `(you)`. A session may take a record in four cases:

- the line is `-`;
- the address is not in `collie walky who`, so that session has ended;
- `collie walky who` cannot run, and the time is over two hours old;
- the owner says to.

To take a record, the session writes its line, commits it, reads the committed line back, and goes on only if the line is still its own. If two sessions race, the one whose commit landed first keeps the record, and the other stops and says which session holds it. A session sets the line to `-` when it stops on purpose.

**The duplicate search covers open interviews too.** Before writing a request, the agent reads the `## Wants` of every other open record as well as the filed requests. When another interview already holds the want, the agent points this want at it as `intake:<record>#<want>` and lists both records under each other's `## Related interviews`. It files no second request.

**Each session commits only its own files**, as described above. Request filenames carry the date and a slug; when a slug is taken, the agent adds `-2`, `-3` and so on.

**The owner sees every waiting question in one place.** `just interviews --waiting` lists the records waiting on the owner, with their open questions, so answers can go to the right session.

## Why feature requests, and not a new tracker

Agent Practice Docs already defines a feature request in `docs/feature-requests/`. Each request is one Markdown file in the tool's own repository, with `Kind: issue` and `Request type: Feature request`. Its `Request state` is `Proposed`, `Accepted`, `Deferred`, `Shipped`, `Rejected` or `Duplicate`. It has sections for the user need, proposed behavior, acceptance criteria, non-goals and a handoff target. Agent Practice Docs indexes it, and agents already read that format.

The format also sets rules this plan must follow:

- every new request is linked from a governed document, such as the repository's `docs/context/intent-map.md`;
- after writing one, run `agent-practice-docs reindex` and `agent-practice-docs check --strict` in the same turn;
- `Proposed`, `Accepted` and `Deferred` keep `Status: active`;
- `Shipped`, `Rejected` and `Duplicate` become `Status: retired` through the `doc-retirer` skill.

The research names two outside backlogs. Backlog.md keeps one Markdown file per task in git, with three review points: the task, the plan and the code. That is the same shape as a feature request. Beads is a graph tracker stored in Dolt. It would add a store and a command for one owner who has none of its scale problems. GitHub Issues would bring issue text into agent sessions, which is the untrusted input the owner's security stance asks to avoid. So the format already in the family wins.

None of the nine existing family repositories has filed a feature request yet, and only Agent Practice Docs has a `docs/feature-requests/` folder. `agent-practice-docs new` scaffolds an issue but not a feature request, so a request is copied from `docs/feature-requests/TEMPLATE.md` by hand today.

## Step 1: run the first interview by hand, on agent-runs

Work with the owner for one session on what agent-runs should do. Write no code. This step finds the questions that work before any skill fixes them in place.

First set up the two repositories:

1. Create Agent Practice Intake, `sengine-team/agent-practice-intake`, checked out at `/mnt/work/projects/agent-practice-intake`, with Agent Practice Docs and an empty justfile. Add `family-repos.txt` with the nine existing family repositories and `intake` itself. Copy Agent Practice Docs' feature request README and template into its `docs/feature-requests/`. Add `docs/interviews/`, and set `required_section_exclude` to both folders.
2. Copy the same README and template into agent-plugins' `docs/feature-requests/`. Confirm that agent-plugins' `agent-practice-docs.toml` does not override `[checks].required_section_exclude`. The default leaves `docs/feature-requests/**` out of required-section checks.
3. Write one throwaway request in each repository with a `Parent request:` line, a `## Child requests` table and a `<repo>:<path>` reference, and one throwaway interview record in Agent Practice Intake with all four Agent Index lines and all five sections. Run `agent-practice-docs check --strict` in both. If either fails, record what the format needs and add that change to step 3's Agent Practice Docs plan. Then delete the throwaway files.

Start the interview record before the first question. The interview first sets its scope, as described above. It has two ways in:

- **The owner names a want**, such as "I want a run to stop when it costs too much." The agent asks one question at a time until the request can be written.
- **The owner walks through a tool.** The agent shows what agent-runs does today, one area at a time, from its README and commands. For each area the owner says keep, change, add or drop. This is how the owner works with the agent on what the tool should do.

For each want, the agent gathers these, asking one question at a time:

1. Who or what uses it, and what they do today.
2. What should happen instead, in the owner's words.
3. How the owner would know it works. Write each answer as an acceptance criterion a command or a reader can check, such as "a run over its cost cap logs `would-pause` with rule `cost`". End each criterion a command can check with `Check:` and the command in backticks.
4. What must not change. Kiro's bugfix files record unchanged behavior for the same reason.
5. Which modules it touches, inside the scope already set, written in a `Modules:` Agent Index line. When the agent cannot tell, it asks, as Ramp's intake answers "unknown".

Before writing a request, the agent searches the existing plans, reports and requests, and the wants in other open interview records, for the same want. It splits a want too big for one run into several requests, because Backlog.md found one task per session and per pull request works.

The agent keeps each request to one screen. The research found that most people do not read long specs, and a median Spec Kit spec runs about 1,300 words.

At the end the agent reads back a one-line summary of each request. The owner answers accept, change, defer or reject for each, and the agent sets `Request state` to match. For each accepted request the agent also asks whether it fits one run, and records `Size: one run` when the owner says yes. It links each request from agent-plugins' intent map and runs `reindex` and `check --strict`.

**Done when:** agent-plugins has at least five agent-runs requests that the owner accepted, and `check --strict` passes in agent-plugins and Agent Practice Intake. The interview record is closed, with every want naming its request. A short note in Agent Practice Intake lists the questions that helped and the ones that wasted the owner's time.

## Step 2: write the interview skill from the pilot

Add Agent Practice Sprawl to Agent Practice Intake, since it now gets code. Turn step 1's questions into a skill in that repository, with the working name `capture-requests`. It has the interview record, the scope step, the two ways in from step 1, the five questions, the duplicate search, the split rule, the read-back, the link and the check. It writes requests as `Proposed` and changes a state only on the owner's answer. It never writes plans or declares runs; step 5 does that.

Follow the superpowers `writing-skills` process. Add a scenario in Agent Practice Intake's tests, built from step 1's transcript, with these negative cases:

- the owner gives no answer at the read-back, and every request stays `Proposed`;
- a seeded request already covers the want, and the skill points to it instead of filing a duplicate;
- a seeded want needs three runs, and the skill files three requests;
- a seeded want changes two repositories, and the skill files one parent in Agent Practice Intake and one child in each repository, linked both ways;
- a want that needs a second repository comes up in a one-repository interview, and the skill stops to set a new scope instead of filing it in the first repository;
- two sessions run interviews at once, and a want heard in the second is already in the first's `## Wants`, so the skill links the records instead of filing a duplicate;
- a session tries to resume a record whose `Session:` line names a live session, and the skill refuses and says which session holds it;
- a session is closed in the middle of a want, after two of the five answers, and a fresh session takes the record at once, reads back the two answers and asks only the third question;
- a record with `Session: -` is taken at once, and one whose session cannot be checked is taken only when its time is over two hours old or the owner says so;
- two fresh sessions try to take the same record, and only one goes on;
- a walk-through of a tool with at least four areas to change produces at least four requests, not one;
- a slug already taken gets a `-2` suffix.

The live-session cases fake `collie walky who` with a stub on `PATH` that prints fixed rows.
- a seeded interview record is `Waiting on owner` with two open questions, and a fresh session resumes from its next step without asking an answered question again.

Roadmap phase 6 can then run the scenario again when the skill changes.

**Done when:** a fresh session with the skill passes the thirteen cases above. Given step 1's opening want, it produces requests the owner would accept with no more than one change each.

## Step 3: add a feature-request kind to agent-practice-docs new

Add a `feature-request` kind to `agent-practice-docs new`, so the skill scaffolds a request instead of copying the template. The change belongs to Agent Practice Docs and gets its own plan there. Until it ships, the skill copies the template.

**Done when:** `agent-practice-docs new feature-request <slug>` writes a request that passes `check --strict` with no edits but the placeholders.

## Step 4: list every request across the family

Add a `just requests` recipe to Agent Practice Intake. It reads every `docs/feature-requests/*.md` in those repositories, skipping `README.md` and `TEMPLATE.md`. From each file it reads the title and the Agent Index lines `Request state` and `Status`. It prints one table grouped by state, then by repository. `--state Accepted` lists only work ready to plan. Retired requests show only with `--all`.

Add `just interviews` beside it. It lists each interview record with its `Interview state`, `Scope`, `Next step`, and the number of bullets under `## Open questions`. Under each record it lists the wants, with each request's state read from the request file. `--open` hides closed ones, and `--waiting` shows only records waiting on the owner, with their open questions. These are errors, as for requests:

- a missing or unknown `Interview state`, or a `Scope:` line that does not parse;
- a `Closed` record with open questions, a want marked "not yet written", or a want whose request file or linked want is missing.

A file with a missing or unknown `Request state` is an error: the recipe names the file and exits non-zero. Agent Practice Docs' `list_issues` lists document check findings, not issue documents, so it does not cover this. Move the recipe into Agent Practice Docs only if a second user needs it.

**Done when:**

- `just requests` lists step 1's requests under `Accepted`;
- a request moved to `Deferred` moves in the listing;
- a seeded file with no `Request state` makes the recipe exit non-zero and name the file;
- `just interviews --open` lists step 1's record while it is open and drops it once closed;
- `just interviews --waiting` lists only records in `Waiting on owner`, each with its open questions;
- each of these makes `just interviews` exit non-zero and name the file: a `Scope:` line that does not parse, a `Session:` line that is neither `-` nor an address and a time, a `Closed` record with a "not yet written" want, and a want whose request or linked want is missing;
- a seeded record with no `Interview state` makes `just interviews` exit non-zero and name the file, and so does a seeded `Closed` record with one open question;
- a parent request shows its children under it in order, each with its own state;
- a `<repo>:<path>` reference to a missing file, or a repository name not in `family-repos.txt`, is an error;
- a `## Child requests` table is an error when a wave is not a whole number, waves do not start at 1 or have a gap, a child waits on its own or a later wave, or a child and its parent do not name each other.

## Step 5: send accepted requests to a run

An accepted request is ready for an unattended run only when all of these hold:

- each acceptance criterion ends with `Check:` and a command in backticks;
- the request has a `Modules:` Agent Index line, and every module it names is in its repository's `agent-practice-sprawl.toml`;
- it has no `## Child requests` section, so it is not a parent;
- if it has a parent, every child it waits for in the parent's `## Child requests` table has shipped;
- the owner confirmed at acceptance that it fits one unit or one declared run, recorded as `Size: one run` in its Agent Index.

Step 5 adds `just ready <repo>:<path>` to Agent Practice Intake. It runs these checks and prints `ready`, `waiting` with the children it waits for, or `interactive` with the check that failed. A request that misses one of these stays interactive: the owner and an agent work on it together. Nx uses a cheap classifier to ask whether an agent can do an issue alone. Here fixed markers and the owner's size answer do the same job without a model call. Diaz and colleagues describe autonomy as "a ladder rather than a switch", set per class of work. So the checks can loosen for a class of request once its run records show unattended runs succeed.

The orchestrating agent, not the interview skill, writes ready requests into the `## Units` table of a new plan, `docs/plans/<date>-requests-<slug>.md` in the target repository. Each request becomes one unit, with its check commands in the `check` column. It shows the owner the table and the check commands before `agent-runs units init`. The owner's approval rules in `units init` stay as they are. For a single request, the agent declares a run whose goal names the request file.

`agent-runs integrate` merges units into `run/<id>/integration`. The owner merges that branch into the repository's main branch, as today.

**Done when:**

- one accepted agent-runs request runs from its unit to `run/<id>/integration`, its checks pass there, and the owner merges it;
- a request whose criterion names no check command is reported as interactive and gets no unit;
- a child whose earlier sibling has not shipped is reported as waiting and gets no unit;
- a child whose `Parent request:` names no file, or whose parent's table does not list it, is reported as an error and gets no unit;
- a parent request, and a request naming a module its repository does not have, are each reported as interactive.

## Step 6: close the loop from runs back to requests

This step joins roadmap phase 3, so it waits for the `agent_runs` split and the progress fixes. No hook writes to a request file. Hooks keep their 5 to 10 second limits and their observe-first stance.

- The run record gets a `requests` field: read-only links to the request files the run served.
- Right after the owner merges a run's work, the orchestrating agent commits one line to each request's `## Resolution` on the repository's main branch. The line holds the run id, its outcome and the merge commit. When no orchestrating session is left, `agent-runs end` prints the lines for the owner to commit. If the commit fails, the agent reports it and leaves the request unchanged.
- The owner then marks the request `Shipped`, and `doc-retirer` retires it. Or the owner sets it back to `Accepted` with what was missing.
- When a parent's last child ships, the agent runs the parent's own criteria and reports the result. The owner marks the parent `Shipped`, or files a new child for what is missing.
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
| New lines, estimated | unset | 1100 | 0 | |

The one new package is the Agent Practice Intake repository, holding the `capture-requests` skill, the interview records, `family-repos.txt`, `just requests`, `just interviews` and `just ready`. The estimate covers the skill and its scenario, about 300 lines; the `feature-request` kind, about 100; `just requests`, `just interviews` and `family-repos.txt`, about 200; `just ready`, about 100; and step 6's agent-runs changes, about 400: the `requests` field, the Resolution line and agent-filed requests.

## Library search

not needed: the research notes already compared Backlog.md, Beads and GitHub Issues, and this plan reuses Agent Practice Docs' existing feature request format.
