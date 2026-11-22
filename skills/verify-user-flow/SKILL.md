---
name: verify-user-flow
description: Use when asked to verify a task through a web, native desktop, mobile, command-line, terminal, or other human interface, including tasks that must continue through a supported programmatic interface.
---

<!-- docgraph: ignore -->

# Verify a user flow

Verify the task in the running product with the actual input and observable outcomes. Use the repository's normal entry points, runners, and gates. Use `design-a-user-flow` for defining missing user flows and `design-programmatic-interfaces` when the supported programmatic contract needs design.

1. **Set the starting state and expectations.** Record the user goal, entry point, build, role, fixture, reset procedure, and settings that affect the result. Specify the actions and expected feedback, state changes, and persistence after reopening or reconnecting. Include a relevant failure or cancellation and what recovery should preserve.
2. **Replay the actual interaction.** Use the supported gesture, keystrokes, or controls on the running build. Check feedback and resulting content or state. Verify the chosen [UI patterns](references/ui-patterns.md) at relevant widths or zoom levels. Check accessible names, status announcements, and non-color cues where the flow uses them. Use screenshots alongside behavioral assertions. For a discoverability claim, give a participant the goal and record wrong turns and help. Attribute automated checks, expert inspection, and participant observations separately.
3. **Verify keyboard consistency wherever the affected surface supports keyboard input.** Run the key path in the changed view and a comparable view where one exists. Assert consistent action, focus order, visible focus, and focus return after dismissal or content changes. Test that editable controls and input-method composition retain their keys. For app shortcut changes, name and replay a relevant platform or assistive-technology command in the target environment and assert that it still works without triggering the app action. Record unavailable combinations as Unrun. Follow [keyboard navigation](references/keyboard-navigation.md) for replay cases and owner-specific conventions.
4. **Check promised programmatic access and continuation.** Compare outcomes over equivalent starting data through the supported entry points. For a promised handoff, close or disconnect the initiating client at the specified boundary. Give a fresh client only the documented references and normal access, then verify it can inspect the work and finish the next meaningful action. If a mutation can be retried after a lost response, keep its pre-submission request reference and drop the response after commit. Use that same reference for lookup or replay. Assert that it returns the original outcome and that exactly one effect committed. Exercise cross-surface undo when supported.
5. **Record the evidence.** For each check, record the expected and observed outcomes, replay steps or command, and evidence location. Mark it Pass for an observed match, Fail for an observed mismatch, or Unrun with a reason. Record unsupported inputs such as pen pressure, report required gaps, and retain failed attempts alongside successful retries.

For changed app shortcuts, record **Assistive-technology collision** as its own check: target environment and assistive technology, one documented command, expected assistive action, and expected absence of an app action. Use Unrun if the target setup is unavailable. A browser or OS shortcut check covers a separate collision.

## Example: layered drawing

Start with a disposable document with one layer, a known revision, and a fixed camera. Use the UI pen gesture to draw a path with pressure variation where supported, move the path, set the preview frame, save, and reopen. Check feedback, retained stroke data, layer membership, transformed geometry, and the preview frame.

On a reset copy, save a partial drawing from the UI and close it. Give a fresh direct client the document ID. Have it look up the revision, enumerate the layers and objects to find the stroke, and inspect its samples. Add a path, move the stroke in the declared coordinate space, set the same frame, and retrieve a preview tied to the saved revision. Compare the result with the equivalent edits through the UI. Assert the expected geometry, retained pressure or timing samples where significant, layer membership, revision, and frame. If revisions are checked, attempt a stale edit and assert a conflict and unchanged content before reloading and retrying. If undo is shared, undo an edit from the other surface and verify the restored content and revision behavior from both clients.

## Route stack and platform work

Use the product's actual surface and input. For a phone, replay touch gestures on a supported device or simulator and check supported external-keyboard behavior. For a native desktop app, use its native controls and supported input devices. For a CLI, invoke the documented commands and check output and exit status. For a terminal UI, drive keys through the terminal and check the visible response. For a web app, drive the rendered page in a browser.

Use `writing-typescript` for TypeScript changes, `writing-react` for React components and component tests, and `writing-app-state` for TypeScript state ownership, jobs, retries, or synchronization. Use `writing-rust` or `writing-cpp` for changes in those languages. Use `omarchy-app` for Omarchy app work, `omarchy` for Omarchy desktop configuration, and `using-herdr` for Herdr commands or session control. Follow the target platform's test setup and the repository's existing gates.
