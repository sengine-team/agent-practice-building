---
kind: research
status: active
last_verified: 2026-12-07
---

# Concrete techniques behind "software factories": Lauren Tan's talk and taxonomy

Lauren Tan, known as `@poteto` and Grok Bot lead at SpaceXSI, argues that "software factory" has diffused into a meaningless label. She urges teams to focus on concrete engineering techniques they build and own in their own codebases. Her core rule pushes agent judgment down into deterministic code, static checks, tests, and runtime or formal verification. Only a thin, evaluated layer of prose rules and human review stays at the top.

Sources were read on 2026-12-07. Primary sources include Tan's AI Engineer CODE 2026 talk ["All Code Is Slop (Except Mine)"](https://www.youtube.com/watch?v=O_zcc6Xl12g), uploaded 2026-11-14 at 17:31, and its [official AI Engineer transcript and chapter write-up](https://ai.engineer/talks/O_zcc6Xl12g-all-code-is-slop-except-mine). They also include her [speaker profile](https://ai.engineer/speakers/lauren-tan), her [`pstack` plugin source](https://github.com/cursor/plugins/tree/main/pstack), and her [X post](https://x.com/poteto/status/2130046873268334977), whose full text was verified via the [AIHOT mirror](https://aihot.news/en/items/vvv37dul17gqokz1zmxrrymkl), published 2026-12-08 UTC. This note complements the [case studies](case-studies.md), [verification](verification.md), [specs and steering](specs-and-steering.md), and [orchestration and operations](orchestration-and-operations.md) notes and maps Tan's seven categories onto the Agent Practices family.

## Why Tan rejects the "software factory" label

In her December 2026 X post, Tan calls `"software factory"` "a term that has been so semantically diffused to become a meaningless weasel word" ([X post mirror](https://aihot.news/en/items/vvv37dul17gqokz1zmxrrymkl)). She asks engineers to discuss concrete techniques that improve agent outcomes instead.

- Most effective techniques convert agent judgment into determinism. That produces more predictable changes, uses fewer tokens because the codebase governs itself, and avoids vendor lock-in because the team owns the code ([X post mirror](https://aihot.news/en/items/vvv37dul17gqokz1zmxrrymkl)).
- Only a "tiny sliver" of work genuinely needs agent judgment through rules or skills. Those prose artifacts must be evaluated with an eval suite to confirm they actually improve outcomes ([X post mirror](https://aihot.news/en/items/vvv37dul17gqokz1zmxrrymkl)).
- Her summary line: `"the best 'factories' are the ones you build and design yourself with your own code!"` ([X post mirror](https://aihot.news/en/items/vvv37dul17gqokz1zmxrrymkl)).

## The inverse pyramid of trust and gardening a codebase

In ["All Code Is Slop (Except Mine)"](https://ai.engineer/talks/O_zcc6Xl12g-all-code-is-slop-except-mine), Tan frames high-volume agent coding around trust in the agent's environment rather than blind trust in model output. She shipped 3,000 pull requests to production in the month before the talk, many while asleep. Reaching that level of trust took roughly six months of investing in guardrails and verification ([talk transcript, 0:42–1:54](https://ai.engineer/talks/O_zcc6Xl12g-all-code-is-slop-except-mine)).

Her **inverse pyramid of trust** orders engineering effort from the widest, cheapest-to-enforce layer down to the narrowest, costliest layer ([talk transcript, 2:03–2:56](https://ai.engineer/talks/O_zcc6Xl12g-all-code-is-slop-except-mine)):

1. **Codebase shape (deterministic):** API design, architecture, and refactoring remove error-prone choices so agents do the right thing by default.
2. **Static analysis and tests (deterministic):** lint rules, type systems, compilers, and automated tests catch mistakes the code still allows.
3. **Runtime and formal verification:** running the app, checking invariants, and proving algorithms confirm both system properties and whether the agent understood user intent.
4. **Prose and human review (narrowest layer):** rules, skills, `AGENTS.md`, and manual review handle only judgment calls that lower layers cannot decide.

Tan compares maintaining an agent-heavy repository to **gardening** ([talk transcript, 3:27–4:55](https://ai.engineer/talks/O_zcc6Xl12g-all-code-is-slop-except-mine)). Daily review volume shifted from roughly three colleague PRs in 2024 to roughly 300 PRs at the time of the talk. The codebase is one of the largest inputs an agent reads. Leftover workarounds, anti-patterns, and deprecated APIs spread like weeds as later agents copy them as the house pattern.

## Concrete architecture and lint constraints from Dune and Grok Bot

Grok Bot's team built **Dune**, an internal Electron client framework Tan compares to Next.js for Electron. Dune encodes hard-won desktop lessons as mechanical constraints ([talk transcript, 5:00–5:26](https://ai.engineer/talks/O_zcc6Xl12g-all-code-is-slop-except-mine)).

- **Ban nuance-heavy APIs in product code.** Tan's rule of thumb is that anything requiring nuance to use well produces slop. Agents repeatedly misused React's `useEffect`, so Dune restricts `useEffect` to selected framework internals and bans it in product code. Reviewers never have to debate `useEffect` exceptions on feature PRs ([talk transcript, 5:26–6:08](https://ai.engineer/talks/O_zcc6Xl12g-all-code-is-slop-except-mine)).
- **Encode context in directory names and enforce import boundaries.** At Cursor, another Electron app, agents imported main-thread code into the renderer thread and caused UI jank from long tasks. Dune puts them in two top-level directories, `electron renderer` and `electron main`, so directory names cue the agent while writing. A dependency-graph analyzer and lint rules forbid cross-imports ([talk transcript, 6:10–6:54](https://ai.engineer/talks/O_zcc6Xl12g-all-code-is-slop-except-mine)).
- **Ban self-justifying comments and move guidance into lint diagnostics.** Tan notes two prose failure modes: agents over-rotate on a minor correction into an absolute rule, or they use comments and Markdown to rationalize shortcuts. At Cursor, agents patched the clash between VS Code's imperative API and React's declarative model with `setTimeout`, `requestAnimationFrame`, and `requestIdleCallback`, adding comments explaining why each timer was justified. Later agents copied those timers until rapid timer creation triggered major garbage-collection lag. Grok Bot responded by banning roughly 99% of code comments because comments go stale, humans skip them, and they cannot enforce anything. Instead, Dune and Grok Bot put guidance in lint error messages. When code breaks a rule, the message tells the agent to fix the root cause ([talk transcript, 6:56–9:38](https://ai.engineer/talks/O_zcc6Xl12g-all-code-is-slop-except-mine)).

## Verification artifacts, formal methods, and token budgets

As code checks absorbed routine review, Grok Bot's review process shrank to inspecting **verification artifacts**: videos, screenshots, state diagrams, and formal verification output ([talk transcript, 9:40–10:02](https://ai.engineer/talks/O_zcc6Xl12g-all-code-is-slop-except-mine)).

- **Runtime verification with a feature map and reusable CLIs.** Runtime verification skills give the agent a running app and developer tools such as the Chrome DevTools Protocol. A **feature map** gives requester and agent a shared vocabulary by listing app features from the user's perspective, like a site map. **Custom CLIs** packaged with the skill let agents reuse one testable driver across runs instead of burning tokens rediscovering how to operate the app ([talk transcript, 10:02–10:48](https://ai.engineer/talks/O_zcc6Xl12g-all-code-is-slop-except-mine)).
- **Selective formal verification and property-based UI tests.** The team treats formal methods as one more layer, not a silver bullet, and reports early bug finds from three tools ([talk transcript, 10:50–11:50](https://ai.engineer/talks/O_zcc6Xl12g-all-code-is-slop-except-mine)):
  - **TLA+** to model-check multi-device, multi-platform flows such as notifications, where a single test run exercises only one interleaving.
  - **Lean** to prove algorithm properties in a custom UI virtualization library against flickering and jitter.
  - **Bombadil** for property-based UI testing against invariants while driving the interface.
- **Most tokens go to verification.** Tan cites Cindy Sridharan, who earlier struggled with subtle bugs slipping into merged patches. Six months later, Sridharan reported spending about 70% of her daily tokens on verification and 20–30% on creating patches. Tan sees the same split. Agents lower the cost of writing and maintaining strict checks that used to be uneconomical ([talk transcript, 11:51–12:52](https://ai.engineer/talks/O_zcc6Xl12g-all-code-is-slop-except-mine)).
- **User-perspective statecharts for intent review.** A passing test does not prove the agent understood what the user wanted. Tan built a `statechart` skill in [`pstack`](https://github.com/cursor/plugins/tree/main/pstack) that draws the user-facing state machine so a reviewer can compare state transitions directly against screenshots and videos ([talk transcript, 12:54–13:20](https://ai.engineer/talks/O_zcc6Xl12g-all-code-is-slop-except-mine)).

## Reported outcomes and order of operations

Grok Bot paired shipping-volume metrics with revert rate and user-facing client responsiveness ([talk transcript, 13:32–15:10](https://ai.engineer/talks/O_zcc6Xl12g-all-code-is-slop-except-mine)):

- **Volume and contributors:** The team shipped 11,000 PRs to production in one month, including Tan's 3,000 PRs. Roughly 227 contributors landed at least one PR in October, and the team cut a stable client release about once a day.
- **Revert rate:** fell on a relative basis and held steady around 0.5%. The AI Engineer write-up notes an important caveat: revert rate misses bugs fixed forward in a later PR ([talk write-up](https://ai.engineer/talks/O_zcc6Xl12g-all-code-is-slop-except-mine)).
- **Client performance:** startup time, typing responsiveness, opening new chats, and switching chats all improved relative to launch, even on Electron.

Tan warns teams against automating the outer loop first ([talk transcript, 15:11–16:54](https://ai.engineer/talks/O_zcc6Xl12g-all-code-is-slop-except-mine)). Her required sequence is:

1. Add a lint rule that stops new occurrences of a recurring mistake.
2. Clean up old examples in the repository so agents stop copying them.
3. Build reliable verification so agents can prove behavior.
4. Only then automate outer loops.

Once Grok Bot had that inner loop, cutting a release triggered a Cursor cloud project. The project boots the new build, fuzzes it like a real user, opens a fix PR for each bug, and automerges it. Automerge worked only because Dune's constraints and checks already made product PRs safe by default ([talk transcript, 16:07–16:54](https://ai.engineer/talks/O_zcc6Xl12g-all-code-is-slop-except-mine)).

## Tan's seven categories mapped onto the Agent Practices family

The table below lists all seven categories from Tan's [X post](https://aihot.news/en/items/vvv37dul17gqokz1zmxrrymkl) verbatim in structure and maps each one onto the eleven-repository Agent Practices family as it stood on 2026-12-07.

| Tan's category and techniques | What the Agent Practices family has today | Gaps for our single-operator setup |
| --- | --- | --- |
| **1. Codebase shape:** type systems, making illegal states unrepresentable, refinement types; deep modules, clear boundaries; AST codemods; deleting dead code and legacy APIs | `agent-practice-architecture` (`design-module-boundaries`, `refactor-into-modules`, `work-within-a-module`, `scope-budget`); `agent-practice-sprawl` module charters, line/complexity/clone budgets | No AST codemod workflow for cleaning up legacy patterns once a rule lands; no standing repo-gardening pass to delete deprecated patterns agents might copy; no repo pattern for banning nuance-heavy APIs or self-justifying comments |
| **2. Static analysis:** type checking, custom lint rules, formatters; architecture and import-boundary checks, dependency rules; dead-code and unused-export detection | Strongest category today: `agent-practice-builds` strict-check skills (Ruff, basedpyright, Clippy pedantic, TypeScript strict + ESLint + knip, deptry, vulture, ShellCheck, shfmt, luacheck, qmllint); `agent-practice-writing-code` PostToolUse lint and Stop typecheck hooks; `agent-practice-sprawl` `may_import` boundaries and plan-lint; `agent-practice-docs` link and lifecycle checks | Custom repo lint rules with agent-facing remediation messages are not part of strict-check templates yet; `agent-practice-sprawl` remains in `observe` mode in several repos rather than enforcing hard blocks |
| **3. Testing:** integration and end-to-end tests (fewer unit tests); snapshot/expect and golden tests; property-based testing and fuzzing; model-based, differential, and contract tests; mutation testing | `agent-practice-builds` diff-scoped `mutation-testing` skill; unit and integration test wiring behind `just check` and `just ci` | As [verification.md](verification.md) noted, behavior checks rely mostly on AI-written unit tests; no shared templates or skills for property-based testing (Hypothesis, `proptest`, `fast-check`, or Bombadil for UIs), golden/snapshot tests, or differential/contract tests |
| **4. Formal methods:** TLA+ model checking; proof assistants (Lean, Coq); SMT solvers (Z3), design by contract | None in the family today | No lightweight pattern for selective formal checks; best local candidates are concurrent state machines (`agent-practice-runs` claims/integration, `collie` message delivery, `pkexec-queued`) rather than simple CRUD code |
| **5. Runtime:** runtime verification, assertions, invariants; deterministic simulation testing (FoundationDB, Antithesis), record and replay; observability, tracing, feature flags, canary releases | `gui-sandbox` (nested Hyprland on `omarchy-main`); `agent-practice-architecture` `verify-user-flow` and `design-programmatic-interfaces` (testable CLIs/APIs alongside human UIs) | No **feature map** convention for GUI apps (`book-workbench`, `herdr`, Omarchy apps/plugins); no deterministic simulation or record-and-replay harness; no user-perceived latency or responsiveness tracking alongside change throughput |
| **6. The feedback loop:** CI gates, hermetic and reproducible builds, sandboxed environments; fast test loops, evals | `just check` / `just ci` (`agent-practice-builds`); `agent-verify` Stop hooks; `agent-practice-runs` worktrees, `tick`, `integrate` merge queue, and stall/loop limits | Hermetic sandboxing is deferred by choice for this single-operator host (see [README.md](README.md)); skill and rule eval suites are still hand-run rather than automated on change (roadmap phases 5 and 6 in [what-to-build-next](../../docs/superpowers/plans/2026-12-02-what-to-build-next.md)) |
| **7. Agent judgment:** rules, skills, prompts, and code review only for things no tool above can decide | `agent-practice-shared-knowledge` (proposals require failure, cause, risk, and re-run cases; facts searched rather than loaded; nightly review); `agent-practice-runs` `consult` and `review` modes; `local-code-review` and `adversarial-review`; `agent-practice-diagramming` (PlantUML architecture, sequence, and state diagrams) | Shared-knowledge proposals auto-approve into prose without first checking whether the fix belongs in a linter, type boundary, or hook, and without ablation evals or probation (echoing [specs-and-steering.md](specs-and-steering.md)); code review still centers on diffs rather than pairing diffs with runtime captures and user-facing statecharts |

## How this shifts priorities beside existing research

Tan's talk reinforces four conclusions already recorded in [reports/agent-runs-and-software-factory-research.md](../../reports/agent-runs-and-software-factory-research.md) and [research_notes/agent-verification-patterns/misses-to-rules.md](../agent-verification-patterns/misses-to-rules.md), and sharpens four concrete next steps:

- **Push rule proposals down the pyramid first.** Before adding a prose rule in `agent-practice-shared-knowledge` or `AGENTS.md`, check whether it belongs in code. Prefer an API constraint, a `may_import` boundary, a custom lint diagnostic with a fix message, or a hook. That directly addresses the rule-bloat and unused-rule risk in [specs-and-steering.md](specs-and-steering.md).
- **Clean legacy patterns after adding a rule.** Adding a lint rule stops new copies, but leftover workarounds still teach agents bad habits. Pairing new rules with targeted cleanup or AST codemods closes that loop.
- **Pair `verify-user-flow` with a feature map and statechart review.** We already have `design-programmatic-interfaces`, `verify-user-flow`, `gui-sandbox`, and `agent-practice-diagramming`. Adding a small user-perspective feature map per GUI app and attaching state diagrams plus screenshots/videos to review moves review toward Tan's verification-artifact model with minimal new tooling.
- **Keep inner-loop verification ahead of outer-loop scale.** Tan's six-month inner-loop prerequisite matches the roadmap's warning from LaunchDarkly and Dex Horthy: fix progress/enforce gates, run records, and rule/skill evals before expanding unattended multi-worker automation or automerge.
