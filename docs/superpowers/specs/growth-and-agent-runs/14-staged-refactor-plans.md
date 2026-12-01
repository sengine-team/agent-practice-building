# Component 14: staged refactor plans with countable progress

**Job:** let agents carry a large refactor across sessions. The plan lives in the repo, each step is one small commit that keeps master working, and progress is a count that the checks see falling. This component also covers redesign, when a module's scope grows or shrinks (decision 47).

**Plan:** [plan 14](../../plans/2026-11-24-staged-refactor-plans.md). **Plugin:** `sprawl`, and `agent-runs` for the fan-out budget. **Needs:**

- component 12, for charter exceptions and the generated rule diff;
- component 13, which every mechanical step calls through `sprawl move` and `sprawl prove`;
- component 3's charters and history signals;
- component 10's plan lint.

## Plan files

A refactor lives in `refactor/<name>/plan.md`, in OpenAI's ExecPlan style. The plan has these sections:

- `## Progress`, `## Surprises`, `## Decision log` and `## Outcomes`;
- `## Mikado graph`, a table with the columns `id | step | parent | refactoring | kind | command | verify | rollback | status | commit`. `verify` holds each step's validation commands and `rollback` how to undo it.

The graph is rooted at the goal. `kind` is `mechanical` or `judgment`. A mechanical step's `command` starts with `sprawl move`. When a plan comes from a redesign, `## Goal` names the old module, the new modules, the proposal file and the base commit.

The research note proposed a separate `mikado.yaml`. The table in `plan.md` replaces it, because the plan lint already reads Markdown tables and the standard library has no YAML parser.

The Mikado rule: try the change, write down what breaks as child nodes, revert, and repeat from the leaves.

## Choosing what and how

- **What first:** `sprawl hotspots` ranks files by how often they changed times their complexity, Tornhill's hotspots. It adds file pairs in different modules that change together. Both come from history signals sprawl already reads.
- **Pattern per step:**
  - parallel change for signatures and schemas: expand, migrate, contract;
  - branch by abstraction for components;
  - strangler fig for whole subsystems;
  - a toggle with a removal date only when the new path must run on master.
- **Pilot before fanning out,** as in Anthropic's code-migration kit. Do two or three steps by hand, write a rulebook in the plan's `## Pilot` section, then fan out with capped agents.

## Checks

| Check | Fails when | Languages |
|---|---|---|
| `migration` | uses of an old symbol or module, or imports between two named modules, go up. The baseline tightens as the count falls, as betterer does. | ast-grep for Python, TypeScript and shell; Rust also counts `#[deprecated]` warnings from `cargo check --message-format=json` |
| `shim-register` | a deprecated shim, adapter or toggle isn't in the `[[shim]]` register, or is past its `remove_by` date | existing shim detection; shell one-line warning shims and old library files that source the new one; Rust `#[deprecated]` items |
| `mikado` | a node is marked done with open children, a done node has no commit, or the open count hasn't fallen over `[refactor] stall_commits` commits that touch the plan, default 5 | plan files |
| `frozen-module` | a module whose charter has `frozen = true` grows | all four, by module lines |
| `tests-before-touch` | one of the top 10 hotspot files changes, and no test covers it at the parent commit: a test file that imports or sources it, or for Rust a `#[cfg(test)]` module in the file or a file under `tests/` that uses its items | all four, through the import graph and the shell scanner |
| `structure-behaviour` | a commit marked as a refactor, with the subject prefix `refactor:` or the trailer `Change: structure`, changes a snapshot, an approved file or an assertion line in a test, or is over the commit size cap | all four |
| `dead-path` | a source file has no importers, sourcers or entry points, and no `[[keep]]` entry for its path with a reason and date | all four, the model behind Meta's SCARF |
| `fan-out` | a declared run names a refactor plan (`plan=refactor/<name>/plan.md`), its subagents or wall time go over `fanout_agents` (default 20) or `fanout_minutes` (default 120) in agent-runs' config, and the plan has no `## Pilot` section with at least two done steps | agent-runs |

Every check starts in observe mode.

## Redesign when a module's scope changes (decision 47)

design-module-boundaries also starts a redesign, not only a new design.

- **Triggers:**
  - module scope's refactor-due signal;
  - an `owns` sentence that no longer describes the code;
  - a new capability, or a consumer the charter doesn't list;
  - a size limit raised more than once;
  - a sprawl-audit verdict of split or extract;
  - shrinking: a module with almost no code or consumers left.
- **Operations:** split, merge or inline into a neighbour, extract to a package or library (component 5), re-charter in place when only `owns` is stale, or retire.
- **Output:** `refactor/<name>/proposal.md`, a charter change proposal for the owner. It holds:
  - the before and after charters;
  - which files go to which new module;
  - the rule diff from `sprawl rules generate --diff --charters <proposed.toml>` (component 12);
  - the decision record.

  Charter changes stay owner decisions.
- **Hand-off:** once the owner approves, the proposal becomes the plan's goal. The old module gets `frozen = true`, and every import that crosses the new line becomes a dated charter exception, so the count can only fall.
- **A check that a split finished:** `split-finished` fails when a plan's Outcomes say done, but the old module still has the same `paths`, `owns` and `may_import` as at the plan's base commit, or a file sits in two modules. `frozen` and `exceptions` are ignored, since the hand-off changes them.

## Skill changes

- **refactor-into-modules:**
  - plan files and the Mikado rule;
  - hotspot ranking and the pattern choice;
  - mechanical steps go through component 13;
  - the shim register with removal dates, and a contract-and-delete phase;
  - pilot before fan-out.
- **design-module-boundaries:** the redesign triggers, operations, proposal and hand-off above.
- **work-within-a-module:**
  - a size cap per commit;
  - a `refactor:` prefix or a `Change: structure` or `Change: behaviour` trailer on each commit;
  - a link to the plan step in the commit body.

## Research

[research_notes/growth-checks/design-and-refactoring-tools.md](../../../../research_notes/growth-checks/design-and-refactoring-tools.md), sections 14, "Rust and shell scripts" and "Changes to the existing skills".
