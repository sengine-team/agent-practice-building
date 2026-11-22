---
name: design-programmatic-interfaces
description: Use when a human-facing application needs a supported API, CLI, library, or tool interface to inspect, edit, preview, or resume domain work, including drawings and scenes.
---
<!-- docgraph: ignore -->

# Design programmatic interfaces

Give the UI and programmatic clients the same domain operations. Choose an exposed surface that fits the caller and the existing application. A library, structured CLI, service, or tool binding can expose the contract.

## Specify the contract

1. Name the owner of the authoritative state and operation rules. Describe discovery, typed inputs, constraints, defaults, structured results, errors, and compatibility expectations. Keep pointer handling, focus, and other presentation state in the UI adapter. Convert gestures into explicit domain operations.
2. Give resources that clients must revisit stable IDs. Expose the current editable state and revision by ID, with scoped enumeration of child resources. Define how edits identify their base revision, what a stale edit returns, and how the caller reloads or resolves the conflict.
3. Describe what each operation publishes on success and what callers see after failure. If a write can commit before its response is lost, provide durable outcome lookup by a request reference known before submission, or safe replay that returns the original outcome without repeating the edit. For example, use a caller-supplied key and commit the deduplication record with the write. Define key scope, retention, and what happens if the key is reused with different inputs. Test a lost response after commit, including for a synchronous edit. If work outlives the initiating client, return a retrievable operation ID with status, failure, and result.
4. If the product supports undo, route both entry points through the same history rules. Specify transaction boundaries, undo scope, and how an undo changes the revision. For previews, identify the source revision and resolved camera or framing. An authored camera that is part of the document can be saved as a revisioned edit. If personal viewport preferences persist, give them their own ownership and persistence rules. A preview request can take a one-off frame override.

## Drawing example

A fresh drawing client starts with a document ID. It retrieves revision R, layer and object IDs, transforms, and saved camera settings. It appends a path to a layer or submits stroke positions with pressure and time when those samples affect brush behavior. Define units, origins, and transform spaces such as object-local, layer, document, or world. Let the caller set camera framing for a preview and request the image for the resulting revision. Camera changes affect artwork geometry only when the contract explicitly defines such an edit.

A pen gesture in the UI commits through the same stroke operation. Verify the gesture using the normal UI and compare observable document state. Separately, give a fresh client the document ID, let it inspect, edit, and preview through the supported programmatic interface, then verify the returned revision and visible result. If undo is supported, exercise a cross-surface edit and undo. Include a stale revision test when the operation accepts a base revision.

## Hand off the design

When call order, retry, or client handoff needs a picture, draw and render a PlantUML sequence or activity diagram using the [drawing reference](references/drawing-designs.md).

Leave the implementer the operation contract, state owner, caller entry points, compatibility expectations, and acceptance cases. Hand off bindings, storage, protocol wiring, and test code to the applicable implementation guidance.

Use design-module-boundaries for ownership across modules and the flow skills for human task design and acceptance evidence. Apply the repository's existing language and framework skills to implementation. For example, use writing-app-state for TypeScript state ownership and synchronization, writing-react for React UI work, and writing-python or writing-rust for those languages' public bindings and tests.
