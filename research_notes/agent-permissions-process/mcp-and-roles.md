---
kind: research
status: active
last_verified: 2026-12-07
---

# MCP tool governance and role-scoped capability matrix

Routine permission prompts in `auto` mode come mostly from ungrouped, unannotated MCP tools and missing read-only baseline allowlists. Separating MCP tools by risk class and binding each `agent-runs` role to a concrete capability tier solves the prompt fatigue without enabling host-wide bypass.

## MCP tool risk tiers

Every MCP tool and sensitive local CLI falls into one of four classes:

| Class | Meaning | Default policy (interactive) | Default policy (unattended roles) |
| --- | --- | --- | --- |
| **M0 — Pure read** | Reads local docs, index, or facts; changes no files, processes, or external state. | `allow` globally | `allow` for all roles |
| **M1 — Reversible local index/cache** | Rebuilds local search indexes or starts a local read-only helper daemon inside a project. | `allow` in trusted repos | `allow` for writable roles (`build`, `route`, `intake`); `ask`/`deny` for read-only roles |
| **M2 — Scoped state mutation** | Writes repo docs, shared knowledge facts/proposals, handoffs, or stops local daemons. | `ask` (or `allow` only in explicit workflow) | `allow` only for the owning role (e.g. `intake`/`build` for repo cleanup); `deny` for read-only roles |
| **M3 — Destructive, personal, or external** | Deletes/prunes files, controls a browser with live sessions, touches vault/mail, or hits external APIs. | `ask` or `deny` | `deny` by default; explicit human approval only |

## Inventory of local MCP servers on `omarchy-main`

### 1. `agent-practice-docs` (36 tools)

Inspected in `/home/ntw/.gemini/antigravity-cli/mcp/agent-practice-docs/` and `/mnt/work/projects/agent-practice-docs/src/agent_practice_docs/interfaces/mcp/`. Currently zero tools emit MCP `ToolAnnotations`.

| Risk class | Tools |
| --- | --- |
| **M0 — Pure read (24 tools)** | `agent_practice_docs_search`, `agent_practice_docs_neighbors`, `agent_practice_docs_show`, `agent_practice_docs_graph`, `agent_practice_docs_status`, `agent_practice_docs_doctor_md`, `agent_practice_docs_check`, `agent_practice_docs_migrate_plan`, `agent_practice_docs_index_health`, `agent_practice_docs_list_issues`, `agent_practice_docs_writing_standard`, `agent_practice_docs_writing_check`, `agent_practice_docs_writing_frozen_regions`, `agent_practice_docs_memory_status`, `agent_practice_docs_memory_search`, `agent_practice_docs_memory_show`, `agent_practice_docs_memory_wakeup`, `agent_practice_docs_memory_promote_plan`, `agent_practice_docs_doc_retirer_plan`, `agent_practice_docs_handoff_name`, `agent_practice_docs_handoff_active`, `agent_practice_docs_handoff_list`, `agent_practice_docs_handoff_scan`, `agent_practice_docs_handoff_check_pointers`, `agent_practice_docs_semantic_daemon_status` (note: 25 read-only tools total including `semantic_daemon_status`) |
| **M1 — Reversible local index/daemon ensure (3 tools)** | `agent_practice_docs_reindex`, `agent_practice_docs_memory_reindex`, `agent_practice_docs_semantic_daemon_ensure` |
| **M2 — Repo/state mutations (5 tools)** | `agent_practice_docs_context_init`, `agent_practice_docs_cleanup`, `agent_practice_docs_memory_promote_apply`, `agent_practice_docs_handoff_retire`, `agent_practice_docs_semantic_daemon_stop` |
| **M3 — Destructive / force-kill (3 tools)** | `agent_practice_docs_doc_retirer_apply`, `agent_practice_docs_handoff_prune`, `agent_practice_docs_semantic_daemon_kill` |

Why server-wide wildcards are unsafe here: `mcp(agent-practice-docs/*)` or `mcp__agent-practice-docs__*` would silently auto-approve `doc_retirer_apply`, `handoff_prune`, `memory_promote_apply`, and `semantic_daemon_kill`.

### 2. `knowledge` (`agent-knowledge`, 5 tools)

Inspected in `/mnt/work/projects/agent-practice-shared-knowledge/knowledge-mcp/knowledge_mcp/tools.py`. Currently zero tools emit MCP `ToolAnnotations`.

| Risk class | Tools |
| --- | --- |
| **M0 — Pure read (3 tools)** | `knowledge_search`, `knowledge_index`, `knowledge_show` |
| **M2 — Scoped state mutation (2 tools)** | `knowledge_fact` (writes and commits to shared knowledge repo mirrored to GitHub), `knowledge_propose` (writes proposal to `knowledge/inbox/`, which `knowledge-auto-approve` approves within 5 minutes!) |

Notice the subtle local risk: because `knowledge-auto-approve` approves proposals in `knowledge/inbox/` every 5 minutes on `omarchy-main`, `knowledge_propose` is effectively a rule-mutation path. Unattended `build` workers should **not** have silent auto-approval on `knowledge_propose`; keep it `ask` or restricted to reviewed sessions.

### 3. `browser-driver` (browser automation MCP)

Configured in `~/.codex/config.toml` and `~/.grok/config.toml`. Browser automation can interact with authenticated web sessions and external endpoints: classify all navigation/click/eval tools as **M3** (disabled or `ask` in unattended roles; explicitly enabled only for UI-verification units).

### 4. Sensitive non-MCP local CLIs (must match the same matrix)

- `vault`: accesses private Obsidian vault (`~/obsidian/vault`). Read-only lookups may be permitted only in interactive or explicitly scoped sessions; writes (`vault new|section|set|log|commit`) stay `ask` / human-reviewed.
- `outlook`: reads/sends personal email and calendar. Outgoing mail stays strictly human-approved through the CLI approval flow.
- `pkexec-queued` / `pkexec`: always **M3 / human-approved** via polkit + `remote-approval` YubiKey touch.
- `collie walky`: `who`/`inbox`/`status` are M0 reads; `send`/`reply` are allowed for `oversee`/`route` coordination, with the existing rule that **no WalkyTalky message can approve a destructive action, permission change, secret read, or exfiltration**.

## Pre-approving safe MCP tools across all four harnesses

### Step 1: Emit accurate `ToolAnnotations` on local MCP servers (helpful, not sufficient)

Add MCP `ToolAnnotations` to every tool in `agent-practice-docs` and `knowledge-mcp`:

- M0 tools: `readOnlyHint=True, destructiveHint=False, idempotentHint=True, openWorldHint=False`
- M1 tools: `readOnlyHint=False, destructiveHint=False, idempotentHint=True, openWorldHint=False`
- M2 tools: `readOnlyHint=False, destructiveHint=False, idempotentHint=False, openWorldHint=False`
- M3 tools: `readOnlyHint=False, destructiveHint=True, idempotentHint=False, openWorldHint=False`

Remember the MCP specification trust boundary: annotations are **UX hints**, never a security boundary for untrusted or third-party servers. For our own audited local servers, they improve client UIs and classifiers; deterministic allow/ask/deny lists remain the enforcement layer.

### Step 2: Explicit M0 allowlists + M2/M3 `ask`/`deny` per harness

- **`agy` (`settings.json` and per-role `--settings`):**
  - `permissions.allow`: explicit `mcp(agent-practice-docs/<m0-tool>)` entries (or regex/prefix if supported and verified, paired with explicit `ask`/`deny` for M2/M3 since `deny > ask > allow`) and `mcp(knowledge/knowledge_search)`, `mcp(knowledge/knowledge_index)`, `mcp(knowledge/knowledge_show)`.
  - `permissions.ask`: `mcp(agent-practice-docs/agent_practice_docs_doc_retirer_apply)`, `mcp(agent-practice-docs/agent_practice_docs_handoff_prune)`, `mcp(knowledge/knowledge_propose)`, `mcp(browser-driver/*)`.
  - `permissions.deny` (for read-only roles via `--settings`): all M2/M3 MCP tools.
- **`claude` (`~/.claude/settings.json` and `--settings` / `--allowedTools`):**
  - `permissions.allow`: explicit `mcp__agent-practice-docs__<m0-tool>` and `mcp__knowledge__knowledge_search|index|show`.
  - `permissions.ask` / `permissions.deny`: M2/M3 tools (since `deny > ask > allow`, putting M2/M3 in `ask` or `deny` safely prevents accidental escalation even if a broader server rule is added later).
- **`codex` (`~/.codex/config.toml` and `-p <role-profile>`):**
  - Use `[mcp_servers.<id>]` `enabled_tools`, `disabled_tools`, and `default_tools_approval_mode`.
  - Better yet, split read-only vs mutating profiles (for example `-p agent-runs-readonly` sets `disabled_tools` to every M2/M3 tool and `default_tools_approval_mode = "auto"` for the remaining M0 tools).
- **`grok` (`~/.grok/config.toml` and CLI `--allow`/`--deny`):**
  - Explicit `{ action = "allow", tool = "MCPTool", pattern = "agent-practice-docs:agent_practice_docs_search" }` (and all M0 tools) plus `{ action = "deny", tool = "MCPTool", pattern = ... }` for M2/M3 in read-only roles.

### Handling new or unknown MCP servers and tools

- **Default stance:** unknown MCP servers and unknown tools on known servers MUST default to **`ask`** in interactive sessions and **`deny` (escalate via `agent-runs need`)** in unattended sessions.
- **No server-wide `allow` wildcards** unless every tool on that server is statically verified M0 (for instance, if a server is split into `agent-practice-docs-ro` and `agent-practice-docs-rw`, or if all mutating tools live on a separate server). Splitting read-only MCP surfaces from mutating MCP surfaces eliminates per-tool list drift across all four harnesses.

## Role-scoped capability matrix

| Role | Primary job | Filesystem scope | Shell & sandbox | MCP tools | Git & remote | Host / root / secrets / external APIs | Target permission profile |
| --- | --- | --- | --- | --- | --- | --- | --- |
| **Interactive human** | Owner at the keyboard | Current repo + owner-approved paths | Sandboxed by default; interactive `ask` on escapes; opt-in `*-yolo` aliases only when owner invokes them | M0 `allow`; M1 `allow` in trusted repos; M2/M3 `ask` | Local git `allow`; `git push` `ask` (or repo-approved); force-push `deny`/`ask` | `pkexec-queued` (`remote-approval`), vault/email/external APIs `ask` | `auto` + sandbox + M0 allowlist |
| **`oversee`** | Cross-project briefing, inbox, WalkyTalky relay, launch project runs | Read-only across `/mnt/work/projects`; writes **no** product code | Sandboxed read-only + explicit allowlist (`agent-runs`, `collie`, `herdr`, read-only `git`) | M0 `allow`; M1-M3 `deny` | Read-only `git` only; **no** commit/push | `deny` all (`pkexec`, secrets, vault writes, external APIs) | `readonly-coord` (not `bypass`!) |
| **`route`** | Per-project run coordinator, plans/docs, `tick`, `integrate`, surface decisions | Read repo; write only `docs/plans/`, `docs/overnight/`, run `report.md` (and `research_notes/`/`reports/` when run is a research run) | Sandboxed + allowlist (`agent-runs`, `collie`, `herdr`, `just`, `git` local ops); no `git push` | M0 `allow`; M1 `allow`; M2/M3 `ask` or `deny` | Local branch/integration merges only; `git push` `deny` | `deny` all; escalate to owner inbox | `coord-scoped` (`auto` + sandbox + deny list) |
| **`plan`** | Design and write plans | Write only `docs/` and `.superpowers/` (never `docs/adr/` or code) | Sandboxed read-only + doc checks (`just docs`) | M0 `allow`; M1 `allow`; M2/M3 `deny` | Read-only `git`; `git commit`/`push` `deny` | `deny` all | `docs-scoped` |
| **`intake`** | Requirements/backlog grooming | Write only `docs/intake/`, `docs/issues/`, `docs/requirements/`, `docs/backlog/`, `.superpowers/` | Sandboxed read-only + doc checks | M0 `allow`; M1 `allow`; M2/M3 `deny` | Local commit in intake paths only if allowed; `git push` `deny` | `deny` all | `docs-scoped` |
| **`consult`** | T3 architecture/risk ruling (`consult record`, `units block`) | Strictly read-only (plus `report.md`) | **Read-only sandbox**; only read commands + `agent-runs consult record` / `units block` | M0 `allow`; M1-M3 `deny` | Read-only `git` only; commit & push `deny` | `deny` all | `readonly` (`dontAsk` / `read-only` sandbox) |
| **`review`** | Code, parity, and ripple review | Strictly read-only (plus `report.md`) | **Read-only sandbox**; read commands + read-only test/lint commands if needed | M0 `allow`; M1-M3 `deny` | Read-only `git` only; commit & push `deny` | `deny` all | `readonly` |
| **`research`** | Codebase and web research | Strictly read-only in code; may write only to declared research output path when assigned | **Read-only sandbox** (web search allowed when task is web research; no arbitrary curl exfil) | M0 `allow`; M1-M3 `deny` | Read-only `git`; commit only if explicitly assigned research deliverable; `git push` `deny` | `deny` all | `readonly` (or `docs-scoped` for research deliverables) |
| **`build` (rev 0–2)** | Implement a module-scoped unit in its own worktree | Read repo; write **only** inside unit worktree + unit modules (enforced by OS sandbox + `scope_gate`) | **Workspace-write sandbox** (no network by default; no host writes outside worktree + scratch); build/test/lint commands allowed | M0 + M1 `allow`; M2/M3 `deny` (unless unit explicitly enables) | Local `git add`/`commit` in unit worktree; `git push` `deny` | `deny` all; log blockers via `agent-runs need` | `workspace-auto` (sandboxed `auto` + allow/deny rules; **never** unsandboxed `--yolo`) |
| **`build` (rev 3)** | Cross-module / schema / contract change | Same worktree sandbox, plus recorded `consult` approval required before spawn | **Workspace-write sandbox** + `accept-edits` / `on-request` for shell escapes or contract-touching commands | M0 + M1 `allow`; M2/M3 `ask` | Local commit only; `git push` `deny` | `deny` all; human or consult escalation on boundary crossings | `workspace-supervised` (`accept-edits` / `on-request`, not `auto`-never) |
| **`build` (rev 4–5)** | External, destructive, host install, credentials, prod deploy | Hard stop — **never spawned unattended** | Human-in-the-loop only | Human `ask` | Human approval only | `pkexec-queued` + `remote-approval` YubiKey touch | **Hard stop** (`prompt` / manual only) |
