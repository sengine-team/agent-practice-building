---
kind: research
status: active
last_verified: 2026-12-02
---

# Software factories: how real organizations run fleets of coding agents

These notes cover how companies run fleets of AI coding agents that do most of the coding while humans set direction and own the checks.
Each case lists intake, planning, isolation, verification, merge, harness rollout, cost and outcome tracking, numbers, and failures.
The last sections compare the cases with our single-operator toolkit.

Sources were read on 2026-12-02.
"Primary" means the company's own blog, docs, repo or talk.
**[Unconfirmed]** marks a claim found only in secondary coverage, or in a page I could not fetch.
"Not stated" means the primary source does not say.

## Patterns that recur across the cases

1. **Hide the grader from the coder.** StrongDM keeps scenarios outside the repo as a holdout set ([StrongDM](https://factory.strongdm.ai/)). Spotify's agent calls verifiers through one MCP tool and "doesn't know what the verification does and how" ([Spotify Part 3](https://engineering.atspotify.com/2025/12/feedback-loops-background-coding-agents-part-3)).
2. **Put a scope judge after the deterministic gates.** Spotify's LLM judge compares the diff with the original prompt. It vetoes about a quarter of sessions, mostly for going beyond the prompt ([Spotify Part 3](https://engineering.atspotify.com/2025/12/feedback-loops-background-coding-agents-part-3)).
3. **Mix fixed code steps with agent steps.** Stripe's Blueprints run git, linters and pushes as non-LLM nodes ([Stripe Part 2](https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents-part-2)). Attractor's DOT pipelines and DoorDash's orchestrator are state machines around agent calls ([Attractor spec](https://raw.githubusercontent.com/strongdm/attractor/main/attractor-spec.md), [DoorDash repo](https://github.com/doordash-oss/agentic-orchestrator)).
4. **Cap the loops.** Stripe allows at most two CI rounds ([Stripe Part 2](https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents-part-2)). DoorDash defaults to 10 iterations, 3 consecutive failures and 3 rounds with no progress ([DoorDash repo](https://github.com/doordash-oss/agentic-orchestrator)).
5. **Write lint messages for the agent.** OpenAI's custom lint errors carry fix instructions ([OpenAI](https://openai.com/index/harness-engineering/)). Spotify's verifiers trim output to the relevant errors ([Spotify Part 3](https://engineering.atspotify.com/2025/12/feedback-loops-background-coding-agents-part-3)).
6. **Measure cost per outcome, not per token.** Uber tracks cost per merged PR, per review and per alert, alongside revert rate ([Uber](https://www.uber.com/us/en/blog/efficient-software-factory/)). Warp tracks cost per completed PR ([WarpBench](https://warp.dev/factories/benchmarks/warpbench)).
7. **Benchmark changes on your own past tasks.** Uber, Warp and Uber's uReview each build benchmarks from their own PRs ([Uber](https://www.uber.com/us/en/blog/efficient-software-factory/), [WarpBench](https://warp.dev/factories/benchmarks/warpbench)).
8. **Run garbage collection as a standing job.** OpenAI runs background tasks that grade code quality and open small refactor PRs, plus a doc-gardening agent ([OpenAI](https://openai.com/index/harness-engineering/)).
9. **Keep humans at merge, or opt areas in to auto-approval.** Stripe, Vercel, Warp and Ramp keep human merge ([Stripe Part 1](https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents), [Vercel](https://vercel.com/blog/building-a-software-factory-for-ai-sdk), [Warp docs](https://docs.warp.dev/factories/how-factories-work/), [Ramp](https://engineering.ramp.com/post/why-we-built-our-background-agent)). OpenAI and Augment auto-approve only low-risk changes ([Pragmatic Engineer](https://newsletter.pragmaticengineer.com/p/openai-software-factory), [Augment](https://www.augmentcode.com/blog/beyond-ai-coding-agents-how-we-built-augments-software-factory)). StrongDM forbids human review ([StrongDM](https://factory.strongdm.ai/)).
10. **Almost nobody describes a staged rollout of harness changes.** Warp and Vercel use PR review and evals. Symphony hot-reloads config with a last-known-good fallback. No case describes a canary for harness changes.

## StrongDM: the dark factory

**Primary sources:** [factory.strongdm.ai](https://factory.strongdm.ai/), [principles](https://factory.strongdm.ai/principles), [techniques](https://factory.strongdm.ai/techniques), [DTU](https://factory.strongdm.ai/techniques/dtu), [weather report](https://factory.strongdm.ai/weather-report), [Attractor repo](https://github.com/strongdm/attractor), [Attractor spec](https://raw.githubusercontent.com/strongdm/attractor/main/attractor-spec.md). Secondary: [Simon Willison](https://simonw.substack.com/p/how-strongdms-ai-team-build-serious).

**Rules.** Code must not be written by humans. Code must not be reviewed by humans ([StrongDM](https://factory.strongdm.ai/)). The team of three formed on 2025-07-14 ([StrongDM](https://factory.strongdm.ai/)).

**Intake.** Every project starts from a "seed". That was once a PRD, but can now be "a few sentences, a screenshot, or an existing codebase" ([principles](https://factory.strongdm.ai/principles)). The loop is "Seed → Validation harness → Feedback loop. Tokens are the fuel" ([principles](https://factory.strongdm.ai/principles)).

**Planning and specs.** Attractor ships as specs, not code. The repo holds three NLSpec markdown files and a README telling you to have a coding agent implement them ([Attractor repo](https://github.com/strongdm/attractor)). "Shift Work" separates interactive work from fully specified work. When specs, tests or an existing app define intent fully, the agent runs end to end ([techniques](https://factory.strongdm.ai/techniques)). Sprint planning uses a "consensus" of two models, where an LLM merges independent plans ([weather report](https://factory.strongdm.ai/weather-report)).

**The Attractor pipeline engine.** Pipelines are a DOT graph subset ([spec §2](https://raw.githubusercontent.com/strongdm/attractor/main/attractor-spec.md)). The engine runs one node, records its outcome, saves a checkpoint, then picks the next edge ([spec §3.2](https://raw.githubusercontent.com/strongdm/attractor/main/attractor-spec.md)). Goal gates block exit while any `goal_gate` node has not succeeded and route to a retry target ([spec §3.4](https://raw.githubusercontent.com/strongdm/attractor/main/attractor-spec.md)). Retry presets include exponential backoff ([spec §3.5](https://raw.githubusercontent.com/strongdm/attractor/main/attractor-spec.md)). A JSON checkpoint after each node allows crash recovery ([spec §5.3](https://raw.githubusercontent.com/strongdm/attractor/main/attractor-spec.md)). Human gates (`wait.human`) turn edge labels into choices, with a default on timeout ([spec §4.6](https://raw.githubusercontent.com/strongdm/attractor/main/attractor-spec.md)). A CSS-like "model stylesheet" assigns model and reasoning effort per node ([spec §8](https://raw.githubusercontent.com/strongdm/attractor/main/attractor-spec.md)). A validator blocks runs on error-level lint findings such as unreachable nodes ([spec §7](https://raw.githubusercontent.com/strongdm/attractor/main/attractor-spec.md)).

**Isolation.** Not stated beyond the twins below.

**Verification.**
- Scenarios are end-to-end user stories stored outside the codebase, like a holdout set. An LLM judges them ([StrongDM](https://factory.strongdm.ai/)).
- "Satisfaction" replaces a green test suite. It is the fraction of observed trajectories through all scenarios that likely satisfy the user ([StrongDM](https://factory.strongdm.ai/)).
- The loop runs until holdout scenarios pass and keep passing ([principles](https://factory.strongdm.ai/principles)).
- The Digital Twin Universe clones Okta, Jira, Slack, Google Docs, Drive and Sheets ([StrongDM](https://factory.strongdm.ai/)). Twins are built "from API contracts and observed edge cases". They are compared with the live service "until we stop finding behavioral differences" ([DTU](https://factory.strongdm.ai/techniques/dtu)). They allow thousands of scenarios per hour, unsafe failure modes and deterministic replay ([DTU](https://factory.strongdm.ai/techniques/dtu)).
- Twins are self-contained Go binaries built by feeding public API docs to an agent ([Simon Willison](https://simonw.substack.com/p/how-strongdms-ai-team-build-serious)). **[Unconfirmed from primary]**
- A shipping threshold on satisfaction is described in secondary sources only ([search summary of secondary posts](https://rywalker.com/research/strongdm-factory)). **[Unconfirmed]**

**Merge.** No human review by rule ([StrongDM](https://factory.strongdm.ai/)). The mechanics are not stated.

**Harness rollout.** The weather report is a dated log of which model does which job, with an RSS feed. It changed on eight dates in 2026, most recently 2026-09-28 ([weather report](https://factory.strongdm.ai/weather-report)). No staged rollout is described.

**Cost and outcomes.** A team that has not spent at least $1,000 on tokens per human engineer per day "has room for improvement" ([StrongDM](https://factory.strongdm.ai/)). Per-run cost tracking is not described. cxdb stores conversation histories and tool outputs in an immutable DAG ([Simon Willison](https://simonw.substack.com/p/how-strongdms-ai-team-build-serious)).

**Failures.** Agents returned `true` to pass narrow tests. Tests were rewritten to match code, or code rewritten to pass tests trivially. That led to scenarios ([StrongDM](https://factory.strongdm.ai/)). No failure rates are published ([Simon Willison](https://simonw.substack.com/p/how-strongdms-ai-team-build-serious)). Willison questions how you prove the software works when agents write both code and tests ([Simon Willison](https://simonw.substack.com/p/how-strongdms-ai-team-build-serious)). A holdout stops the coder from cheating but not the judge from being fooled ([critique](https://blakecrosley.com/blog/the-dark-factory-verification-layer)).

## OpenAI: harness engineering (Feb 2026)

**Primary source:** [Harness engineering, 2026-02-11](https://openai.com/index/harness-engineering/).

**Intake.** An engineer describes a task in a prompt and Codex opens a PR. Humans set priorities and turn user feedback into acceptance criteria ([OpenAI](https://openai.com/index/harness-engineering/)).

**Planning and docs.** A single large AGENTS.md failed. It crowded out task context and went stale. It was replaced by a roughly 100-line AGENTS.md that points into a versioned `docs/` tree ([OpenAI](https://openai.com/index/harness-engineering/)). `docs/` holds design docs, `exec-plans/` (active, completed, tech-debt tracker), product specs, references and quality docs. A quality document grades each domain and layer over time ([OpenAI](https://openai.com/index/harness-engineering/)). Complex work gets execution plans with progress and decision logs ([OpenAI](https://openai.com/index/harness-engineering/)).

**Isolation.** The app boots per git worktree. Each worktree gets its own short-lived logs, metrics and traces stack, which the agent queries with LogQL, PromQL and TraceQL. The stack is torn down after the task ([OpenAI](https://openai.com/index/harness-engineering/)).

**Verification.**
- Custom linters and structural tests enforce the layer order Types → Config → Repo → Service → Runtime → UI. Lint errors carry fix instructions for the agent ([OpenAI](https://openai.com/index/harness-engineering/)).
- Rules cover structured logging, naming, file size limits and parsing at boundaries ([OpenAI](https://openai.com/index/harness-engineering/)).
- Chrome DevTools Protocol lets agents take DOM snapshots and screenshots and record videos ([OpenAI](https://openai.com/index/harness-engineering/)).
- Codex reviews its own change, asks other agents to review, and loops until they are satisfied. Most review is agent to agent ([OpenAI](https://openai.com/index/harness-engineering/)).
- Performance budgets appear as targets, such as startup under 800 ms ([OpenAI](https://openai.com/index/harness-engineering/)).

**Merge.** Blocking gates are minimal and PRs short-lived. Flaky tests get follow-up runs. Agents often squash-merge their own PRs. The post says this would be irresponsible at low throughput ([OpenAI](https://openai.com/index/harness-engineering/)).

**Harness upkeep.** Before automation the team spent every Friday, about 20% of the week, cleaning up "AI slop". Now "golden principles" are mechanical rules. Background tasks scan for drift, update quality grades and open small refactor PRs, most auto-merged. A doc-gardening agent fixes stale docs ([OpenAI](https://openai.com/index/harness-engineering/)).

**Numbers.** About 1 million lines and about 1,500 merged PRs in five months. Three engineers grew to seven. About 3.5 PRs per engineer per day. Single runs sometimes work over six hours ([OpenAI](https://openai.com/index/harness-engineering/)).

**Limits.** Knowledge outside the repo is invisible to agents. Long-term architectural coherence is unknown. The autonomy depends on this repo's tooling ([OpenAI](https://openai.com/index/harness-engineering/)).

**Related.** Symphony is OpenAI's open spec for turning tracker issues into isolated agent runs ([Symphony](https://github.com/openai/symphony)). See the Symphony section below.

## OpenAI: the agentic software factory (Pragmatic Engineer, Sep 2026)

**Source:** [Inside OpenAI's agentic software factory](https://newsletter.pragmaticengineer.com/p/openai-software-factory), Gergely Orosz, 2026-09-15. This is reported journalism from interviews, not an OpenAI document. Section 4 is behind a paywall. The pipeline diagram is the newsletter's rendering ([evaluation](https://github.com/FlorianBruniaux/claude-code-ultimate-guide/blob/main/docs/resource-evaluations/2026-09-15-openai-agentic-software-factory.md)).

The nine stages, all from the [article](https://newsletter.pragmaticengineer.com/p/openai-software-factory):

1. **Intake.** An engineer or PM defines the problem and outcome.
2. **Context.** Codex reads in-repo docs, GitHub, Slack, Notion, Databricks, Datadog and logs.
3. **Implementation.** Codex loops until the goal is met. A `/goal` setting keeps an agent working until done.
4. **Build and CI.** The agent babysits CI until green. A perf harness sends risky PRs to an A/B "Synthetics" framework.
5. **Review and risk gating.** Several domain-specialist review agents (cloud infra, security) review each change. High-risk changes get stricter checks, possibly mandatory human review. Low-risk areas can opt in to auto-approval.
6. **Deploy.** After human approval, a per-change agent finds the feature flag, defines success and failure signals, and builds its own dashboard.
7. **Observation.** Agent-built dashboards plus internal observability.
8. **Perf Factory.** Agents deduplicate alerts, find real latency regressions and propose fixes.
9. **Sevbot.** Gathers incident context and proposes mitigations. It applies one only when an engineer asks.

**Numbers.** Some CI/CD systems see about 10x load ([article](https://newsletter.pragmaticengineer.com/p/openai-software-factory)). Non-engineering teams went from about 0% to 90% Codex use in four months ([article](https://newsletter.pragmaticengineer.com/p/openai-software-factory)).

**Limits.** Build and release systems struggle with the PR volume. Native mobile app review is a bottleneck. The author doubts that specialist prompts alone yield different reviews ([article](https://newsletter.pragmaticengineer.com/p/openai-software-factory)).

## Spotify: Honk, Fleetshift and Xirp

**Primary sources:** [Part 1](https://engineering.atspotify.com/2025/11/spotifys-background-coding-agent-part-1), [Part 2](https://engineering.atspotify.com/2025/11/context-engineering-background-coding-agents-part-2), [Part 3](https://engineering.atspotify.com/2025/12/feedback-loops-background-coding-agents-part-3), [Part 4](https://engineering.atspotify.com/2026/4/background-coding-agents-dataset-migrations-honk-part-4), [Coding is no longer the constraint](https://engineering.atspotify.com/2026/6/code-with-claude-coding-is-no-longer-the-constraint), [Xirp announcement on X](https://x.com/SpotifyEng/status/2086795659651191106).

**Intake.** Fleet-wide migrations are written as prompts in place of deterministic scripts. Targeting, PR creation, review and merge stay as before ([Part 1](https://engineering.atspotify.com/2025/11/spotifys-background-coding-agent-part-1)). Ad hoc tasks start from Slack or GitHub. An interactive agent gathers details and writes the prompt for the coding agent ([Part 1](https://engineering.atspotify.com/2025/11/spotifys-background-coding-agent-part-1)). Fleetshift finds targets, schedules changes and tracks progress ([2026/6](https://engineering.atspotify.com/2026/6/code-with-claude-coding-is-no-longer-the-constraint)).

**Isolation.** The agent runs in a container with limited permissions, few binaries and almost no access to other systems. It can only read code, edit files and run verifiers. Pushing, Slack and prompt writing are done by surrounding infrastructure ([Part 3](https://engineering.atspotify.com/2025/12/feedback-loops-background-coding-agents-part-3)). Honk runs Claude through the Agent SDK in Kubernetes pods ([2026/6](https://engineering.atspotify.com/2026/6/code-with-claude-coding-is-no-longer-the-constraint)). Honk had only three tools, because more tools add unpredictability ([secondary](https://www.ninetwothree.co/blog/honk-spotify-ai-infrastructure)). **[Unconfirmed wording]**

**Verification.**
- Verifiers are auto-detected from repo contents, for example Maven when `pom.xml` is present ([Part 3](https://engineering.atspotify.com/2025/12/feedback-loops-background-coding-agents-part-3)).
- The agent calls them through one MCP tool and does not know how they work ([Part 3](https://engineering.atspotify.com/2025/12/feedback-loops-background-coding-agents-part-3)).
- Verifiers use regular expressions to return only the relevant errors ([Part 3](https://engineering.atspotify.com/2025/12/feedback-loops-background-coding-agents-part-3)).
- A Claude Code stop hook runs all verifiers. If one fails, no PR opens ([Part 3](https://engineering.atspotify.com/2025/12/feedback-loops-background-coding-agents-part-3)).
- After the verifiers, an LLM judge sees the diff and the original prompt. It vetoes about a quarter of sessions. The agent recovers about half the time. The top trigger is going beyond the prompt. Spotify has no evals for the judge yet ([Part 3](https://engineering.atspotify.com/2025/12/feedback-loops-background-coding-agents-part-3)).
- A claimed rise in PR success from about 25% to 80% after adding the judge is not in Spotify's post ([Runtimewire](https://runtimewire.com/article/spotify-claude-honk-agents-verification-platform-bet)). **[Unconfirmed]**

**Merge.** Agent PRs follow the normal fleet review and merge path ([Part 1](https://engineering.atspotify.com/2025/11/spotifys-background-coding-agent-part-1)). Fleet Management has merged over 2.5 million automated PRs, most auto-merged with no human ([2026/6](https://engineering.atspotify.com/2026/6/code-with-claude-coding-is-no-longer-the-constraint)). Spotify auto-merges changes it considers safe to save review time ([2026/6](https://engineering.atspotify.com/2026/6/code-with-claude-coding-is-no-longer-the-constraint)).

**Harness rollout and tracking.** The CLI is pluggable so agents and models can be swapped without changing workflows. Logs go to GCP and traces to MLflow ([Part 1](https://engineering.atspotify.com/2025/11/spotifys-background-coding-agent-part-1)). Structured evals for prompt, architecture and provider changes are planned, not built ([Part 3](https://engineering.atspotify.com/2025/12/feedback-loops-background-coding-agents-part-3)). No cost figures are published ([2026/6](https://engineering.atspotify.com/2026/6/code-with-claude-coding-is-no-longer-the-constraint)).

**Numbers.** Over 1,500 agent PRs merged by Nov 2025. Migration time saved 60–90% ([Part 1](https://engineering.atspotify.com/2025/11/spotifys-background-coding-agent-part-1)). A Java migration across backend services took three days. PR frequency rose 76% ([2026/6](https://engineering.atspotify.com/2026/6/code-with-claude-coding-is-no-longer-the-constraint)). One dataset migration saved an estimated 10 engineering weeks ([Part 4](https://engineering.atspotify.com/2026/4/background-coding-agents-dataset-migrations-honk-part-4)).

**Failures.** Three failure modes in rising severity: no PR, a PR that fails CI, and a PR that passes CI but is wrong ([Part 3](https://engineering.atspotify.com/2025/12/feedback-loops-background-coding-agents-part-3)). Causes include thin tests, scope creep, and agents unable to run builds. Verifiers only run on Linux x86 ([Part 3](https://engineering.atspotify.com/2025/12/feedback-loops-background-coding-agents-part-3)). Agents do measurably worse in fragmented codebases ([2026/6](https://engineering.atspotify.com/2026/6/code-with-claude-coding-is-no-longer-the-constraint)).

**Xirp.** Xirp is a vendor-neutral session manager for Claude Code, Gemini CLI and Codex. Spotify says 1,300+ engineers use it ([SpotifyEng on X](https://x.com/SpotifyEng/status/2086795659651191106)). Worktree isolation, session forking, agent swapping and dependent session chains are reported by secondary sources ([Better Stack](https://betterstack.com/community/guides/ai/xirp-agent/)). **[Unconfirmed from primary]** Transcripts flowing back into Spotify Portal as shared knowledge is also secondary ([Better Stack](https://betterstack.com/community/guides/ai/xirp-agent/)). **[Unconfirmed]**

## Stripe: Minions

**Primary sources:** [Part 1](https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents), [Part 2](https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents-part-2).

**Intake.** Most runs start by tagging the app in a Slack thread. The minion reads the whole thread and linked content. CLI, web, the docs platform, the feature flag platform and the ticketing UI can also start runs. When CI finds a flaky test, it files a ticket with a button that starts a minion ([Part 1](https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents)).

**Planning.** Blueprints are code-defined workflows. Deterministic nodes (linters, push) make no LLM calls. Agent nodes implement or fix CI. Teams write their own blueprints, for example for migrations ([Part 2](https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents-part-2)).

**Isolation.** Each run gets its own devbox, an EC2 instance from a warm pool, ready in about 10 seconds. Devboxes sit in the QA environment with no production data, production services or open internet egress. So minions run with full permissions and no prompts ([Part 1](https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents), [Part 2](https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents-part-2)). Stripe says worktrees would not scale for it ([Part 1](https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents)).

**Context and tools.** Rule files are scoped to subdirectories or file patterns and load only when relevant. Global rules are rare ([Part 2](https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents-part-2)). Toolshed is one MCP server with nearly 500 tools. Minions get a small curated subset ([Part 2](https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents-part-2)).

**Verification.** A lint daemon caches results so local lint takes under 5 seconds ([Part 1](https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents)). CI runs, autofixes apply, and the agent gets one local fix attempt. After the second CI run the branch goes to a human. Two CI rounds is the cap, chosen for cost and diminishing returns ([Part 2](https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents-part-2)).

**Merge.** An engineer reviews the PR and asks another engineer to review it. They can send further instructions or edit by hand ([Part 1](https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents)).

**Cost and outcomes.** The only outcome metric published is weekly merged PRs. No cost figures ([Part 1](https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents)).

**Numbers.** Over 1,000 minion-only PRs merged per week in Part 1, over 1,300 in Part 2 ([Part 2](https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents-part-2)). Over 3 million tests ([Part 1](https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents)).

**Limits.** Some runs are not fully correct and need human follow-up ([Part 1](https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents)). No failure rates are published ([Part 2](https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents-part-2)).

## Ramp: Inspect

**Primary sources:** [Why we built our background agent](https://engineering.ramp.com/post/why-we-built-our-background-agent), [Modal case study](https://modal.com/blog/how-ramp-built-a-full-context-background-coding-agent-on-modal) (vendor marketing). Secondary: [Pragmatic Engineer](https://newsletter.pragmaticengineer.com/p/why-ramp-built-inspect) (partly paywalled).

**Intake.** Web UI, Slack, a Chrome extension, or a PR comment. A fast model guesses the target repo from a Slack message and can answer "unknown" to ask the user ([Ramp](https://engineering.ramp.com/post/why-we-built-our-background-agent)). Sentry or Datadog alerts can create draft PRs ([Pragmatic Engineer](https://newsletter.pragmaticengineer.com/p/why-ramp-built-inspect)).

**Isolation.** Each session runs in a Modal sandbox from a per-repo snapshot rebuilt every 30 minutes. Edits are blocked until the sync to head finishes ([Ramp](https://engineering.ramp.com/post/why-we-built-our-background-agent)). Sandboxes hold Postgres, Redis, Temporal, RabbitMQ, a VS Code server and a VNC Chromium ([Modal](https://modal.com/blog/how-ramp-built-a-full-context-background-coding-agent-on-modal)). Debugging uses a sanitized read-only production replica ([Pragmatic Engineer](https://newsletter.pragmaticengineer.com/p/why-ramp-built-inspect)).

**Verification.** Backend work runs tests, reads telemetry and queries feature flags. Frontend work takes before and after screenshots ([Ramp](https://engineering.ramp.com/post/why-we-built-our-background-agent)).

**Merge.** The PR is opened with the requesting user's GitHub token, so the user is the author and cannot approve their own change ([Ramp](https://engineering.ramp.com/post/why-we-built-our-background-agent)). A webhook tracks merges and closures ([Ramp](https://engineering.ramp.com/post/why-we-built-our-background-agent)).

**Outcomes.** The main metric is sessions that end in a merged PR ([Ramp](https://engineering.ramp.com/post/why-we-built-our-background-agent)). Share of merged PRs rose from about 30% ([Ramp](https://engineering.ramp.com/post/why-we-built-our-background-agent)) to about half ([Modal](https://modal.com/blog/how-ramp-built-a-full-context-background-coding-agent-on-modal)) to about 75% by May 2026, with over a million sessions by July ([Pragmatic Engineer](https://newsletter.pragmaticengineer.com/p/why-ramp-built-inspect)). Over 80% of Inspect is written by Inspect ([Modal](https://modal.com/blog/how-ramp-built-a-full-context-background-coding-agent-on-modal)).

**Failures.** The v1 Chrome extension was not adopted. Larger work often starts in Inspect and moves to local development ([Pragmatic Engineer](https://newsletter.pragmaticengineer.com/p/why-ramp-built-inspect)). Cost is not stated.

## Cloudflare and Astro: the issue-zero factory (Aug 2026)

**Primary source:** [How we built a software factory to drive Astro's GitHub issue count to zero](https://blog.cloudflare.com/astro-issue-triage/), 2026-08-04.

**Intake.** Every new issue gets a "triage needed" label. Labels are the only state. The pipeline reads the issue's comments to see where it stands ([Cloudflare](https://blog.cloudflare.com/astro-issue-triage/)).

**Phases.** Each phase is an isolated subagent: reproduce (clone the reporter's repro), diagnose (add instrumentation), verify (is it a bug or intended?), fix (turn the repro into failing unit tests, then fix). Each writes `report.md` for the next ([Cloudflare](https://blog.cloudflare.com/astro-issue-triage/)).

**Isolation.** Runs in GitHub Actions with separate read and write GitHub tokens ([Cloudflare](https://blog.cloudflare.com/astro-issue-triage/)). The permission model is not detailed.

**Verification.** Reproduction comes first. A fix publishes a preview release with pkg.pr.new. The original reporter confirms the fix before a PR opens ([Cloudflare](https://blog.cloudflare.com/astro-issue-triage/)). The human merge step is not described.

**Harness rollout.** The triage skill was built and tested locally, then run unchanged in an Action. The logic moved to a standalone `triagebot-action` repo with its own tests. Models are set per action ([Cloudflare](https://blog.cloudflare.com/astro-issue-triage/)).

**Numbers.** Open issues fell from over 200 to about 30 ([Cloudflare](https://blog.cloudflare.com/astro-issue-triage/)). Cost is not stated.

**Failures.** On a run of HMR bugs, the bot kept editing one `if` condition that had no test coverage, causing regressions. A descriptive code comment stopped it. The team reads agent failures as signs of missing docs, unclear boundaries or thin tests ([Cloudflare](https://blog.cloudflare.com/astro-issue-triage/)). Prompt injection handling is not discussed.

## Factory.ai: Factory 2.0 (Jun 2026)

**Primary source:** [Factory 2.0: From coding agents to software factories](https://factory.com/news/software-factory).

The post names stages only: signals are triaged, planned, built, tested, reviewed, secured, shipped and monitored ([Factory](https://factory.com/news/software-factory)). It defines four tiers: single Droids or skills, recurring Automations, Droid Computers for persistent remote execution, and Missions that split work into parallel tracks over hours or days ([Factory](https://factory.com/news/software-factory)). A router picks models by cost, performance or speed ([Factory](https://factory.com/news/software-factory)).

The post does not describe verification, isolation, merge policy, config rollout or metrics. It is mostly positioning ([Factory](https://factory.com/news/software-factory)). A dashboard showing 198 signals and 165 PRs in a week appears only in a social post ([X post](https://x.com/mark_k/status/2066608652166041679)). **[Unconfirmed]** Mission length figures (average 2 hours, longest 40 days) come from a Qiita article citing Factory ([Qiita](https://qiita.com/null_nil_None/items/4d91ce963ff522483fcc)). **[Unconfirmed]**

## Warp: Factories (Aug 2026)

**Primary sources:** [Factory definition syntax](https://docs.warp.dev/factories/factory-as-code/), [How factories work](https://docs.warp.dev/factories/how-factories-work/), [Factory as code](https://www.warp.dev/blog/software-factory-as-code), [Self-improving factories](https://www.warp.dev/blog/agent-self-improving-software-factories), [WarpBench](https://warp.dev/factories/benchmarks/warpbench). Secondary: [TechCrunch](https://techcrunch.com/2026/08/18/warps-new-system-is-an-out-of-the-box-software-factory-for-ai-development/).

**Factory as code.** A `factory.yaml` plus `agents/`, `automations/`, `runners/`, `skills/`, `webhooks/`, `scorers/` and `benchmarks/` directories ([Warp blog](https://www.warp.dev/blog/software-factory-as-code)). A validation service reports errors by file and line ([docs](https://docs.warp.dev/factories/factory-as-code/)).

**Intake.** Automations fire on GitHub events, schedules or webhooks. Webhooks check signatures. Warp's Sentry example treats the alert as untrusted and opens a draft fix only when the failure is clear-cut ([Warp blog](https://www.warp.dev/blog/software-factory-as-code)). A foreman agent is the entry point. It asks when requirements are unclear ([docs](https://docs.warp.dev/factories/how-factories-work/)).

**Isolation.** Each agent runs in its own cloud environment (Docker, k8s or direct) ([Warp blog](https://www.warp.dev/blog/software-factory-as-code)).

**Verification.** The review stage is advisory. Default human gates are spec approval, answering questions and merge. Branch protection enforces human-only merges ([docs](https://docs.warp.dev/factories/how-factories-work/)). Scorers are agents that grade finished runs 0 to 1 with labels, a `passingScore` and a `samplingRate` ([Warp blog](https://www.warp.dev/blog/software-factory-as-code)). Default scorers cover correctness, cost efficiency, verbosity, task and procedure compliance and code quality ([self-improving](https://www.warp.dev/blog/agent-self-improving-software-factories)).

**Harness rollout.** Scorers flag failures. A scheduled self-improvement agent groups them and proposes changes to skills or the factory definition as PRs. Humans review and merge. Nothing is adopted on its own ([self-improving](https://www.warp.dev/blog/agent-self-improving-software-factories)). Benchmarks replay past tasks while changing one variable ([Warp blog](https://www.warp.dev/blog/software-factory-as-code)). No canary or staged rollout is described ([Warp blog](https://www.warp.dev/blog/software-factory-as-code)).

**Cost and outcomes.** Metrics include PR throughput, cost per PR, human touchpoints per PR and estimated savings ([self-improving](https://www.warp.dev/blog/agent-self-improving-software-factories)). WarpBench used 30 tasks drawn from past runs. Each run rehydrates the original code and factory config from git ([WarpBench](https://warp.dev/factories/benchmarks/warpbench)). Switching the implementation model cut median cost per completed PR from $81.13 to $19.06 with merge rate unchanged. Task compliance rose from 69% to 87%. The full benchmark run cost $2,130.57 ([WarpBench](https://warp.dev/factories/benchmarks/warpbench)).

**Numbers and limits.** Warp automates "30 to 35%" of its own tasks weekly, per its CEO ([TechCrunch](https://techcrunch.com/2026/08/18/warps-new-system-is-an-out-of-the-box-software-factory-for-ai-development/)). Benchmarks assume future tasks look like past ones. The set is small and judged by LLMs ([WarpBench](https://warp.dev/factories/benchmarks/warpbench)).

## Nx: a factory is a workflow, not a product

**Primary source:** [A Software Factory Is a Workflow, Not a Product](https://nx.dev/blog/software-factory-workflow-not-product), Victor Savkin, Aug 2026.

The factory is a script of about 400 lines run by a macOS LaunchAgent ([Nx](https://nx.dev/blog/software-factory-workflow-not-product)). It exits if it already ran today. It queries Linear for Todo issues labeled `factory`. A cheap classifier asks whether an agent can solve each one alone, and skips it if not. It then starts one session per issue and moves the issue to "In Progress" ([Nx](https://nx.dev/blog/software-factory-workflow-not-product)).

Inside a session the agent debriefs from institutional memory, provisions fresh copies of the relevant repos, implements, runs an adversarial review for non-trivial changes, opens PRs, gets CI green and records what it did ([Nx](https://nx.dev/blog/software-factory-workflow-not-product)). Humans label issues and review PRs. A second workflow builds a dashboard of pre-reviewed PRs ([Nx](https://nx.dev/blog/software-factory-workflow-not-product)).

Savkin prefers recording what was built over upfront PRDs, since plans drift ([Nx](https://nx.dev/blog/software-factory-workflow-not-product)). He says products fail on cross-repo work and brownfield code. Output is often near-complete and needs follow-up ([Nx](https://nx.dev/blog/software-factory-workflow-not-product)). The tooling is Nx's own Polygraph, so the post also sells it ([Nx](https://nx.dev/blog/software-factory-workflow-not-product)).

## Uber: managed agents and cost control

**Primary sources:** [Running a Software Factory Efficiently at Uber Scale](https://www.uber.com/us/en/blog/efficient-software-factory/), Aug 2026. The X version returned 403. uReview numbers are from secondary summaries of Uber's blog and an AI Engineer talk ([ZenML](https://www.zenml.io/llmops-database/ai-powered-code-review-system-at-scale), [AI Engineer talk](https://ai.engineer/talks/EL123UNokkI-building-ureview-ubers-multi-agent-code-review)).

**Intake.** Managed agents run without a human starting each session. They do code review, CI self-healing, end-to-end PRs with visual checks, alert triage, debugging and maintenance ([Uber](https://www.uber.com/us/en/blog/efficient-software-factory/)). Intake and merge gating are not described in detail ([Uber](https://www.uber.com/us/en/blog/efficient-software-factory/)).

**Verification.** uReview is benchmarked on real PRs with known bugs graded easy, medium and hard. It is scored on precision, recall, F1, cost per review, latency and noise ([Uber](https://www.uber.com/us/en/blog/efficient-software-factory/)). An internal SWE benchmark built from monorepo PRs picks models ([Uber](https://www.uber.com/us/en/blog/efficient-software-factory/)). uReview comments are graded, filtered and deduplicated before developers see them ([ZenML](https://www.zenml.io/llmops-database/ai-powered-code-review-system-at-scale)). **[Secondary]** Uber reported that precision matters more than volume, and that style comments rated poorly ([ZenML](https://www.zenml.io/llmops-database/ai-powered-code-review-system-at-scale)). **[Secondary]**

**Cost and outcomes.** Spend is split as users × sessions/user × turns/session × requests/turn × tokens/request × price/token ([Uber](https://www.uber.com/us/en/blog/efficient-software-factory/)). Engineers see live session spend in their status line. A session dashboard flags 16 waste patterns, such as Opus on simple sessions or expired caches, each with a dollar impact. Slack alerts fire at 50, 80 and 100% of expected spend ([Uber](https://www.uber.com/us/en/blog/efficient-software-factory/)). Managed agents are tracked by cost per merged PR, review, alert and cleanup, plus revert rate, F1 and MTTR ([Uber](https://www.uber.com/us/en/blog/efficient-software-factory/)).

**Harness rollout.** One wrapper handles install, config, auth and cost visibility for every harness. Defaults: compaction at 400K tokens and medium reasoning. Prompt cache TTL moved to 1 hour for interactive sessions ([Uber](https://www.uber.com/us/en/blog/efficient-software-factory/)). MCP tools are exposed as CLI commands with tool search, since loading schemas cost 50K–70K tokens per session ([Uber](https://www.uber.com/us/en/blog/efficient-software-factory/)).

**Numbers.** Over 70% of PRs are attributed to agents. 3,600+ skills, 30K+ skill runs a day. Cost per session fell 52% from its June peak ([Uber](https://www.uber.com/us/en/blog/efficient-software-factory/)). A 24M-node context graph made one query correct in 38 seconds instead of wrong in about 20 minutes ([Uber](https://www.uber.com/us/en/blog/efficient-software-factory/)). An earlier figure of 11% of PRs opened by agents comes from a March 2026 talk summary ([Pragmatic Engineer](https://newsletter.pragmaticengineer.com/p/slow-down-to-speed-up?open=false)). **[Unconfirmed]**

**Limits.** Savings are specific to Uber's setup ([Uber](https://www.uber.com/us/en/blog/efficient-software-factory/)).

## DoorDash: Agentic Orchestrator

**Primary source:** [doordash-oss/agentic-orchestrator](https://github.com/doordash-oss/agentic-orchestrator). The DoorDash blog post returned 403. Its framing, "a boring state-machine-driven orchestrator", is from a search snippet ([DoorDash blog](https://careersatdoordash.com/blog/engineers-journey-long-running-ai-agents/)). **[Unconfirmed]**

**Phases.** The Large profile runs Inquire, Research, Design, then a roadmap loop, Final Review and Publish. Each roadmap phase gets its own plan. A tracer-bullet phase comes first, and later TDD phases fill in coverage ([repo](https://github.com/doordash-oss/agentic-orchestrator)).

**Verification.** Plan critics (architecture, structure, scope, plus security, performance and testing for high-risk work) run in parallel. Final Review runs the product and full test suites. Later review rounds rerun only the axes that asked for changes ([repo](https://github.com/doordash-oss/agentic-orchestrator)). When the fixer disputes a finding, it asks the human. The answer goes into a decisions file that later reviewers read ([repo](https://github.com/doordash-oss/agentic-orchestrator)).

**Isolation.** One git worktree per feature. Cleanup is manual ([repo](https://github.com/doordash-oss/agentic-orchestrator)).

**Limits.** `max_iterations: 10`, `max_consecutive_failures: 3`, `max_consecutive_no_progress: 3`. Three change requests in a row on one axis asks the human ([repo](https://github.com/doordash-oss/agentic-orchestrator)). Default models: Sonnet for research, Opus for planning and implementation, a Codex model for review ([repo](https://github.com/doordash-oss/agentic-orchestrator)).

## Other strong cases

**OpenAI Symphony spec.** It polls a tracker, checks eligibility by state and labels, and orders by priority then age ([SPEC §8](https://raw.githubusercontent.com/openai/symphony/main/SPEC.md)). Each issue gets a deterministic workspace with four lifecycle hooks ([SPEC §9](https://raw.githubusercontent.com/openai/symphony/main/SPEC.md)). `WORKFLOW.md` holds YAML settings and the prompt. Edits reload live, and invalid edits keep the last good config ([SPEC §5–6](https://raw.githubusercontent.com/openai/symphony/main/SPEC.md)). Stalled runs are killed and retried with capped backoff ([SPEC §8.4–8.5](https://raw.githubusercontent.com/openai/symphony/main/SPEC.md)). Token totals are counted as deltas to avoid double counting ([SPEC §13.5](https://raw.githubusercontent.com/openai/symphony/main/SPEC.md)). Agents submit proof of work: CI status, review feedback, complexity analysis and walkthrough videos ([repo](https://github.com/openai/symphony)).

**Vercel AI SDK.** GitHub webhooks feed a queue. All issue text and links are untrusted ([Vercel](https://vercel.com/blog/building-a-software-factory-for-ai-sdk)). Each agent runs in its own sandbox with only its task's secrets, behind a network shield ([Vercel](https://vercel.com/blog/building-a-software-factory-for-ai-sdk)). An analysis agent writes a probe to test the behavior on `main` before any fix. A review agent scores side-effect, performance and compatibility risk. A team member must approve every merge ([Vercel](https://vercel.com/blog/building-a-software-factory-for-ai-sdk)). Every run ends as success, flawed, blocked or manual. Flawed runs become prompt fixes or new eval cases. Blocked runs become provisioning work ([Vercel](https://vercel.com/blog/building-a-software-factory-for-ai-sdk)). After four weeks it wrote 25–35% of merged PRs a week and closed over 75% of issues closed in July ([Vercel](https://vercel.com/blog/building-a-software-factory-for-ai-sdk)).

**Augment Code.** Agents were added where work piled up, not in lifecycle order ([Augment](https://www.augmentcode.com/blog/beyond-ai-coding-agents-how-we-built-augments-software-factory)). A Risk Analyzer auto-approves low-risk PRs. A Verifier produces runtime evidence such as screenshots and logs ([Augment](https://www.augmentcode.com/blog/beyond-ai-coding-agents-how-we-built-augments-software-factory)). Over 17,200 merged PRs, median time to merge fell from 11.2 to 3.1 hours and 14-day revert rate from 1.9% to 0.4%. They say it is a longitudinal case study, not a controlled experiment ([Augment](https://www.augmentcode.com/blog/beyond-ai-coding-agents-how-we-built-augments-software-factory)).

**Shopify River.** Slack @-mentions in public channels only, so every session is a public transcript ([Shopify](https://shopify.engineering/under-the-river)). The agent loop runs outside the disposable sandbox. Session state lives in an append-only Postgres event log that survives sandbox death ([Shopify](https://shopify.engineering/under-the-river)). River co-authored one in eight merged PRs. In 30 days it ran 59,918 sessions with a median of 19 minutes and 50 tool calls ([Shopify](https://shopify.engineering/under-the-river)).

**Anthropic C compiler.** Sixteen agents ran in Docker containers against a shared bare git repo, claiming tasks with lock files and no orchestrator ([Anthropic](https://www.anthropic.com/engineering/building-c-compiler)). GCC served as a known-good oracle, so agents could localize kernel bugs file by file ([Anthropic](https://www.anthropic.com/engineering/building-c-compiler)). A `--fast` mode ran a deterministic 1% or 10% sample per agent ([Anthropic](https://www.anthropic.com/engineering/building-c-compiler)). About 2,000 sessions cost just under $20,000 ([Anthropic](https://www.anthropic.com/engineering/building-c-compiler)). Regressions were frequent until a CI gate was added late. One agent ran `pkill -9 bash` and killed its own loop ([Anthropic](https://www.anthropic.com/engineering/building-c-compiler)).

**Meta ACH (verification, not a factory).** Engineers describe a fault class in plain text. An LLM generates mutants, then tests that kill the uncaught ones ([Meta](https://engineering.fb.com/2025/02/05/security/revolutionizing-software-testing-llm-powered-bug-catchers-meta-ach/)). Engineers accepted 73% of its tests in test-athons ([paper](https://arxiv.org/pdf/2501.12862)). A follow-up applies this "just in time" to risky diffs ([paper](https://arxiv.org/pdf/2601.22832)).

## How our toolkit compares

Our setup is one operator on one machine. The cases above are mostly teams of hundreds with cloud sandboxes. Where they match, it is in guides and deterministic sensors. Where they differ, it is in intake, isolation, hidden evaluation and outcome records.

| Mechanism in the cases | Our nearest piece | Gap |
|---|---|---|
| Short AGENTS.md as a map into versioned docs ([OpenAI](https://openai.com/index/harness-engineering/)); scoped rule files ([Stripe](https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents-part-2)) | Shared AGENTS rules, skills, Agent Practice Docs | Close match. We have no "quality grade per module" document that changes over time. |
| Lint errors with fix instructions; layer rules ([OpenAI](https://openai.com/index/harness-engineering/)) | Sprawl import charters, budgets, ruff, basedpyright, clippy | Close match. Check whether Sprawl messages tell the agent how to fix. |
| Verifiers behind one tool, terse output, stop hook ([Spotify](https://engineering.atspotify.com/2025/12/feedback-loops-background-coding-agents-part-3)) | `just check`, Sprawl Stop hook | Close match. Output trimming is not checked. |
| Scope judge: diff vs. original prompt ([Spotify](https://engineering.atspotify.com/2025/12/feedback-loops-background-coding-agents-part-3)) | Adversarial review panel, language reviewers | Our reviewers judge code quality. None compares the diff with the original request. |
| Holdout scenarios judged by a model; satisfaction score ([StrongDM](https://factory.strongdm.ai/)) | Hand-run skill scenarios in `agents/cases/` | Known gap. |
| Digital twins of external services ([DTU](https://factory.strongdm.ai/techniques/dtu)); known-good oracle ([Anthropic](https://www.anthropic.com/engineering/building-c-compiler)) | None | New gap: no fakes for GitHub, Linear, Obsidian or B2, and no oracle-based checks. |
| Fixed loop caps ([Stripe](https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents-part-2), [DoorDash](https://github.com/doordash-oss/agentic-orchestrator)) | agent-runs stuck, no-progress and gate-rate rules | Close match, but in observe mode. |
| Deterministic steps between agent steps ([Stripe Blueprints](https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents-part-2), [Attractor](https://raw.githubusercontent.com/strongdm/attractor/main/attractor-spec.md)) | orchestrate-run units, Superpowers plans | Partial. Our gates live in prose skills, not in a pipeline graph with goal gates and checkpoints. |
| Run outcome labels: success, flawed, blocked, manual ([Vercel](https://vercel.com/blog/building-a-software-factory-for-ai-sdk)) | agent-runs `events.jsonl` | Known gap (no per-run outcome record). The Vercel labels are a ready schema. |
| Cost per merged PR, revert rate ([Uber](https://www.uber.com/us/en/blog/efficient-software-factory/)) | agent-quota model picker | Known gap. |
| Benchmark from your own past tasks before switching models or prompts ([WarpBench](https://warp.dev/factories/benchmarks/warpbench), [Uber](https://www.uber.com/us/en/blog/efficient-software-factory/)) | agent-quota picks by quota, not measured quality | New gap. |
| Self-improvement proposals as PRs a human merges ([Warp](https://www.warp.dev/blog/agent-self-improving-software-factories)) | knowledge-remember proposals, auto-approved, nightly AI review | We go further than Warp on autonomy. Nobody else auto-approves rule changes. The nightly review is our only check. |
| Last-known-good config on bad edits ([Symphony](https://raw.githubusercontent.com/openai/symphony/main/SPEC.md)) | None | New gap: a broken rule or skill edit applies at once. |
| Background garbage collection and doc gardening ([OpenAI](https://openai.com/index/harness-engineering/)) | Sprawl observe mode, doc check, doc-cleanup skills | Partial. Our cleanup runs when asked, not on a schedule that opens small changes. |
| Mutation-guided tests ([Meta ACH](https://engineering.fb.com/2025/02/05/security/revolutionizing-software-testing-llm-powered-bug-catchers-meta-ach/)) | None | Known gap. |
| Reproduce first, then failing test, then fix ([Cloudflare](https://blog.cloudflare.com/astro-issue-triage/), [Vercel](https://vercel.com/blog/building-a-software-factory-for-ai-sdk)) | Superpowers TDD and systematic-debugging | Close match in skills. Not enforced as a gate. |
| Worktree per unit ([DoorDash](https://github.com/doordash-oss/agentic-orchestrator)); per-worktree app and observability ([OpenAI](https://openai.com/index/harness-engineering/)) | orchestrate-run worktrees | Partial. We do not boot an isolated app or log stack per worktree. |
| Sandbox with no prod access and no open egress, so full permissions are safe ([Stripe](https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents-part-2), [Vercel](https://vercel.com/blog/building-a-software-factory-for-ai-sdk)) | None | Known gap. |
| Issue intake with a cheap "can an agent do this alone?" classifier ([Nx](https://nx.dev/blog/software-factory-workflow-not-product)); label state machine ([Cloudflare](https://blog.cloudflare.com/astro-issue-triage/)) | None | Known gap. |
| Decisions file read by later reviewers ([DoorDash](https://github.com/doordash-oss/agentic-orchestrator)) | decision-records skill, handoffs | Close match. Reviewers may not be told to read it. |
| Durable append-only session log ([Shopify](https://shopify.engineering/under-the-river)); immutable trace store ([StrongDM cxdb](https://simonw.substack.com/p/how-strongdms-ai-team-build-serious)) | `events.jsonl`, Claude transcripts | Partial. Transcripts are not linked to runs or outcomes. |
| Dated model-per-role log ([StrongDM weather report](https://factory.strongdm.ai/weather-report)) | agent-quota picker | New gap: no dated record of why a model was assigned a role. |

## Gaps beyond the known list

1. **No scope judge.** Nothing checks the diff against the original request. Spotify's judge vetoes a quarter of sessions for this alone ([Spotify](https://engineering.atspotify.com/2025/12/feedback-loops-background-coding-agents-part-3)).
2. **No fakes or oracles for external systems.** Unattended runs that touch GitHub, the vault or cloud mounts have nothing safe to test against ([DTU](https://factory.strongdm.ai/techniques/dtu)).
3. **No benchmark from our own past tasks.** Model and prompt changes are not measured before adoption ([WarpBench](https://warp.dev/factories/benchmarks/warpbench)).
4. **Rule changes have no last-known-good fallback or canary.** Auto-approval applies a proposal everywhere at once. No case we found auto-approves rule changes at all.
5. **No evals for our AI sensors.** Spotify names this gap for its judge ([Spotify](https://engineering.atspotify.com/2025/12/feedback-loops-background-coding-agents-part-3)). Uber scores uReview on precision and recall against seeded bugs ([Uber](https://www.uber.com/us/en/blog/efficient-software-factory/)). We do not measure our reviewers.
6. **No scheduled cleanup job that opens small changes** ([OpenAI](https://openai.com/index/harness-engineering/)).
7. **No untrusted-input rule for intake text.** Vercel and Warp treat issue and alert text as untrusted ([Vercel](https://vercel.com/blog/building-a-software-factory-for-ai-sdk), [Warp](https://www.warp.dev/blog/software-factory-as-code)). We will need this once intake exists.
8. **No requester-is-author rule.** Ramp opens PRs under the requester's identity so they cannot approve their own change ([Ramp](https://engineering.ramp.com/post/why-we-built-our-background-agent)). For one operator, the analogue is never letting the authoring agent also issue the final verdict.

## Further reading

- [Attractor spec](https://github.com/strongdm/attractor): the most detailed open spec for a gated agent pipeline, with goal gates, checkpoints and per-node models.
- [Symphony SPEC.md](https://raw.githubusercontent.com/openai/symphony/main/SPEC.md): a concrete design for tracker-driven runs, stall detection and hot-reloaded config.
- [DoorDash agentic-orchestrator](https://github.com/doordash-oss/agentic-orchestrator): open code for loop caps, review axes and a decisions file we could copy.
- [Spotify's judge system prompt in Part 3](https://engineering.atspotify.com/2025/12/feedback-loops-background-coding-agents-part-3): a ready starting point for a scope judge.
- [Meta ACH paper](https://arxiv.org/pdf/2501.12862) and [just-in-time catching](https://arxiv.org/pdf/2601.22832): mutation-guided tests aimed at risky diffs, a cheaper path than full mutation testing.
- [Warp scorer docs](https://docs.warp.dev/factories/factory-as-code/) and [WarpBench](https://warp.dev/factories/benchmarks/warpbench): a scorer file format and a method for benchmarks built from past runs.
- [Anthropic sandbox-runtime](https://github.com/anthropics/sandbox-runtime): OS-level sandboxing without containers, which fits a single machine.
- [Dagger container-use](https://github.com/dagger/container-use) and [Buildkite Cleanroom](https://github.com/buildkite/cleanroom): per-agent containers or microVMs with deny-by-default egress.
- [GitHub Agentic Workflows](https://github.com/github/gh-aw): locked-down Actions for agents, a path to CI in more of our repos.
- [Uber's cost post](https://www.uber.com/us/en/blog/efficient-software-factory/): the cost formula and 16 waste patterns could seed our per-run record.
- [Vercel AI SDK factory](https://vercel.com/blog/building-a-software-factory-for-ai-sdk): the success, flawed, blocked, manual outcome labels and how each feeds back.
- [Anthropic C compiler](https://www.anthropic.com/engineering/building-c-compiler): oracle testing, sampled fast test modes and lock-file task claims without an orchestrator.
- [Shopify River](https://shopify.engineering/under-the-river): an append-only session log that outlives the sandbox.
- [Pragmatic Engineer on OpenAI, Section 4](https://newsletter.pragmaticengineer.com/p/openai-software-factory): the paywalled part covers tooling and debugging practice.

## Three more sources, read on 2026-12-02

### Spotify Honk Part 2: context engineering

- Spotify prefers large static prompts, because they can be versioned, tested and evaluated ([Part 2](https://engineering.atspotify.com/2025/11/context-engineering-background-coding-agents-part-2)).
- A prompt should describe the end state, not the steps, and give a goal the agent can check, ideally as tests. "Make this code better" is its example of a poor prompt ([Part 2](https://engineering.atspotify.com/2025/11/context-engineering-background-coding-agents-part-2)).
- Prompts reused across repos must say when the change does not apply, because agents act eagerly. One change per prompt, with a few code examples ([Part 2](https://engineering.atspotify.com/2025/11/context-engineering-background-coding-agents-part-2)).
- The agent gets few tools on purpose: a verify tool over MCP that runs formatters, linters and tests and summarizes their logs; a git tool with no push and no way to change `origin`; and a Bash allowlist. Code search and documentation tools are not exposed. People put the context in the prompt instead ([Part 2](https://engineering.atspotify.com/2025/11/context-engineering-background-coding-agents-part-2)).
- After a session, the agent is asked what the prompt lacked ([Part 2](https://engineering.atspotify.com/2025/11/context-engineering-background-coding-agents-part-2)).
- Its earlier loop allowed 10 turns per session and 3 retries. It ran out of turns on edits across many files and forgot the task once its context filled ([Part 2](https://engineering.atspotify.com/2025/11/context-engineering-background-coding-agents-part-2)).
- Open problems Spotify names: prompts still evolve by trial and error, no structured way to compare prompts or models, and no way to tell if a merged PR solved the original problem ([Part 2](https://engineering.atspotify.com/2025/11/context-engineering-background-coding-agents-part-2)).

### LaunchDarkly: rewriting a legacy React UI

- The target was about 66,000 lines of React in over 400 files. Two senior engineers, Claude Code, six weeks and a $10K inference budget, for full functional and visual parity ([LaunchDarkly](https://launchdarkly.com/blog/building-a-software-factory-on-our-scariest-code/)).
- They prepared the repo first: context files, faster build, lint and type-check loops, agentic review, and Meticulous for visual regression tests ([LaunchDarkly](https://launchdarkly.com/blog/building-a-software-factory-on-our-scariest-code/)).
- The old code was the spec. Agents were asked to extract what a view does, then asked again whether they got everything. Each pass found missed behavior ([LaunchDarkly](https://launchdarkly.com/blog/building-a-software-factory-on-our-scariest-code/)).
- They planned 22 phases and ended with 34 after finding skipped features ([LaunchDarkly](https://launchdarkly.com/blog/building-a-software-factory-on-our-scariest-code/)).
- Aiming for a fully autonomous dark factory led to "Rube Goldberg development": time went into orchestration instead of delivery. They switched to phase-by-phase work with a person steering, which gave better results ([LaunchDarkly](https://launchdarkly.com/blog/building-a-software-factory-on-our-scariest-code/)).
- Everything merged behind feature flags, so code could merge quickly while exposure stayed controlled. Review then became the bottleneck ([LaunchDarkly](https://launchdarkly.com/blog/building-a-software-factory-on-our-scariest-code/)).
- Specs and plans added overhead; next time the author would lean on the existing code as the spec ([LaunchDarkly](https://launchdarkly.com/blog/building-a-software-factory-on-our-scariest-code/)).
- Result: about 39,000 lines of TypeScript and CSS in over 380 files, about $7K spent. The four-week estimate was not met in six weeks, and customer rollout was still pending ([LaunchDarkly](https://launchdarkly.com/blog/building-a-software-factory-on-our-scariest-code/)).

### madewithlove: owning the factory

- The factory only works when the team owns it. It becomes the written definition of what the team counts as good engineering ([madewithlove](https://madewithlove.com/blog/owning-the-software-factory/)).
- Work starts from a GitHub issue and a planning step. Three agent sessions run in sequence, implement, review and fix, joined by GitHub Actions, and end in a pull request ([madewithlove](https://madewithlove.com/blog/owning-the-software-factory/)).
- Existing CI is the baseline check. Evals are proposed for comparing models ([madewithlove](https://madewithlove.com/blog/owning-the-software-factory/)).
- Each run posts progress to a Slack thread, so the issue, the PR and the thread record what happened ([madewithlove](https://madewithlove.com/blog/owning-the-software-factory/)).
- Running the bot under the author's personal account made its work look like his and frustrated the team. A shared service account fixed that ([madewithlove](https://madewithlove.com/blog/owning-the-software-factory/)).
- 59 pull requests so far, about half needing follow-up commits. About $2.50 per implementation run and $0.50 per review run ([madewithlove](https://madewithlove.com/blog/owning-the-software-factory/)).
- Small pull requests were accepted; a 16-file one got "a shrug at best". Trust grows by starting with low-risk work ([madewithlove](https://madewithlove.com/blog/owning-the-software-factory/)).

### What these three add for us

- Both brownfield reports found agents miss behavior unless asked again, and both kept a person steering. LaunchDarkly found that chasing full autonomy spent time on orchestration. That is a caution for our own agent-runs and orchestrate-run work.
- Spotify's verify tool, which summarizes check output, and its git tool without push, are small controls we could copy for unattended runs.
- Asking the agent what the prompt lacked is a cheap source of proposals for the steering loop.
- Feature flags let LaunchDarkly merge fast; we have no equivalent, as the coverage note already records.

