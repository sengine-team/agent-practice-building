# Decisions and follow-ups

## What is open now

One item waits on the owner. The rest is queued, outside the build, deferred or standing.

**Waiting for the owner:**

- Lane C has built and measured the writing checker inside the readability-editing skill, on branch `writing-checker`. Whether and when to merge it is the owner's call (C1, closed as a build item).

**Small fixes queued for lane A, after its current work:**

- The plugin's real hook files and the Grok installer still need a live test. So far a wrapper ran the hook instead (F12).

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
| Test the plugin's real hook files and the Grok installer live, not through a wrapper | lane A | wiring done; live session open | growth-checks commits `89d2b1d`, `d37187e`: the shipped Codex hook file and the Grok installer, run with recorded Codex and Grok Stop events in a scratch home, pass all cases. A live session needs the owner to answer trust prompts | F12 |
| Make agent-runs block a stop once on Grok, as it does on Claude and Codex, instead of ending the run (`continue: false`) | lane B | closed | agent-plugins commit `d877649` on branch `agent-runs`; tests use the Grok Stop events from the live test | F13 |
| Wire the writing checker into the readability-editing skill: spec, plan, build and measurement (component 11) | lane C | closed: built and measured on branch `writing-checker`, not merged | decisions 20 and 21; agent-plugins commits `69d3772`..`82942ec`; measurement record `docs/measurements/2026-11-23-edit-for-readability-checker.md` on that branch; report `/mnt/scratch/writing-checker/lane-c-build-report.md` | C1 |
| Count moved files the way git does in the diff-size check (decision 23) | lane B | closed | agent-plugins commits `422088d`, `7cd4f18` on branch `perf-budgets`; a move-only refactor counts 0 lines | G1 |
| Split growth-check's own size budget into modules, and raise each with a reason that names the plan (decision 24) | lane A, then lanes B and C | lane A's split done; lane B done; lane C open | growth-checks commit `6b2242e`: modules `growth_check` 5,956, `growth_check.smells` 2,553, `growth_check.perf` 0, `growth_check.portfolio` 0. `accept` cannot raise a module budget: a raise is a `growth.toml` edit, shown as a config-change warning. Lane B: agent-plugins `2615587` moves plan 7's code into the perf module, `7702adb` sets `growth_check.perf` to 867 lines with a reason naming plan 7 and accepts its 12 imports; plan 7's wiring still leaves `growth_check` 64 lines and `growth_check.smells` 10 lines over, not raised | G2 |
| Judge diff size on what changed since the last passing check, not the whole branch (decision 25) | lane B | closed | agent-plugins commits `b5b02be`, `21b7e35`, `9ed9baf` on branch `perf-budgets`; the whole-branch figure only warns, and a large chunk since the last pass blocks once | G3 |
| Find Python packages anywhere, such as `scripts/<pkg>`, not just under `src/` | lane A | closed | growth-checks commits `3df3ae5`, `6bbd224` (135 edges in growth_check; `[graph] python_roots`, `[graph] loose`) | D1 |
| Let `init` measure part of a monorepo (`init --paths`), with subpackages as modules | lane A | closed | growth-checks commits `018851a`, `882c9fb` | D2 |
| Run every measuring tool through one shared helper, instead of repeating the code | lane A | closed | growth-checks commits `1b06aff`, `9a0b23d` (tools.py `failed`, `parse_output`; one `jsonshape`) | D3 |
| Add a test timeout to growth-checks | lane A | closed | growth-checks commits `664e12c`, `e753a26` (120 s in the plugin pyproject) | D4 |
| Make the checks a gate in agent-plugins, so `make test` fails on a regression in either plugin | lane A | closed | growth-checks commits `94d1b02`, `68302b9`, `14a11c6` (enforce mode; `make test` runs `growth-check check --no-update --strict`) | D5 |
| Run growth-check on growth-checks' own code at the end of every plan | lane A | done for plan 1b; standing | growth-checks commit `7476305`; `check --full --verbose` at `14a11c6`: 0 fail, 6 warn (module charters for the owner); `/mnt/scratch/growth-checks-pilot/d6-check-full.txt` | D6 |
| Add a test timeout to agent-runs | lane B | closed | agent-runs commit `dffcc4e` | E1 |
| Bring agent-runs' five most complex functions down to 15 or below | lane B | closed | agent-runs commits `66728f9`..`9749367`; `9749367` finishes it | E2 |
| Tune four code smells that gave false alarms (decision 16: tune them before any is set to fail) | lane A | closed | growth-checks commits `e6bf34d`, `87e7903`; in omarchy-auth-prompts, hedging comments 7→0, placeholders 10→1, numbered names 22→20, vague names 9→0 | S1 |
| Set one test timeout in a place the test-timeout check can see (decision 17: pytest timeouts in one place) | lane B | closed | agent-plugins commit `1236ea5` on branch `agent-runs`, on top of the merge `0f4f26f` of growth-checks `7476305` | T1 |
| Run growth-check on agent-runs' own code at the end of every plan | lane B | done for plan 2b; standing | agent-runs commits `9683aa6`, `87fb8fb`; `/mnt/scratch/agent-runs-probe/lane-b-plan-2b-report.md` | E3 |

## Decisions, newest first

Each decision says what it changes and what follow-up work it creates. Lane A's evidence for the 2026-11-23 pilot decisions is in [pilot.md](../../../../research_notes/growth-checks/pilot.md) and [lane-a-plan-1-report.md](../../../../research_notes/growth-checks/lane-a-plan-1-report.md).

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
