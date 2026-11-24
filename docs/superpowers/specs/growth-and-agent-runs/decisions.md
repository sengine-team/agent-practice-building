# Decisions and follow-ups

## Follow-ups and their status

This table is where follow-ups are tracked. Each status here is checked against commits, not against anyone's memory, so update the row in the same commit that closes the item.

| Id | Follow-up | Owner | Status | Evidence |
|---|---|---|---|---|
| F1 | jscpd minimum copy size | lane A | closed | decision 8; growth-checks commit `6468d92` |
| F2 | Runtime for each source | lane A | closed | growth-checks commit `2c5251a` |
| F3 | No config-change noise before the config is committed | lane A | closed | growth-checks commit `1790e3f` |
| F4 | Module edges for auth's `sys.path` imports | — | deferred | decision 6 |
| F5 | Install the Grok hook from the hook manifest | lane A | closed | growth-checks commit `a7842d6` |
| F6 | Live test of the Codex and Grok Stop hooks for growth-checks | lane B (decision 18) | closed | agentic-building commit `2ae6aa2`, `research_notes/growth-checks/f6-stop-hooks.md` |
| F7 | Commit the pilot record | coordinator | closed | agentic-building commit `e80ae8c` |
| F8 | WalkyTalky can't reach the moved build panes | Collie project | open | lanes report through files meanwhile |
| F9 | Hygiene check must require an actual pytest `timeout` setting, not just the text `pytest-timeout` | lane A | open | F6 report |
| F10 | A tree blocked once and later passed should block again on an identical regression | lane A | open | F6 report |
| F11 | growth-checks' Stop hook ignores Grok's `reason: "shutdown"` Stop | lane A | open | F6 report |
| F12 | Exercise the plugin's own hook manifests and the Grok installer live, not a wrapper | lane A | open | F6 report |
| F13 | agent-runs: use block-once on Grok instead of `continue: false` | lane B | closed | agent-plugins commit `d877649` on branch `agent-runs`; tests use the F6 Grok Stop events |
| C1 | Component 11: wire the prose checker into edit-for-readability (spec, plan, build, measure) | lane C | open: spec and plan written, waiting for the owner | decision 20; [11-evidence-guided-writing.md](11-evidence-guided-writing.md), [plan 11](../../plans/2026-11-23-evidence-guided-writing.md) |
| D1 | growth-check finds packages anywhere, such as `scripts/<pkg>` | lane A | closed | growth-checks commits `3df3ae5`, `6bbd224` (135 edges in growth_check; `[graph] python_roots`, `[graph] loose`) |
| D2 | `init --paths`, with subpackages as modules | lane A | closed | growth-checks commits `018851a`, `882c9fb` |
| D3 | One helper that runs tools | lane A | closed | growth-checks commits `1b06aff`, `9a0b23d` (tools.py `failed`, `parse_output`; one `jsonshape`) |
| D4 | pytest timeout for growth-checks | lane A | closed | growth-checks commits `664e12c`, `e753a26` (120 s in the plugin pyproject) |
| D5 | The checks as a gate in agent-plugins, failing `make test` | lane A | closed | growth-checks commits `94d1b02`, `68302b9`, `14a11c6` (enforce mode; `make test` runs `growth-check check --no-update --strict`) |
| D6 | Run the checks on our own code at the end of every plan | lane A | done for plan 1b; standing | growth-checks commit `7476305`; `check --full --verbose` at `14a11c6`: 0 fail, 6 warn (module charters for the owner); `/mnt/scratch/growth-checks-pilot/d6-check-full.txt` |
| E1 | pytest timeout for agent-runs | lane B | closed | agent-runs commit `dffcc4e` |
| E2 | agent-runs' five worst functions brought to 15 or below | lane B | closed | agent-runs commits `66728f9`..`9749367`; `9749367` finishes E2 |
| S1 | Tune four smells (decision 16) | lane A | closed | growth-checks commits `e6bf34d`, `87e7903`; auth hedging 7→0, placeholder 10→1, numbered 22→20, vague 9→0 |
| T1 | One pytest timeout setting the hygiene check can see (decision 17) | lane B | closed | agent-plugins commit `1236ea5` on branch `agent-runs`, on top of the merge `0f4f26f` of growth-checks `7476305` |
| E3 | Run the checks on our own code at the end of every plan | lane B | done for plan 2b; standing | agent-runs commits `9683aa6`, `87fb8fb`; `/mnt/scratch/agent-runs-probe/lane-b-plan-2b-report.md` |

The owner's decisions on this design, newest first, with what each one changes and the follow-up work it creates. Lane A's evidence for the 2026-11-23 pilot decisions is in [pilot.md](../../../../research_notes/growth-checks/pilot.md) and [lane-a-plan-1-report.md](../../../../research_notes/growth-checks/lane-a-plan-1-report.md).

## 2026-11-24: lane C takes over evidence-guided writing

| # | Decision |
|---|---|
| 20 | **The owner confirmed the handoff of the writing-checker work from a closed Codex session to a new lane C.** Lane C works in `/mnt/work/projects/agent-plugins/.worktrees/writing-checker`, on branch `writing-checker`, starting from handoff commit `0966144`; the checker itself is commit `75afb39`. It writes component 11, a spec and plan in agentic-building, then stops for the owner before implementing. The checker stays advisory and separate from the code gates. The handoff note is `docs/handoff/2026-11-24-005223-evidence-guided-writing-to-agentic-building.md` on that branch. |

## 2026-11-23: after plan 1b's pilot and plan 6's skills

Reports: [plan-1b-pilot.md](../../../../research_notes/growth-checks/plan-1b-pilot.md) and [lane-b-plan-6-skills-report.md](../../../../research_notes/growth-checks/lane-b-plan-6-skills-report.md).

| # | Decision |
|---|---|
| 16 | **Tune four smells before any is set to fail.** Drop `temporar(y\|ily)` from the hedging-comment pattern. Placeholders in test files don't count. Numbered names: leave out `_v\d+` when a sibling with another version exists, and never match a name that is only the suffix. Vague names: skip methods, including C++ methods marked `override`. "Test without assertion" stays as it is. D5 may then go ahead. |
| 17 | **Set pytest timeouts in one place the hygiene check can see.** Add `pytest-timeout` to agent-plugins' dev dependencies, with a `timeout` setting in the pytest config, replacing the `conftest.py` timeout fixtures in both plugins. Lane B does this. |
| 18 | **Lane B takes F6:** a live test of growth-checks' Stop hook on Codex and Grok, using its probe setup. A temporary Grok hook is allowed on the usual terms. |
| 19 | **Lane A's order:** the smell fixes, then merge `agent-runs` again (picking up decision 17), then D5 and D6, then plan 6's lints (Tasks 1 and 2), then plans 3b, 4, 5 and 7. |

## 2026-11-23: after plan 2b

Plan 2b is done, and so is Task E. See [lane-b-plan-2b-report.md](../../../../research_notes/growth-checks/lane-b-plan-2b-report.md).

| # | Decision |
|---|---|
| 14 | **Lane A merges branch `agent-runs` at `87fb8fb` into `growth-checks` before D5.** It merges the whole branch, not cherry-picked commits, and keeps both lanes' registry entries. |
| 15 | **Lane B takes plan 6's skill tasks, Tasks 3 to 6.** That covers the scope-budget, decision-records and sprawl-audit skills, and the edits to existing skills. They run alongside lane A, because they don't touch growth-check's core. Plan 6's lints, Tasks 1 and 2, stay with lane A, after plan 1b. |

These failures come from outside this work and are noted for later: `make test` has 4 failures in `scripts/tests/test_writing_shell_delivery.py`, for writing-posix-shell. They fail without either lane's changes.

## 2026-11-23: next plans for both lanes

Plan 3's pilot and plan 2's live proof are done. The reports are [plan-3-pilot.md](../../../../research_notes/growth-checks/plan-3-pilot.md) and [lane-b-plan-2-report.md](../../../../research_notes/growth-checks/lane-b-plan-2-report.md).

| # | Decision |
|---|---|
| 11 | **Lane A starts plan 1b**, code smells, clean-room from qlty's docs. |
| 12 | **Lane B starts plan 2b**, parallel runs. Lane B merges the `growth-checks` branch into its own `agent-runs` branch, not into `master`, because `master`'s checkout holds another session's staged files. It resolves the expected registry conflicts by keeping both lanes' entries. |
| 13 | **Everything stays in observe mode.** Nothing is merged to `master` or installed. A separate step later decides what lands and what gets enforced first. Lane B's open points stay open until then: spent coordinator markers (Ruling S), which rules to enforce, and Grok enforcement. |

## 2026-11-23: F1 result and the plan 3 pilot

Lane A finished the plan 1 follow-ups (F1, F2, F3 and F5) and built plan 3 up to its pilot. The details are in [lane-a-plan-3-status.md](../../../../research_notes/growth-checks/lane-a-plan-3-status.md).

| # | Question | Decision | What changes |
|---|---|---|---|
| 8 | F1: jscpd's minimum copy size | **50 tokens, 8 lines.** In a hand-read sample, 17 of 20 newly found pairs were real copies (85%). Going below 50 tokens added only junk, 5 lines was borderline, and runtime did not change. See [f1-jscpd-minimum.md](../../../../research_notes/growth-checks/f1-jscpd-minimum.md). | `init`'s default `dup_min_lines` becomes 8, and jscpd keeps `--min-tokens 50`. Plan 1b's "copied code" smell uses the same minimum, recorded in `rules/smells/DECISIONS.md`. That closes F1. |
| 9 | A module already above the cluster ratio (clusters ÷ files > 0.2, with 5 or more files) | **Accept: it carries 2 points permanently.** One more signal makes it refactor-due. | No change to plan 3's scoring rule (lane A's Ruling V). |
| 10 | Plan 3's pilot | **Go ahead,** on fresh copies of the pilot config. | Before running `init` again, delete `growth.toml` and `.growth/` in each clone, and warm the ast-grep download first. |

These gaps are known and accepted for the pilot:

- auth's `lib` reaches D-Bus by running `busctl`, so it won't show the system-bus capability.
- C headers are not scanned for `#include`.

## 2026-11-23: after the plan 1 pilot

Plan 1 is built on branch `growth-checks` in `/mnt/work/projects/agent-plugins/.worktrees/growth-checks`: 21 commits, reviewed, gate green. It is not merged, released or installed.

The pilot ran on throwaway copies of omarchy-auth-prompts and book-workbench:

- The numbers matched `baseline.md`.
- `check` took 2.0 s on auth and 2.8 s on book-workbench.
- A planted copy of a function produced exactly one `functions` failure and one `clones` failure.

The owner accepted every recommendation below.

| # | Question | Decision | What changes |
|---|---|---|---|
| 1 | `init` sets budgets at current size +10%, so every module starts at 91%, above the 90% warning line | Use **+15%** headroom. The warning stays at 90%. | `init`'s default headroom becomes 15%. A warning then means the module has grown since init. |
| 2 | The module budgets `init` proposed for the two pilot repos | **Accept them, at +15%.** | Budgets are applied only when each repo opts in. Nothing is written to the real repos now. |
| 3 | Test code is left out of every count; auth has 110k test lines | **Give tests their own module budget.** | `init` writes a `tests` module from the `tests` globs, with its own `budget_lines`. Tests stay out of the complexity and smell checks. |
| 4 | auth has 1,424 "unassigned" lines (`install.py`, `bin`, `auth-ui`, `machines`) with no headroom | **Give "unassigned" +15% headroom for now.** Split it into modules when auth is reorganized. | `init` gives `unassigned` the same headroom as the other modules. |
| 5 | jscpd's default minimum (5 lines or 50 tokens) may hide short copies | **Keep the default for the first rollout. Measure before changing it.** See follow-up F1. | The minimum is unchanged for now. |
| 6 | auth's Python imports modules by plain name through `sys.path`, so grimp finds no module edges there | **Accept the gap for now.** auth is due a split. See follow-up F4. | No change. The graph-coverage warning stays. |
| 7 | Lane B's Task 7 needs probe tabs and the temporary Grok hook again | **Yes**, on the same terms as Task 1. | The hook only logs, and is removed and confirmed gone afterwards. The probe tabs run in `/mnt/scratch` with `--no-focus`. |

### Follow-ups

**F1. Pick jscpd's minimum clone size from evidence (decision 5).** This is the most important follow-up. Closed by decision 8: 50 tokens and 8 lines.

The problem is that two sources disagree. The qlty clean-room spec flags copies at **12 lines**, with a 50-node minimum. The pilot used jscpd's defaults, **5 lines or 50 tokens**. The pilot also counts copied lines per file pair, whereas `baseline.md` counted the longest single copy. So the number we ratchet depends on settings nobody has chosen on purpose.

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

**F2. Show each source's runtime.** `check` and `init` print no timing for individual sources, so a slow tool can't be named without timing it by hand. Add a runtime for each source to the `measure --json` output, and to the text report under `--verbose`. This goes into lane A's next plan as a small task.

**F3. Fix `config-change` noise after `init`.**

- The problem: until `growth.toml` and `.growth/` are committed, every baseline entry counts as "new", which gave 820 warnings on auth and 323 on book-workbench.
- The fix: skip `config-change` for files that are not yet tracked, and have `init` end by saying "commit growth.toml and .growth/ before the first check".
- This is a small task, to do before any repo opts in.

**F4. Module edges for imports through `sys.path` (decision 6).** This is postponed until auth is reorganized, or until a second repo needs it. If it is ever built, add an optional `[graph] python_roots` setting to `growth.toml`. grimp would then treat each listed folder as a source root, so imports of plain module names resolve. Check first whether grimp can do this through `sys.path` alone.

**F5. Wire the Grok hook into the installer.** `scripts/install_marketplace.py` installs Grok hooks only for a fixed list of writing-* plugins, so growth-checks' Grok hook is never installed. The fix is to read the plugin list from the manifest instead of the fixed list, then add a test. It must be fixed before the plugin is offered on Grok.

**F6. Live tests of the Codex and Grok Stop hooks.** growth-checks' Stop hook has been tested live only on Claude. Run it on Codex and Grok in a scratch repo, reusing lane B's probe setup, before either host relies on it.

**F7. Commit the pilot record.** Done: [pilot.md](../../../../research_notes/growth-checks/pilot.md) and [lane-a-plan-1-report.md](../../../../research_notes/growth-checks/lane-a-plan-1-report.md) are now in agentic-building.

**F8. WalkyTalky can't reach the moved build panes.** Moving the lanes' panes into the `agent-plugins` workspace broke Collie's link to them, so lane A couldn't send its report. Until this is fixed, reach the lanes with `herdr agent prompt`. Whether Collie can pick up a moved pane is a question for the Collie project.

## 2026-11-23: during the design

| Decision | Where it is recorded |
|---|---|
| Build with the recommended defaults for names, limits and pilots | [README.md](README.md), "Defaults the build starts with" |
| Never use the qlty binary. Rebuild everything qlty-like clean-room from its docs. | README.md, question 5 |
| Library search may query crates.io, npm, ecosyste.ms, deps.dev and GitHub, using generic terms only | README.md, question 6 |
| Lane B may install a temporary logging Grok hook and open probe tabs for Task 1 | Relayed to lane B |
