---
kind: research
status: active
last_verified: 2026-12-07
---

# Audit of local repos and agent-practice-runs commit 6c0d445

Reviewing `/mnt/work/projects/agent-practice-runs` at commit `6c0d445` alongside `scope_gate.py`, `mode_gate.py`, `hook.py`, `machine-configuration-omarchy-main`, `shared-devtools`, and `remote-approval` shows why the owner was right to pause `6c0d445` before installing or pushing it.

Commit `6c0d445` assumes that `agent-runs` `PreToolUse` hooks (`scope_gate` and `mode_gate`) protect the machine while every host runs in `bypass` mode. The code shows they do not.

## What commit `6c0d445` changed

Commit `6c0d445` (`feat(permissions): add role-based [permissions] policy and host CLI permission flags`, 2026-12-07) added:

1. `plugin/scripts/agent_runs/permissions.py`:
   - Defines `PermissionLevel = Literal["prompt", "accept-edits", "auto", "bypass"]`.
   - Defaults `PermissionPolicy.default = "bypass"` and `high_irreversibility = "auto"` (applied when `irreversibility >= 3`).
   - Maps roles `oversee`, `route`, `plan`, `consult`, `research`, `intake`, `build`, and `review`.
2. `plugin/scripts/agent_runs/herdr_launch.py`:
   - Sets `DEFAULT_PERMISSIONS = "bypass"`.
   - Maps each `(kind, level)` to host flags:
     - `agy`: `accept-edits` -> `--mode accept-edits`; `auto` -> `--mode auto`; `bypass` -> `--dangerously-skip-permissions`.
     - `claude`: `accept-edits` -> `--permission-mode acceptEdits`; `auto` -> `--permission-mode auto`; `bypass` -> `--dangerously-skip-permissions`.
     - `codex`: `accept-edits` -> `--ask-for-approval on-request --sandbox workspace-write`; `auto` -> `--ask-for-approval never --sandbox workspace-write`; `bypass` -> `--yolo`.
     - `grok`: `accept-edits` -> `--permission-mode acceptEdits`; `auto` -> `--permission-mode auto`; `bypass` -> `--always-approve`.
     - `prompt`: passes **no permission flags** on any host.
3. Call sites: `oversee.py`, `route_spawn.py`, `spawn.py`, `cli_parallel.py`, and `dispatch.py` wire `--permissions` and `config.load_config().permissions.for_role(...)`.

## Eight concrete gaps verified in local code

### 1. Bypass is the default for every role, including read-only and oversight roles

In `permissions.py` lines 40 and 66, `default = "bypass"` applies to `oversee`, `route`, `consult`, `review`, `research`, `intake`, `plan`, and `build`. A read-only `review` or `consult` pane, and the cross-project `oversee-runs` session running in `/mnt/work/projects`, all receive full host bypass flags unless the user manually writes overrides in `~/.config/agent-runs/config.toml`.

### 2. `scope_gate` and `mode_gate` do not run at all when `run.units_repo` is `None`

In `hook.py` line 686:

```python
if run is None or run.units_repo is None or run.status == "ended":
    return ""
```

And in `scope_gate.py` lines 194 and 699, and `mode_gate.py` line 78, all checks exit early when `run.units_repo is None`.

Consequence: `oversee-runs` (never bound to a run), any plain declared run started without `--plan` (including this research run `r-20261207-2153-c32a`), and any interactive session receive **zero** `scope_gate` or `mode_gate` enforcement. Running them with `bypass` removes the only active guardrail.

### 3. `mode_gate` does not restrict shell writes, destructive commands, `build`, or `oversee`

In `mode_gate.py` lines 60-67 and 96-100:

- Line 98 returns `""` immediately for `mode is None` (which includes `oversee`) and `mode == "build"`. That means `build` workers are not even blocked from `git push` by `mode_gate`.
- `_shell_deny` checks only `_PUSH` (`git ... push`) and `is_read_only_mode(mode) and commits(call.command)`. It does not inspect shell redirects (`>`), `rm`, `sed -i`, `python -c`, `curl`, `pkexec`, `vault`, `knowledge-remember`, `ssh`, or edits to `~/.claude` / `~/.codex` / `~/.grok`.
- `_write_deny` checks only structured file-write tools (`write_paths(call)`). In a read-only `consult`, `review`, or `research` pane launched with `bypass`, any shell write passes `mode_gate` unchallenged.

### 4. `scope_gate` is a worktree coordination lock, not a host security boundary

In `scope_gate.py` lines 581-585:

```python
for target in _written(call, scope.run.report):
    if not target.is_relative_to(scope.tree):
        if _same_repo(target, repo):
            return _deny(call, _scope_text(scope.unit))
        continue
```

Writes to another repository, `~/.bashrc`, `~/.ssh`, `~/.config/agent-runs/config.toml`, or `/tmp` hit `continue` and are allowed. Moreover, `scope_gate` checks shell side effects **after** execution (`PostToolUse` via `git diff` against `mine.base`) and explicitly never fails closed on module-map errors (`scope_gate.py` line 534: `# hooks never fail closed (ruling R2)`). That is appropriate for intra-repo coordination, not as the sole safety layer under host-wide `bypass`.

### 5. `herdr_launch.py` turns off Codex's OS sandbox on `bypass` and disables human prompts on `high_irreversibility`

- `("codex", "bypass")` sends `--yolo`, which is `--dangerously-bypass-approvals-and-sandbox`. It drops both approvals and the Linux workspace sandbox.
- `("codex", "auto")` sends `--ask-for-approval never --sandbox workspace-write`. Combined with `high_irreversibility = "auto"`, a `rev >= 3` Codex unit **still runs with `--ask-for-approval never`** instead of `--approve-for-me` or `--ask-for-approval on-request`.
- `("agy", "bypass")` sends `--dangerously-skip-permissions` with neither `--sandbox` nor `--settings`, losing `agy`'s per-session declarative policy capability.

### 6. `"prompt"` passes no flags, so user config overrides silently defeat it

In `herdr_launch.py` line 143:

```python
if permissions == "prompt" or _has_explicit_perm(extra_args):
    return []
```

Because `~/.grok/config.toml` sets `[ui] permission_mode = "always-approve"`, requesting `--permissions prompt` on a Grok pane passes no `--permission-mode default` flag and silently launches Grok in `always-approve` mode. Similarly, if a user sets `permissions.defaultMode = "bypassPermissions"` in `~/.claude/settings.json` or `approval_policy = "never"` in `~/.codex/config.toml`, `"prompt"` fails to restore prompting.

### 7. Local MCP servers expose zero `ToolAnnotations`, causing needless `auto` prompts

Inspected directly:

- `/mnt/work/projects/agent-practice-docs/src/agent_practice_docs/interfaces/mcp/` (`document_tools.py`, `writing_tools.py`, `lifecycle_tools.py`, `handoff_tools.py`, `daemon_tools.py`, `memory_tools.py`): all 36 tools use bare `@mcp.tool()` with no `annotations` (`readOnlyHint`, `destructiveHint`, `idempotentHint`, `openWorldHint`).
- `/mnt/work/projects/agent-practice-shared-knowledge/knowledge-mcp/knowledge_mcp/tools.py`: all 5 tools return `{"name": ..., "description": ..., "inputSchema": ...}` with no `annotations`.

Under the MCP specification, omitted annotations default to `readOnlyHint: false`, `destructiveHint: true`, `openWorldHint: true`. Harnesses therefore treat `agent_practice_docs_search` and `knowledge_search` as destructive mutations until explicitly allowlisted.

### 8. `machine-configuration-omarchy-main` and `shared-devtools` have no unified permission baseline

- `/mnt/work/projects/machine-configuration-omarchy-main/agents/plugins.json` manages plugins for `claude`, `codex`, and `grok`, not `agy`, and manages no permission baseline files (`settings.json` permissions block, `~/.codex/rules/default.rules`, `~/.grok/config.toml` rules, or `~/.gemini/antigravity-cli/settings.json` guidance).
- `/mnt/work/projects/agent-practice-runs/plugin/hooks.json` registers `agy` hooks correctly (`AGENT_RUNS_HOOK_HOST=agy`), while `plugin/hooks/hooks.json`, `plugin/hooks/codex/hooks.json`, and `plugin/hooks/grok/agent-runs-gate.json` cover the other three harnesses. All four exit 0 on error (`|| true` or try/except fail-open in `hook.py`), which is fine for liveness rules but too weak as a standalone security boundary.

## Existing local strength: `remote-approval` and `pkexec-queued`

`/mnt/work/projects/remote-approval` already implements the gold-standard human boundary for root actions on this fleet:

- Root commands go through `pkexec-queued` (serialized so polkit never drops concurrent dialogs).
- `approve-pam` verifies a physical FIDO2 security-key signature from a trusted seat listed in root-owned `/etc/remote-approval/target.toml`.
- `~/.config/remote-approval/seat.toml` explicitly separates `purposes = ["approval"]` from `purposes = ["login"]` and pins per-host login targets.
- `auth-cards` displays the command and security key on the seat so the owner verifies what they touch.

This separation — routine local work automated inside tight boundaries, irreversible privilege escalation gated by out-of-band human confirmation — is the right template for the entire agent permissions stack.
