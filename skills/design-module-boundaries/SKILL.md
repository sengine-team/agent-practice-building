---
name: design-module-boundaries
description: Use when a plan introduces or moves responsibility for behavior, authoritative state, or a public contract, including duplicated rules, hidden writes, new consumers, or dependency cycles.
---

<!-- docgraph: ignore -->

# Design module boundaries

Give each rule and piece of authoritative state one owner. During the File Structure step of `superpowers:writing-plans`, record the decisions below in the existing plan before mapping files and tasks. A change within an established boundary follows the normal planning path.

When an existing working prototype needs these boundaries introduced incrementally, use `refactor-into-modules` to capture behavior and migrate callers.

| Decision | What to record in the plan |
| --- | --- |
| Ownership | Name the owner of each affected rule and invariant. Name who can write the authoritative state and how other modules read it. |
| Dependencies | Write each changed edge as `consumer → contract it calls`. Trace real callers. Check for cycles, writes that bypass the owner, and rules duplicated across callers. If infrastructure varies, have the owner define the operations it needs and let application wiring supply the implementation. |
| Consumer compatibility | List existing entry points and the inputs, outcomes, errors, and ordering or retry guarantees callers rely on. Include older persisted data where supported. For an intentional change, identify affected consumers and order the migration so each step keeps its callers working. Use `design-programmatic-interfaces` when an operation gains or changes a programmatic caller. |
| Charter and import contract | Write each boundary as checkable config, not prose alone. Add a `growth.toml` `[[module]]` charter for each new or changed module, with `owns`, `capabilities` and `consumers`. `capabilities` takes only `subprocess`, `network`, `database`, `ui`, `llm`, `crypto`, `system-bus` and `browser`; any other name is a config error. Add an import contract for the allowed edges, and run it as a `[[boundary]]` command: import-linter for Python (`lint-imports`), tach for a Python monorepo (`tach check`), dependency-cruiser for JavaScript or TypeScript (`npx depcruise --config .dependency-cruiser.js src`, or the repo's script). A failing `[[boundary]]` command fails growth-check; the charter's `module-capability` and `module-consumer` findings are only warnings. Propose each `owns` for the owner to confirm. |
| Test evidence | Name a repo-native test and its expected outcomes. Exercise the owner through a public operation with controlled dependencies so the test runs independently of unrelated application components. Add a focused integration check where wiring or real storage matters. Check each affected entry point for compatibility or its intended change. |

## Layered drawing example

The document module owns contents, revisions, edit rules, and undo history, and both UI gesture handling and API handlers call its edit contract. Its focused test applies a transform through that contract with a controlled store, then submits an edit against the old revision and asserts a conflict with no state change. The [worked example](references/worked-example-drawing.md#module-boundaries) adds the preview service, shared undo, and older-drawing checks.

## Charter and contract example

An invoicing app adds `billing`, `ledger` and `notify` beside `api`. Each gets a `[[module]]` charter with `name`, `paths`, `budget_lines` and `reason` as the `growth-checks` skill shows, plus, for `notify`, `owns = "Sending invoice emails with bounded retry"`, `capabilities = ["network"]` and `consumers = ["billing"]`. A `[[boundary]]` with `name = "imports"` and `command = ["lint-imports"]` runs this `.importlinter` contract, which lets only `api` and `billing` combine the lower modules:

```ini
[importlinter]
root_package = invoicing
[importlinter:contract:layers]
name = api calls billing; ledger and notify stay independent
type = layers
layers =
    invoicing.api
    invoicing.billing
    invoicing.ledger | invoicing.notify
```

## Hand off the design

When a picture clarifies ownership or a cross-module exchange, use the existing C4 or sequence guidance linked in the [drawing reference](references/drawing-designs.md). Include the reviewed diagram in the handoff.

Leave the implementer the owners, charters, import contract, permitted dependency edges, affected callers, migration order, and expected test outcomes. Use `work-within-a-module` to apply the boundaries during implementation.

Load the implementation and test skills for the target from [implementation skills](references/implementation-skills.md).
