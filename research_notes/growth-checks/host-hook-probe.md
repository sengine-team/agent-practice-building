# How Claude, Codex and Grok hooks behave for agent-runs

Probed on 2026-11-23 for plan 2, Task 1, in the scratch repo `/mnt/scratch/agent-runs-probe/repo`. Versions: Claude Code with Sonnet 5.5, Codex with GPT-6.2-Sol, and Grok Build 1.0.92. Each host ran interactively in its own herdr tab, and Claude also ran twice in print mode. A logging hook appended every hook's stdin to a JSON-lines file. The raw logs are `/mnt/scratch/agent-runs-probe/*.jsonl`. The fixtures cut from them are in `/mnt/work/projects/agent-plugins/.worktrees/agent-runs/marketplace/plugins/agent-runs/tests/fixtures/`, committed on branch `agent-runs` as 483301b. Each fixture's file name says the host, the event and the case.

Two kinds of evidence appear below. **Logged** means the hook payload shows it. **Screen** means it was read from the agent's terminal through herdr, because the probe hook logged its input but not the reply it printed.

## How to tell an owner prompt on each host

No host marks typed input with a field. The rules below therefore list the shapes that count as owner prompts. Anything else counts as not an owner prompt.

- **Claude.** A UserPromptSubmit is an owner prompt only when all of these hold:
  - The prompt does not start with `<` or `[`. Every system-made prompt seen started with one of them. All logged:
    - `<agent-message from=` marks a subagent's hand-back.
    - `<task-notification>` marks a Monitor or background task finishing.
    - `[walky-talky wt_` marks a WalkyTalky message.
  - The prompt does not start with `/loop`.
  - The prompt is not equal to a `prompt` listed in `session_crons` on the session's last Stop. A ScheduleWakeup wake arrives with the same text as the `/loop` prompt, and no field tells it apart from typed text. Logged.
- **Codex.** Neither a typed `/goal` nor a goal continuation fires UserPromptSubmit. Logged. A continuation is therefore a new `turn_id` whose tool calls come after a Stop with no UserPromptSubmit in between. Apply this only to events without `agent_id`, because subagent events also have their own `turn_id` and no UserPromptSubmit. A UserPromptSubmit is an owner prompt when it does not start with `<` or `[`. That prefix rule is carried over from Claude. WalkyTalky, `/loop` and cron prompts were not probed on Codex.
- **Grok.** A UserPromptSubmit that carries `subagentType` is a subagent's first prompt. Logged. Otherwise apply the same prefix rule as Codex. WalkyTalky, `/loop`, cron and goals were not probed on Grok.

## Facts that hold on all three hosts

- **The hook sees the agent's environment.** `PROBE_ENV=1`, exported in the shell before the agent started, reached every hook on all three hosts. Logged. A variable can't be added to a session that is already running, so `AGENT_RUNS_RUN_ID` binds only sessions launched with it already exported. It cannot bind the session that runs `agent-runs start` partway through.
- **A Stop reply of `{"continue": false, "stopReason": "..."}` stops the turn.** Screen: Claude showed "Stop hook stopped Claude" with the reason, Codex showed "Hook stopped" with the reason, and Grok showed "Agent stopped by global/agent-runs-probe" with the reason.
- **A PreToolUse deny reaches the model.** The model quoted the deny reason in its final message on every host. Logged in each Stop's `last_assistant_message`.

## Where the hosts differ

- **A Stop reply did not end a Codex goal.** In the run logged as `codex-4.jsonl`, the probe printed `continue:false` on the goal's first Stop and then deleted its reply file. The goal still ran two more turns and marked itself complete. The turns are logged. What happened to the reply comes from the probe procedure, not from a log. A design implication, not yet tested: to pause a Codex goal, the hook has to deny tool calls on every continuation turn.
- **A Claude session woke again after a Stop.** A Monitor that finished after the turn ended started a new turn with a `<task-notification>` prompt. Logged. A design implication, not yet tested: a paused run must keep denying tools on such turns.
- **Failed commands look different on each host:**
  - Claude sends no PostToolUse for a failed Bash call. When PostToolUseFailure is registered, it sends that instead, with the output in `error`, for example `"Exit code 2\nls: cannot access ..."`. Logged for an exit-2 command. An earlier exit-1 command, run before PostToolUseFailure was registered, produced no event at all. The cause is not logged. The plugin must register PostToolUseFailure.
  - Codex sends PostToolUse with `tool_response` set to stdout only, with no exit code. Logged. A passing and a failing gate run can only be told apart from the output text.
  - Grok sends PostToolUse with `tool_response.exit_code` and `tool_response.output_for_prompt`. Logged.
- **Subagent events reach the parent differently:**
  - On Claude and Codex, a subagent's tool events carry the parent's `session_id`, plus `agent_id` and `agent_type`. Logged.
  - On Grok, a subagent has its own `session_id`. The parent's SubagentStart carries `subagentId`, which is the child's session id. The parent's PostToolUse for `spawn_subagent` carries `tool_response.subagent_id` too. Logged. The hook must record that child-to-parent link.
- **Grok tool events carry no turn id.** `promptId` appears only on UserPromptSubmit, Stop and SubagentStop. Logged. The adapter has to carry the turn over from the last UserPromptSubmit.
- **Grok sends Stop for two reasons.** `reason` is `end_turn` at the end of a turn and `shutdown` when the session exits. Logged. A shutdown Stop is not a turn end.
- **Stop hooks made no tool events on Claude.** The screen showed "Ran 8 stop hooks", from the installed writing-* plugins. No PostToolUse for a Stop-hook subprocess appeared. The only PostToolUse after a Stop was a subagent's own tool call. The logs do not show whether any Stop hook ran a gate. This supports, but does not prove, that only the agent's own gate runs reach PostToolUse. Codex and Grok were not checked.
- **Claude print mode differs mainly in environment variables.** `claude -p` sets `CLAUDE_CODE_ENTRYPOINT=sdk-cli` and `CLAUDE_CODE_SESSION_ATTENDED=0`. Interactive sessions set `cli` and `1`. `CLAUDE_CODE_CHILD_SESSION` is `1` in both, probably because the probes were launched from inside another Claude session. Logged. The payloads differ only a little: print mode has no `scratchpad_dir`, and its `permission_mode` was `default` against `auto` interactively.

## The deny and Stop replies that worked

| Host | Deny on PreToolUse | Stop |
|---|---|---|
| Claude | `{"hookSpecificOutput": {"hookEventName": "PreToolUse", "permissionDecision": "deny", "permissionDecisionReason": "<reason>"}}` | `{"continue": false, "stopReason": "<reason>"}` |
| Codex | the same as Claude | the same as Claude; it did not end a goal |
| Grok | `{"decision": "deny", "reason": "<reason>"}` | `{"continue": false, "stopReason": "<reason>"}` |

## Fields per host

| | Claude | Codex | Grok |
|---|---|---|---|
| Session id | `session_id` | `session_id`; logged equal to `goal.threadId` in the `update_goal` PostToolUse, and a sqlite query on the screen showed it equals `thread_goals.thread_id` in `~/.codex/goals_1.sqlite` | `session_id`, also `sessionId` |
| Turn | `prompt_id`, on every event after SessionStart | `turn_id`, on every event after SessionStart, new for each continuation turn | `promptId`, only on UserPromptSubmit, Stop and SubagentStop |
| Shell tool | `Bash`, input `command` | `Bash`, input `command` | `run_terminal_command`, input `command` |
| Read tool | `Read`, input `file_path`; response `file.numLines`, `file.totalLines` | no read tool was exercised; under a prompt that asked for `cat`, reads went through `Bash` | `read_file`, input `target_file`; response `FileContent.total_lines`, `offset` |
| Write tool | `Write` | `apply_patch`, taken from writing-python's matcher, not probed | `write`, input `file_path` |
| Subagent spawn | `Agent`, input `subagent_type` | `collaborationspawn_agent`, input `task_name` | `spawn_subagent`, input `description`, `prompt` |
| Subagent marker on its events | `agent_id`, `agent_type` | `agent_id`, `agent_type` | its own `session_id`, `subagentType` |
| Tool output | `tool_response`; for Bash, `stdout` and `stderr` | `tool_response`, stdout as a string | `tool_response.output_for_prompt`, `exit_code` |
| Failed tool | PostToolUseFailure with `error` | PostToolUse, no exit code | PostToolUse with `exit_code` |
| Loop markers | `ScheduleWakeup` (input `delaySeconds` and `prompt`, or `stop: true`), `Monitor`, and `session_crons` on Stop | a goal row in `thread_goals`, and the `update_goal` tool | `sessionCrons` on Stop; not probed further |
| Stop fields | `last_assistant_message`, `stop_hook_active`, `background_tasks`, `session_crons` | `last_assistant_message`, `stop_hook_active`, `turn_id` | `reason`, `last_assistant_message`, `sessionCrons`, `backgroundTasks` |

## What the probes did not cover

- A headless `claude -p --permission-mode bypassPermissions` probe was refused by Claude Code's auto-mode classifier. The interactive probes replaced it.
- Claude `Read` with `offset` and `limit` was not exercised.
- The probes trusted the scratch folder and its hooks in Claude and Codex. Those trust records stay in each host's own state.
- The probe hook files have been removed, and so has `~/.grok/hooks/agent-runs-probe.json`.
