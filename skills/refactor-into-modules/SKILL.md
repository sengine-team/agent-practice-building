---
name: refactor-into-modules
description: Use when a working prototype or tangled code needs incremental refactoring into modules because workflows, rules, state, or side effects have unclear ownership.
---
<!-- docgraph: ignore -->

# Refactor into modules

Move one cohesive responsibility at a time behind a boundary that can be tested through a public operation. Preserve the existing entry points and observable behavior while callers move.

1. **Trace a real workflow.** Start at its shipped entry points. Record each state write, transaction or commit point, external effect, error, and retry. Include configuration and older persisted data where relevant. Identify the specific coupling that makes the next change difficult.
2. **Capture behavior before moving it.** Run existing checks and add focused characterization where they are missing. Cover the normal path and the failure modes the seam touches, including partial effects, retries, inputs, outputs, and ordering. Use the real caller entry points where practical. Record known defects and agree separately on intentional behavior changes.
3. **Choose a seam.** Use [design-module-boundaries](../design-module-boundaries/SKILL.md) to record the owner, invariant, allowed dependency edges, and smallest contract for the next slice. Split by the rules and state that change together. Use an existing abstraction when it fits. Extracting a helper is enough when it solves the coupling. Add a module or adapter when it gives the responsibility a useful boundary.
4. **Redirect one slice.** Use [work-within-a-module](../work-within-a-module/SKILL.md) and the applicable implementation guidance. Keep the old entry point as a thin adapter where callers need compatibility. Move the rule and its authority together so two paths cannot write or enforce it independently. Migrate callers in an order that keeps each intermediate state usable. Give temporary adapters a removal condition.
5. **Prove behavior and structure.** Run the baseline and new focused checks after each slice. Check that callers go through the public contract and dependencies point in the agreed direction. Confirm that former writers cannot bypass the new owner. Remove the superseded path when caller inventory and compatibility checks support removal. Record the remaining coupling before choosing the next slice.

## Example: save an order from CLI and web

Characterize both adapters, including validation failure and a notification retry after the order is saved. Capture exit or HTTP status, response shape, order ID, stored rows, and notification attempts. Keep parsing and presentation in the adapters. Give the save operation ownership of order invariants, the ID and commit policy, and the boundary at which notification work begins. Keep the existing transaction and retry mechanism through the extraction. Reuse the same save operation from each caller, then check both public paths and confirm the old code can no longer create a second write path.
