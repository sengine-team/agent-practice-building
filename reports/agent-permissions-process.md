---
kind: report
status: active
last_verified: 2026-12-07
---

# A permissions process for coding agents across harnesses, roles, MCP tools, and unattended runs

Do not install or push commit `6c0d445` in `/mnt/work/projects/agent-practice-runs` as written. It defaults every `agent-runs` role to `bypass` on the assumption that `agent-runs` `PreToolUse` hooks protect the host. Code inspection shows they do not: `scope_gate` and `mode_gate` skip runs without a `units_repo`, skip `oversee` and `build`, do not block shell writes in read-only modes, and intentionally ignore writes outside the repository. On Codex, `bypass` also passes `--yolo`, which disables the OS sandbox completely.

The real cause of routine prompt stalls in `auto` mode is missing baseline allowlists for safe read-only MCP tools and commands, not missing `bypass` flags. On this machine, all 36 `agent-practice-docs` tools and all 5 `knowledge` MCP tools omit MCP `ToolAnnotations`, so harnesses treat every search call as a destructive write and pause for approval.

Replace bypass-by-default with a five-layer permissions process. Run every worker inside an OS sandbox by default, maintain declarative `deny > ask > allow` baselines with explicit read-only MCP allowlists, and inject role-scoped profiles at spawn time. Backstop those rules with hardened `agent-runs` `PreToolUse` hooks and strict human approval through `oversee-runs` and `remote-approval`. Reserve `bypass` strictly for disposable containers or explicit one-off overrides.

Supporting evidence, CLI verification output, and full tool inventories live in [the permissions research notes](../research_notes/agent-permissions-process/README.md).

## Why commit `6c0d445` should be revised before installation

Commit `6c0d445` (`feat(permissions): add role-based [permissions] policy and host CLI permission flags`) introduces `[permissions]` in `~/.config/agent-runs/config.toml` and forwards host flags from `herdr_launch.py`. Eight verified defects make its current defaults unsafe on a shared developer host:

1. **Every role defaults to `bypass`.** `permissions.py` lines 40 and 66 set `default = "bypass"`, granting full host permissions to `oversee`, `route`, `consult`, `review`, `research`, `intake`, `plan`, and `build` unless manually overridden.
2. **Runs without `units_repo` get zero hook enforcement.** `hook.py` line 686, `scope_gate.py` lines 194 and 699, and `mode_gate.py` line 78 return immediately when `run.units_repo is None`. That leaves `oversee-runs`, plain declared runs without `--plan`, and unbound sessions completely unprotected under `bypass`.
3. **`mode_gate` skips `build`, skips `oversee`, and misses shell writes.** `mode_gate.py` line 98 returns early for `build` and `None`, so `build` workers are not even blocked from `git push`. In read-only modes (`consult`, `review`, `research`), `_shell_deny` checks only `git push` and `git commit`, leaving shell redirects, `rm`, `curl`, `pkexec`, and edits to `$HOME` open.
4. **`scope_gate` protects worktree coordination, not the host.** `scope_gate.py` lines 582–585 skip any write outside the repository (`continue`). Shell changes are checked after execution on `PostToolUse`, and the hook fails open on errors by design.
5. **Codex `bypass` disables the OS sandbox, and `high_irreversibility` never prompts on Codex.** `herdr_launch.py` lines 47–48 map `("codex", "bypass")` to `--yolo` (`--dangerously-bypass-approvals-and-sandbox`) and `("codex", "auto")` to `--ask-for-approval never --sandbox workspace-write`. Even units with `irreversibility >= 3` still run Codex with `--ask-for-approval never`.
6. **`"prompt"` passes no flags, so user configs silently override it.** Because `~/.grok/config.toml` and `shared-devtools/agent-defaults/grok/config.toml` set `[ui] permission_mode = "always-approve"`, requesting `--permissions prompt` on Grok passes nothing and silently launches in `always-approve`.
7. **`agy` `--settings` and `--sandbox` go unused.** `agy` 1.5.25 supports session-only `--settings <json-or-file>` and `--sandbox`, which allow exact role policies without touching `~/.gemini/antigravity-cli/settings.json`. Commit `6c0d445` passes only `--dangerously-skip-permissions` or bare `--mode`.
8. **Local MCP servers lack `ToolAnnotations`.** Neither `agent-practice-docs` (36 tools) nor `knowledge-mcp` (5 tools) emits `readOnlyHint` or `destructiveHint`. Under the MCP specification, omitted hints default to `readOnlyHint: false` and `destructiveHint: true`.

## How the four installed harnesses enforce permissions

Verified on 2026-12-07 against installed binaries on `omarchy-main` and current vendor documentation. Full details live in [harness-mechanics.md](../research_notes/agent-permissions-process/harness-mechanics.md).

| Mechanism | `agy` 1.5.25 | `claude` 2.1.337 | `codex` 0.174.0 | `grok` 1.0.100 |
| --- | --- | --- | --- | --- |
| Declarative precedence | `deny > ask > allow` | `deny > ask > allow` | `forbidden > prompt > allow` (`.rules`) | `deny > ask > allow` |
| Session-only policy flag | `--settings <json\|file>` | `--settings <json\|file>`, `--allowedTools`, `--tools` | `-p <profile>`, `-c key=val` | `--permission-mode`, `--allow`, `--deny`, `--tools` |
| OS sandbox | `--sandbox` (on in Default/Auto) | `sandbox.enabled` (`bwrap`/`socat`) | `-s read-only\|workspace-write` | `--sandbox <profile\|enabled>` (Landlock) |
| Fail-closed unattended mode | `--sandbox` + `--settings` `deny`/`allow` + hook | `--permission-mode dontAsk` or `--restricted` | `-s read-only\|workspace-write -a never` | `--permission-mode dontAsk` |
| Classifier auto-approve | `--mode auto` | `--permission-mode auto` (`claude auto-mode`) | `--approve-for-me` (`auto_review`) | `--permission-mode auto` |
| MCP per-tool scoping | `mcp(server/tool)`, `mcp(server/*)` | `mcp__server__tool`, `mcp__server__*` | `[mcp_servers.<id>]` `enabled_tools`, `disabled_tools`, `default_tools_approval_mode` | `MCPTool` rules (`server:tool`) |
| What bypass actually skips | Prompts (and can auto-approve `BypassSandbox`); keeps `deny` and hooks | Prompts; keeps `deny`, `ask`, `PreToolUse` hooks, and sandbox if enabled | **Both prompts and OS sandbox** (`--yolo`) | Prompts; keeps `deny`, hooks, and `--sandbox` if enabled |
| Config self-protection | Hardcoded boundary blocks agent reads/writes of `settings.json` | Requires explicit `deny` rule | Hook SHA-256 hashes pinned in `config.toml`; requires `.rules`/sandbox for `config.toml` | Requires explicit `deny` rule |

Two local baseline hazards need immediate attention outside `agent-practice-runs`:

- `~/.grok/config.toml` sets `permission_mode = "always-approve"` globally and loads `0` permission rules (`grok inspect`).
- `~/.claude/settings.json` sets no `permissions` or `sandbox` block at all.

## Role-scoped capability tiers

Privilege should follow the role's job and unit irreversibility, never a single machine-wide switch. Full matrix in [mcp-and-roles.md](../research_notes/agent-permissions-process/mcp-and-roles.md).

| Role | Default profile | Filesystem & OS sandbox | Allowed commands & MCP | Hard denials |
| --- | --- | --- | --- | --- |
| **Interactive human** | `supervised-auto` | Workspace sandbox; prompts on escapes; opt-in `*-yolo` only when typed by owner | Read-only and local-index MCP allowlist; local dev commands | Secrets, broad `/` walks, `sudo`, force-push without explicit prompt |
| **`oversee`** | `readonly-coord` | **Read-only sandbox** across `/mnt/work/projects` | `agent-runs`, `collie`, `herdr`, read-only `git`, read-only MCP only | All file writes, `git commit`/`push`, mutating/destructive MCP, `pkexec`, vault, mail, external APIs |
| **`route`** | `coord-scoped` | Sandbox with writes limited to `docs/plans/`, `docs/overnight/`, run `report.md` (or declared research output) | `agent-runs`, `collie`, `herdr`, local `git` merges, `just`, read-only and local-index MCP | Code edits, `docs/adr/`, `git push`, mutating/destructive MCP, host configs, `pkexec` |
| **`plan` / `intake`** | `docs-scoped` | Sandbox with writes limited to `docs/` and `.superpowers/` (or intake paths only) | Read-only `git`, `just docs`, read-only and local-index MCP | Code edits, `docs/adr/`, `git push`, mutating/destructive MCP |
| **`consult` / `review` / `research`** | `readonly` | **Read-only sandbox** (`dontAsk` / `-s read-only` / `--restricted` or `--sandbox read-only`) | Read tools, read-only MCP, `agent-runs consult record` / `units block` for `consult` | All repo writes, `git commit`/`push`, mutating/destructive MCP, `pkexec`, host writes |
| **`build` (rev 0–2)** | `workspace-auto` | **Workspace-write sandbox** confined to unit worktree + scratch + `/tmp`; network off by default | Build/test/lint commands, local `git add`/`commit`, read-only and local-index MCP | Writes outside worktree/modules, `git push`, mutating/destructive MCP, secrets, harness configs |
| **`build` (rev 3)** | `workspace-supervised` | **Workspace-write sandbox** + recorded `consult` approval before spawn | Auto-approve edits inside worktree; **prompt/escalate** on shell escapes or contract crossings (`accept-edits` / `on-request`, not `never`) | Same hard denials as rev 0–2 |
| **`build` (rev 4–5)** | **Hard stop** | Never spawned unattended | Human-in-the-loop only (`prompt` / manual) | All unattended execution blocked |

## MCP tool governance without blind bypass

Classify every MCP tool into four risk classes and never allowlist a mixed server with a wildcard such as `mcp(agent-practice-docs/*)` or `mcp__agent-practice-docs__*`. Full inventory in [mcp-and-roles.md](../research_notes/agent-permissions-process/mcp-and-roles.md).

- **Pure read (pre-approve everywhere):** 25 read-only tools in `agent-practice-docs` (`search`, `show`, `neighbors`, `graph`, `status`, `check`, `index_health`, `list_issues`, `doctor_md`, `writing_standard`, `writing_check`, `writing_frozen_regions`, `memory_status/search/show/wakeup/promote_plan`, `doc_retirer_plan`, `migrate_plan`, `handoff_name/active/list/scan/check_pointers`, `semantic_daemon_status`) plus 3 read-only tools in `knowledge` (`knowledge_search`, `knowledge_index`, `knowledge_show`).
- **Reversible local index or helper (pre-approve for writable roles in trusted repos):** `agent_practice_docs_reindex`, `agent_practice_docs_memory_reindex`, `agent_practice_docs_semantic_daemon_ensure`.
- **Scoped state mutation (`ask` interactively; `deny` in unattended read-only roles):** `agent_practice_docs_context_init`, `cleanup`, `memory_promote_apply`, `handoff_retire`, `semantic_daemon_stop`, `knowledge_fact`, and `knowledge_propose`. Keep `knowledge_propose` out of unattended auto-approval because `knowledge-auto-approve` applies inbox proposals every 5 minutes.
- **Destructive or external (`ask` or `deny`; never unattended auto-allow):** `agent_practice_docs_doc_retirer_apply`, `agent_practice_docs_handoff_prune`, `agent_practice_docs_semantic_daemon_kill`, and all `browser-driver` tools unless a unit explicitly requests UI verification.

Two complementary fixes eliminate MCP prompt fatigue permanently:

1. **Short term (this week):** ship explicit read-only allowlists and mutating/destructive `ask`/`deny` rules in the host baselines and `agent-runs` session profiles. Add accurate `ToolAnnotations` (`readOnlyHint`, `destructiveHint`, `idempotentHint`, `openWorldHint`) to `agent-practice-docs` and `knowledge-mcp`. Treat annotations as UX hints, not as a security boundary for untrusted servers.
2. **Medium term (cleanest architecture):** split `agent-practice-docs` and `knowledge` into separate read-only and mutating MCP endpoints. Once a read-only server exposes only read tools, one allow rule per harness (`mcp(agent-practice-docs-ro/*)`, `mcp__agent-practice-docs-ro__*`) stays accurate as new read tools arrive. Unknown or mutating tools still fall back to `ask` or `deny`.

## Defense-in-depth architecture

Safe unattended execution comes from five independent layers that backstop one another rather than trusting any single flag or hook. Details in [defense-and-lifecycle.md](../research_notes/agent-permissions-process/defense-and-lifecycle.md).

1. **OS and worktree sandbox (Layer 1):** enforces kernel boundaries on filesystem writes and network access for every spawned session. Even if a shell command slips past regex rules, it cannot touch `$HOME`, `~/.ssh`, other repos, or harness configs.
2. **Harness declarative rules and session profiles (Layer 2):** enforces `deny > ask > allow`, pre-approves read-only MCP tools and routine checks, and injects role-scoped limits via `--settings`, `-p`, or `--allow`/`--deny` without mutating user defaults.
3. **Factory `PreToolUse` hooks in `agent-runs` (Layer 3):** enforces dynamic run state that harnesses cannot express. That includes active unit claims, `agent-practice-sprawl.toml` module scope, plan approval, drain mode, and hardened role gates that run even when `units_repo` is `None`.
4. **Human escalation (Layer 4):** unattended workers never hang indefinitely on hidden TUI prompts; when blocked on a needed capability, they log `agent-runs need` and stop. `route` and `oversee-runs` surface one prioritized decision at a time to the owner. Root and host system actions always route through `pkexec-queued` and `/mnt/work/projects/remote-approval` (`approve-pam` + `auth-cards` + physical YubiKey touch).
5. **Audit and nightly review (Layer 5):** structured denial and override events go to `events.jsonl`, and periodic review prunes stale project trusts and overly broad rules.

### Permanently human-approved actions

These actions stay outside default auto-approval and can never be authorized by another agent or a WalkyTalky message:

- Root actions (`pkexec-queued`, `pkexec`, `sudo`, `/etc/` writes, system packages).
- Remote git mutations (`git push`, force-push, branch/tag deletion, changing remotes, releases).
- Secrets, keychains, SSH keys, `~/obsidian/vault` writes, and `remote-approval` configs.
- External communications and personal-data egress (`outlook`, external APIs with personal identifiers, live authenticated `browser-driver` sessions).
- Self-modification of harness configs, hooks, plugins, MCP server lists, `agent-runs` state, and unattended `knowledge_propose`.
- Irreversibility 4–5 operations (host-wide deletes, reboots, unverified `docker rmi`).

## The ongoing permissions lifecycle

A new command or MCP tool moves through five explicit stages instead of jumping straight to `bypass`:

1. **Request and classify:** an interactive `ask` prompt or an unattended `agent-runs need` entry names the exact tool or command, its risk class, and its needed scope.
2. **One-off grant:** approve once interactively or pass an explicit single-run override (`--permissions`, `--add-dir`, or a `consult` ruling). Never grant permanent wildcards like `Bash(*)` from a TUI prompt.
3. **Promote to repo or role policy:** after two or more legitimate hits, commit repo-specific build or test rules in the repository, or add role-specific rules to `agent-practice-runs` role profiles. Back every policy change with automated checks, including `codex execpolicy check` for `.rules` files.
4. **Promote to machine baseline:** cross-project read-only MCP allowlists and universal `deny` rules live in `/mnt/work/projects/machine-configuration-omarchy-main` and `shared-devtools`, installed with `--check` drift detection. Any rule change for agents goes through `knowledge-remember propose`.
5. **Review and revoke:** revoke immediately after any scope leak, harness flag change, or new mutating tool on an allowlisted MCP server. Prune stale one-off entries during regular maintenance (for example the ~100 old `/tmp` and trial repo trust entries currently in `~/.codex/config.toml`).

## Concrete recommendations by repository

### 1. `/mnt/work/projects/agent-practice-runs` (revise commit `6c0d445`)

- **Replace bypass-by-default with role-specific profiles.** Change `PermissionLevel` and defaults from `default = "bypass"` to least-privilege profiles:
  - `oversee`: `readonly-coord`
  - `consult`, `review`, `research`: `readonly`
  - `route`, `plan`, `intake`: `scoped-auto` (or `docs-scoped`)
  - `build` (rev 0–2): `workspace-auto`
  - `build` (rev 3): `workspace-supervised` (requires `accept-edits` / `on-request`, not `auto`-never)
  - `build` (rev 4–5): refuse unattended spawn (hard stop)
  - Keep `bypass` strictly opt-in (`--permissions bypass` or explicit config opt-in) and log a warning event whenever used outside a container.
- **Fix host flag mappings in `herdr_launch.py`:**
  - `agy`: generate a temporary session-only JSON file passed via `--settings <path>` plus `--sandbox` and `--mode auto` (for `workspace-auto`/`coord-scoped`) or `--mode plan` + write-deny rules (for `readonly`).
  - `claude`: pass `--settings <path>` with `sandbox.enabled = true`, role `permissions.allow`/`ask`/`deny`, and `--permission-mode dontAsk` or `--restricted` for `readonly` roles, `--permission-mode auto` for `workspace-auto`, `--permission-mode acceptEdits` for `workspace-supervised`, and explicit `--permission-mode manual` for `prompt`.
  - `codex`: map `readonly` to `-s read-only -a never`, `workspace-auto` to `--approve-for-me` (or `-s workspace-write -a never` with `-p <role-profile>` for read-only MCP), `workspace-supervised` to `-s workspace-write -a on-request`, and **never** use `--yolo` as a default.
  - `grok`: always pass explicit `--permission-mode` (including `--permission-mode default` for `prompt`, `--permission-mode dontAsk` + `--sandbox read-only` for `readonly`, `--permission-mode auto` + `--sandbox enabled` for `workspace-auto`) so `~/.grok/config.toml` cannot silently escalate a session.
- **Harden `mode_gate.py` and `hook.py`:**
  - Run `mode_gate` even when `run.units_repo is None` (so `oversee` and plain declared runs are enforced).
  - Add `oversee` to `MODES` (or bind it as a read-only coordination mode).
  - Block `git push` in `build` mode as well as all other modes.
  - In read-only modes, block mutating shell patterns (reusing `hosts.read_only_command` allowlisting plus explicit `agent-runs` / `collie` / `herdr` subcommands) instead of only checking `git commit` and structured file-write tools.
  - Block direct writes to harness config files (`~/.claude/`, `~/.codex/`, `~/.grok/`, `~/.gemini/antigravity-cli/`) and `~/.config/agent-runs/` in `PreToolUse` across all modes.

### 2. `/mnt/work/projects/machine-configuration-omarchy-main` and `/mnt/work/projects/shared-devtools`

- **Add a managed permissions baseline installer** alongside `agents/install-agent-instructions.sh` and `agents/install-agent-plugins.sh` with `--check` drift detection, covering:
  - `~/.claude/settings.json`: `permissions.allow` for read-only MCP and safe reads, `permissions.ask` for mutating/destructive tools, `permissions.deny` for secrets, configs, and destructive ops, and `sandbox.enabled = true`.
  - `~/.codex/rules/default.rules`: Starlark `prefix_rule` entries (`forbidden` for destructive/secret commands, `prompt` for `git push`, `allow` for safe read/check commands, validated by `codex execpolicy check`) plus `[mcp_servers.*]` tool controls and role profiles in `~/.codex/`.
  - `~/.grok/config.toml`: change `[ui] permission_mode` from `"always-approve"` to `"auto"` on the workstation; keep `"always-approve"` only in disposable container profiles in `shared-devtools`; add explicit `[permission] rules` for read-only MCP and hard denials.
  - `~/.gemini/antigravity-cli/settings.json`: template documented and installed by the owner (since `agy` protects it from agent writes) with read-only MCP `allow` rules (`mcp(agent-practice-docs/<read-tool>)`, `mcp(knowledge/knowledge_search|index|show)`), mutating/destructive `ask` rules, and universal `deny` rules.
- **Add `agy` to `agents/plugins.json`** once plugin installation parity is ready, and prune stale `/tmp` and archived project trust entries from `~/.codex/config.toml`.

### 3. `/mnt/work/projects/agent-practice-docs` and `/mnt/work/projects/agent-practice-shared-knowledge`

- **Add MCP `ToolAnnotations`** (`readOnlyHint`, `destructiveHint`, `idempotentHint`, `openWorldHint`) to all 36 tools in `agent-practice-docs` and all 5 tools in `knowledge-mcp`, with unit tests asserting every registered tool declares annotations.
- **Consider exposing a read-only server mode** (`agent-practice-docs mcp --read-only` / `knowledge-mcp --read-only`) so read-only roles and baseline configs can allow an entire read-only server cleanly without maintaining a 28-entry per-tool list across four harnesses.

## Open owner decisions (prioritized)

Present these one at a time before implementing:

1. **Revise `agent-practice-runs` commit `6c0d445` before installing?** Recommended: **yes**. Replace `default = "bypass"` with role-scoped sandboxed profiles (`readonly`, `readonly-coord`, `coord-scoped`, `workspace-auto`, `workspace-supervised`), fix Codex/Grok/Agy flag mappings, and harden `mode_gate.py`.
2. **Switch workstation `~/.grok/config.toml` from `permission_mode = "always-approve"` to `"auto"` with read-only MCP allowlists?** Recommended: **yes** on `omarchy-main`, keeping `always-approve` only in container defaults and the explicit `gx-yolo` alias.
3. **Adopt a read-only MCP endpoint split (`--read-only` server mode) in `agent-practice-docs` and `knowledge-mcp`, or keep single servers with per-tool allowlists and `ToolAnnotations`?** Recommended: **add `ToolAnnotations` and per-tool read-only allowlists immediately**, and add `--read-only` server mode as the follow-up cleanup so future read tools never reintroduce prompt fatigue.
4. **Enable Linux OS sandboxing by default for unattended `build` workers on all four harnesses (network off by default, explicit allowlist for dependencies and web research)?** Recommended: **yes**, starting with a single-run trial on one repo before enabling across the fleet.
