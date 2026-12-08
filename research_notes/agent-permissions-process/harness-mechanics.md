---
kind: research
status: active
last_verified: 2026-12-07
---

# Harness permission mechanics across agy, claude, codex, and grok

All four harnesses installed on `omarchy-main` expose separate levers for approval policy, declarative allow/ask/deny rules, OS sandboxing, MCP tool scoping, and lifecycle hooks. None of the four maps cleanly onto a single four-level flag like `prompt | accept-edits | auto | bypass`, because "bypass" disables the OS sandbox on `codex` while keeping `deny` rules and hooks active on `claude`, `grok`, and `agy`.

Verified on 2026-12-07 against installed binaries on `omarchy-main` and live vendor documentation.

## Installed versions and local config baseline

| Harness | Installed version | Binary path | User config path | Current baseline on `omarchy-main` |
| --- | --- | --- | --- | --- |
| `agy` | `1.5.25` | `/home/ntw/.local/bin/agy` | `~/.gemini/antigravity-cli/settings.json` | Hardcoded system protection boundary blocks agents from reading or editing `settings.json` directly. |
| `claude` | `2.1.337` | `~/.local/share/mise/installs/claude/2.1.337` | `~/.claude/settings.json` | No `permissions` block or `sandbox` block configured; `"skipDangerousModePermissionPrompt": true`; hooks installed via plugins and `SessionStart`/`SessionEnd`. |
| `codex` | `0.174.0` | `/usr/bin/codex` | `~/.codex/config.toml` | No `sandbox_mode` or `approval_policy` set at top level; `[features] hooks = true`; over 100 `[projects."..."] trust_level = "trusted"` entries; pinned `[hooks.state.*]` hashes; `browser-driver` MCP configured. |
| `grok` | `1.0.100 (a43f92cc35ed)` | `/usr/bin/grok` | `~/.grok/config.toml` | `[ui] permission_mode = "always-approve"` and `yolo = false`; `0` permission rules loaded (`grok inspect`); `compat.claude.hooks = false` and `compat.claude.mcps = false`; 3 MCP servers (`browser-driver`, `agent-practice-docs`, `knowledge`). |

In `/mnt/work/projects/shared-devtools/shell/interactive-shell.bash`, four opt-in interactive aliases exist:

- `cl-yolo='claude --dangerously-skip-permissions'`
- `cx-yolo='codex --yolo --no-daemon'`
- `gx-yolo='grok --always-approve'`
- `ag-yolo='agy --dangerously-skip-permissions'`

`/mnt/work/projects/shared-devtools/agent-defaults/grok/config.toml` also seeds `permission_mode = "always-approve"` into container and host Grok configs.

## Antigravity CLI (`agy` 1.5.25)

### Verified CLI flags (`agy --help`)

- `--mode <accept-edits|auto|plan>`: sets execution mode for the session.
- `--sandbox`: runs in a sandbox with terminal restrictions enabled.
- `--settings <json-or-file>`: applies `settings.json` keys for this session only and never saves them to disk.
- `--dangerously-skip-permissions`: auto-approves all tool permission requests without prompting.
- `--add-dir <dir>`: repeatable; adds extra workspace directories.
- `--agent`, `--model`, `--effort`, `-p/--print`, `--print-timeout`.

### Rule engine, sandbox, MCP, and hooks (`antigravity.google/docs/permissions`, `sandbox`, `hooks`)

- **Precedence:** strict `deny > ask > allow`. Putting `command(*)` in `ask` and `command(git)` in `allow` still prompts because `ask` beats `allow`.
- **Rule syntax in `settings.json`:** `permissions.allow`, `permissions.ask`, and `permissions.deny` use `action(target)` strings such as `command(git)`, `command(regex:npm run (build|lint|test))`, `write_file(src/)`, `read_url(google.com)`, `mcp(server/tool)`, `mcp(server/*)`, and `mcp(*)`.
- **MCP default:** unconfigured MCP tools default to `ask`. That is why `agy --mode auto` prompts on every `agent-practice-docs/*` call unless an explicit `mcp(...)` allow rule is present.
- **Terminal sandbox:** runs commands inside OS isolation (Linux namespaces) limited to workspace and temp paths with no network. Escapes require `BypassSandbox: true`, which normally prompts. Combining sandbox mode with `--dangerously-skip-permissions` can auto-approve `BypassSandbox` requests unless blocked by `deny` rules or a `PreToolUse` hook.
- **Self-protection boundary:** observed live on `agy` 1.5.25 when `read_file` on `~/.gemini/antigravity-cli/settings.json` returned `Matches hardcoded system protection boundary rule`. Agents cannot self-edit their own `agy` permission file.
- **Session-only scoping:** `--settings <path-or-json>` lets a launcher such as `agent-runs` pass role-specific `permissions.allow` / `ask` / `deny` rules per spawned pane without mutating the user's `settings.json`.
- **Hooks:** `PreToolUse` receives tool name and arguments on stdin and returns JSON decisions on stdout: `allow`, `auto_approve`, `deny`, `ask`, `force_ask` (ignores cached grants), and `deny_unless_prior_grant`.
- **Folder trust:** prompts interactively on untrusted directories unless already trusted.

## Claude Code (`claude` 2.1.337)

### Verified CLI flags (`claude --help`, `claude auto-mode --help`)

- `--permission-mode <acceptEdits|auto|bypassPermissions|manual|dontAsk|plan>`: selects the permission mode.
- `--dangerously-skip-permissions`: alias for `bypassPermissions`; recommended only for sandboxes with no internet access.
- `--allow-dangerously-skip-permissions`: enables toggling into bypass without activating it at startup.
- `--allowedTools <tools...>` / `--disallowedTools <tools...>`: session-level tool allow/deny lists using rule syntax such as `Bash(git *)`, `Edit`, `mcp__server__tool`.
- `--tools <tools...>`: restricts the set of built-in tools exposed to the model at all (for example `"Read,Glob,Grep"` or `""`).
- `--restricted`: removes built-in command-execution tools (`Bash`, `PowerShell`, `WebFetch`) unless named by `--tools`, ignores user/project/local settings files, confines file tools to working dirs, refuses `bypassPermissions`, and requires human approval for settings/git/tool-config writes.
- `--settings <file-or-json>` and `--setting-sources <user,project,local>`: layers per-session settings JSON cleanly.
- `--strict-mcp-config` with `--mcp-config <configs...>`: locks the session to an explicit MCP server list.
- `--permission-prompts <host|none>`: with `--print`, `"none"` auto-denies anything that would prompt.
- `claude auto-mode defaults|config|critique|reset`: inspects or tunes the built-in classifier rules (`allow`, `soft_deny`, `hard_deny`, `environment`).

### Rule engine, sandbox, MCP, and hooks (`code.claude.com/docs`, local binary)

- **Precedence:** strict `deny > ask > allow`, first matching rule wins. `allow` cannot carve an exception out of `deny`.
- **Modes:**
  - `manual` / `default`: prompts on edits, shell, and external calls.
  - `acceptEdits`: auto-approves workspace file edits; still prompts on shell and MCP.
  - `auto`: delegates unruled calls to a secondary safety classifier whose defaults (`claude auto-mode defaults`, inspected locally) explicitly separate local project ops, declared dependencies, sensitive-source provenance, data exfiltration, and containment escape.
  - `dontAsk`: fails closed on any call not matched by an `allow` rule. Ideal for strict unattended read-only or CI roles.
  - `bypassPermissions`: skips interactive prompts and classifier prompts, but **`deny` rules, `ask` rules, and denying `PreToolUse` hooks still hold**.
- **Sandbox:** off by default (`sandbox.enabled: false`). When enabled on Linux, uses `bubblewrap` and `socat` for filesystem and network isolation. Since Claude Code v2.1.325+, `sandbox.autoAllowBashIfSandboxed` defaults to `false`; setting it to `true` auto-approves commands that stay inside the sandbox without disabling prompts for escapes.
- **MCP rules:** namespaced as `mcp__<server>__<tool>` or `mcp__<server>__*` in `permissions.allow`, `ask`, and `deny`, or via `--allowedTools` / `--disallowedTools`. Managed settings can enforce `allowedMcpServers` or `allowManagedMcpServersOnly`.
- **Hooks:** `PreToolUse` returns `hookSpecificOutput.permissionDecision` of `allow`, `deny`, `ask`, or `defer` and fires on every call across all modes. `PermissionRequest` fires only when a prompt would be shown, making it the clean integration point for external approval routers.

## OpenAI Codex CLI (`codex` 0.174.0)

### Verified CLI flags (`codex --help`, `codex exec --help`, `codex sandbox --help`, `codex execpolicy --help`)

- `-s, --sandbox <read-only|workspace-write|danger-full-access>`: sets OS-level filesystem and network isolation.
- `-a, --ask-for-approval <on-request|never>`: controls interactive prompting. Legacy `untrusted` is deprecated and can break startup.
- `--approve-for-me`: routes approval requests through automatic review (`approvals_reviewer = "auto_review"`) while keeping `sandbox_mode = "workspace-write"` and `approval_policy = "on-request"`. Cannot be combined with `--sandbox`.
- `--dangerously-bypass-approvals-and-sandbox` (hidden alias `--yolo`): **disables BOTH approval prompts AND OS sandboxing**.
- `--dangerously-bypass-hook-trust`: runs hooks without persisted hash approval in `~/.codex/config.toml`.
- `-p, --profile <name>`: layers `$CODEX_HOME/<name>.config.toml` onto base user config.
- `-c, --config <key=value>`: repeatable dotted TOML overrides for one session.
- `--add-dir <dir>`: adds extra writable roots alongside workspace.
- `--no-daemon`: required in Herdr so tool shells keep the pane's own environment and WalkyTalky identity.
- `codex execpolicy check --pretty --rules <file> -- <cmd>`: tests Starlark `.rules` files deterministically.
- `codex sandbox -P <profile>`: runs commands under a named permissions profile.

### Rule engine, sandbox, MCP, and hooks (`developers.openai.com/codex`, local binary)

- **Two orthogonal axes:** `sandbox_mode` enforces OS kernel limits; `approval_policy` controls prompts. `approval_policy` also supports a granular table (`[approval_policy.granular]`) for `sandbox_approval`, `rules`, `mcp_elicitations`, `request_permissions`, and `skill_approval`.
- **Important trap:** `codex --yolo` disables the OS sandbox completely, unlike `claude --dangerously-skip-permissions` with `sandbox.enabled = true`. And `codex -a never -s workspace-write` never prompts the user at all — it simply fails commands that need outside-workspace access.
- **`execpolicy` `.rules` files:** Starlark `prefix_rule(pattern=[...], decision="allow"|"prompt"|"forbidden", justification="...", match=[...], not_match=[...])` in `~/.codex/rules/default.rules` or `.codex/rules/`. Precedence is **`forbidden > prompt > allow`**. Built-in `match`/`not_match` assertions validate rules on load.
- **MCP governance:** MCP approvals are **separate** from shell `approval_policy`. Under `[mcp_servers.<id>]` in `config.toml`, Codex supports `enabled`, `required`, `enabled_tools` (allowlist), `disabled_tools` (denylist applied after allowlist), and `default_tools_approval_mode` (such as `auto` or `prompt`). Unsandboxed `stdio` MCP servers inherit the user's host permissions unless wrapped or restricted.
- **Hook trust:** `~/.codex/config.toml` pins SHA-256 `trusted_hash` and `trusted_content_hash` per hook entry, preventing silent repo-level hook tampering.

## Grok Build CLI (`grok` 1.0.100)

### Verified CLI flags (`grok --help`, `grok help`, `grok inspect`)

- `--permission-mode <default|acceptEdits|auto|dontAsk|bypassPermissions|plan>`: selects permission mode.
- `--always-approve`: auto-approves all tool executions.
- `--allow <RULE>` (aliases `--allowedTools`, `--allowed-tools`) and `--deny <RULE>` (alias `--disallowedTools`): declarative allow/deny rules.
- `--tools <TOOLS>` and `--disallowed-tools <TOOLS>`: controls which built-in tools are exposed at all.
- `--sandbox <PROFILE>` (or `enabled` / `disabled`; env `GROK_SANDBOX`): OS-level Landlock/Seatbelt sandbox, independent of permission mode.
- `--disable-web-search`: removes web search and fetch tools.
- `--add-dir <DIR>`: repeatable additional trusted directories.
- `grok inspect`: prints effective trust, loaded permissions, MCP servers, hooks, and config sources.

### Rule engine, sandbox, MCP, and hooks

- **Precedence:** `deny` always beats `allow`, `auto`, and `always-approve`/`bypassPermissions`. Hooks still run in `bypassPermissions`.
- **Config rules (`~/.grok/config.toml`):** `[permission]` supports structured rules (`action`, `tool`, `pattern`) covering shell (`bash`), file tools, and MCP tools (`MCPTool` with `server:tool` patterns).
- **Fail-closed unattended mode:** `--permission-mode dontAsk` silently denies any call not covered by an explicit `allow` rule instead of hanging on a prompt.
- **Current local hazard:** `~/.grok/config.toml` currently sets `[ui] permission_mode = "always-approve"` globally. Any Grok launch that omits `--permission-mode` (such as `agent-runs`'s `"prompt"` level, which passes no flag) silently inherits `always-approve` from user config!

## Cross-harness comparison matrix

| Capability | `agy` 1.5.25 | `claude` 2.1.337 | `codex` 0.174.0 | `grok` 1.0.100 |
| --- | --- | --- | --- | --- |
| Declarative rule precedence | `deny > ask > allow` | `deny > ask > allow` | `forbidden > prompt > allow` (`.rules`) | `deny > ask/default > allow` |
| Session-only config injection | `--settings <json\|file>` | `--settings <json\|file>` | `-p <profile>`, `-c k=v` | `--allow`, `--deny`, `--tools`, `--permission-mode` |
| OS sandbox flag/config | `--sandbox` (on in Default/Auto) | `sandbox.enabled` (`bwrap`/`socat`) | `-s read-only\|workspace-write` | `--sandbox <profile\|enabled>` (Landlock) |
| Fail-closed unattended mode | `PreToolUse` hook / `deny` + allowlist | `--permission-mode dontAsk` or `--restricted` | `-s read-only\|workspace-write -a never` | `--permission-mode dontAsk` |
| Classifier auto-approve mode | `--mode auto` | `--permission-mode auto` | `--approve-for-me` (`auto_review`) | `--permission-mode auto` |
| MCP per-tool allow/deny | `mcp(server/tool)`, `mcp(server/*)` | `mcp__server__tool`, `mcp__server__*` | `enabled_tools`, `disabled_tools`, `default_tools_approval_mode` | `MCPTool` rules (`server:tool`) |
| What "bypass" disables | Interactive prompts (and can auto-approve `BypassSandbox`); keeps `deny` and hooks | Interactive/classifier prompts; keeps `deny`, `ask`, `PreToolUse` hooks, and sandbox if enabled | **Both prompts AND OS sandbox** (`--yolo`) | Interactive prompts; keeps `deny`, hooks, and `--sandbox` if enabled |
| Read-only built-in restriction | `--mode plan` + `--settings` `deny` | `--restricted` or `--tools Read,Glob,Grep` | `-s read-only` | `--permission-mode plan` + `--sandbox read-only` + `--disallowed-tools` |
