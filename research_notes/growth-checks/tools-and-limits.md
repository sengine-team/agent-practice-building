# Tools and limits for catching code growth and runaway agent sessions

Researched on 2026-11-23 by six subagents: three web searches (Python and TypeScript tools; Rust, C++, QML and Bash tools; architecture drift and ratchets), one hooks search, and surveys of `/mnt/work/projects/agent-plugins` and `/mnt/work/projects/shared-devtools`. Release dates were read from PyPI, npm, crates.io and GitHub on that day. The tools were not run at this stage; [baseline.md](baseline.md) records measured runs.

## Why this was researched

Two repos grew without anyone noticing.

- `omarchy-auth-prompts` reached 392k lines. About 300k of them were a remote broker that went past its goal, and about 22k were an upgrader the owner had rejected. The local `pkexec-queued` path depended on the broker. Its Codex sessions spawned 1,173 subagents (581 of them reviewers), reran gates 11,986 times and ran `/goal` for 31 hours without the owner.
- `book-workbench` had 162 imports between domains and an 8,000-line React component. Its live preview hashed a 744 MiB title folder on every request. Its scratch tree reached 90 GiB, with no cleanup.

## No single tool covers every language

| Language | Function complexity and size | Duplication | Boundaries and dead code |
|---|---|---|---|
| Python | complexipy (cognitive), ruff C901 and PLR09xx | jscpd | import-linter, vulture, deptry |
| TypeScript and TSX | ESLint `complexity`, `max-lines`, `max-depth`, sonarjs `cognitive-complexity` | jscpd | dependency-cruiser, knip |
| Rust | clippy `cognitive_complexity` (restriction), `too_many_lines` (pedantic) | jscpd | cargo-shear, `cargo modules dependencies --acyclic` |
| C++ | clang-tidy `readability-function-cognitive-complexity`, `readability-function-size` | jscpd | none found |
| QML | size only, through scc | jscpd untested (`--formats-exts`) | none |
| Bash | shellcheck for lint; shellmetrics is unmaintained since 2021 | jscpd | none |

Two tools cover every language:

- **scc** (v4.1.0, 2026-09) counts lines in every language here: `scc --by-file --format json`. Its complexity figure counts branch keywords per file, with no syntax tree, so it suits size trends and not a per-function gate. https://github.com/boyter/scc
- **jscpd** (v5.4.3, 2026-11-08) is now a Rust binary. It tokenizes 224 formats and has a baseline: `--baseline .jscpd-baseline.json --fail-on-new-clones`, or `--baseline-from-ref origin/main`. https://github.com/kucherenko/jscpd

For function complexity, **lizard** (1.26.1, 2026-11-16) covers Python, TS/TSX, Rust and C++. It outputs CSV only, has no preprocessor, can be confused by complex C++ templates, and has open issue #461 on unstable findings. Its whitelist file (`-W`) works as a baseline. https://github.com/terryyin/lizard

## Tools per language

Python, see https://github.com/rohaquinlop/complexipy and https://docs.astral.sh/ruff/:

- **complexipy** 9.0.0 (2026-11-13) measures cognitive complexity and is written in Rust. Run `complexipy src --output-format json`. Its snapshot file tightens itself as functions improve (`--snapshot-create`, `--diff`, `--staged`). https://complexipy.com/diff-and-snapshots/
- **ruff** 0.17.6 runs `--select C901,PLR09 --output-format json`. It has no baseline (issue #1149 is open). The shared baseline in `writing-python/strict-config.toml` leaves PLR and C901 off.
- **import-linter** 2.17 (2026-11-18) has forbidden, layers, independence and acyclic-siblings contracts. It checks indirect imports. https://import-linter.readthedocs.io/en/stable/contract_types/
- **tach** 0.35.3 is now community-run after Gauge stopped work in June 2025. One report says it stops enforcing edges in nested pyprojects. Prefer import-linter.
- **vulture** 2.16 and **deptry** 0.25.1 find dead code and unused dependencies.
- **radon**, **xenon** and **mccabe** have had no release since 2022–2024. ruff and complexipy replace them.

TypeScript:

- **ESLint** 10.15.0 has bulk suppressions (`--suppress-all`, `--prune-suppressions`). These work as a ratchet, and the run fails while unused suppressions remain. https://eslint.org/docs/latest/use/suppressions
- **eslint-plugin-sonarjs** 4.2.2 provides `cognitive-complexity`.
- **dependency-cruiser** 18.9.0 has rules, `--metrics` for instability, and `--baseline` with `--ignore-known`. https://github.com/sverweij/dependency-cruiser
- **knip** 6.48.0 finds unused files, exports and dependencies. It has no baseline, so diff its JSON against a committed list.
- **fallow** 3.47.0 is new in 2026 and written in Rust. It reports health, complexity, duplication and dead code, and has `--save-baseline` and `fallow audit`. Worth a trial. https://github.com/fallow-rs/fallow
- madge, ts-prune and betterer are stale or dormant.

Rust, see https://doc.rust-lang.org/nightly/clippy/lint_configuration.html:

- The clippy thresholds go in `clippy.toml`: `cognitive-complexity-threshold` (default 25), `too-many-lines-threshold` (default 100), `too-many-arguments-threshold` (default 7) and `excessive-nesting-threshold` (default 0, which means off).
- The shared `writing-rust/strict-lints.toml` sets pedantic to warn, which turns on `too_many_lines`. `cognitive_complexity` is off.
- **cargo-shear** 1.14.1 finds unused dependencies and unlinked files. **cargo-modules** 0.28.0 provides `--acyclic`.
- **rust-code-analysis** has had no crates.io release since 2023, so don't make it the primary tool.

C++, see https://clang.llvm.org/extra/clang-tidy/checks/readability/function-cognitive-complexity.html:

- The shared `writing-cpp/strict-tidy.yaml` already sets cognitive complexity to 25. `readability-function-size` is on through `readability-*`, but no thresholds are set.

## Thresholds with a source

- **Cognitive complexity 15** is Sonar's default for rule S3776.
- **McCabe 10** is recommended by NIST SP 500-235 (15 has also been used successfully) and is ruff's default. ESLint's default is 20.
- **ruff pylint defaults:** args 5, returns 6, branches 12, statements 50, nested blocks 5.
- **ESLint defaults:** max-depth 4, max-lines 300, max-lines-per-function 50, max-params 3.
- **Duplication on new code ≤ 3%** is from the "Sonar way" gate, and it is skipped under 20 new lines.
- **Change coupling** alarms at 30% with at least 5 shared revisions (the code-maat defaults). CodeScene uses 20%.
- **Propagation cost:** pre-redesign Mozilla was 17.35%, post-redesign Mozilla 2.78% and Linux 5.82% (MacCormack, Rusnak and Baldwin 2006). A warning above 15% is our own heuristic.
- **No published threshold exists** for total lines per repo or per domain. That budget has to be the owner's.

## Caps, ratchets and new-code gates

- **A fixed cap on file length invites gaming.** An agent splits one 8,000-line file into 16 files of 500 lines with the same coupling. Pair any line cap with measures that don't fall when a file is split: total lines per domain, imports across domains, propagation cost and duplication percentage.
- **A ratchet** records the current state and fails only when it gets worse. Store finding identities (rule, path, symbol), not counts, so that a new finding can't hide behind a deleted one. Fail on stale entries so the baseline can only shrink.
- **New-code-only gates** miss growth that is spread across many small diffs.

## AI-written code and duplication

- GitClear's 2025 report covers 211M changed lines. Moved (refactored) lines fell from about 25% to under 10%, and copy-pasted lines rose from 8.3% to 12.3%. https://www.gitclear.com/ai_assistant_code_quality_2025_research
- GitClear's June 2026 report found duplicated blocks rising from 40.3 to 73.0 per million changed lines between 2023 and 2026. https://www.gitclear.com/the_ai_code_quality_maintainability_gap
- GitClear sells analysis tools, so treat these as vendor numbers.

## Behavioural analysis from git history

- **code-maat** writes CSV for revisions, coupling and age. Hotspots are revisions × lines. https://github.com/adamtornhill/code-maat
- **git-of-theseus** writes JSON for code age.
- **hercules** is stale upstream.

## Agent session limits

None of the three agent CLIs caps the total number of subagents per session. Each limits only how many run at once and how deeply they nest.

**Claude Code:**

- Default limits: 20 subagents at once (`CLAUDE_CODE_MAX_CONCURRENT_SUBAGENTS`) and a nesting depth of 3. https://code.claude.com/docs/en/sub-agents
- A PreToolUse hook can match `Agent` and deny a call with `permissionDecision: "deny"` or exit code 2. https://code.claude.com/docs/en/hooks
- Hook input includes `session_id`, `transcript_path`, `tool_name` and `tool_input`. Inside a subagent it also includes `agent_id`.
- A Stop hook can force the agent to continue, but it is capped at 8 consecutive continuations.
- OpenTelemetry metrics are switched on by `CLAUDE_CODE_ENABLE_TELEMETRY`. https://code.claude.com/docs/en/monitoring-usage

**Codex 0.171.0**, see https://learn.chatgpt.com/docs/hooks:

- Hooks use the same deny format. The subagent tool is matched as `spawn_agent`.
- `agents.max_concurrent_threads_per_session` limits how many agents run at once. Issue #32027 reports that `max_depth` does not stop grandchildren.
- `/goal` has only `goals.max_goal_token_budget`. It is unset by default and has no time limit, so a 31-hour run is normal behaviour.
- Rollout files live at `~/.codex/sessions/YYYY/MM/DD/rollout-*.jsonl`. Their lines have the type `session_meta`, `response_item` (`function_call` with name `spawn_agent`), `event_msg` or `token_usage_record`.

**Grok 1.0.92**, see `/home/ntw/.grok/docs/user-guide/10-hooks.md`:

- Hooks are compatible with Claude's. The subagent tool is `spawn_subagent`, and the matcher `Task` aliases it.
- `failClosed: true` makes a crashed hook deny the call. The CLI also has `--max-turns` and `--no-subagents`.

**Loop patterns** from claude-guardrails, AgentGuard and agent-run-guard:

- Hash identical tool calls, warn on the first repeat and deny on the second.
- Key a gate rerun on a hash of `git diff`.
- Track the time since the last owner prompt.

## Where the new checks fit locally

- **Language gates, `review-policy.json` and the code that writes the managed CLAUDE.md blocks** live in `/mnt/work/projects/agent-plugins/marketplace/plugins/`. shared-devtools only pins a release in `agent-plugins.lock.json`.
- **Plugin hook pattern:**
  - Hooks go in `hooks/hooks.json` (Claude), `hooks/codex/hooks.json` and `hooks/grok/*.json`.
  - Shared scripts are rendered from `marketplace/shared/hooks/*.tmpl` by `make hooks`.
  - Hooks are opt-in per repo through `.claude/<plugin>-gate.local`.
  - The existing Stop hooks only advise; they always exit 0.
- **No plugin has a PreToolUse or SessionStart hook yet.**
- **Nothing enforces `review-policy.json`.** Its cap of 2 reviewers exists only as prose.
- **The maintained agent-verify checker** is in `/mnt/work/projects/pdomain/pdomain-ocr-cli/agent_verify/check.py`:
  - Its Stop hook runs a just recipe from the integration branch.
  - Observe mode logs `Would-block` lines to `~/.local/state/agent-verify/<repo>/would-block.log`.
  - Enforce mode blocks twice and then stops the agent.
- **No size, complexity, duplication or dead-code tool runs anywhere today.**
- **New plugins:**
  - Register them in `components.toml`.
  - Add them to `DEFAULT_PLUGINS` or `DEFAULT_PLUGIN_OPT_OUTS`.
  - Give them both manifests and a README with an Agent Index.
  - They must pass the strict Python gate.
