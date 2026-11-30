---
kind: handoff
status: active
created: "2026-11-21"
owner: agent:codex
branch: main
scope: skill-module-design
worktree: /mnt/work/projects/agent-practice-building
base_commit: ""
supersedes: ""
handoff_reason: user_requested
host: codex
---

# Module boundaries and programmatic interfaces

Resume the design-only proposal for `design-module-boundaries` and its overlap with `design-programmatic-interfaces`. The drafts below were delivered in chat. The scene/document brief is pending design work. No skill files were edited, installed, or published. This handoff is the only workspace edit from this session. The local repository is on unborn `main`, so there is no base commit. Existing untracked research files are outside this handoff.

## Draft module-boundary rule

Add a small language-neutral skill, called from the File Structure step of `superpowers:writing-plans` when a plan introduces or moves a behavior owner, a state owner, or a contract. Put the decisions in the existing plan before mapping files and tasks. A routine change inside an established boundary follows the normal planning path.

Give cohesive behavior and its invariants one owner. Identify who writes authoritative state and who observes it. Specify the smallest public contract callers need, including inputs, outcomes, errors, and ordering or retry guarantees when relevant. Draw dependencies from consumers toward the contracts they use. Where infrastructure varies, let the owner define its needs and let application wiring supply the implementation. Trace actual callers and look for cycles, hidden writes, and business rules repeated across callers.

Check each changed boundary through its public operation with controlled dependencies, without starting unrelated parts of the application. Use a focused integration test where wiring or real storage matters. Use repo-native commands. Package visibility and export syntax constrain entry points. Dependency analyzers can detect forbidden edges and cycles. Ownership, contract usefulness, and independent testability still require a design decision.

The greenfield walkthrough used a React and TypeScript job UI. The server owns transitions and retry eligibility. The UI owns presentation, reads status, and submits retry through the job contract. Test the job rule with controlled storage and time, and test the route with a substitute for that contract. The legacy Python walkthrough kept two CLI entry points and their output and exit codes. Characterize existing behavior, put the overwrite rule behind one operation, migrate both callers in scope, and test the operation with a temporary directory plus CLI compatibility checks. Both were paper checks.

## Draft programmatic-interface rule

Recommend a standalone companion invoked when a meaningful domain operation gains or changes a programmatic caller. Module boundaries assign behavior and state. The companion decides which operations to expose and what a caller needs to continue a task across calls. Start with shared domain operations and keep presentation in the UI. Choose exposure deliberately among an in-process library, structured CLI, service interface, or tool binding.

Document discoverable operations and how to find valid IDs. Use typed or schema-defined inputs and results with constraints, defaults, and structured outcomes. Return resource or job IDs when callers need to revisit state. Provide authoritative retrieval by ID, with relevant status, results, and errors. A fresh client should be able to continue using those explicit inputs and retrieved state. Distinguish invalid input, conflict, and transient or ambiguous failure when recovery differs. Explain how to check the outcome and when a retry is safe. Identify which names, fields, errors, and behaviors stay stable, and use repo compatibility conventions. A synchronous CLI operation can return a structured result and path without creating a durable job.

## Pending scene and document design

Apply both drafts to a shared scene/document operation set. Expose scene and document state, stable IDs and revisions, and inspection of layers and objects. Provide domain edits for adding paths or meaningful stroke pressure and time samples, transforms with explicit coordinate spaces, camera changes, and preview renders. Share undo where the application supports it. UI gestures and programmatic clients should call the same domain operations. Keep UI-only selection and presentation in the UI while making domain targets explicit in operation inputs.

Decide who owns revision and undo state, what happens on a stale edit, how stroke and transform inputs carry their coordinate space, and how callers identify the revision and camera used for a preview. These are open design decisions. Route implementation only when the target stack and surface are known.

## Specialist routing

Use `superpowers:writing-plans` for task decomposition and `superpowers:test-driven-development` for implementation tests. For React TypeScript routes, components, hooks, or UI tests use `writing-typescript:writing-react` with `writing-typescript:writing-typescript`. For TypeScript URL state, server data, shared state, jobs, or retries use `writing-typescript:writing-app-state`. For a Python backend or CLI use `writing-python:writing-python`. Use `writing-rust:writing-rust`, `writing-cpp:writing-cpp`, `writing-bash:writing-bash`, or `writing-posix-shell:writing-posix-shell` when editing those languages. For an Omarchy desktop app use `omarchy-app`. For Blender or MPFB headless rendering use `image-pipelines:headless-blender` when that surface applies. Framework state rules, ownership and lifetime checks, shell portability, platform constraints, and language gates belong to those skills.

## First useful test and remaining work

Use one scene/document planning prompt for a small forward test. Compare fresh planner runs with existing guidance and with the proposed guidance. Give them a document with two layers and an existing object, plus a UI gesture that adds a stroke. Ask for a plan in which a fresh API client receives only the document ID, reloads its current revision, discovers the layer and object IDs, applies one transform in a named coordinate space, and renders a preview with a specified camera. Score whether the UI gesture and API edits use the same domain operations, the client can resume without chat or UI state, and preview output identifies the relevant revision. Include stale-revision recovery and one shared undo assertion where supported. This is a proposed test and has not run.

The prior module-only pilot was to compare two planners on inconsistent overwrite rules across CLI subcommands. Score one rule owner, both callers using its contract, independence from parsing, safe refusal, successful forced overwrite, and compatibility. The prior API-only pilot used an import job ID to resume after session loss and checked for duplicate work when retry acknowledgement was lost. Neither pilot ran. After one small pilot, revise against observed misses and try a second surface. Consider repo-native dependency or compatibility checks only after a stable contract and a demonstrated need.

## Sources and blocker

- Paper: https://arxiv.org/abs/2610.38214
- AI Hero reference: https://www.aihero.dev/skills-codebase-design
- Planning source: `/home/ntw/.codex/plugins/cache/openai-curated-remote/superpowers/7.0.1/skills/writing-plans/SKILL.md`, File Structure.
- Skill authoring sources: `/home/ntw/.codex/plugins/cache/openai-curated-remote/superpowers/7.0.1/skills/writing-skills/SKILL.md` and `/home/ntw/.codex/skills/.system/skill-creator/SKILL.md`.
- Repository guidance: `/mnt/work/projects/agent-practice-building/README.md` and the shared project index at `/home/ntw/.agents/common/agents/projects/README.md`. The index had no matching project note.
- WalkyTalky message `wt_8n9g3lxkc311` remained unread because no Collie bridge recognized the current pane. The owner's inline scene/document brief supplied the pending scope recorded above. No session control was performed.
