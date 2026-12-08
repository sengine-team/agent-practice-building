---
kind: report
status: active
last_verified: 2026-12-08
---

# Stack review against pstack (/poteto-mode) and the agent-native factory model

Your `agent-practice-*` stack is already stronger than `pstack` on deterministic enforcement, architectural budgets, and multi-project unattended execution. Its real gaps are at the **front door for everyday single-session work**, **standard runtime verification (Layer 3)**, **low-ceremony fast-path dispatch through `oversee-runs`**, and **trace-driven guardrail gardening**.

This report compares the 11 `agent-practice-*` repositories (as of 2026-12-08) against two references:

1. **`pstack` / `/poteto-mode`** (Lauren Tan / `@poteto`): a verification-first engineering skill and playbook suite centered on a single task router.
2. **The "agent-native codebase = factory" model**: a 5-layer guardrail pyramid (conventions → static analysis → runtime verification → prose → human review), two workflows (direct-to-factory vs. synchronous design), a single coordinator with low-friction/webhook triggers, and trace-driven gardening.

## 1. What `pstack` and `/poteto-mode` do

`pstack` is a collection of principles (`principle-*`), task playbooks (`playbooks/*.md`), and focused leaf skills bundled behind one entry-point router, `/poteto-mode`. When given a goal, `/poteto-mode`:

1. Loads core engineering principles (reproduce first, fix root causes, minimal code footprint, prove it works).
2. Matches the request to one of ~20 playbooks (`bug-fix`, `feature`, `refactoring`, `investigation`, `perf-issue`, `hillclimb`, `prototype`, `shipping`, `session-pickup`, `orchestrate`).
3. Copies that playbook's steps into a visible checklist.
4. Calls single-purpose leaf skills (`/how`, `/why`, `/tdd`, `/unslop`, `/deslop`, `/arena`, `/interrogate`, `/show-me-your-work`, `/benchmark-checklist`) and refuses to finish without runtime proof.

## 2. The 5-layer guardrail pyramid vs. your stack

The factory post's core claim is right: **most people start with prose (skills and `AGENTS.md`), but prose should be the last resort.** Deterministic checks come first; prose fills only what tooling cannot check.

| Layer | Factory model | What you already have | Status | Real gap |
| --- | --- | --- | --- | --- |
| **1. Codebase conventions & architecture** | Good API design, clean module boundaries, refactors; code is documentation for agents | `agent-practice-architecture` (ADRs, module boundaries, user flows, programmatic interfaces), `agent-practice-sprawl` (charters, import edge boundaries, budgets), `agent-practice-docs` (indexed docs) | **Strong** | None structurally; keep refactoring hot modules (`agent_runs.hook`, `units.py`) before they drift |
| **2. Static analysis & CI** | Strict lints, types, unit tests, CI | `agent-practice-builds` (`strict-*-checks`, `just check`/`just ci`, diff-scoped `mutation-testing`), `agent-practice-sprawl` (complexity/smell ratchets), `agent-verify` Stop hooks | **Strong** | Already ahead of `pstack` — enforced in code and hooks, not prompts |
| **3. Runtime verification** | Smoke tests, Playwright/UI checks, fuzz/property tests | `verify-user-flow` skill, `gui-sandbox` for desktop apps, `install-smoke.bash` in `agent-practice-runs` | **Uneven** | No standard `just smoke` / runtime-proof template wired into `setup-repo`, and no default "prove it ran" contract for ad-hoc interactive fixes |
| **4. Prose (skills, `AGENTS.md`)** | Playbooks, principles, task routing | 30+ specialist skills, `writing-docs` readability standard, `agent-practice-shared-knowledge` | **Strong specialists, missing router** | Missing a single interactive front-door router (`/poteto-mode` equivalent) and 3 everyday playbooks: `bug-fix`, `investigate`, `perf`/`hillclimb` |
| **5. Human review** | Final judgment on architecture and behavior | 4-angle `local-code-review` (with Parity & ripple pass), `adversarial-review`, `oversee-runs` single owner inbox, push via `route` / pull into specialists | **Strong** | Already well-structured; focus review time on design and outcomes, not lint or slop |

## 3. Two workflows and the single coordinator

The factory post splits work into two distinct modes behind one coordinator:

- **Workflow A — Direct to factory:** Well-defined tasks (bug fixes, error investigations, query/page optimizations, CI speedups, polish) go straight to a worker with zero design ceremony.
- **Workflow B — Synchronous design:** Ambiguous goals, prototypes, architecture tradeoffs, and creative work happen synchronously with you, then hand off to the factory once the plan is crisp.
- **Single coordinator + triggers:** One coordinator receives quick notes (chat/voice) and automated alerts (webhooks/failures), dispatches coding agents, and returns tested, verified fixes.

### How your stack maps today

- **Workflow B (synchronous design → factory)** is in great shape: you have `collect-requirements` / `groom-backlog` / `run-intake-backlog`, `/grill-me`, `design-module-boundaries`, and `start-project-run` (with `--spawn-route` and `--tick`).
- **Single coordinator** is now live: your singleton **`oversee-runs`** workspace at position #1 in Herdr (`agent-runs oversee`, defaulting to `agy` / `gemini-4-neon-high`) is the exact coordinator layer.
- **Workflow A (direct to factory)** has too much ceremony for small tasks. Starting a full `agent-runs` multi-unit plan works well for multi-hour features, but firing a one-line bug fix or small optimization into `oversee-runs` should not require authoring a `plan.md` first.
- **Event / alert triggers** are not yet wired into `oversee-runs`. You already have local failure signals (failed `systemd --user` units, `knowledge-nightly-review` `CHECK`/`REVERT` alerts, failing `just ci` runs), but nothing posts them into `oversee-runs`'s inbox for triage or dispatch.

## 4. Trace-driven factory gardening

The post highlights the loop that actually eliminates slop: **work synchronously for a few days, read agent traces, and turn recurring failures into Layer 1–3 guardrails** (not longer `AGENTS.md` files).

You already log the raw material:

- `~/.local/state/agent-runs/events.jsonl` and per-run `ledger.jsonl` (`would-pause`, stalls, mode denials, consult blocks).
- `local-code-review` findings before PRs.
- `knowledge-nightly-review` reports under `~/.local/state/knowledge-review/nightly/`.

What is missing is a lightweight **post-run / weekly trace-review routine** that reads those logs, groups repeated failure modes, and recommends concrete deterministic checks (a new Ruff/Clippy/Sprawl rule, a test fixture, or a `just smoke` check) instead of adding more prose.

## 5. What you do NOT need to copy from `pstack`

- **Prose unslopping (`/unslop`)** — already covered by `writing-docs` (`write-readably` / `edit-for-readability`) and global readability rules.
- **Code slop / comment cleanup (`/deslop`, `/no-comments`, Laziness Protocol)** — already enforced deterministically by `agent-practice-sprawl`.
- **Session pickup (`session-pickup`)** — already covered by `agent-practice-docs` handoffs.
- **Multi-angle review (`/interrogate`)** — already covered by `local-code-review` + `adversarial-review` + `/grill-me`.
- **Unattended orchestration (`orchestrate`, `autopilot`)** — `agent-practice-runs` + `oversee-runs` is already more rigorous and host-enforced.

## 6. Prioritized gaps to close

Ranked by impact per line of effort, keeping everything inside existing repositories (no new repo sprawl):

1. **Interactive front-door router skill (`route-task` / `work-mode`) — High impact, small effort**
   - **Owner repo:** `agent-practice-builds` (or `agent-practice-runs` alongside `start-project-run`).
   - **Job:** Classify any single-session request into 6 playbooks (`bug-fix`, `feature`, `refactor`, `investigate`, `perf`, or `project-run` → `start-project-run`) and chain your existing skills automatically.
2. **Repro-first `bug-fix` playbook skill — High impact, small effort**
   - **Owner repo:** `agent-practice-builds`.
   - **Job:** Enforce: reproduce with a failing command/test first → trace root cause (reject band-aids) → minimal patch + regression test → show live passing proof.
3. **Fast-path single-task dispatch in `oversee-runs` — High impact, small effort**
   - **Owner repo:** `agent-practice-runs`.
   - **Job:** Let you drop a one-sentence bug fix, polish item, or optimization into `oversee-runs` (or via voice-to-text) and have `oversee-runs` spawn a single scoped worker in `agent-runs:<project>` running the matching playbook, run `just ci` + `local-code-review`, and report back with proof — no `plan.md` required.
4. **Standard Layer 3 runtime verification (`just smoke` + `prove-it` rule) — Medium-high impact, medium effort**
   - **Owner repo:** `agent-practice-builds` + `setup-repo`.
   - **Job:** Add a standard `smoke` recipe pattern (CLI smoke, Playwright/headless UI, or `gui-sandbox` check) to `setup-repo`, and require concrete runtime evidence before claiming done in interactive sessions.
5. **Read-only `investigate` (`/how`, `/why`) and iterative `perf` (`hillclimb`) skills — Medium impact, small effort**
   - **Owner repo:** `agent-practice-builds` (or `agent-practice-architecture` for `investigate`).
   - **Job:** Read-only code/git archaeology with file/line citations for `investigate`; baseline → hypothesis → isolated change → re-measure → keep/revert loop for `perf`.
6. **Trace-to-guardrail gardening loop & alert triggers into `oversee-runs` — Medium impact, medium effort**
   - **Owner repo:** `agent-practice-runs`.
   - **Job:** A periodic review of `events.jsonl` / `ledger.jsonl` stalls (`garden-guardrails`) that proposes Layer 1–3 checks, plus an optional local hook/script that posts critical alerts (systemd unit failures, nightly review `REVERT` verdicts) into `oversee-runs` via WalkyTalky.
7. **Proactive prose audit & blinded A/B/C ablation eval (`prune-agent-prose`) — Medium-high impact, periodic effort**
   - **Owner repo:** `agent-practice-runs`.
   - **Job:** The subtractive counterpart to `garden-guardrails`: inventory all `AGENTS.md`, skills, and spec docs by byte size; delete claims that restate code/types; convert mechanically enforceable rules into Layer 1–3 lints/tests; and run 3-replicate blinded A/B/C ablation evals (full vs. domain-only vs. minimal) with transcript leak audits and a pre-registered prune rule so every remaining byte of prose proves it earns its context window.
