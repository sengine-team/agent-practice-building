---
kind: research
status: active
last_verified: 2026-12-02
---

# Software factories: the orchestration and operations layer

The layer above one coding-agent run is now a crowded field. Open-source orchestrators already cover intake, scheduling, retry, stall detection and per-run cost. The weakest areas across the field are the security of unattended runs, failure records, and staged rollout of harness changes. This note covers what coordinates many runs, not controls inside one run. Research date: 2026-12-02. Most sources are READMEs and vendor docs, and several facts come from third-party write-ups; those are marked.

## The boundary paper: which layer a mechanism belongs to

[arXiv 2611.06946](https://arxiv.org/abs/2611.06946) (Lei Hua, 3 Nov 2026, 37 pages) gives rules for deciding the layer of a mechanism or a failure. It does not claim to invent the orchestration layer. [Full text](https://arxiv.org/html/2611.06946v1).

- A run is one agent-harness session, from dispatch to terminal status. Sub-agents inside it belong to the run. ([html](https://arxiv.org/html/2611.06946v1))
- The stack has five layers: domain, factory harness, agent harness, foundation model, and plant (infrastructure). ([html](https://arxiv.org/html/2611.06946v1))
- C1: a mechanism confined to one run is agent harness. ([html](https://arxiv.org/html/2611.06946v1))
- C2: a mechanism is factory harness if it coordinates two or more runs, hands state to a later run, or is updated from other runs' outcomes. A static file that every run loads does not count by itself. ([html](https://arxiv.org/html/2611.06946v1))
- C3: a mechanism is domain if it must change when the application domain changes. ([html](https://arxiv.org/html/2611.06946v1))
- Two residual tests: R-P (plant, infrastructure state) and R-M (model, wrong output from correct inputs). A cap or lock enforced by run-organising software is factory, not plant. Tests run in the order R-P, C3, C2, C1, R-M; first match wins. ([html](https://arxiv.org/html/2611.06946v1))
- Incidents get three separate fields: DEFECT_ORIGIN, CONTROL_GAP and FIX_LAYER. "A missing gate is recorded as a control gap and does not move the origin." ([html](https://arxiv.org/html/2611.06946v1))
- A failure is blamed on the environment only with positive evidence. ([abs](https://arxiv.org/abs/2611.06946))
- Two model coders agreed on all 26 mechanism layers and on 18 to 19 of 20 incident fields (kappa 0.86 to 0.93). But 8 to 13 of 20 cases per field were marked undetermined or unrecorded, mostly from missing records. ([abs](https://arxiv.org/abs/2611.06946))
- H3 predicts most failed deliveries originate in the factory or plant layer, not inside one run. H5 predicts a failure class recurs less once it becomes a rule or evaluation. H6 predicts that without environment preflight a large share of apparent quality failures come from the environment. ([html](https://arxiv.org/html/2611.06946v1))
- The author's own pipeline runs resume, steer and cancel; cleans up processes when the parent dies; and reports "unknown" status after a restart rather than false success. ([html](https://arxiv.org/html/2611.06946v1))
- Limits: one operator, about four weeks of history, no run over 24 hours, coders from one model family, and no cost savings computed because backends account tokens differently. ([html](https://arxiv.org/html/2611.06946v1))

Compared with our setup: our triage counted 110 would-pause events but recorded no origin, gap or fix layer. The two bugs it found (reading only HEAD commits, one shared gate limit across worktrees) are factory-layer control gaps under C2. The three-field coding fits `events.jsonl` triage directly.

## Orchestrators

### Ticket-driven daemons

- **Symphony** (OpenAI, Apache 2.0, April 2026) is a spec plus an Elixir reference. It polls an issue tracker and gives each issue a workspace, an agent session and a retry-aware lifecycle. ([SPEC](https://github.com/openai/symphony/blob/main/SPEC.md), [announcement](https://openai.com/index/open-source-codex-orchestration-symphony/))
  - `WORKFLOW.md` holds YAML config plus the per-issue prompt. An invalid reload keeps the last good config. ([SPEC §5, §6.2](https://github.com/openai/symphony/blob/main/SPEC.md))
  - Workspace hooks: `after_create`, `before_run`, `after_run`, `before_remove`, each with a 60 s default timeout. ([SPEC §9.4](https://github.com/openai/symphony/blob/main/SPEC.md))
  - Concurrency is a global slot count plus optional per-state limits. ([SPEC §8.3](https://github.com/openai/symphony/blob/main/SPEC.md))
  - Stall detection kills a worker whose elapsed time passes `stall_timeout_ms` and queues a retry. Retries back off as `min(10000 * 2^(attempt-1), max_retry_backoff_ms)`, capped at five minutes by default. ([SPEC](https://github.com/openai/symphony/blob/main/SPEC.md), summarised by search)
  - Restart does not preserve timers or sessions. Recovery is startup cleanup, fresh polling and re-dispatch. ([SPEC §14.3](https://github.com/openai/symphony/blob/main/SPEC.md))
  - "A run MUST NOT stall indefinitely waiting for user input." Tracker credentials stay out of the agent process. ([SPEC §10.5, §15.3](https://github.com/openai/symphony/blob/main/SPEC.md))
  - Out of scope: a web UI, a general workflow engine, and mandated sandboxing. ([SPEC §2.2](https://github.com/openai/symphony/blob/main/SPEC.md))
- **Sortie** is one Go binary. It polls GitHub, GitLab, Gitea, Linear or Jira for issues matching a filter such as `label:agent-ready`, runs them in isolated workspaces up to `max_concurrent_agents`, retries failures, and feeds CI failures and review comments back. Run history and costs survive restarts. It serves a dashboard, a JSON API, health probes and Prometheus metrics on one port. ([repo](https://github.com/sortie-ai/sortie))
- **Cyrus** watches Linear, GitHub, GitLab or Slack issues, makes a git worktree per issue, runs Claude Code, Codex, Cursor, Gemini or OpenCode, and streams activity back. It runs a `cyrus-teardown.sh` before removing a worktree. ([repo](https://github.com/cyrusagents/cyrus)) A third-party guide says it uses 3 to 5 times the tokens of local Claude Code. ([Zaira Labs](https://zairalabs.ai/guide/tools/cyrus/))
- **Optio** turns GitHub, Linear, Jira or Notion tickets into merged PRs through a reconciliation control plane. ([awesome list](https://github.com/Ghosts/awesome-software-factories))
- **Superplane** picks backlog issues an agent can handle with high confidence and leaves ambiguous ones to people. It sends failures back to the agent with context and rates merge confidence. Self-host on Docker Compose or Kubernetes. ([repo](https://github.com/superplanehq/superplane))

### Queue and graph engines

- **Gas Town** (Steve Yegge, released 1 Jan 2026) runs 20 to 30 agents in tmux. A Mayor files work as Beads; Polecats are ephemeral workers; a Witness unsticks them; a Deacon restarts stuck sessions; a Refinery runs the merge queue. ([Yegge](https://steve-yegge.medium.com/welcome-to-gas-town-4f25ee16dd04), [yegge.ai](https://yegge.ai/gastown)) Yegge described the Deacon "taking out random workers mid-job". Reported problems include a $100/hour burn rate and auto-merged failing tests. (search summary of [Yegge's emergency manual](https://steve-yegge.medium.com/gas-town-emergency-user-manual-cf0e4556d74b) and others; not checked line by line)
- **Wheelhouse** (Steve Yegge, closed source) runs over 40 agents around the clock on his game Wyvern. 18 Fable agents design and write beads, a fleet of Opus 5 agents implements them, and each bead goes "Fable design, Opus implementation, Fable review." He keeps over 700 designed beads so the fleet runs all night. About 45 launchd and systemd units watch: "crons watch, models act." He reports about $87k a month of tokens at API prices, paid as about $2,800 a month in Max accounts, with five Codex agents as a fallback when those run out. At about 175 commits a day and a 30-minute gate his merge queue passed 100, so he lands 120 to 150 commits on main at once and rolls forward. He says Gas Town broke down when Opus 4.7 kept changing the orchestrator itself. One developer's self-reported account, partly promotional. ([essay](https://yegge.ai/essays/the-shape-of-things-to-come/), read 2026-12-03) Lessons for our overnight runs: [overnight runs report](../../reports/overnight-runs-lessons-from-wheelhouse.md).
- **NEEDLE** (Rust) is a headless worker with a deterministic state machine over a Beads queue. Every outcome (success, failure, timeout, crash) has a defined path. Several workers share a `.beads/` SQLite store with atomic claims and no central orchestrator. Its author also ships SIGIL, which injects secrets without them entering the agent's context. ([repo](https://github.com/jedarden/NEEDLE), [author](https://github.com/jedarden))
- **Bernstein** (Python, Apache 2.0, beta, one maintainer) has no model in the coordination loop. It runs per-task git worktrees, gates output, and writes an HMAC-chained append-only audit log under `.sdd/`. Its own docs warn agents still run code with the runtime's privileges unless you add a sandbox. ([ENTERPRISE.md](https://github.com/sipyourdrink-ltd/bernstein/blob/main/docs/ENTERPRISE.md))
- **Fabro** (Rust, MIT) defines workflows as Graphviz graphs of agent, command, conditional, human-gate and parallel nodes. A stylesheet assigns models to stages. It has a dashboard for runs, human gates and retrospectives. ([repo](https://github.com/fabro-sh/fabro), [docs](https://docs.fabro.sh/getting-started/introduction))

### Loops

- The Ralph loop is `while :; do cat PROMPT.md | claude ; done`. Each pass reloads the same files and reads state from disk. ([Huntley](https://ghuntley.com/ralph/), [playbook](https://github.com/ghuntley/how-to-ralph-wiggum))
- **continuous-claude** runs the loop with PRs: branch, run, optional reviewer pass, push, wait for `gh pr checks`, one auto-fix pass on CI failure, merge, repeat. It requires `--max-runs`, `--max-cost` or `--max-duration`, and has `--stall-threshold` and `--worktree`. Cost is summed from each run's `total_cost_usd`. ([repo](https://github.com/AnandChowdhary/continuous-claude), [script](https://github.com/AnandChowdhary/continuous-claude/blob/main/continuous_claude.sh))

### Session managers (interactive, not factories)

- **Claude Squad**: TUI, AGPL-3.0, one tmux session and worktree per agent. ([repo](https://github.com/smtg-ai/claude-squad))
- **Vibe Kanban**: Bloop shut down on 10 April 2026; the project is community-maintained, and one reviewer says it runs agents with skip-permissions by default. ([DEV](https://dev.to/nora_podium/vibe-kanban-alternatives-in-2026-where-to-run-your-coding-agents-now-that-the-board-is-retired-3ki), [agentvera](https://agentvera.dev/en/blog/vibe-kanban-alternatives/))
- **Conductor**: closed source, macOS only, worktree per agent. ([nimbalyst roundup](https://nimbalyst.com/blog/best-multi-agent-coding-tools-2026/))

Compared with our setup: herdr plus WalkyTalky is in this class. None of these add run records or security. The ticket daemons (Symphony, Sortie, Cyrus) are what we lack for intake.

### CI-hosted agents

- **GitHub Agentic Workflows** compiles a Markdown workflow into a `.lock.yml`. ([how it works](https://github.github.com/gh-aw/introduction/how-they-work/)) The agent job is read-only. Writes are buffered as "safe outputs" and applied by separate jobs with scoped permissions. A Squid proxy enforces an egress allowlist. A threat-detection job scans outputs and patches for secret leaks and malicious changes; it warns by default and "a detector failure ... means no security verdict, not a clean result." Secret redaction runs unconditionally. ([architecture](https://github.github.com/gh-aw/introduction/architecture/))
- **Copilot coding agent** pushes only to its own `copilot/` branch, opens draft PRs it cannot mark ready, cannot approve or merge, and needs a human to "Approve and run workflows". Only users with write access can trigger it, and hidden characters such as HTML comments are filtered from input. Commits are signed and link to session logs. ([risks and mitigations](https://docs.github.com/en/copilot/concepts/agents/coding-agent/risks-and-mitigations)) Actions-based sessions stop at 59 minutes. ([about](https://docs.github.com/en/copilot/concepts/agents/coding-agent/about-coding-agent))
- **Claude Code GitHub Action**: Anthropic's docs now say it is designed for trusted inputs, after the Comment and Control disclosure. ([CSA note](https://labs.cloudsecurityalliance.org/research/csa-research-note-comment-control-github-prompt-injection-20/))

## Scheduling, restart and stuck detection

- Symphony detects stalls by elapsed time and re-dispatches from tracker state after restart. ([SPEC](https://github.com/openai/symphony/blob/main/SPEC.md))
- OpenHands' StuckDetector matches four patterns: repeated action-observation, repeated action-error, monologue, and alternating A/B. It matches on tool name and content and ignores timestamps. ([SDK docs](https://docs.openhands.dev/sdk/api-reference/openhands.sdk.conversation))
- OpenHands bugs show the hard cases. Context-window error loops were never detected and ran to the 500-iteration cap ([#6104](https://github.com/OpenHands/software-agent-sdk/issues/6104), [fix #6105](https://github.com/OpenHands/software-agent-sdk/pull/6105)). Repeated empty polls of a still-running command were falsely flagged as stuck ([#7082](https://github.com/OpenHands/software-agent-sdk/issues/7082)).
- `claude -p` stops background work after 10 minutes of idle waiting by default. SIGTERM exits 143 and leaves the turn unfinished; SIGINT ends the turn first. ([headless docs](https://code.claude.com/docs/en/headless))

Compared with our setup: our no-progress and repeat-call rules match OpenHands' first two patterns. #7082 is the same false-positive class as our would-pause errors: a signal that looks repeated but is progress.

## Isolation

The Agent Sandbox Taxonomy scores mechanisms by strength: containers S2, gVisor S3, namespaces plus seccomp or Landlock S3, microVMs (Firecracker, Kata) S4. It does not treat worktrees as isolation. It says itself that it is unreviewed. ([taxonomy](https://github.com/kajogo777/the-agent-sandbox-taxonomy))

- **Anthropic sandbox runtime (`srt`)**: bubblewrap on Linux, network namespace removed, all traffic through host proxies with a domain allowlist, seccomp blocking Unix sockets and new namespaces. Writes are denied by default. It drops resolved addresses on loopback, link-local and cloud metadata. Beta. Linux globs are narrower: "A skipped deny pattern hides nothing." It can wrap any command or MCP server. ([repo](https://github.com/anthropics/sandbox-runtime))
- **Codex** on Linux uses bubblewrap by default, with Landlock as a deprecated fallback. `.git/` and `.codex/` stay read-only inside writable roots. A managed proxy enforces domain allowlists but does not cover web search, MCP or Codex's own model traffic. (third-party: [Vaughan](https://codex.danielvaughan.com/2026/05/03/codex-cli-sandbox-internals-seatbelt-bubblewrap-landlock-windows-dacl/), [search summary](https://codex.danielvaughan.com/2026/03/31/codex-cli-network-security-requirements-toml/))
- **Container Use** (Dagger, experimental): an MCP server that gives each agent a container and a git branch, with full command history. ([repo](https://github.com/dagger/container-use))
- **Docker Sandboxes (`sbx`)**: one microVM per agent, only the project directory mounted, network presets, and a host proxy that injects credentials so the agent never sees them. Not open source. ([INNOQ](https://www.innoq.com/en/blog/2026/07/trust-but-sandbox/)) Linux needs KVM; Docker ships the package for Ubuntu 24.04+ only, with community Nix and Debian ports. ([Arm guide](https://learn.arm.com/install-guides/sbx/), [awesome-docker-sbx](https://github.com/ajeetraina/awesome-docker-sbx/))
- **E2B**: Firecracker microVMs, hosted. ([awesome list](https://github.com/Ghosts/awesome-software-factories))
- Local microVMs with brokered secrets and deny-by-default egress: Gondolin, Shuru, smolvm, Buildkite Cleanroom. Landlock-only: Landrun. ([awesome list](https://github.com/Ghosts/awesome-software-factories))

Compared with our setup: our units share the host, the owner's home, keys and network. A worktree only separates files git tracks.

## Permissions for unattended agents

- `claude -p --permission-prompts none` denies anything that would prompt and tells Claude not to retry. `permissions.denyInsteadOfPrompting` makes that permanent. Denials appear in `permission_denials`. ([headless docs](https://code.claude.com/docs/en/headless))
- `--permission-mode auto` has a classifier review each action; `dontAsk` denies every call that would prompt. ([headless docs](https://code.claude.com/docs/en/headless))
- Without `--bare`, `claude -p` runs a repo's `.claude/settings.json` hooks and `.mcp.json` servers "even in a folder you've never trusted", with no trust dialog. ([headless docs](https://code.claude.com/docs/en/headless))
- OpenAI runs Codex internally with a managed network policy, "We do not run Codex with open-ended outbound access", and admin-enforced requirements users cannot override. An auto-review subagent approves low-risk actions. ([OpenAI, 8 May 2026](https://openai.com/index/running-codex-safely/))
- A July 2026 policy write-up allows bypass flags only inside a sandbox. ([search summary](https://dibranmulder.github.io/2026/07/31/lights-out-02-old-school-stays-king/))

## Prompt injection and secrets in unattended runs

- The lethal trifecta is private data plus untrusted content plus a way out. "The only way to stay safe there is to avoid that lethal trifecta combination entirely." ([Willison](https://simonwillison.net/tags/lethal-trifecta/))
- Comment and Control (15 April 2026): PR titles and issue text hijacked Claude Code Security Review, Gemini CLI Action and Copilot Agent. Anthropic's agent posted its own API key as a PR comment; Anthropic rated it CVSS 9.4. ([CSA](https://labs.cloudsecurityalliance.org/research/csa-research-note-comment-control-github-prompt-injection-20/))
- A Claude Code CVE (CVE-2026-54316) leaked a key one character at a time through a pre-approved Hugging Face domain. Gemini CLI ran a crafted `.gemini/.env` before its sandbox started. Codex was steered by a poisoned `AGENTS.md`. ([CSA, Aug 2026](https://labs.cloudsecurityalliance.org/research/csa-research-note-ai-coding-agent-ci-prompt-injection-202608/))
- Microsoft got the Claude Code Action to read `/proc/self/environ` by framing the task as a compliance review; fixed in 2.1.128 on 5 May 2026. ([Microsoft](https://www.microsoft.com/en-us/security/blog/2026/06/05/securing-ci-cd-in-agentic-world-claude-code-github-action-case/))
- Clinejection (Feb 2026): an issue-title injection against a triage bot plus cache poisoning shipped a malicious Cline npm release for about eight hours. ([search summary of CSA/DEV](https://dev.to/aamin_ai_d2bf67890397e6af/prompt-injection-in-the-wild-how-ai-coding-agents-leaked-their-own-secrets-in-2026-44ik))
- CSA advice: assume any env var the agent can read is exposed; use short-lived per-run credentials; separate reading untrusted input from credentialed actions; validate the command the shell will actually run; allowlist egress and review even pre-approved domains. ([CSA](https://labs.cloudsecurityalliance.org/research/csa-research-note-ai-coding-agent-ci-prompt-injection-202608/))
- Plugins are a supply-chain path: a "Plugin4Shell" SHA-pin bypass with auto-update allowed zero-click code execution; the write-up says to run 2.1.179 or later. (third-party: [buildthisnow](https://www.buildthisnow.com/blog/guide/mechanics/claude-code-plugin-security))
- GPT-Pilot's README reports malicious code in its repo during 2025 to 2026 and tells users to rotate credentials. ([awesome list](https://github.com/Ghosts/awesome-software-factories))

Compared with our setup: unattended runs bypass approvals on the host with the owner's SSH keys, gh tokens and vault reachable. Any run that reads web pages, issues or another repo's files has all three trifecta legs.

## Cost control

- `claude -p --output-format json` reports `total_cost_usd` and a per-model breakdown; these are client-side estimates. `--max-budget-usd` caps a run and stops background work. ([headless docs](https://code.claude.com/docs/en/headless))
- continuous-claude requires a run, cost or duration cap. ([repo](https://github.com/AnandChowdhary/continuous-claude))
- Claudexor pools Claude and Codex subscriptions, routes unpinned runs to the account with most headroom, rotates only on typed vendor limits, and keeps pinned runs fixed or fails with `subscription_window_exhausted`. Its zero paid budget does not cap subscription spend. ([repo](https://github.com/razzant/claudexor))
- clodfarm and Even Keel pace work against subscription limits. Mission Control, Warren and paperclip add spend limits or tracking. ([awesome list](https://github.com/Ghosts/awesome-software-factories))
- Reported numbers: Uber cut cost 34% by model routing and context work; WarpBench cost per PR fell from about $80 to $30 after a model switch. ([Uber](https://www.uber.com/us/en/blog/efficient-software-factory/), [WarpBench](https://warp.dev/factories/benchmarks/warpbench))

Compared with our setup: agent-quota is like Claudexor's picker, but no run records what it spent or what it produced.

## Observability

- OpenTelemetry GenAI conventions name `invoke_agent`, `chat` and `execute_tool` spans with `gen_ai.agent.name`, `gen_ai.conversation.id` and token usage attributes. All are still Development status. ([spec v1.41.0](https://github.com/open-telemetry/semantic-conventions/blob/v1.41.0/docs/gen-ai/gen-ai-spans.md))
- Claude Code exports metrics (`claude_code.cost.usage`, `token.usage`, `pull_request.count`, `commit.count`), events (`tool_result`, `api_request`, `api_error`), and beta traces. Prompts, responses and tool details are redacted by default. ([monitoring docs](https://code.claude.com/docs/en/monitoring-usage))
- Codex exports OTel events (`codex.tool_decision`, `codex.tool_result`, `codex.api_request`) from user-level `[otel]` config only. ([config-advanced](https://developers.openai.com/codex/config-advanced))
- OpenAI feeds Codex OTel logs, including network allow and deny events, to a security triage agent. ([OpenAI](https://openai.com/index/running-codex-safely/))
- Audit chains: Bernstein's HMAC log ([ENTERPRISE.md](https://github.com/sipyourdrink-ltd/bernstein/blob/main/docs/ENTERPRISE.md)); MartinLoop's signed run receipts; Chainloop's signed evidence in git. ([awesome list](https://github.com/Ghosts/awesome-software-factories))
- Dashboards: Sortie and Fabro ship one; Agent Deck is a TUI; OrcaReplay replays a run with no model calls. ([Sortie](https://github.com/sortie-ai/sortie), [awesome list](https://github.com/Ghosts/awesome-software-factories))

## Failure taxonomies

- The boundary paper's three-field coding is the most usable scheme found. ([html](https://arxiv.org/html/2611.06946v1))
- The awesome list has no dedicated failure-taxonomy entry. It points to software-factory-reliability (fault-injection drills) and Dex Horthy's essay. ([awesome list](https://github.com/Ghosts/awesome-software-factories))
- Horthy's failure modes: lights-off review causes outages, maintainability declines within months, PRs grow large, and costs surface late. His fix: keep humans reviewing and build in small vertical slices. ([wsff.md](https://github.com/humanlayer/advanced-context-engineering-for-coding-agents/blob/main/wsff.md))

## Merge policy

- GitHub auto-merge waits for required reviews and checks. It does not order competing PRs, so a merge queue is needed when the combined branch must pass. Every required check must also run on `merge_group`. ([search summary](https://www.cubic.dev/blog/github-merge-queue))
- Since 25 March 2026, users report HTTP 422 when enabling auto-merge before all requirements pass, on repos with a ruleset merge queue. ([discussion #190610](https://github.com/orgs/community/discussions/190610))
- Copilot's model is the strictest default: draft PR, agent cannot mark ready, approve or merge. ([GitHub](https://docs.github.com/en/copilot/concepts/agents/coding-agent/risks-and-mitigations))
- Local landing: claude-code-merge-queue serialises merges from parallel worktrees. Cross-family review gates: Turbo Flow, Sno Station, Claudexor. ([awesome list](https://github.com/Ghosts/awesome-software-factories), [Claudexor](https://github.com/razzant/claudexor))

## Staged rollout of harness and plugin changes

- Claude Code plugin sources take a `ref` (branch or tag) and a `sha`; the sha wins. A marketplace can be tracked at a channel such as `#stable`, and each channel must resolve to a different version. There is no built-in percentage rollout. ([summary of marketplace reference](https://code.claude.com/docs/en/plugins/marketplace-reference))
- Auto-update applies a random delay of up to ten minutes, then the next launch loads new code. `DISABLE_AUTOUPDATER=1` freezes it. Turning auto-update off is not pinning: an install by marketplace name refreshes the marketplace first. (same source, via search)
- `claude -p` reports loaded plugins and `plugin_errors` in `system/init`, so a run can fail fast when a plugin did not load. ([headless docs](https://code.claude.com/docs/en/headless))
- Symphony keeps the last good config on an invalid reload. ([SPEC §6.2](https://github.com/openai/symphony/blob/main/SPEC.md))
- No orchestrator found does canary runs of a harness change. LaunchDarkly's write-up keeps agent work behind feature flags. ([LaunchDarkly](https://launchdarkly.com/blog/building-a-software-factory-on-our-scariest-code/))

## Gaps in our setup beyond the known list

1. Unattended runs can read the owner's credentials and reach any host. Nothing separates untrusted-input reading from credentialed actions.
2. `claude -p` workers load repo hooks and `.mcp.json` without a trust prompt; a cloned repo can run code in an unattended worker.
3. No egress allowlist, so a prompt injection has an open exfiltration path.
4. Plugins come from marketplaces that can change under a running fleet; no pinned sha per run.
5. Incidents carry no origin, control-gap or fix-layer field, so the 9-of-110 triage cannot say which layer to fix.
6. Not checked: whether a killed or rebooted unit is marked "unknown" rather than left silent or looking done. The boundary paper's pipeline does this.
7. Not checked: whether our stuck rules exempt idle polls of a running command, the false positive OpenHands hit in #7082.
