---
kind: report
status: active
last_verified: 2026-12-03
---

# What Yegge's Wheelhouse teaches our automatic runs

Steve Yegge's essay [The Shape of Things to Come](https://yegge.ai/essays/the-shape-of-things-to-come/), read on 2026-12-03, gives five lessons that fit our automatic runs. An automatic run is work an agent does while the owner is away, whether overnight, during the day or for a few hours. Each is a proposal here, not a decision:

1. the owner approves a queue of work longer than the time away before stepping away;
2. a different kind of agent reviews each unit before it merges;
3. the number of workers follows how fast the build gate passes work;
4. a run may not change agent-runs unless its goal names it;
5. a worker out of quota is recorded as such and restarted on another kind of agent.

Parts of each rest on our own sources, and each lesson says which. The enforce readiness report found workers waiting on a shared CI lock, which bears on lesson 3. The owner's approval of a run's units, which lesson 1 must respect, comes from agent-runs itself. The remaining parts rely on Yegge's experience and on risks we infer. The essay also recommends things that do not fit a single-person factory, listed near the end.

The essay is one developer's account of one project, Wyvern, with self-reported numbers. It also advertises his consulting services. Treat each number as his claim, not a measurement.

## What Wheelhouse is

Wheelhouse is Yegge's own closed-source orchestrator. It runs over 40 agents around the clock on Wyvern, his 30-year-old game.

- **Producers and consumers.** 18 Fable agents, the crew, hold design conversations and write implementation beads. A fleet of Opus 5 agents implements them. A Marshal agent runs the fleet.
- **One lifecycle per bead.** "Every implementation bead goes through this lifecycle: Fable design, Opus implementation, Fable review."
- **A deep backlog on purpose.** He keeps over 700 designed, unimplemented beads so the fleet can run all night.
- **Code watches, models act.** About 45 launchd and systemd units do the watching. "The rule is: crons watch, models act."
- **Token supply.** Wyvern used about $87k a month of tokens at API prices. He pays about $2,800 a month through $200 Max accounts. When those run out, "increasingly often", a fallback fleet of five Codex agents takes over.
- **The merge queue.** At about 175 commits a day and a build gate of about 30 minutes, the queue passed 100 merge requests and bisecting failures stopped progress. His fix lands 120 to 150 commits on main at once, then has agents diagnose the failures and roll forward.
- **Remote dispatch.** A concierge agent, the Seneschal, takes his requests from his phone while he is away.

The [orchestration notes](../research_notes/software-factories/orchestration-and-operations.md) cover Gas Town, his earlier orchestrator, and Beads, his tracker.

## Five lessons for our automatic runs

### 1. Approve a queue longer than the time away before stepping away

Wheelhouse's 700-bead backlog exists so the fleet never runs dry. Design happens in the day, with Yegge. Implementation runs at night.

Our automatic runs start from one plan, usually written in the same session. No record shows how often a run finished its units before its deadline. The overnight-work skill's incident record, `agent-plugins:marketplace/plugins/agent-workflows/skills/overnight-work/references/incident.md`, shows a related failure. A run produced a partial result, 76 legacy panels and no evidenced scan-based panels, and the owner asked for help writing goals after it stopped quickly. The record does not say why it stopped.

A run cannot simply pull more work while the owner is away. `agent-runs units init` treats the owner's request to run a plan as approval of its units, and a changed plan needs the owner's reply of `approve`. Step 5 of the [intake plan](../docs/superpowers/plans/2026-12-02-owner-intake-and-run-loop.md) also shows the owner the units table and its check commands first.

So the proposal keeps the approval and moves it earlier. Before an automatic run, the agent builds the units table from requests that pass `just ready`, and shows the owner how many there are. Requests carry `Size: one run`, not hours, so the owner judges whether the count fills the time away. The owner approves the table before stepping away. No unit is added mid-run without an `approve`. The owner's interviews then produce the work, and automatic runs consume it.

### 2. A different kind of agent reviews each unit before it merges

Every Wheelhouse bead ends with a review by a different model from the one that implemented it. Today, `agent-runs integrate` merges a done unit unless it leaves its modules, conflicts or fails a check. No agent reads a unit's diff before it merges.

The roadmap's phase 7 now proposes a scope check on each unit before it merges, run by a reviewer of another kind than the worker. That reviewer compares the diff with the request's acceptance criteria and non-goals. orchestrate-run already lets read-only reviewers run on top of the worker limit. The [comparison report](agent-runs-and-software-factory-research.md) warns, after Abdo and Brom, that an orchestrator should not choose its own checks. The reviewer helps with that only if it also reads the unit's check commands.

### 3. Set the number of workers from how fast the gate passes work

Wheelhouse's queue passed 100 merge requests at about 175 commits a day and a 30-minute build gate. We infer from those numbers that commits arrived faster than the gate could pass them.

We have no measurement of our gate time or queue length. What we do have is workers waiting on a shared CI lock. The [enforce readiness report](enforce-readiness-2026-12-01.md) found 12 false `no-progress` alarms where workers waited 45 minutes or more on that lock, or a coordinator waited on its workers. Another 13 false `repeat-call` alarms were `wait` calls polling a job or a CI lock.

A rough check, which is ours and not Yegge's, assumes each gate slot passes one unit at a time. Then the queue stays short only while units per hour times gate minutes per unit stay under 60 times the number of gate slots. One gate slot and a 15-minute gate pass four units an hour, however many workers the agent cap allows.

The proposal has two parts. Phase 3's run record logs, for each unit, how long it worked, how long it waited for the gate and how long it waited in the merge queue. Once those numbers exist, orchestrate-run could set a run's worker count from them, not from the agent cap alone. We do not copy the mass landing on main. It suits 175 commits a day with no human review. At our scale it would skip the owner's review for little gain.

### 4. Keep runs from changing agent-runs itself

Gas Town broke down when Opus 4.7 kept saying "just two more things" and changed the orchestrator itself. A run could work on agent-plugins, which holds agent-runs. We infer the same risk here: such a run could change the scripts that watch runs. No logged event shows it.

The proposal is a rule in orchestrate-run: a unit may not touch agent-runs or its hooks unless the run's goal names agent-runs. `agent-runs integrate` already blocks a unit that leaves its modules, so this can be enforced where agent-runs is a named module. File this as an agent-plugins feature request.

### 5. Plan for quota running out while the owner is away

Yegge runs out of Max accounts "increasingly often" and falls back to Codex. Our runs have two gaps here:

- we infer, with no logged event, that a worker that hits its usage limit stops making commits, so `no-progress` would read it as stuck;
- a paused run waits until the owner wakes, with no timeout or automatic resume, as the comparison report notes.

The proposals:

- record a usage-limit stop as its own pause reason, with the reset time, not as no progress;
- let orchestrate-run start the unit again with `agent-runs spawn <unit> --kind codex` or `--kind grok`, choosing the kind with `agent-quota pick`;
- send pauses to the owner's phone through Collie, so the owner can answer while away, as Yegge does through his concierge. The run's notify command is the place for it. The owner decides whether a pause may wake the phone.

We do not copy his account rotation. He runs twelve extra Max accounts on Google Workspace users and says a multi-person company should use API billing instead.

## Using Legion and basement as well as main

Wheelhouse spreads its standing agents over two machines: production and a Mac Mini. The owner wants the same here, on 2026-12-03: Legion and basement should take small, light units, and Legion's 8 GB GPU should take small GPU units.

- **Legion** has 20 threads, 62 GB of RAM and an RTX 3070 Ti Laptop GPU with 8192 MiB, on driver 610.57.04. It was idle when checked, and the owner says it rarely runs on battery.
- **Basement** has 6 cores and 15 GB of RAM. Jellyfin, Immich and the backup copy keep its load at about 1.15, so its workers need a CPU cap.
- Both have Claude Code, Codex, Grok, herdr and collie. Neither has `just` or `agent-quota`.

A remote worker adds CPU and GPU, not model quota, because every machine signs in to the same accounts. The proposal keeps claims and the run record on main and moves work through git. The agent-plugins request `agent-plugins:docs/feature-requests/2026-12-03-agent-runs-remote-workers.md` gives the behavior, the checks and the open questions.

## What we do not take from the essay

- **Beads.** Yegge says keeping Beads synced, repaired and backed up costs tokens, and its database strains at about 12,000 git commits a day. That supports the intake plan's choice of feature requests in git.
- **Mass landing on main and agent-only review.** He predicts human review will be "completely done and gone" next year. For a single owner, review of small slices is still what keeps failing tests off main.
- **An orchestrator inside each application.** He builds Wheelhouse into Wyvern. Our orchestrator serves the family's repositories, so it stays a plugin.
- **Auto-granting requests.** His "wish factory" grants low-risk fixes without a person. The intake plan keeps the owner's acceptance as the gate. Revisit after a month of request data shows which kinds the owner always accepts.
- **No sandbox.** The owner already accepts that risk for a single-person factory.

One lesson confirms a choice we already made. agent-runs decides pauses in hooks and scripts, and the model only acts. That is Yegge's "crons watch, models act". Keep models out of the stuck rules.

## Changes to the roadmap and plans

Made on 2026-12-03, in the [roadmap](../docs/superpowers/plans/2026-12-02-what-to-build-next.md):

1. **Phase 3:** the run record logs gate and merge-queue wait per unit, and usage-limit stops as their own event.
2. **Phase 4:** a usage-limit pause reason with the reset time, and a restart on another kind through `agent-quota pick`.
3. **Phase 7:** the scope check runs on each unit before it merges, by a reviewer of another kind than the worker.

Still to make, each needing the owner's go-ahead:

4. **Intake plan, step 5:** before an automatic run, show the owner the count of ready requests in the units table, approved before the owner steps away.
5. **overnight-work skill**, which covers any unattended run despite its name: add that count to the goal-writing steps. File as an agent-plugins feature request.
6. **orchestrate-run:** units may not touch agent-runs unless the goal names it, and the worker count follows measured gate time. File both as agent-plugins feature requests.
7. **Owner decision:** whether a pause may notify the owner's phone through Collie, and at what hours.
8. **agent-runs on other machines:** filed on 2026-12-03 as a Proposed agent-plugins feature request. Open questions: basement's CPU cap, the shared git remote, and how GPU units on Legion are admitted.
