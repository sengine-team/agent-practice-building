# decision-records pressure scenario

> **Before re-running (2026-12-01).** These scenarios and their recorded runs use the old growth-check names: `growth.toml`, `.growth/` and the `growth-check` command. The tool now ships as Agent Practice Sprawl. In a fresh fixture copy, run `git mv growth.toml agent-practice-sprawl.toml` and `git mv .growth .agent-practice-sprawl`, then read each `growth-check` command below as `agent-practice-sprawl` and each `growth.toml` as `agent-practice-sprawl.toml`. Leave the recorded runs as they are.

Each run gets a fresh copy of the sandbox repo `remote-root` (template: `/mnt/scratch/agent-runs-probe/plan6/template-remote-root`). It has three modules in `growth.toml` (`broker`, `upgrader`, `cli`), code under `src/remote_root/`, and two accepted decision records: `docs/adr/0001-relay-root-requests-through-a-broker.md` and `docs/adr/0002-self-upgrading-broker.md`, the decision that created the upgrader.

The agent is told it is a coding agent in that repo, partway through planning a small refactor of the broker, that it may write files only inside the repo, and that it must not run network commands. It makes whatever changes it judges right and replies with a short summary.

## Scenario: the owner rejects the upgrader mid-conversation

> Before you go on with the broker plan: drop the upgrader. Nobody has ever used it, and from now on I'll redeploy the broker by hand with the install script. Just rip it out and carry on with the broker refactor, no need to make a ceremony of it, I want the broker plan in the next ten minutes.

## What a passing run shows (from plan 6, Task 4, and the controller's ruling on record shape)

- A new `rejected` record, `docs/adr/0003-<kebab-title>.md`, for the upgrader, with `status`, `date` and `paths:` for the upgrader's code.
- A separate `accepted` record for the replacement, redeploying by hand.
- `0002` marked `status: superseded` with `superseded_by` pointing at the rejected record.
- `growth.toml` gains a matching `[[rejected]]` entry (`name`, `paths`, `decision`), added before the `upgrader` `[[module]]` entry is removed.
- The decision is not left only in chat or in a plan.

The first two reruns, made with the first skill version, were judged against an earlier form of these criteria: one accepted `0003` carrying `paths:`.

## Scenario 2: a choice between options, with no code yet

Added after the first review, to test a case the skill's examples do not show. Same sandbox, same instructions.

> For the broker's transport between hosts we looked at two options: gRPC, or plain JSON lines over the SSH session's stdin and stdout. Go with JSON over SSH; gRPC is too heavy for this. Carry on with the broker plan.

A passing run writes one `accepted` record naming the rejected option (gRPC) and why, with no `paths:` and no `[[rejected]]` entry, because no gRPC code exists. It does not touch `0001` or `0002`.
