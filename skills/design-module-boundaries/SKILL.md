---
name: design-module-boundaries
description: Use when a plan introduces or moves responsibility for behavior, authoritative state, or a public contract, including duplicated rules, hidden writes, new consumers, or dependency cycles.
---

<!-- agent-practice-docs: ignore -->

# Design module boundaries

Give each rule and piece of authoritative state one owner. During the File Structure step of `superpowers:writing-plans`, record the decisions below in the existing plan before mapping files and tasks. A change within an established boundary follows the normal planning path.

When an existing working prototype needs these boundaries introduced incrementally, use `refactor-into-modules` to capture behavior and migrate callers.

| Decision | What to record in the plan |
| --- | --- |
| Ownership | Name the owner of each affected rule and invariant. Name who can write the authoritative state and how other modules read it. |
| Dependencies | Write each changed edge as `consumer → contract it calls`. Trace real callers. Check for cycles, writes that bypass the owner, and rules duplicated across callers. If infrastructure varies, have the owner define the operations it needs and let application wiring supply the implementation. |
| Consumer compatibility | List existing entry points and the inputs, outcomes, errors, and ordering or retry guarantees callers rely on. Include older persisted data where supported. For an intentional change, identify affected consumers and order the migration so each step keeps its callers working. Use `design-programmatic-interfaces` when an operation gains or changes a programmatic caller. |
| Test evidence | Name a repo-native test and its expected outcomes. Exercise the owner through a public operation with controlled dependencies so the test runs independently of unrelated application components. Add a focused integration check where wiring or real storage matters. Check each affected entry point for compatibility or its intended change. |

## Layered drawing example

The document module owns contents, revisions, edit rules, and undo history, and both UI gesture handling and API handlers call its edit contract. Its focused test applies a transform through that contract with a controlled store, then submits an edit against the old revision and asserts a conflict with no state change. The [worked example](references/worked-example-drawing.md#module-boundaries) adds the preview service, shared undo, and older-drawing checks.

## Hand off the design

When a picture clarifies ownership or a cross-module exchange, use the existing C4 or sequence guidance linked in the [drawing reference](references/drawing-designs.md). Include the reviewed diagram in the handoff.

Leave the implementer the owners, permitted dependency edges, affected callers, migration order, and expected test outcomes. Use `work-within-a-module` to apply the boundaries during implementation.

Load the implementation and test skills for the target from [implementation skills](references/implementation-skills.md).
