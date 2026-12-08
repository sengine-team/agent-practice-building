---
kind: research
status: active
last_verified: 2026-12-07
---

# Defense in depth and the ongoing permissions lifecycle

No single mechanism can enforce agent permissions safely on a developer workstation. OS sandboxes do not understand git module boundaries, declarative allowlists cannot parse every shell trick, and `PreToolUse` hooks in `agent-runs` fail open on error. Safe unattended autonomy comes from composing five independent layers and managing rule changes through an explicit lifecycle.

## Five-layer defense-in-depth architecture

```text
Layer 1: OS / Worktree Sandbox     (kernel boundary: filesystem roots, read-only vs worktree-write, network)
Layer 2: Harness Policy Rules      (declarative Allow / Ask / Deny, MCP allowlists, tool removal, session --settings)
Layer 3: Factory PreToolUse Hooks  (agent-runs: role/mode gate, module scope gate, store protection, audit log)
Layer 4: Human Escalation          (oversee-runs single inbox, pkexec-queued + remote-approval YubiKey touch)
Layer 5: Audit & Nightly Review    (events.jsonl denial/allow telemetry, knowledge-nightly-review, periodic pruning)
```

### Layer 1: OS and worktree sandboxing (non-negotiable floor)

- Every unattended worker runs inside an OS sandbox (`agy --sandbox`, `claude` `sandbox.enabled: true`, `codex -s read-only|workspace-write`, `grok --sandbox <profile>`).
- Read-only roles (`consult`, `review`, `research`, `oversee`) run with a read-only filesystem sandbox so even a shell command cannot mutate the repo or `$HOME`.
- Writable `build` workers get `workspace-write` scoped strictly to their git worktree plus the configured scratch dir and `/tmp`, with outbound network off by default.
- A git worktree alone is **not** isolation; it must be paired with the OS sandbox so processes cannot write `~/.ssh`, `~/.bashrc`, `~/.claude`, `~/.codex`, `~/.grok`, or sibling repos.

### Layer 2: Harness declarative Allow / Ask / Deny and session profiles

- Each harness enforces `deny > ask > allow` before executing tools (or `forbidden > prompt > allow` in Codex `.rules`).
- Safe routine reads — including M0 MCP tools (`agent-practice-docs` read tools, `knowledge_search`/`index`/`show`) and read-only CLI tools (`git status/diff/log/show`, `rg`, `just check`, `pytest`, `agent-runs status`, `collie walky who/inbox`) — are pre-approved in Layer 2 so `auto` mode stops nagging on routine work.
- Hard `deny` rules block dangerous classes even if a session ever runs in `bypass` or `auto`:
  - Reading or copying secrets (`~/.ssh/id_*`, `~/.aws`, `~/.gnupg`, `.env*`, credential stores).
  - Editing harness configs, hooks, or `agent-runs` state (`~/.claude/settings.json`, `~/.codex/config.toml`, `~/.grok/config.toml`, `~/.gemini/antigravity-cli/settings.json`, `~/.config/agent-runs/`, `~/.local/state/agent-runs/`).
  - Destructive commands (`rm -rf /`, `rm -rf ~`, `git push --force`, `git reset --hard` outside owned worktree, `sudo`, `docker rmi` without check).
  - Broad filesystem walks (`find /`, `du /`, `rg ... /` without `-xdev` / `--one-file-system`, touching `/run/media/` or `~/B2`).
- `agent-runs` injects role-scoped policies at spawn time via session-only mechanisms (`agy --settings`, `claude --settings` / `--tools`, `codex -p <profile>` / `-c`, `grok --permission-mode` / `--allow` / `--deny` / `--sandbox`) without modifying the user's persistent config.

### Layer 3: Factory `PreToolUse` hooks (`agent-runs`)

`agent-runs` hooks enforce what harnesses cannot know:

- Which unit and `agent-practice-sprawl.toml` modules a worker currently holds a live lease on (`scope_gate`).
- Whether the run is approved, draining, paused, or past its deadline (`plan_step`, `drain_reply`, `decide.py`).
- Role-bound mode restrictions (`mode_gate`): must be hardened to run **even when `run.units_repo is None`** (covering `oversee`, plain declared runs, and unbound roles), to block `git push` in `build` mode too, and to block mutating shell patterns in read-only modes instead of only `git commit` and structured file writes.
- Every hook denial and every escalated permission need logs a structured event to `events.jsonl` with origin, tool, role, and reason.

### Layer 4: Human escalation (`oversee-runs` and `remote-approval`)

- **During unattended runs:** workers never interrupt the owner directly and never hang indefinitely on a forgotten TUI prompt. When a sandboxed or `dontAsk` worker hits a denied action it genuinely needs, it logs a structured blocker via `agent-runs need "<tool/command + why>"` and stops or moves on.
- **`route` and `oversee-runs`:** aggregate blockers into the single owner inbox and present **one prioritized decision at a time** (with project, run title, exact action requested, irreversibility, and whether to grant once or promote).
- **Root and host privilege escalation:** always goes through `pkexec-queued` and `/mnt/work/projects/remote-approval` (`approve-pam` + `auth-cards` + physical YubiKey touch on a trusted seat). No agent flag or WalkyTalky message can bypass this.
- **Future optional bridge:** Claude Code's `PermissionRequest` hook and `agy`'s `PreToolUse` `force_ask` could later forward high-irreversibility requests to `auth-cards` / `oversee-runs` for out-of-band phone or desktop approval, reusing the same verified approval model rather than falling back to `bypass`.

### Layer 5: Audit and nightly review

- Log permission denials, sandbox escapes, and one-off overrides in `events.jsonl`.
- Extend `knowledge-nightly-review` (which already audits `knowledge/inbox/` approvals at 23:30) or add a weekly check to review new allowlist additions, spot overly broad rules, and flag unused or over-permissive rules for pruning.

## What stays strictly human-approved (never default-bypassed, never delegated via WalkyTalky)

These actions are permanently outside automatic approval and can never be authorized by another agent or a WalkyTalky message:

1. **Root / system privilege escalation:** `pkexec`, `pkexec-queued`, `sudo`, systemd system units, `/etc/` writes, package installs on the host OS.
2. **Remote git mutations:** `git push`, force-push, tag push, branch deletion on remotes, changing git remotes, publishing packages or releases.
3. **Secrets, credentials, and private personal stores:** reading/writing SSH keys, API tokens, keychains, `~/obsidian/vault` writes, password managers, `~/.config/remote-approval/seat.toml`, `/etc/remote-approval/target.toml`.
4. **External communication and personal-data egress:** sending email (`outlook`), posting to GitHub issues/PRs/APIs, sending personal identifiers to external APIs, authenticated browser actions (`browser-driver`).
5. **Control-plane self-modification:** editing harness permission configs (`settings.json`, `config.toml`, `.rules`), installing or trusting new hooks/plugins/MCP servers, changing `agent-runs` config or state, or running `knowledge_propose` unattended (since `knowledge-auto-approve` applies proposals in 5 minutes).
6. **Irreversibility 4–5 operations:** destructive deletes outside a disposable worktree, database drops, hardware/firmware changes, reboots, and `docker rmi` of images used by scheduled jobs.

## The ongoing permissions lifecycle

A permission should earn permanence by passing through four explicit stages instead of jumping straight to `bypass`:

```text
1. Hit / Request  ──►  2. One-off Grant  ──►  3. Repo / Role Policy  ──►  4. Machine Baseline  ──►  5. Review & Revoke
   (blocked in          (interactive yes       (checked into repo or       (machine-configuration-    (quarterly / nightly
    sandbox/ask          or explicit            agent-runs role profile     omarchy-main +             audit, prune unused
    or logged via        --permissions          with tests/rationale)       shared-devtools +          or overly broad
    agent-runs need)     override for 1 run)                                knowledge proposal)        rules)
```

### Stage 1: Request and classify

- Interactive session hits an `ask` prompt, or an unattended worker hits a denial and calls `agent-runs need`.
- Classify the action by:
  - **Target:** built-in tool, shell command prefix, filesystem path, or `mcp(server/tool)`.
  - **Risk class:** M0–M3 / irreversibility `0..5`.
  - **Scope:** one command in one repo, one `agent-runs` role across repos, or all sessions on the machine.

### Stage 2: One-off grant (no persistent drift)

- For rare or rev 3+ actions, approve once in the TUI or pass a one-run override (`--permissions`, `--add-dir`, or a one-off `consult` ruling).
- Never click "Always Allow" for broad patterns like `Bash(*)` or `mcp(agent-practice-docs/*)` — one accidental wildcard silently disables future prompts across sessions.

### Stage 3: Promote to repo or role policy

- When the same safe M0/M1 tool or build command blocks across two or more sessions:
  - **Repo-specific build/test commands** go in the repo's project config (`.claude/settings.json`, `.codex/rules/`, or project profile) and are committed in git with a one-line comment explaining why.
  - **Role-specific permissions** (such as `route` running `agent-runs tick` and `collie walky`) go into versioned role profiles in `agent-practice-runs` (generated into `--settings` / `-p` / `--allow` at spawn time) with unit tests verifying both allowed and forbidden commands (using `codex execpolicy check` for `.rules`).

### Stage 4: Promote to machine baseline

- Safe cross-project defaults (such as M0 read-only MCP allowlists for `agent-practice-docs` and `knowledge`, and universal `deny` rules for secrets, `/run/media`, `~/B2`, and `rm -rf`) belong in `/mnt/work/projects/machine-configuration-omarchy-main` (and `/mnt/work/projects/shared-devtools` for container/shell parity), installed reproducibly with `--check` parity just like `install-agent-instructions.sh` and `install-agent-plugins.sh`.
- Any change to agent rules or standing policy goes through `knowledge-remember propose` with failure, cause, risk, and test cases.

### Stage 5: Audit, review, and revoke

- **Trigger for immediate revocation:** any security incident, unexpected write outside scope, new mutating tool added to an allowlisted MCP server, or harness update that changes flag semantics (for example Claude Code v2.1.325 changing `autoAllowBashIfSandboxed` default to `false`).
- **Routine hygiene:** check `events.jsonl` permission denials and `grok inspect` / `codex execpolicy check` / `claude auto-mode config` during monthly or milestone maintenance. Remove rules for retired tools, retired MCP servers, or temporary one-off directories (for example the ~100 stale `/tmp` and old trial entries currently accumulated in `~/.codex/config.toml`).
- **Rollout discipline:** follow `agent-runs`'s own rule — test new deny/restrict policies in observe or single-run mode first, confirm zero false-positive stalls on real runs, then make them default.
