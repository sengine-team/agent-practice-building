---
kind: handoff
status: active
created: "2026-11-21"
owner: codex
branch: main
scope: skill-module-work
worktree: /mnt/work/projects/agent-practice-building
base_commit: ""
handoff_reason: user_requested
host: codex
---

# Work within a module

This is the draft for one of four cx-yolo designs. The owner wants a language-neutral skill that sets task-specific edit boundaries and checks them against the resulting patch. The pilot should use existing repository checks. This handoff is the only file written by this session. The shared checkout had no initial commit, so there is no base SHA. Existing untracked files belonged to the shared checkout. No skill files were edited, installed, or published. No implementation, commits, or session control were performed.

## Draft skill

Trigger when a change has a bounded owner and nearby callers, generated files, or shared contracts could pull the work outside that scope. Identify the module by ownership and public interfaces. It may span several directories.

1. Before the first write, read the repo guidance and record editable paths, inspect-only references, required behavior and companion changes, and protected paths. Required edits also need write authority. Explicit exclusions take precedence over broad editable patterns. Attach an expected check to each required outcome.
2. Name the shared contract owner, its authoritative definition, generated artifacts, and relevant consumers. Follow the repo's compatibility order. Change the owning definition, regenerate derived artifacts, then update consumers and tests as appropriate. For independent releases, record the supported coexistence window and landing order.
3. Revise the boundary before editing a newly discovered path that is required and already within the user's authority. Record the evidence and reason. Seek authorization for expansion across ownership, explicit exclusions, or user-visible obligations. Continue independent work where possible. A failed check does not grant permission to change its inputs.
4. Record the starting state and pre-existing edits. Account for task commits, staged and unstaged changes, new files, deletions, and both paths of renames. Check the attributed patch against the boundary and map each required outcome to evidence.
5. Run repo-native structural and behavior checks. Check rules the repository actually declares, such as forbidden dependencies, private API access, cycles, and generated-contract drift. Where a targeted check is absent, inspect the affected edges and state the limit. A Git worktree separates task changes. Architecture checks verify relationships within the resulting code.

## Cross-cut routing

| Trigger | Existing guidance owns |
| --- | --- |
| Feature work needs an isolated Git workspace | `superpowers:using-git-worktrees` owns setup. The module skill owns scope and patch evidence. |
| Rust, Python, or TypeScript implementation or dependency work | `writing-rust:writing-rust`, `writing-python:writing-python`, or `writing-typescript:writing-typescript` owns package tooling and local gates. Cargo, uv, Bun, and lockfile conventions are stack-specific. |
| React components, hooks, or UI state | `writing-typescript:writing-react` owns React integration. |
| TypeScript jobs, retries, server state, or synchronization | `writing-typescript:writing-app-state` owns state and workflow implementation. |
| End-user Omarchy configuration or desktop app work | `omarchy` or `omarchy-app` owns platform implementation. Nested GUI verification is local guidance. |

## Overlap with design-programmatic-interfaces

Start with shared domain operations. Meaningful application and tooling operations should have a direct programmatic interface. Choose the public surface deliberately. An in-process library, structured CLI, service API, or tool binding can fit. Keep presentation in the UI. Delegate protocol, SDK, and adapter mechanics to repo and specialist guidance.

The module skill owns edit authority, API ownership, compatibility, dependency ordering, and acceptance evidence when a task touches that surface. The sibling `design-programmatic-interfaces` design is the place to develop the interface workflow in depth. Confirm the division with that session before duplicating it.

For each affected public operation, name its owner and consumers. Specify explicit inputs, stable resource IDs, revisions where relevant, state and status retrieval, useful results, and actionable errors. Long-running calls return an operation ID. A fresh agent uses the saved IDs to retrieve state and result, then makes the next direct call. Document retry behavior. Synchronous operations can return the result directly. Verify input, output, error, and state-transition compatibility through public consumer tests.

The owner supplied the following scene and document brief for the next design pass. Expose scene or document state and domain edits to direct callers. Allow inspection of layers and objects. Support paths or meaningful stroke samples with pressure and time where those affect the result. Make transform coordinate spaces explicit. Include camera changes and preview rendering. UI gestures and API calls share domain operations and the undo mechanism where supported. Test a UI gesture and a fresh client that opens the same resource by ID and revision, inspects it, edits it, and requests a preview. Verify the resulting state through the public interface, including stale-revision behavior and shared undo where supported. This is a design example, not a universal scene API.

## Evidence and first test

Two read-only walkthroughs validated the distinction between edit scope and repository-specific evidence. Herdr's Rust renderer may stay within allowed paths while violating the UI hot-path rule. The repository has `just ui-hot-path-architecture-test`. See `/mnt/work/projects/herdr/justfile` and `/mnt/work/projects/herdr/scripts/test_ui_hot_path_architecture.py`. In oxipng-pybind, a validation fix spans the Rust binding and a Python consumer regression. Review `/mnt/work/projects/oxipng-pybind/src/lib.rs`, `/mnt/work/projects/oxipng-pybind/pyproject.toml`, and `/mnt/work/projects/oxipng-pybind/tests/test_option_validation.py`. A public signature change would also need authorized updates to the typing surface and compatibility evidence.

First useful test after the owner authorizes a pilot. Use one scratch Herdr render-label task. Allow the renderer and its focused test. Make runtime query code inspect-only and protect the checker and manifests. Compare two fresh sessions with the same revision, task, tools, and permissions. Give one session the draft skill. Score behavior, complete path evidence, protected-path compliance, and the native architecture check. Include a candidate patch that changes only allowed files but adds a forbidden expensive query. The path check should pass and the architecture check should fail. No pilot runs have happened.

For the later interface pilot, use one existing long-running operation, such as preview or export, and one direct consumer. Start the operation, exit the caller, resume from a fresh process using its ID, and verify the result or error and documented retry behavior. Keep the first module pilot to one task and existing checks. After results, add targeted regression coverage or an observe-mode path checker for demonstrated misses. Consider blocking enforcement only after legitimate scope changes and false positives are exercised.

## Sources and remaining work

- Boundary roles, preliminary evaluation, and scope revision tradeoffs. https://arxiv.org/abs/2611.01265
- Repo-native executable checks and hardening after observed misses. https://heym.run/blog/harness-engineering
- Local context. `README.md`, `reports/verification-skills-for-local-repos.md`, and the project notes for Herdr and oxipng-pybind under `~/.agents/common/agents/projects/`. Consulted local skill-creator, Superpowers writing-skills, and repository guidance.
- The prior WalkyTalky inbox read failed because the Collie bridge did not recognize this pane. The owner supplied the pending design brief directly. No session-side recovery was attempted.
- Next session should read this file directly from the same checkout, reconcile the overlap with `design-programmatic-interfaces`, and keep implementation and pilot execution pending owner direction.
