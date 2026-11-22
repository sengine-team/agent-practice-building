---
name: design-module-boundaries
description: Use when a plan introduces or moves responsibility for behavior, authoritative state, or a public contract, including duplicated rules, hidden writes, new consumers, or dependency cycles.
---

<!-- docgraph: ignore -->

# Design module boundaries

Give each rule and piece of authoritative state one owner. During the File Structure step of `superpowers:writing-plans`, record the decisions below in the existing plan before mapping files and tasks. A change within an established boundary follows the normal planning path.

When an existing working prototype needs these boundaries introduced incrementally, use [refactor-into-modules](../refactor-into-modules/SKILL.md) to capture behavior and migrate callers.

| Decision | What to record in the plan |
| --- | --- |
| Ownership | Name the owner of each affected rule and invariant. Name who can write the authoritative state and how other modules read it. |
| Dependencies | Write each changed edge as `consumer → contract it calls`. Trace real callers. Check for cycles, writes that bypass the owner, and rules duplicated across callers. If infrastructure varies, have the owner define the operations it needs and let application wiring supply the implementation. |
| Consumer compatibility | List existing entry points and the inputs, outcomes, errors, and ordering or retry guarantees callers rely on. Include older persisted data where supported. For an intentional change, identify affected consumers and order the migration so each step keeps its callers working. Use [design-programmatic-interfaces](../design-programmatic-interfaces/SKILL.md) when an operation gains or changes a programmatic caller. |
| Test evidence | Name a repo-native test and its expected outcomes. Exercise the owner through a public operation with controlled dependencies so the test runs independently of unrelated application components. Add a focused integration check where wiring or real storage matters. Check each affected entry point for compatibility or its intended change. |

## Layered drawing example

The document module owns contents, revisions, edit rules, and undo history. UI gesture handling and API handlers both call its edit contract. UI selection stays in the UI. The preview service reads a document snapshot by ID and revision and renders it with an explicit camera. Document edits go through the owner, including undo where supported.

Test the edit contract with a controlled store. Apply a transform in the stated coordinate space to a known object, assert the updated geometry and revision, then submit an edit against the old revision and assert a conflict with no state change. Where undo is supported, undo via a second caller and verify both callers can read the restored geometry. Check that an older drawing still opens and that a preview identifies its source revision and camera.

## Hand off the design

When a picture clarifies ownership or a cross-module exchange, use the existing C4 or sequence guidance linked in the [drawing reference](references/drawing-designs.md). Include the reviewed diagram in the handoff.

Leave the implementer the owners, permitted dependency edges, affected callers, migration order, and expected test outcomes. Use `work-within-a-module` to apply the boundaries during implementation.

- Use `superpowers:test-driven-development` for implementation tests.
- Load `writing-typescript:writing-typescript` for TypeScript. Add `writing-typescript:writing-react` for React UI and `writing-typescript:writing-app-state` for URL state, server data, shared state, jobs, or retries.
- Load the matching language skill for Python, Rust, C++, Bash, or POSIX shell: `writing-python:writing-python`, `writing-rust:writing-rust`, `writing-cpp:writing-cpp`, `writing-bash:writing-bash`, or `writing-posix-shell:writing-posix-shell`.
- Load `omarchy-app` for Omarchy desktop apps and `image-pipelines:headless-blender` for headless Blender or MPFB rendering.
