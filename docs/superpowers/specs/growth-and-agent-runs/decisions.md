# Decisions and follow-ups

## What is open now

The owner settled every overnight item on the morning of 2026-11-24 (decisions 26 to 41). Nothing waits on the owner now except the merge, release and install steps themselves, which the owner starts.

**Work the decisions created, before the merge:**

- Move library search out of `growth_check.reuse` into its own module with a network charter (decision 26). Lane A.
- Count tests against their own module's limit (decision 39). Lane A.
- Add shfmt, bats, Bash 4.4, corepack and markdown-it-py through mise, so master's 82 failures and the 141 skipped writing-docs tests go away (decision 29). Lane A.
- Build the coordinator-marker fix with its seven tests (decision 33). Lane B.
- Turn on osv-scanner's online lookup in the weekly scan (decision 41). Lane C.
- Run the live enforce-mode proof of agent-runs on Grok (decision 34). Coordinator.
- Apply the scratch age rule and the nightly disk index in main's config repo (decision 36). Coordinator.

**Then the merge (decision 30):** rebuild the rehearsal from the latest heads, rename growth-check to `sprawl` there (decision 42), run the full gate, merge as one commit, then unstage master's 10 leftover files (decision 27).

**Queued:**

- The writing checker's `session prepare` still scans without a repo (N1).
- The writing checker doesn't offer paths it can resolve as links (N2).
- knip fails on pdomain-ui, so the dead-code check is unavailable there (N12).
- Unused-dependency warnings miss packages imported under another name, such as Pillow as `PIL` (N13).
- The weekly cross-repo scan should not be scheduled until its drift and name-only noise are fixed (N14).

**Outside the build:**

- WalkyTalky messages can't reach the build sessions since their panes were moved. The lanes report through files instead. The fix belongs to the Collie project (F8).

**Deferred:**

- omarchy-auth-prompts imports its Python modules by plain name, so the import graph can't see the links between its modules there. This waits until that repo is reorganized (F4).

**Standing:**

- At the end of every plan, each lane runs growth-check on its own plugin. It fixes or explains each new finding (D6, E3).

## Who's who

**Lanes.** Each lane is one build session with its own branch in agent-plugins.

- **Lane A** builds `growth-checks`, the code checks. Its branch is `growth-checks`.
- **Lane B** builds `agent-runs`, the limits on agent runs and parallel work. Its branch is `agent-runs`.
- **Lane C** builds the evidence-guided writing work. Its branch is `writing-checker`.

**Plans.** All are in `docs/superpowers/plans/`.

| Plan | What it builds |
|---|---|
| 1 | growth-check core: sizes, complex functions, copied code, imports between modules |
| 1b | code smells |
| 2 | run limits |
| 2b | parallel runs |
| 3 | module scope |
| 3b | architecture smells |
| 4 | the weekly scan across repos |
| 5 | reuse before building, and licenses |
| 6 | planning gates and skills |
| 7 | readability and performance budgets |
| 11 | evidence-guided writing |

## Every follow-up and its status

This table is the record of follow-ups. Each status is checked against commits, not memory. Update a row in the same commit that closes it. The build lanes find rows by the code in the last column.

The rows after E3 come from the overnight build of 2026-11-23 to 24. Their codes are the build's row ids in `/mnt/scratch/overnight-2026-11-24/inventory.tsv`. Codes starting with N mark items the build found that have no row of their own there. Lane C's C1 and C2 there are marked "overnight", because C1 here is the writing checker.

A code in brackets after an older code, as in F12 (A3), G1 (B1), G2 (A4) and G3 (B1), names the overnight row that handled that follow-up.

| Follow-up | Owner | Status | Evidence | Code |
|---|---|---|---|---|
| Pick jscpd's minimum copy size from measurements, not defaults | lane A | closed | decision 8 (50 tokens, 8 lines); growth-checks commit `6468d92` | F1 |
| Show how long each measuring tool takes | lane A | closed | growth-checks commit `2c5251a` | F2 |
| Stop the flood of "config changed" warnings before the config is first committed | lane A | closed | growth-checks commit `1790e3f` | F3 |
| See module links in omarchy-auth-prompts, which imports by plain module name through `sys.path` | — | deferred | decision 6 (accept the gap for now) | F4 |
| Install growth-checks' Grok hook, using the shared hook list instead of a fixed list | lane A | closed | growth-checks commit `a7842d6` | F5 |
| Test growth-checks' Stop hook live on Codex and Grok | lane B | closed | decision 18 (lane B tests the hook live); agentic-building commit `2ae6aa2`, `research_notes/growth-checks/f6-stop-hooks.md` | F6 |
| Commit the pilot record to agentic-building | coordinator | closed | agentic-building commit `e80ae8c` | F7 |
| Let WalkyTalky reach the build sessions again after their panes moved | Collie project | open | the lanes report through files meanwhile | F8 |
| Make the test-timeout check require a real `timeout` setting, not just the text `pytest-timeout` | lane A | closed | growth-checks commits `123da45`, `3980b32` (follows pytest 9.1.1's config order) | F9 |
| Block an identical regression again after a change that was blocked once has passed | lane A | closed | growth-checks commit `f6755d4` | F10 |
| Have growth-checks' Stop hook ignore Grok's shutdown Stop (`reason: "shutdown"`) | lane A | closed | growth-checks commit `e1f26a5` | F11 |
| Test the plugin's real hook files and the Grok installer live, not through a wrapper | lane A, then the owner | wiring done; live session open | growth-checks commits `89d2b1d`, `d37187e`: the shipped Codex hook file and the Grok installer, run with recorded Codex and Grok Stop events in a scratch home, pass all cases; agentic-building `234c1ef`. A live session needs the owner to answer trust prompts. The rollout plan makes it step 6 | F12 (A3) |
| Make agent-runs block a stop once on Grok, as it does on Claude and Codex, instead of ending the run (`continue: false`) | lane B | closed | agent-plugins commit `d877649` on branch `agent-runs`; tests use the Grok Stop events from the live test | F13 |
| Wire the writing checker into the readability-editing skill: spec, plan, build and measurement (component 11) | lane C | closed: built and measured on branch `writing-checker`, not merged | decisions 20 and 21; agent-plugins commits `69d3772`..`82942ec`; measurement record `docs/measurements/2026-11-23-edit-for-readability-checker.md` on that branch; report `/mnt/scratch/writing-checker/lane-c-build-report.md`. The rollout plan lists the merge as an owner decision before its first step; the overnight fixes to the checker are row R1 | C1 |
| Count moved files the way git does in the diff-size check (decision 23) | lane B | closed | agent-plugins commits `422088d`, `7cd4f18` on branch `perf-budgets`; a move-only refactor counts 0 lines; agentic-building `e643f59` | G1 (B1) |
| Split growth-check's own size budget into modules, and raise each with a reason that names the plan (decision 24) | lane A, then lanes B and C | closed for all three lanes; the shared tests limit is open as N8 | Each lane set or raised its modules' budgets with a reason naming the plan; the commits and numbers are listed under the table. `accept` cannot raise a module budget, so every raise is a `growth.toml` edit, shown as a config-change warning (N7) | G2 (A4) |
| Judge diff size on what changed since the last passing check, not the whole branch (decision 25) | lane B | closed | agent-plugins commits `b5b02be`, `21b7e35`, `9ed9baf` on branch `perf-budgets`; the whole-branch figure only warns, and a large chunk since the last pass blocks once; agentic-building `ef75cad` | G3 (B1) |
| Find Python packages anywhere, such as `scripts/<pkg>`, not just under `src/` | lane A | closed | growth-checks commits `3df3ae5`, `6bbd224` (135 edges in growth_check; `[graph] python_roots`, `[graph] loose`) | D1 |
| Let `init` measure part of a monorepo (`init --paths`), with subpackages as modules | lane A | closed | growth-checks commits `018851a`, `882c9fb` | D2 |
| Run every measuring tool through one shared helper, instead of repeating the code | lane A | closed | growth-checks commits `1b06aff`, `9a0b23d` (tools.py `failed`, `parse_output`; one `jsonshape`) | D3 |
| Add a test timeout to growth-checks | lane A | closed | growth-checks commits `664e12c`, `e753a26` (120 s in the plugin pyproject) | D4 |
| Make the checks a gate in agent-plugins, so `make test` fails on a regression in either plugin | lane A | closed | growth-checks commits `94d1b02`, `68302b9`, `14a11c6` (enforce mode; `make test` runs `growth-check check --no-update --strict`) | D5 |
| Run growth-check on growth-checks' own code at the end of every plan | lane A | done for plans 1b, 3b and plan 6's lints; standing | growth-checks commit `7476305`; `check --full --verbose` at `14a11c6`: 0 fail, 6 warn (module charters for the owner); `/mnt/scratch/growth-checks-pilot/d6-check-full.txt`. Plan 3b: `check --full` 0 fail, 18 warn. Plan 6's lints: `check --full --verbose` 0 fail, `/mnt/scratch/growth-checks-pilot/plan6-lints-check-full.txt`. After plan 5 merged, growth-checks' own gate: 0 fail, 31 warn (`e623b3a`) | D6 |
| Add a test timeout to agent-runs | lane B | closed | agent-runs commit `dffcc4e` | E1 |
| Bring agent-runs' five most complex functions down to 15 or below | lane B | closed | agent-runs commits `66728f9`..`9749367`; `9749367` finishes it | E2 |
| Tune four code smells that gave false alarms (decision 16: tune them before any is set to fail) | lane A | closed | growth-checks commits `e6bf34d`, `87e7903`; in omarchy-auth-prompts, hedging comments 7→0, placeholders 10→1, numbered names 22→20, vague names 9→0 | S1 |
| Set one test timeout in a place the test-timeout check can see (decision 17: pytest timeouts in one place) | lane B | closed | agent-plugins commit `1236ea5` on branch `agent-runs`, on top of the merge `0f4f26f` of growth-checks `7476305` | T1 |
| Run growth-check on agent-runs' own code at the end of every plan | lane B | done for plan 2b; standing | agent-runs commits `9683aa6`, `87fb8fb`; `/mnt/scratch/agent-runs-probe/lane-b-plan-2b-report.md` | E3 |
| Build, pilot and self-check the architecture smells (plan 3b) | lane A | closed | growth-checks `c9028fc`..`c2d7a6a`: 6 tasks, the speed fix `349e54e` (scan from 10–19 s to 2 s) and final fixes `57423fc`, `c2d7a6a`. Pilot on copies of omarchy-auth-prompts (`e3f76a1`) and book-workbench (`e6773bd`), fast check 6.4–8.3 s; report `/mnt/scratch/growth-checks-pilot/plan-3b-pilot.md` | A1 |
| Stop the dead-code check flagging unused parameters of interface stubs, found in the plan 3b pilot | lane A | closed | growth-checks `696825b`, `86bf020`; smells budget raised to 2,706 with a comment (`c7d6b06`, `489d5f1`); 775 plugin tests pass, own gate 0 fail | N15 |
| Build plan 6's plan lint and decision-record lint | lane A | closed | growth-checks: plan lint `7630b12`, `0da6eeb`; decision-record lint `3f393ec`, `b22e8f1`; baseline accept `f6c7e30`; 614 plugin tests pass | A2 |
| Merge every lane branch into a rehearsal branch and run the full gate there | lane B | closed | agent-plugins branch `rehearsal/2026-11-24` at `dda50ad`, from master `445534d`: it fails exactly master's 82 tests and no others; make gate passes; agent-plugins' growth gate 0 fail, 24 warn. `/mnt/scratch/perf-budgets/overnight/rehearsal-result.md` | B2 |
| Refresh the rehearsal with every branch head and rerun the pdomain trial | lane B | closed | rehearsal `76c2084`: the same 82 failures as master, make gate passes. The growth gate failed 7, all from code landed after the last rehearsal; the lanes then fixed theirs (agent-runs `b1b5232`, growth-checks `c8e29da`, portfolio-scan `a15ad67`). pdomain before and after: agentic-building `d7a4721`, `research_notes/growth-checks/pdomain-trial.md` | R6 |
| Fold plan 5 into the rehearsal, raise the remaining budgets with reasons, reach 0 growth-gate failures, and run the reuse and license checks on the pdomain clones | lane B | in progress; result unknown | growth-checks `8fa3b7e` merges portfolio-scan `a15ad67`, and `e623b3a` raises core to 6,088 and tests to 32,975 (growth-checks' own gate 0 fail, 31 warn). The rehearsal reached `5fc5900`, which raises the core and tests budgets for plan 7's share. The sources record no gate result for `5fc5900` and no pdomain run yet | R7 |
| Build the weekly cross-repo scan (plan 4) and run it once, read-only | lane C | closed | portfolio-scan `cb18c02`..`4bd2d09`, lane B's merge point `5fdfc69`. agentic-building `a301c42`, `research_notes/growth-checks/portfolio-first-run.md`, records two runs. Run 1 took 202 s and wrote into herdr-web-ui (N10). Run 2, after the no-download fix `4bd2d09`, covered 103 repos in 88 s. The timer is drafted, not installed | C1 (overnight) |
| Measure history size in the weekly scan without installing git-sizer | lane C | closed | A downloaded git-sizer binary was refused by the safety check. At the owner's request the scan runs `mise x aqua:github/git-sizer@1.5.0` (portfolio-scan `857651a`). It measured 101 repos; outlook-mcp and herdr-web-ui could not be measured | N16 |
| Keep the weekly scan from writing into a repo it reads | lane C, then the owner | fix closed; leftover files open | Run 1 made git download 789 pack files into herdr-web-ui, a partial clone. portfolio-scan `4bd2d09` turns off git's lazy fetch, and run 2 added nothing there. The files are valid git objects, left in place; removing them is the owner's call | N10 |
| Fix the weekly scan's drift and name-only noise before scheduling it | lane C | open | the recommendation in `portfolio-first-run.md`; the sources record no fix yet | N14 |
| Build reuse before building, and licenses (plan 5) | lane C | built; whole-branch review running | portfolio-scan `fddbd88`..`bea8fb5`, 6 tasks plus the gate items (`a15ad67`), whole-folder ScanCode scans (`ffd73a9`) and the clean-room skill (`bea8fb5`); qlty attestation note agentic-building `ab3a346`. Pilot on scratch clones of book-workbench and omarchy-auth-prompts: 101 and 108 hand-written helpers the standard library covers. Open: the license check silently did nothing on clones with no installed environment, which goes into the fix wave | C2 (overnight) |
| Allow osv-scanner's online lookup | owner | open | off until the owner approves; osv-scanner runs offline (`ab6bb60`) | N11 |
| Try the rehearsal's tools on throwaway clones of the four pdomain repos | lane B | closed | `/mnt/scratch/overnight-2026-11-24/pdomain/report.md`: real repos unchanged; 5 tool problems found, which became P2, P3, R1's second round, N12 and N13 | P1 |
| Skip the unpushed-commits check in a repo with no remote, no upstream or a detached HEAD | lane B | closed | growth-checks `8162f38`, `d2a4675`; 778 tests pass, repo gate 0 fail | P2 |
| Have `init` propose generated and vendored globs, and stop counting `docs/` as source by default | lane B | closed; two minor points parked | growth-checks `2bd293b`, `e10923b`, `2474519`; 786 tests pass, repo gate 0 fail. Parked: the mock-up glob is slightly wide, and the merged init note's wording, both in `/mnt/scratch/perf-budgets/p2p3/report-p3.md` | P3 |
| Make the dead-code check work on pdomain-ui, where knip fails | — | open | pdomain report, problem 4: the check shows as unavailable there, correctly; the sources name no owner or fix | N12 |
| Count a package imported under another name as used, such as Pillow as `PIL` | — | open | pdomain report, problem 5: these are warnings only. Unclear whether lane C's alias fix for plan 5's dependency checks (`8071925`) covers this older warning; the sources don't say | N13 |
| Work through the writing checker's backlog, then its false positives from the pdomain trial | lane A | closed | writing-checker `50d0b1d`..`f7220dc`: session module 954 → 733 lines; 6 of the 14 unresolved Git-shaped strings no longer flagged, the other 8 marked as real commits in other repos. Round 2, `d6b15dc`..`a83097f`: findings on the pdomain clones 3,876 → 2,099. Report `/mnt/scratch/overnight-2026-11-24/laneA-R1/report.md` | R1 |
| Stop the writing checker's `session prepare` scanning without a repo | lane A | open | left over from R1's second round | N1 |
| Offer paths the writing checker can resolve as links | lane A | open | left over from R1's second round | N2 |
| Give the writing-docs test command markdown-it-py, so its checker tests run | owner | open | the command in `make test` skips about 157 checker tests (R1's count) or 141 (the rehearsal's count) without it; with it, writing-docs passes 223 tests | N3 |
| Bring agent-runs' functions over complexity 15 down, and propose what agent-runs should enforce | lane A, taken from lane B | closed | agent-runs `89ea1e8`: all 9 functions at 15 or below, 532 tests identical before and after; `b1b5232` cuts two of the new helpers to 5 parameters. Proposal agentic-building `1d9a4f8`, `research_notes/growth-checks/agent-runs-enforcement-proposal.md` | R2 |
| Fix agent-runs' coordinator markers before enforcing `deadline` or `undeclared-idle` | owner | open: awaits the owner's approval | the enforcement proposal: a spent marker stays spent for every later session, so later workers would run undeclared | N4 |
| Prove agent-runs in enforce mode live on Grok before enforcing there | owner | open | the enforcement proposal: no Grok session has run agent-runs in enforce mode | N5 |
| Audit book-workbench and omarchy-auth-prompts for sprawl, on copies | lane A | closed | agentic-building `54dab2d`, `research_notes/growth-checks/sprawl-audit-2026-11-24.md`; raw outputs `/mnt/scratch/sprawl-audit/`. The owner reads the verdicts | R3 |
| Fix the three weaknesses the audit found in the sprawl-audit skill | lane A | closed | agent-runs `6320564`, `566ee3a`; before and after tables in `/mnt/scratch/overnight-2026-11-24/laneA-skill/` | N17 |
| Write a rollout plan for the owner | lane A | closed: written, nothing done | agentic-building `29695a7`, `docs/superpowers/specs/growth-and-agent-runs/rollout-plan.md` | R4 |
| Write the four proposals for main's config repo | lane A | closed: written, nothing applied | agentic-building `3540c0a`, `research_notes/growth-checks/config-proposals/` | R5 |
| Propose module charters for agent-plugins and the two pilot repos, and bring this table and coverage.md up to date | lane A | closed | agentic-building `dcf1fe4`, `a7f318e`, `7e03f0e`, `research_notes/growth-checks/charter-proposals.md`: 12 agent-plugins modules, 21 book-workbench and 9 auth modules; no `growth.toml` edited. This table and coverage.md were updated in the same commit as this row | R8 |
| Write the module charters | owner | open | the charter proposals (R8). Settle `growth_check.reuse` first: it makes HTTPS calls and is new to the baseline, so the first updating check records network use without a warning. The portfolio and perf modules run local commands with empty capability lines and warn on every check | N9 |
| Decide how the shared tests budget works | owner | open | every test file under `tests` counts against one limit, so a plan's tests cannot get a module of their own; lane B raised the limit to 32,975 (`e623b3a`) | N8 |
| Decide whether `growth-check accept` may raise a module budget | owner | open | decision 24 says lanes raise budgets with `accept`, but `accept` cannot; every raise tonight was a `growth.toml` edit. The rollout plan recommends keeping it that way | N7 |
| Make master's 82 failing tests pass on this machine, or waive them by name | owner | open | a clean master clone at `445534d` fails writing-bash 38, writing-typescript 26, writing-posix-shell 14 plus its 4 delivery tests (`/mnt/scratch/perf-budgets/overnight/master.failed.txt`). Missing here: shfmt, bats and the provisioned bash 4.4; corepack for pnpm under node 26.13.1. Candidates for mise | N6 |

**Budget commits for G2.** The size-budget split and the raises that followed:

- **Lane A** split the budget in growth-checks `6b2242e` into `growth_check` 5,956, `growth_check.smells` 2,553, `growth_check.perf` 0 and `growth_check.portfolio` 0 lines (agentic-building `10545df`). Smells later went to 2,619 (`57423fc`) and 2,706 (`c7d6b06`, `489d5f1`). `0baec7d` raised core to 6,069, smells to 2,716 and tests to 27,991, measured on the rehearsal, naming plans 4 and 7. This covers plan 7's 64 and 10 lines over.
- **Lane B** moved plan 7's code into the perf module (`2615587`) and set `growth_check.perf` to 867 lines naming plan 7, accepting its 12 imports (`7702adb`; agentic-building `70ddd61`). Later it raised core to 6,088 for plan 5's seams and tests to 32,975 for plans 4 and 5 (growth-checks `e623b3a`).
- **Lane C** set `growth_check.portfolio` to 3,039 lines naming plan 4 (portfolio-scan `e880711`). It gave plan 5 a new module, `growth_check.reuse`, at 1,738 lines naming plan 5 (`261101c`), and moved plan 5's core edits into it (`9ea0912`).

## Decisions, newest first

Each decision says what it changes and what follow-up work it creates. Lane A's evidence for the 2026-11-23 pilot decisions is in [pilot.md](../../../../research_notes/growth-checks/pilot.md) and [lane-a-plan-1-report.md](../../../../research_notes/growth-checks/lane-a-plan-1-report.md).

## 2026-11-24 morning: the owner's review of the overnight build

The owner went through the overnight report's open items in four rounds of questions. The live test of the shipped hook files ran during the review and passed on Codex and Grok: [live-hook-test-2026-11-24.md](../../../../research_notes/growth-checks/live-hook-test-2026-11-24.md).

| No. | Decision |
|---|---|
| 26 | **Library search moves out of `growth_check.reuse` into its own module.** That module's charter allows network use; `reuse` stays offline. The move must land before any updating check runs on a branch that contains `reuse/`. Lane A. |
| 27 | **The 10 staged files on agent-plugins' master are unstaged and discarded after the writing-checker merge,** which brings the same bytes. |
| 28 | **The writing checker goes into the first master merge, and its own size limits are not raised.** Its tests (3,158 lines against 2,044) and skills (3,415 against 2,378) stay over, as a prompt to cut the code back. |
| 29 | **Missing test tools come through mise:** shfmt, bats, Bash 4.4 and corepack in agent-plugins' mise config, and markdown-it-py in the repo's environment. The merge gate then runs without waivers. |
| 30 | **The branches reach master as one tested merge.** Rebuild the rehearsal from each branch's latest head, run the full gate, merge it as one commit. |
| 31 | **growth-checks and agent-runs join the default install with the next release, in observe mode.** They only act in a repo with the opt-in marker. |
| 32 | **No agent-runs rule pauses yet.** Every rule, `gate-repeat` included, observes for two weeks; then the owner decides all of them together. |
| 33 | **Build the coordinator-marker fix before the merge,** with the seven tests the enforcement proposal lists. Lane B. |
| 34 | **Run the live enforce-mode proof of agent-runs on Grok now,** in a scratch repo with a temporary hook, removed afterwards. The coordinator answers the scratch-folder trust prompt. |
| 35 | **Both size-limit raises on growth-checks are approved:** plan 5's on core and tests, and plan 7's on the rehearsal branch. |
| 36 | **Apply two config-repo proposals: the scratch age rule and the nightly disk index.** The Codex goal budget and the weekly scan timer are not applied. |
| 37 | **The sprawl-audit findings stay as notes.** No refactor plans for book-workbench or omarchy-auth-prompts until the owner next works there. |
| 38 | **`growth-check accept` never raises a size limit.** An agent raises one only when the owner asks, by editing `budget_lines` in `growth.toml` with a reason, which shows as a config change. |
| 39 | **Tests count against their own module's limit,** matched by path, instead of one shared tests limit. Lane A. |
| 40 | **The 789 pack files in herdr-web-ui stay.** |
| 41 | **osv-scanner's online lookup is allowed.** It sends package names and versions to osv.dev, nothing personal. Lane C turns it on in the weekly scan. |
| 42 | **growth-check is renamed `sprawl` before the merge.** The tool now lints plans and decision records, searches for libraries, runs performance budgets and scans every repo, so "growth-check" no longer says what it does. The command, plugin, `growth.toml` and `.growth/` become `sprawl`, `sprawl.toml` and `.sprawl/`, with the hooks, skills and docs. A `growth-check` alias and old config names keep working for a while. Done once, on the rebuilt rehearsal branch, so the lane branches don't conflict. Lane A. |
| 43 | **Four new components go on the roadmap:** 12 boundary rules generated from charters, 13 a mechanical move command with safety nets, 14 staged refactor plans with countable progress, and 15 design before code with a generated repo map. See [design-and-refactoring-tools.md](../../../../research_notes/growth-checks/design-and-refactoring-tools.md). Each covers Rust and shell scripts as well as Python and TypeScript; research for those two is running. |
| 44 | **The new components are built after the merge,** on master, so the tested rehearsal branch doesn't move again. |
| 45 | **The architecture-skill test runs now,** after the rename, with today's skills, as a baseline for measuring what the new components add. |
| 46 | **The writing checker's engine moves into docgraph; the workflow stays in writing-docs.** docgraph takes the prose scan, path and link resolution, the protected-text verify and the standard itself, so the vendored copy goes away. writing-docs keeps the skills, the editor agent and its brief, and a fallback for repos without docgraph. The writing-checker branch still merges as it is; the move is follow-up work in a docgraph Claude session that the coordinator directs. Handoff: [2026-11-24-writing-checker-into-docgraph.md](../../../../handoffs/2026-11-24-writing-checker-into-docgraph.md). |
| 47 | **design-module-boundaries also covers redesign** when a module's scope grows or shrinks: split, merge, extract, re-charter or retire. Triggers come from module scope, stale `owns` sentences, new capabilities or consumers, repeated size-limit raises and sprawl-audit verdicts. It produces a charter change proposal for the owner. Once approved, the proposal becomes refactor-into-modules' goal: the old module may only shrink, and imports crossing the new line become dated exceptions. Details in [design-and-refactoring-tools.md](../../../../research_notes/growth-checks/design-and-refactoring-tools.md). |
| 48 | **Go-ahead for the one-step merge into agent-plugins master** (2026-11-24 05:40), once the rebuilt rehearsal with the `sprawl` rename passes the full gate with no failures beyond those settled. Master's 10 leftover staged files are unstaged and removed first, after checking each is byte-identical to the writing-checker branch, since the merge brings the same bytes. Release, the shared-devtools pin and install stay separate owner steps. Lane C writes the plans for components 12 to 15 meanwhile, documents only. |
| 49 | **Finish the leftover work in agent-plugins' master checkout before the merge.** No session was working on any of it, and none of it was committed anywhere. Commit, each on its own: the using-herdr skill edit (it matches the approved Codex and permission-skip launch decisions); the image-pipelines camera-move rules (kept marked as untested beliefs); the 5 C4 research notes behind the c4-pictures skill; and the overnight-iteration design spec as a draft. Throw away the random IDs in `tests/fault-matrix.json`, and fix the fault-matrix test so it no longer rewrites that file on every run. Then merge with the rebuilt rehearsal. Lane A. |
| 50 | **Fix the eight problems the architecture-skill test found, on master, before the agent-plugins release,** then re-run the with-skills test. A split along an audit verdict is not growth: it does not count against scope-budget's new-module limit, and only modules taking on new responsibilities count. sprawl must recognise moved files, so a move's existing imports and copies are not reported as new. Lane A takes the sprawl code problems and lane B the skill problems. See [architecture-skill-test-2026-11-24.md](../../../../research_notes/growth-checks/architecture-skill-test-2026-11-24.md). |
| 51 | **The sprawl core's limit rises from 16,395 to 18,207 lines for decision 50's fixes, then shrinks.** Merge now; lane A then moves the move-tracking code (`moves.py`, `moved_edges.py`, `moved_consumers.py` and their tests) into its own module with its own limit. A charter-only split counts like a move: a file's existing imports are not new when its module is new or split and it already imported the same path at the baseline. |
| 52 | **sprawl's own core, about 16,000 lines with its tests, is the sprawl the tool exists to catch, and nothing caught it.** Every limit raise was allowed and logged, but nothing counted them. Two new checks: a module whose limit is raised a second time within 30 days fails with "redesign due" until an approved redesign proposal exists; and a hard ceiling of 4,000 source lines per module fails regardless of its limit unless the owner signs it off. Lane C builds them. Lane A replaces the narrow move-tracking split with a full sprawl-audit and design-module-boundaries redesign of the sprawl core, as a proposal for the owner. It doubles as the second skill test. |
| 53 | **The sprawl core split is approved:** eight modules, each limit 15% above its measured size. Imports inside the old core that cross the new lines become dated exceptions with a reason, so the count can only fall. import-linter becomes a dev dependency for the boundary contract. The two `config.py` cycles stay as dated exceptions, and their removal gets its own plan. Delete the unused `lizard_sample/` and `jscpd_sample/` fixtures. The plan gains a step that splits the diff-size check out of `sprawl.perf`. Lane A builds it. |
| 54 | **Order: the split lands before the raise checks.** Lane C first teaches the repeated-raise check that a limit transferred between modules in a split is not a raise. Lane A's split then lands, and the checks merge after. `agent_runs` gets a dated ceiling sign-off for 30 days, until 2026-12-24, after which it fails again unless redesigned. |
| 55 | **A 2,500-line soft target warns, never fails,** for modules over 2,500 source lines. The owner asked for it in lane C's session, and confirmed it on 2026-11-24. The 4,000-line ceiling still fails. |
| 56 | **The split's extra headroom on existing modules is removed.** `sprawl.library_search` and `sprawl.portfolio` go back to their measured size plus only what moved in. Decision 53's 15% covers the eight new modules only. A raise that a later commit undoes no longer counts toward "redesign due". `sprawl.perf`'s two earlier raises are cleared as redesigned: the split removed its second job, the diff-size check. Then the raise checks merge into master. Lane C. |
| 57 | **Component 12 is merged, released and installed.** It was merged into agent-plugins master as `1fd81bf`. Its three new modules get fresh headroom, measured size plus 15%, as one owner-approved raise: `sprawl.shscan`, `sprawl.edgecheck` and `sprawl.rulegen`. Splitting them was rejected: each is under 1,300 lines with tests and does one job. More specific charters listed first win on overlaps. The edit hook stays as built, with `rules-stale` as the backstop for `cp`, `mv` and `sed -i`. Lane A. |

## 2026-11-24: after the readability and performance budgets pilot

Lane B built plan 7 on branch `perf-budgets`. See [lane-b-plan-7-report.md](../../../../research_notes/growth-checks/lane-b-plan-7-report.md).

| No. | Decision |
|---|---|
| 23 | **The diff-size check counts moved files the way git does,** with rename detection. A refactor that only moves files should not warn. Lane B. |
| 24 | **growth-check's own size budget is split, and raised with reasons.** It had reached 8,959 lines against a budget of 8,700, more than double its size a day earlier. In agent-plugins' own `growth.toml`, the cross-repo scan (`growth_check/portfolio`), the performance budgets and the smell sources each become a module with its own budget. Each approved plan then raises only its own module's budget, with `accept` and a reason that names the plan, so the growth stays visible. Lane A splits the config, and lanes B and C raise their modules' budgets that way. |
| 25 | **The Stop hook judges diff size on what changed since the last passing check,** not the whole branch. The whole-branch figure is reported but never blocks, so long-lived lane branches don't fail by design. Lane B. |

## 2026-11-24: lane A's remaining plans shared out

Lane C finished the writing work: the readability-editing skill now runs the prose checker before and after an edit. See [lane-c-build-report.md](../../../../research_notes/growth-checks/lane-c-build-report.md).

| No. | Decision |
|---|---|
| 22 | **The remaining plans are split across the three lanes so they run in parallel.** Lane A keeps architecture smells (plan 3b) and plan 6's two lints. Lane B builds readability and performance budgets (plan 7) on branch `perf-budgets`. Lane C builds the weekly scan across repos (plan 4), then reuse and licenses (plan 5), on branch `portfolio-scan`. Both new branches start at growth-checks `f9ada90`. Each lane merges `growth-checks` again before its pilot, and keeps both lanes' entries in shared files. |

## 2026-11-24: lane C's writing plan approved

| No. | Decision |
|---|---|
| 21 | **The owner approved lane C's plan for evidence-guided writing** (plan 11, 7 tasks). The checker gains `prepare` and `verify` commands, and the readability-editing skill calls them. Each task gets a fresh implementer and a fresh reviewer. Lane C also weighs the two checker gaps the coordinator found while rewriting this file: table cells aren't scanned, and a code that trails its plain description still gets flagged. |

## 2026-11-24: lane C takes over evidence-guided writing

| No. | Decision |
|---|---|
| 20 | **The owner confirmed the handoff of the writing-checker work from a closed Codex session to a new lane C.** Lane C works in `/mnt/work/projects/agent-plugins/.worktrees/writing-checker`, on branch `writing-checker`. It starts from handoff commit `0966144`, and the checker itself is commit `75afb39`. Lane C writes component 11, a spec and plan in agentic-building, then stops for the owner before implementing. The checker stays advisory and separate from the code gates. The handoff note is `docs/handoff/2026-11-24-005223-evidence-guided-writing-to-agentic-building.md` on that branch. |

## 2026-11-23: after plan 1b's pilot and plan 6's skills

Reports: [plan-1b-pilot.md](../../../../research_notes/growth-checks/plan-1b-pilot.md) and [lane-b-plan-6-skills-report.md](../../../../research_notes/growth-checks/lane-b-plan-6-skills-report.md).

| No. | Decision |
|---|---|
| 16 | **Tune four smells before any is set to fail.** Drop `temporar(y\|ily)` from the hedging-comment pattern. Placeholders in test files don't count. Numbered names: leave out `_v\d+` when a sibling with another version exists, and never match a name that is only the suffix. Vague names: skip methods, including C++ methods marked `override`. "Test without assertion" stays as it is. The gate in agent-plugins may then go ahead. |
| 17 | **Set pytest timeouts in one place the test-timeout check can see.** Add `pytest-timeout` to agent-plugins' dev dependencies, with a `timeout` setting in the pytest config, replacing the `conftest.py` timeout fixtures in both plugins. Lane B does this. |
| 18 | **Lane B tests growth-checks' Stop hook live on Codex and Grok,** using its probe setup. A temporary Grok hook is allowed on the usual terms. |
| 19 | **Lane A's order:** the smell fixes, then merge `agent-runs` again to pick up decision 17 (the shared pytest timeout setting), then the gate in agent-plugins and the standing self-check, then plan 6's two lints (Tasks 1 and 2), then plans 3b, 4, 5 and 7. |

## 2026-11-23: after plan 2b

Plan 2b (parallel runs) is done. So are the fixes from running the checks on agent-runs' own code (Task E). See [lane-b-plan-2b-report.md](../../../../research_notes/growth-checks/lane-b-plan-2b-report.md).

| No. | Decision |
|---|---|
| 14 | **Lane A merges branch `agent-runs` at `87fb8fb` into `growth-checks` before building the gate in agent-plugins.** It merges the whole branch, not cherry-picked commits, and keeps both lanes' registry entries. |
| 15 | **Lane B takes plan 6's skill tasks, Tasks 3 to 6.** That covers the scope-budget, decision-records and sprawl-audit skills, and the edits to existing skills. They run alongside lane A, because they don't touch growth-check's core. Plan 6's lints, Tasks 1 and 2, stay with lane A, after plan 1b. |

These failures come from outside this work and are noted for later: `make test` has 4 failures in `scripts/tests/test_writing_shell_delivery.py`, for writing-posix-shell. They fail without either lane's changes.

## 2026-11-23: next plans for both lanes

Plan 3's pilot and plan 2's live proof are done. The reports are [plan-3-pilot.md](../../../../research_notes/growth-checks/plan-3-pilot.md) and [lane-b-plan-2-report.md](../../../../research_notes/growth-checks/lane-b-plan-2-report.md).

| No. | Decision |
|---|---|
| 11 | **Lane A starts plan 1b** (code smells), built clean-room from qlty's docs. |
| 12 | **Lane B starts plan 2b** (parallel runs). Lane B merges the `growth-checks` branch into its own `agent-runs` branch, not into `master`. The reason is that `master`'s checkout holds another session's staged files. It resolves the expected registry conflicts by keeping both lanes' entries. |
| 13 | **Everything stays in observe mode.** Nothing is merged to `master` or installed. A separate step later decides what lands and what gets enforced first. Lane B's open points stay open until then: spent coordinator markers (Ruling S), which rules to enforce, and Grok enforcement. |

## 2026-11-23: jscpd's minimum and the plan 3 pilot

Lane A finished the follow-ups from the plan 1 pilot (jscpd's minimum, tool runtimes, the config-change warnings and the Grok hook install) and built plan 3 up to its pilot. The details are in [lane-a-plan-3-status.md](../../../../research_notes/growth-checks/lane-a-plan-3-status.md).

| No. | Question | Decision | What changes |
|---|---|---|---|
| 8 | jscpd's minimum copy size | **50 tokens, 8 lines.** In a hand-read sample, 17 of 20 newly found pairs were real copies (85%). Going below 50 tokens added only junk, 5 lines was borderline, and runtime did not change. See [f1-jscpd-minimum.md](../../../../research_notes/growth-checks/f1-jscpd-minimum.md). | `init`'s default `dup_min_lines` becomes 8, and jscpd keeps `--min-tokens 50`. Plan 1b's "copied code" smell uses the same minimum, recorded in `rules/smells/DECISIONS.md`. That closes the follow-up on jscpd's minimum. |
| 9 | A module already above the cluster ratio (clusters ÷ files > 0.2, with 5 or more files) | **Accept: it carries 2 points permanently.** One more signal makes it refactor-due. | No change to plan 3's scoring rule (lane A's Ruling V). |
| 10 | Plan 3's pilot | **Go ahead,** on fresh copies of the pilot config. | Before running `init` again, delete `growth.toml` and `.growth/` in each clone, and warm the ast-grep download first. |

These gaps are known and accepted for the pilot:

- omarchy-auth-prompts' `lib` reaches D-Bus by running `busctl`, so it won't show the system-bus capability.
- C headers are not scanned for `#include`.

## 2026-11-23: after the plan 1 pilot

Plan 1 is built on branch `growth-checks` in `/mnt/work/projects/agent-plugins/.worktrees/growth-checks`: 21 commits, reviewed, gate green. It is not merged, released or installed.

The pilot ran on throwaway copies of omarchy-auth-prompts (called auth below) and book-workbench:

- The numbers matched `baseline.md`.
- `check` took 2.0 s on auth and 2.8 s on book-workbench.
- A planted copy of a function produced exactly one `functions` failure and one `clones` failure.

The owner accepted every recommendation below.

| No. | Question | Decision | What changes |
|---|---|---|---|
| 1 | `init` sets budgets at current size +10%, so every module starts at 91%, above the 90% warning line | Use **+15%** headroom. The warning stays at 90%. | `init`'s default headroom becomes 15%. A warning then means the module has grown since init. |
| 2 | The module budgets `init` proposed for the two pilot repos | **Accept them, at +15%.** | Budgets are applied only when each repo opts in. Nothing is written to the real repos now. |
| 3 | Test code is left out of every count; auth has 110k test lines | **Give tests their own module budget.** | `init` writes a `tests` module from the `tests` globs, with its own `budget_lines`. Tests stay out of the complexity and smell checks. |
| 4 | auth has 1,424 "unassigned" lines (`install.py`, `bin`, `auth-ui`, `machines`) with no headroom | **Give "unassigned" +15% headroom for now.** Split it into modules when auth is reorganized. | `init` gives `unassigned` the same headroom as the other modules. |
| 5 | jscpd's default minimum (5 lines or 50 tokens) may hide short copies | **Keep the default for the first rollout. Measure before changing it.** See the follow-up below on jscpd's minimum. | The minimum is unchanged for now. |
| 6 | auth's Python imports modules by plain name through `sys.path`, so grimp finds no module edges there | **Accept the gap for now.** auth is due a split. See the follow-up below on module edges. | No change. The graph-coverage warning stays. |
| 7 | Lane B's later probe task (Task 7) needs probe tabs and the temporary Grok hook again | **Yes**, on the same terms as its earlier probe task (Task 1). | The hook only logs, and is removed and confirmed gone afterwards. The probe tabs run in `/mnt/scratch` with `--no-focus`. |

### Follow-ups from the plan 1 pilot

**Pick jscpd's minimum copy size from evidence.** This was the most important follow-up. Decision 8 (the jscpd decision above) closed it: 50 tokens and 8 lines. It came from decision 5, which kept jscpd's default for the first rollout (F1).

The problem was that two sources disagreed. The qlty clean-room spec flags copies at **12 lines**, with a 50-node minimum. The pilot used jscpd's defaults, **5 lines or 50 tokens**. The pilot also counts copied lines per file pair, whereas `baseline.md` counted the longest single copy. So the number we ratchet depended on settings nobody had chosen on purpose.

Steps:

1. On both pilot copies, run `growth-check measure --json` with every combination of these settings, nine runs per repo:
   - `--min-tokens` at 20, 30 and 50;
   - `--min-lines` at 5, 8 and 12.
2. For each run, record four things: the number of file pairs, the total copied lines, the share of copies inside test files, and the runtime.
3. From the smallest setting that adds new pairs, read 20 newly found pairs by hand. Mark each one as real duplication, boilerplate (imports, license headers, generated code) or noise.
4. Choose the setting where at least 3 of every 4 newly found pairs are real duplication. If no setting meets that bar, keep the default.
5. Write the result here as a decision. Then set `[duplication] min_lines` and a new `min_tokens` key in `init`'s default `growth.toml`.
6. Reconcile it with plan 1b's "copied code, 12 lines" smell. Either both use the same minimum, or the difference is explained in `rules/smells/DECISIONS.md`.

Done when this file has a recorded decision on the minimum, backed by counts for both repos and a precision figure from step 3. Lane A runs this on the existing pilot copies before plan 3. It's a measurement task, not a code change.

**Show each tool's runtime.** `check` and `init` print no timing for individual sources, so a slow tool can't be named without timing it by hand. Add a runtime for each source to the `measure --json` output, and to the text report under `--verbose`. This goes into lane A's next plan as a small task (F2).

**Stop the "config changed" warnings after `init`.** Until `growth.toml` and `.growth/` are committed, every baseline entry counts as "new" (F3).

- The problem: this gave 820 warnings on auth and 323 on book-workbench.
- The fix: skip `config-change` for files that are not yet tracked, and have `init` end by saying "commit growth.toml and .growth/ before the first check".
- This is a small task, to do before any repo opts in.

**Module edges for imports through `sys.path`.** This follows decision 6 and is postponed until auth is reorganized, or until a second repo needs it (F4). If it is ever built, add an optional `[graph] python_roots` setting to `growth.toml`. grimp would then treat each listed folder as a source root, so imports of plain module names resolve. Check first whether grimp can do this through `sys.path` alone.

**Install growth-checks' Grok hook.** `scripts/install_marketplace.py` installs Grok hooks only for a fixed list of writing-* plugins, so growth-checks' Grok hook is never installed. The fix is to read the plugin list from the manifest instead of the fixed list, then add a test. It must be fixed before the plugin is offered on Grok (F5).

**Test the Stop hook live on Codex and Grok.** growth-checks' Stop hook has been tested live only on Claude. Run it on Codex and Grok in a scratch repo, reusing lane B's probe setup, before either host relies on it (F6).

**Commit the pilot record.** Done: [pilot.md](../../../../research_notes/growth-checks/pilot.md) and [lane-a-plan-1-report.md](../../../../research_notes/growth-checks/lane-a-plan-1-report.md) are now in agentic-building (F7).

**WalkyTalky can't reach the moved build sessions.** Moving the lanes' panes into the `agent-plugins` workspace broke Collie's link to them, so lane A couldn't send its report. Until this is fixed, reach the lanes with `herdr agent prompt`. Whether Collie can pick up a moved pane is a question for the Collie project (F8).

## 2026-11-23: during the design

| Decision | Where it is recorded |
|---|---|
| Build with the recommended defaults for names, limits and pilots | [README.md](README.md), "Defaults the build starts with" |
| Never use the qlty binary. Rebuild everything qlty-like clean-room from its docs. | README.md, question 5 |
| Library search may query crates.io, npm, ecosyste.ms, deps.dev and GitHub, using generic terms only | README.md, question 6 |
| Lane B may install a temporary logging Grok hook and open probe tabs for its first probe task (Task 1) | Relayed to lane B |
