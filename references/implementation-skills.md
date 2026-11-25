---
title: Implementation skills to load
kind: process
status: active
---

# Implementation skills to load

The design and verification skills end at a handoff. Load the skill that matches the code being changed, then follow the repository's own gates. When a listed skill is not installed, use the repository's guidance for that language or platform.

| Work | Skill |
| --- | --- |
| TypeScript edits | `writing-typescript:writing-typescript` |
| React components, hooks, routes, or component tests | `writing-typescript:writing-react` |
| TypeScript URL state, server data, shared client state, jobs, retries, or synchronization | `writing-typescript:writing-app-state` |
| Python, including public bindings and tests | `writing-python:writing-python` |
| Rust, including public bindings and tests | `writing-rust:writing-rust` |
| C++ | `writing-cpp:writing-cpp` |
| Bash | `writing-bash:writing-bash` |
| POSIX shell | `writing-posix-shell:writing-posix-shell` |
| A new durable document: spec, plan, runbook or report | `writing-docs:write-readably`. Follow [checking writing](checking-writing.md) for its evidence. |
| Cleanup of an existing document or draft | `writing-docs:edit-for-readability`, with the same pattern |
| Implementation tests | `superpowers:test-driven-development` |
| A task that calls for an isolated workspace | `superpowers:using-git-worktrees`. A worktree separates edits; run the structural checks in that workspace as well. |
| A new Omarchy desktop app | `omarchy-app` |
| Omarchy desktop configuration | `omarchy` |
| Herdr commands or session control | `using-herdr` |
| Headless Blender or MPFB rendering | `image-pipelines:headless-blender` |
| Mobile and other native platforms | The repository's platform guidance, supported input conventions, and device or simulator test setup |

When the work designs or reviews a command-line interface, read [CLI design](cli-design.md) for argument shape, help, prompts, and which setting wins, and for the rule on streams and exit status. Then open the language skill. Its CLI note, when it has one, owns the parser and how that language writes streams and exit codes. The Rust and C++ notes include measurements. The Python note states the rules.

For terminal programs, also follow the target's key, output, and GUI test conventions where they apply.
