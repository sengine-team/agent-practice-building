# F6: growth-checks' Stop hook, live on Codex and Grok

**growth-checks' Stop hook logic and replies work on both Codex and Grok. Each host honoured the hook's `{"decision": "block", "reason": ...}` reply: it showed the reason and kept the turn going. Each also showed the non-blocking summary message. This is the first time a Stop block has been verified on Grok. A wrapper ran the hook, so the plugin's shipped hook manifests were not exercised (see "Limits of this test").**

Verdict: ready on logic and replies for both hosts. Lane A has three open items:

- the block-memory fix, on both hosts;
- a test of the shipped wiring, on both hosts;
- what the hook does on Grok's shutdown Stop.

Whether Codex fires a Stop at exit was not tested.

The test ran on 2026-11-23 for follow-up F6 (decision 18). It used the growth-checks plugin from agent-plugins branch `agent-runs`, which includes growth-checks `7476305`, merged as `0f4f26f`. The versions were Codex v0.171.0 with GPT-6.2-Sol (`pane-codex.txt`), and Grok Build 1.0.92 with Grok 4.7 (`grok-screen-captures.txt`). Grok ran with `permissionMode: bypassPermissions`, as its Stop events show.

## How the test was set up

- **Repo.** `/mnt/scratch/agent-runs-probe/f6/repo` is a small Python app with one module, `core`. Its `growth.toml` is in enforce mode, with a `[[rejected]]` entry `legacy-shim` for `src/app/legacy/**`. The baseline was committed, and `check` gave 0 fails and 1 warning (`no-charter core`). With the rejected file present, the check gave 1 fail and 2 warnings. The second warning is `graph-coverage`, because the new `src/app/legacy/` folder had no `__init__.py`.
- **Opt-in.** The untracked marker `.claude/growth-checks-gate.local`.
- **Hooks.**
  - Codex used a project-level `.codex/hooks.json` with one Stop hook.
  - Grok used a temporary global hook, `~/.grok/hooks/f6-growth-checks-probe.json`. The owner approved letting it return the real reply, including a block, inside the scratch repo only.
  - Both called one wrapper. Outside `/mnt/scratch/agent-runs-probe/f6` the wrapper returns nothing and exits 0. Inside it, the wrapper logs each Stop event and reply. It then runs the plugin's `hooks/common/stop_hook.py` with the host name and a scratch state folder.
- **Sessions.** Each host ran interactively in its own herdr tab, opened without focus. I typed the owner's prompts.

## What each host did in the four checks

| Check | Codex | Grok |
|---|---|---|
| 1. The agent creates a rejected file and finishes | blocked once: "Blocked by hook" with the reason; the turn continued | blocked once: "Stop blocked by global/f6-growth-checks-probe, continuing:" with the reason; the turn continued |
| What the agent did next | asked the owner whether to override the rejection; its next Stop got "1 fail still unresolved after one block" | read the report, removed the file, and its next Stop got the summary "0 fail, 1 warn" |
| 2. The file kept on purpose | (seen in check 1) | the hook replied "1 fail still unresolved after one block"; there was no second block |
| 3. The file removed | summary "0 fail, 1 warn" shown under the turn | the same summary |
| 4. A turn that changes nothing | no reply (the tree was unchanged) | no reply |

Every reply above is in the wrapper's log, `logs/stop-hook.log`. Each entry has the time, the host, the Stop event as the host sent it, and the hook's output. Codex's screen is in `logs/pane-codex.txt`.

Grok's pane keeps only recent turns. Its screen for check 1 is in `logs/grok-screen-captures.txt`, copied from a pane read taken during the run. That screen includes the block banner, the agent exploring `reports.jsonl` and the summary message. Grok's display of the "unresolved" message was not captured.

## What the test found

- **Grok honours a Stop block.** A reply of `{"decision": "block", "reason": ...}` kept the turn going with the reason shown. This settles a question left open in the agent-runs proof (`agent-runs-proof.md`). There, agent-runs gives Grok `continue: false` at the end of a turn because Grok's block was unverified. Lane B can now extend agent-runs' block-once fix to Grok.
- **Grok's Stop event fields.** Grok sends the event name in lowercase, `hookEventName: "stop"`. It carries most fields in both camelCase and snake_case: `sessionId` and `session_id`, `transcriptPath` and `transcript_path`, `hookEventName` and `hook_event_name`, `lastAssistantMessage`, `permissionMode` and `stopHookActive` with their snake_case twins. It also sends `cwd`, `workspaceRoot`, `timestamp`, `promptId`, `backgroundTasks`, `sessionCrons` and `reason`. At the end of a turn, `reason` is `end_turn`.
- **Grok also fires Stop at shutdown.** When I closed the tab, Grok sent a Stop event with `reason: "shutdown"` (log line 19, 19:46:44). The hook does not read `reason`. It returned nothing only because the tree was unchanged. With a changed tree in enforce mode, it would run the check and could return a block to a session that is exiting. Lane A should skip `reason == "shutdown"` or test what Grok does with a block at shutdown.
- **Codex behaves as the earlier probe found.** It honours the same block reply and shows `systemMessage` under the turn. Its Stop event carries `session_id`, `turn_id`, `transcript_path` and `cwd`.
- **A tree's block is remembered after the check passes.** In check 2 on Grok, the agent recreated the same file with the same content. The tree hash, `e8b18ce1`, matched the tree blocked in check 1 (`reports.jsonl` rows 4 and 6). `state.json` still holds that block entry, so the hook sent only the "unresolved" message. Only Grok showed this case. Codex's "unresolved" came in the same turn as its block. The effect is that putting back a change identical to one already blocked gets a message, not a block. Fix for lane A: clear `state.blocks` when a check passes, or at least drop the entry for a tree once a different, passing tree is seen.
- **First use of a folder needs the owner.** Codex asked to trust the folder and then the new Stop hook. Grok asked to trust the folder. Both trust decisions were removed afterwards.

## Limits of this test

- **The shipped hook wiring was not run.** Both hosts called a hand-made wrapper, `f6/bin/hook`, which sets `GROWTH_CHECKS_HOOK_HOST` and runs `hooks/common/stop_hook.py`. Codex used a hand-written project `.codex/hooks.json`, and Grok used a temporary global hook file. The plugin's own `hooks/codex/hooks.json`, its Grok manifest and the Grok installer (F5) were not exercised. So this test covers the hook's logic, its replies and how each host treats them. A short follow-up by lane A, installing the plugin's manifests into a scratch home, would cover the wiring.
- One run per check, per host.

## What was removed and what was kept

- **Removed:**
  - the herdr workspace I created, with both tabs;
  - the Grok hook `~/.grok/hooks/f6-growth-checks-probe.json`, confirmed absent;
  - the F6 entries in `~/.codex/config.toml`, the project trust and the Stop-hook trust;
  - the F6 folder in `~/.grok/trusted_folders.toml`.
- **Kept, under `/mnt/scratch/agent-runs-probe/f6/`:**
  - the repo;
  - the wrapper;
  - `logs/`, with the hook log, both pane transcripts, the Grok screen captures, the hook's state and reports, and backups of the two config files from before the removal.
