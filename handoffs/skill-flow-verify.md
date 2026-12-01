---
kind: handoff
status: active
created: "2026-11-22"
created_at: "2026-11-22T01:06:08Z"
owner: codex
host: codex
branch: main
scope: skill-flow-verify
worktree: /mnt/work/projects/agent-practice-building
base_commit: ""
supersedes: ""
handoff_reason: user_requested
---

# Resume the verify-user-flow design

The draft is ready for discussion. The next useful step is to walk the scene-editing brief through the verification design and align the boundary with the sibling `design-programmatic-interfaces` design. The owner asked for design only in this session. This handoff is the only file written. There were no skill edits, installs, commits, or session-control actions. The checkout is on an unborn `main`, so there is no base commit. Preserve the existing untracked research files and sibling handoffs.

## Draft and decisions

**Proposed trigger.** Use `verify-user-flow` when asked to verify a concrete task through a human interface, or when acceptance depends on behavior through both a human interface and the supported programmatic interface.

1. Define the user goal, build, role, starting state, fixture, entry point, dimensions or settings that affect the result, and reset procedure. Record the action sequence and expected observable checkpoints. Include a relevant error or cancellation, recovery and what it preserves, and the promised persistence boundary.
2. Start from the shared domain operation. Compare equivalent outcomes from equivalent fixtures through the UI and the supported direct interface. Prefer repo-native runners. Treat a library, structured CLI, service interface, or tool binding as valid options. Check the returned IDs, state, relevant results, and errors required for the next action. A fresh client receives only the goal, relevant IDs and normal access. It retrieves state and continues without the previous chat or UI session.
3. Drive the actual human UI. Check visible feedback, keyboard and focus, supported constrained layout, and applicable accessibility behavior. Keep browser tests for human interaction. Put browser drivers and axe in the browser reference, native tools in the native reference, and terminal harnesses in the TUI reference. A deterministic replay verifies a known route. To evaluate discoverability, give a person the goal without instructions and record wrong turns and help. For readability, record what they understood. Attribute participant observations, expert inspection, and automated accessibility results to their sources.
4. Record each claim with the expected and observed outcome, replay steps or command, and evidence pointer. Pass means observed match. Fail means observed mismatch. Skipped means the check did not run, with a reason. Surface required gaps and preserve failed attempts in the record even after a successful retry.

Keep the core language-neutral and short. Existing repo gates still apply. Use `writing-typescript` for TS changes, `writing-react` for React TS UI or component tests, and `writing-app-state` for TS state ownership, retries or synchronization. Use `writing-rust` for Rust changes and `writing-cpp` for C++ changes. Use `omarchy-app` for Omarchy app implementation, `omarchy` for desktop config, and `using-herdr` for Herdr commands or session control. Qt Quick, qmake6, local theme and keyboard rules, `gui-sandbox`, and Herdr's `just check` have local scope. Use `writing-docs:edit-for-readability` if the request is to rewrite existing prose.

## Overlap with design-programmatic-interfaces

The sibling design owns the choice of shared domain operations, what to expose, and the programmatic contract. This skill owns acceptance scenarios and evidence that those operations work, can be resumed, and agree with the human interface. Keep presentation such as focus, labels, and layout in the UI. Coordinate the shared example and terminology without duplicating interface-authoring instructions.

The owner's latest brief is pending integration. Expose scene or document state and domain edits with stable document, layer and object IDs and explicit revisions. Support inspecting layers and objects, adding paths or meaningful pressure/time stroke samples, transforming in explicit coordinate spaces, setting cameras, rendering previews, and shared undo where supported. Verify UI gestures and fresh-client API resume, edit, and preview against the shared operations. Choose public exposure deliberately and route implementation to the applicable stack and platform skills.

## First useful test

Use one disposable scene with one layer, a known revision, and a fixed camera. Via the UI, draw a path, move it, save, reopen, and inspect the path and preview. Via the direct interface on a reset copy, add the equivalent path and capture the document ID, path ID, and revision. Give a fresh client the goal and IDs. It must inspect the layer and path, retrieve the current revision, move the path in the declared coordinate space, and retrieve a preview of the saved revision. Compare persisted geometry, layer membership, camera, and preview outcome. Inject one stale-revision edit where the contract supports revision checking. Expect a recoverable conflict, unchanged scene, and a successful retry after retrieving the current revision. Missing path ID or ambiguous coordinate space should fail its own check even if the UI replay passes. Keep pressure/time, camera changes, and shared undo as follow-up scenarios where the fixture supports them.

Earlier design walkthroughs used a React browser app with a service API and a Rust TUI with a structured CLI. They established that the same scenario and result format fits both on paper. The earlier concrete pilot was a report export whose first attempt fails, can be retried with a durable export ID by a fresh client, and yields exactly one completed result. Its fault variant omitted the export ID despite an accepted response. No runtime or fresh-agent test has run.

## Sources and open work

- VISTA, https://arxiv.org/abs/2605.26144, supports checking the behavior of controls in the running app.
- FlowEval, https://machinelearning.apple.com/research/floweval-ui-evaluation, supports realistic task traces.
- W3C WAI, https://www.w3.org/WAI/test-evaluate/, calls for knowledgeable human accessibility evaluation alongside automated tools.
- Repo guidance is in `README.md` and `reports/verification-skills-for-local-repos.md`. The latter favors forcing existing repo-native checks and identifies the live acceptance gap. Consulted local `skill-creator` and Superpowers `writing-skills` guidance for the narrow trigger, short entry point, on-demand references, and forward test.
- The sibling WalkyTalky brief about programmatic interfaces remains unread. The inbox call returned “no Collie bridge on this machine knows this pane.” The latest scene brief in this handoff came directly from the owner and is sufficient to continue the design.
- After relaunch, reconcile the sibling boundary and apply the scene case to the draft. When a pilot is authorized, choose one existing fixture and runner. Then compare fresh sessions with and without the guidance and repeat on a second surface. Add repo-owned regressions after observing real misses. Defer enforced gates, pinning, and provenance until the owner has seen the proof of concept.
