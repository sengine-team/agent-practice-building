---
kind: research
status: active
last_verified: 2026-12-07
---

# Agent permissions process: research notes

These notes record local verification and upstream documentation checks done on 2026-12-07 for designing a permissions process across our four coding-agent harnesses (`agy`, `claude`, `codex`, and `grok`), our `agent-runs` roles, our MCP servers, and unattended runs.

Why this work started:

- Agents running in `auto` mode block on routine read-only actions, most visibly per-tool MCP prompts such as `agent-practice-docs/*` in `agy`.
- Commit `6c0d445` in `/mnt/work/projects/agent-practice-runs` added a `[permissions]` config table whose default level is `bypass`, which the owner paused before installing or pushing.
- A permissions process must remove routine prompt friction without turning off sandboxes, host boundaries, or human approval for irreversible actions.

## Notes in this folder

- [Harness permission mechanics](harness-mechanics.md): verified CLI flags, config files, precedence rules, sandboxes, hooks, and MCP allowlists on `agy` 1.5.25, `claude` 2.1.337, `codex` 0.174.0, and `grok` 1.0.100, plus current `omarchy-main` baselines.
- [Audit of local repos and commit 6c0d445](local-audit-and-gaps.md): code-level review of `agent-practice-runs` commit `6c0d445`, `scope_gate.py`, `mode_gate.py`, `hook.py`, `machine-configuration-omarchy-main`, `shared-devtools`, and `remote-approval`.
- [MCP governance and role capability matrix](mcp-and-roles.md): tool-by-tool classification of local MCP servers (`agent-practice-docs`, `knowledge`, `browser-driver`) and the least-privilege matrix across `oversee`, `route`, `plan`, `intake`, `consult`, `review`, `research`, `build`, and interactive human sessions.
- [Defense in depth and permissions lifecycle](defense-and-lifecycle.md): how OS sandboxes, harness rules, factory hooks, human escalation, and `remote-approval` compose, plus the promotion, audit, and revocation process.

## Written-up report

The decision-ready synthesis and recommended patch set live in [Agent permissions process report](../../reports/agent-permissions-process.md).
