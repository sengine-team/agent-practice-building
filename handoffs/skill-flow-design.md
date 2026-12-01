---
kind: handoff
status: active
scope: skill-flow-design
created: "2026-11-22"
created_at: "2026-11-22T01:06:09Z"
owner: agent:codex
host: codex
branch: main
worktree: /mnt/work/projects/agent-practice-building
base_commit: null
handoff_reason: user_requested
---

The proposed `design-a-user-flow` skill starts with shared domain operations and designs human and agent entry points over them. This session owns that proposal only. The latest scene and document editing brief is ready to apply to the draft after relaunch.

**Draft delivered in chat**

Trigger the skill when designing or materially changing how someone completes a task in a web, desktop, or terminal interface. Use one short, language-neutral `SKILL.md` for the pilot.

1. Name the user goal, real entry points, prerequisites, and observable result. List the domain operations needed to complete the task, including relevant recovery and re-entry.
2. Choose programmatic exposure based on the caller and repository conventions. Options include an in-process library, structured CLI, service interface, or tool binding. Identify how a fresh agent discovers operations and reads task context directly. Use explicit resource and operation IDs, retrievable state or status, actionable errors, and usable result references as relevant.
3. Trace the human path over those operations. Cite a shipped flow and the canonical component or command guidance. Say what to reuse, what needs adapting, and why. Keep layout, styling, focus, dialogs, and progress presentation in the UI.
4. For each reachable state, give the trigger, human feedback, programmatic result, and available next actions. Check parity for meaningful work, including supported recovery. Use repository-native entry points and checks to define acceptance.
5. Hand implementation to applicable specialists. For TypeScript React UI use `writing-typescript:writing-react`, for TypeScript URL state, shared state, or jobs use `writing-typescript:writing-app-state`, and for TypeScript edits use `writing-typescript:writing-typescript`. For a new Omarchy desktop app use `omarchy-app`, and for applicable C++ edits use `writing-cpp:writing-cpp`. For terminal implementation use the matching `writing-rust`, `writing-python`, `writing-bash`, or `writing-posix-shell` skill. Qt Quick, qmake, Arch packaging, local GUI sandbox rules, and terminal output and key conventions are scoped to their applicable surface or environment.

The original tabletop check used filtered report export across React web, Qt Quick desktop, and a structured CLI. A fresh caller given a report ID discovers operations, finds the failed export, retrieves its filter scope and unwritable-destination error, retries with a valid destination, and verifies the exported records. This established the shape of the contract on paper. No fixture or runtime test ran.

**Pending scene and document editing brief**

Expose document and scene state and meaningful domain edits. Use stable IDs and revisions so a fresh client can retrieve a document, inspect its layers and objects, and make a follow-on edit. Cover adding a path or meaningful stroke samples with pressure and time, transforming an object in a declared coordinate space, setting a camera, rendering a preview, and sharing undo where supported. Describe how a caller discovers these operations, which revision a preview represents, and how the caller recovers when the document has changed. The UI should translate gestures to the shared operations. Keep input-device handling, visual overlays, viewport controls, and styling in the UI.

Overlap with the sibling `design-programmatic-interfaces` proposal is deliberate. The flow skill owns user goals, human and agent entry points, reuse and rationale, and acceptance for parity across the task. The sibling is the natural owner for detailed interface contracts, exposure and discovery mechanics, identity and revisions, and error and result shapes. Confirm that division with the sibling before duplicating guidance. Its draft was not available in this session.

**First useful test after relaunch**

Use one scratch scene with one layer and one object. Start from the app's existing entry point. Draw one stroke through the UI and record the document ID. Start a fresh client with that ID and the documented programmatic discovery entry. It should retrieve the revision, find the layer and stroke by stable ID, read relevant path or pressure/time data, transform the stroke in an explicit coordinate space, and request a preview for the resulting revision with a known camera. Verify that the UI sees the same transform and that the preview reflects it. Where shared undo is supported, undo from the UI and verify the restored geometry through the API. Keep the first pilot to this single path across both entry points. Add stale-revision and camera-edit cases after the first result. Consider automated parity checks once the contract is stable.

**Sources, edits, and blockers**

- Vercel's account of keeping product rationale with the repository and routing to canonical sources is at https://vercel.com/blog/teaching-agents-product-design-at-vercel.
- BILL's account of exposing one component source of truth to people and agents is at https://www.bill.com/engineering/how-we-made-our-design-system-bilingual.
- Local guidance consulted includes `README.md`, `reports/verification-skills-for-local-repos.md`, the shared project index, skill-creator, and Superpowers writing-skills. The project index had no matching project note.
- This handoff is the only edit by this session. The draft and steering were previously delivered in chat. The checkout was on `main` with no initial commit. Pre-existing untracked entries included `=`, `README.md`, `reports/`, and `research_notes/`.
- The sibling message on “Programmatic interface design brief” could not be opened. Collie reported that no bridge on this machine recognized the pane. The owner supplied the scene-editing brief directly. The requested relaunch uses `--no-daemon`.
- Remaining work is to revise the proposal around the scene case, check the sibling boundary, and run the small forward test if authorized. Skill implementation, commits, and session control are outside this handoff turn.
