---
name: work-within-a-module
description: Use when implementing a bounded change in an existing module and nearby callers, shared contracts, or generated files could expand the patch. For deciding module ownership or dependency direction, use design-module-boundaries.
---
<!-- docgraph: ignore -->

# Work within a module

Tie each edit to an authorized outcome. Identify the module by who owns its behavior and public interfaces, even when its files span directories.

## Set the edit boundary

Before writing, read the repository guidance and record the starting revision, if any, and relevant pre-existing changes. Identify editable files or path patterns, inspect-only references, and protected paths. Explicit exclusions take precedence over broad patterns. List the required behavior and companion edits, with a check for each outcome. Preserve existing work and identify your own changes if you edit a file that already has changes.

When evidence reveals a necessary edit already within the user's authority, record the path and reason before editing it. Ask before expanding into another owner's scope, an explicit exclusion, or a new user-visible obligation. Continue independent work where possible. A failing check does not expand edit authority.

## Order contract and consumer changes

Name the authoritative definition, its owner, derived files, and affected consumers. Follow the repository's compatibility rules. Change the owning definition first, regenerate derived files, then update affected consumers and tests as appropriate. For components that land or release independently, specify which versions must coexist and the landing order that keeps each intermediate state usable. Include existing persisted data and clients in the compatibility checks.

Use `design-module-boundaries` when ownership or dependency direction needs a design decision. Use `design-programmatic-interfaces` when defining or changing the public operation. Verify affected callers through the supported entry point.

## Verify the patch and behavior

Include a final patch check in the implementation plan. Compare the finished patch against the recorded boundary. Account for task commits, staged and unstaged changes, new files, deletions, and both paths of renames. Resolve uncertain attribution before claiming the patch is in scope.

Run repository-native behavior and architecture checks for the affected relationships, such as dependency direction, private API access, cycles, and generated-contract drift. A patch can stay within editable paths and still violate a structural rule. If a targeted check is unavailable, inspect the affected dependencies and report what remains unverified. Report the attributed paths, any justified scope changes, and the check result or evidence for each required outcome.

For a layered drawing app, identify the document owner, pen and camera adapters, and public consumer tests before editing. Check that old drawings still load and retain their content. If a new client must resume editing, exercise the supported interface with the saved document ID and revision. Check the affected stroke and camera inputs, stale revision handling, and the preview's source revision. When both entry points support undo, verify that they share the same history rules.

## Apply implementation guidance

- Use `superpowers:using-git-worktrees` when the task calls for isolation. A worktree separates edits. Run the structural checks in that workspace as well.
- Use the applicable language skill for implementation, package tooling, and tests, such as `writing-rust:writing-rust`, `writing-python:writing-python`, or `writing-typescript:writing-typescript`.
- Use `writing-typescript:writing-react` for React components and hooks, and `writing-typescript:writing-app-state` for TypeScript jobs, retries, or state synchronization.
- Use `omarchy` for end-user Omarchy configuration and `omarchy-app` for Omarchy desktop app development.
