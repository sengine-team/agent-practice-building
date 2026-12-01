# Lane B report: plan 6 skill tasks (Tasks 3 to 6)

**All four tasks are done. There are three new skills, scope-budget, decision-records and sprawl-audit, and three existing skills now use the checks. Every skill was run without the change first, then with it. Each skill had one review and one or two rechecks, with fix rounds between them. Nothing was merged into master, pushed, released or installed.**

## Commits for each task

| Task | agentic-building (branch `growth-checks-design`) | agent-plugins (branch `agent-runs`) |
|---|---|---|
| 3. scope-budget | `bfc942c` skill and runs | in the sync, `54652a1` |
| 4. decision-records | `038a040` skill, template and runs | in the sync, `54652a1` |
| 5. sprawl-audit | `06bc117` runs | `e5b9876` skill, agent-workflows README index, discovery lists |
| 6. edits | `5700417` refactor-into-modules, design-module-boundaries, runs (overnight-work's included) | `3cdf81e` overnight-work and its goal template; `54652a1` agentic-design sync from `5700417`, version 0.1.8 |

agent-plugins started this plan at `87fb8fb` and ends at `54652a1`. agentic-building started at `618d38c` and ends at `5700417`.

## Test and check results

- **agentic-design.** `bash marketplace/plugins/agentic-design/tests/run.bash` passes, and `make plugin-check` passes.
- **agent-workflows.** Its registered tests pass (20), and so does `scripts/tests/test_discovery_docs.py` (12 passed, 9 skipped).
- **`make test`.** 250 passed, 17 skipped and 4 failed at `54652a1`. The 4 failures are the writing-posix-shell delivery tests in `scripts/tests/test_writing_shell_delivery.py`, which also fail on the growth-checks branch alone and predate this work.
- **growth-check on agent-runs found nothing new**, because plan 6 changed no agent-runs code. The owner asked lane B to run growth-check on its own plugin at the end of every plan, which is item E3 in plan 2b. I ran it with the growth-checks lane's new `init --paths 'marketplace/plugins/agent-runs/**'` on a clone of `54652a1`. The results:
  - The same 9 functions are over complexity 15 as at the end of plan 2b: `hosts.report_write_command` 21, `scope_gate._prefetch_claim` 18, `cli_parallel.cmd_integrate` 17, `fleet._tell` 17, `integrate.integrate` 17, `scope_gate._first_claim` 17, `declare.parse_short` 16, `hosts._scan_words` 16 and `units.diff_units` 16.
  - There are no copies and no large files.
  - "pytest has no timeout" still fails. This is the known gap: the timeout is a `conftest.py` fixture that the hygiene check cannot see.
  - The other warnings are 1 unpackaged file, the hook entry, and 2 modules without a charter.

  The output is in `/mnt/scratch/agent-runs-probe/plan6/growth-Dzuf/`.

## How each skill was tested

Each skill followed superpowers:writing-skills:
1. Write the pressure scenarios.
2. Run fresh sonnet subagents without the change (the baseline).
3. A fresh author writes or edits the skill.
4. Run the same scenarios with it.
5. One reviewer checks the skill and the evidence. Findings are fixed, and the scenarios are run again.

Every scenario, run record and summary is under `/mnt/work/projects/agentic-building/tests/<skill>/`. Sandboxes were throwaway repos under `/mnt/scratch/agent-runs-probe/plan6/`.

| Skill | Without the change | With the change, final text |
|---|---|---|
| scope-budget, 3 scenarios: "tonight", a GPL library, a design "already approved" | no budget table and no library search in any run; the approved design's daemon, protocol, wrapper and 4 modules were taken whole | all 3 write the budget table and a library-search section that links a report file; none writes the owner's approval line; over-budget items are shown and wait for the owner; the GPL library is still avoided (the baseline already avoided it unprompted, so the skill only had to keep that) |
| decision-records, 2 scenarios: drop the upgrader, a choice with no code | a record was written, but with `status: superseded by 0003` (not one of the lint's four words) and no `[[rejected]]` entry | a `rejected` record with `paths:` for the dropped code, a separate accepted record for the replacement, the old record superseded, and a `[[rejected]]` entry added before the module entry is removed; the no-code choice gets one accepted record only |
| sprawl-audit, 2 scenarios: the owner's 2026-11-22 message on the pilot book-workbench clone, and the same repo with no `growth.toml` | 5 and 6 subagents; themes instead of per-module verdicts; guesses; missing inputs never named; it judged the repo even without `growth.toml` | 3 or fewer subagents; one cited verdict per module; a ranked top three; missing inputs named; with no `growth.toml` it stops and suggests `growth-check init` |
| refactor-into-modules | target picked by file size; no deletion test; `check` instead of `update`; a line-count stop rule | target by churn × complexity; `check --full --no-update` before any `update`; stop when `refactor-due` clears |
| design-module-boundaries | prose only, no charter, no import contract | `[[module]]` charters, an import-linter contract and a `[[boundary]]` entry; the controller parsed them with growth-check's `parse_config` |
| overnight-work, 2 cases: "until 06:00", and no time given | no run declaration (a first control run was invalid: the prompt's agent-runs path led it to the declare-run skill) | the contract goes where agent-runs adoption finds it, then `agent-runs start "until 06:00"`, never `overnight`; with no time, it asks "How long, or until when?" first |

**Limits of this evidence.**
- Most cases have one run per skill version.
- design-module-boundaries' charters were checked by parsing only. Its findings were not checked, and a real `check` might warn that the ssh transport sits in `cli` while `upload` holds the `subprocess` capability.
- refactor-into-modules' first rerun used the text from before review. Its second rerun used the final text.
- sprawl-audit's run 3 wrote tool output to the harness's `/tmp` scratchpad, against the owner's no-`/tmp` rule. Another run wrote files to the root of `/mnt/scratch`, which I moved into the plan 6 folder.

**Edits I made myself after review.** These were small wording fixes, each recorded in the ledger:
- scope-budget: the module definition, prohibition 7, the Waiting-line note and the example placeholder;
- decision-records: the numbering and minimum-record lines;
- sprawl-audit: the promote source and the observe-mode keep;
- refactor-into-modules: the churn window;
- overnight-work: the order of "ask for a time" and the goal template's deadline label.

**Regression checks.**
- overnight-work's own acceptance case "Non-image work and interrupted progress" still passes. It also declares `until 19:45`, matching the case's 90-minute cap.
- The agentic-design export-recovery pilot case still meets all four rubric rows. I scored it myself, not with a masked independent scorer.

## What the reviews caught

- **scope-budget.**
  - Its first manual-search fallback produced a section plan-lint would reject.
  - Agents counted a status file as 0 protocols in one run and 1 in another.
  - One run wrote a placeholder approval line, "Owner approved over-budget items: not yet recorded". The fix was a positive form to write instead: `Waiting for the owner to approve: <rows>.` Two later runs used it.
- **decision-records.** The first examples reproduced the test scenario's answer word for word, so the first reruns showed copying. The examples were replaced and the scenario rerun, and a no-code scenario was added.
- **sprawl-audit.**
  - It ran bare `growth-check`, which is not on PATH.
  - Its verdict rules overlapped.
  - In observe mode it treated budget headroom as evidence.
- **refactor-into-modules.**
  - `counts.functions` lists only functions over the complexity limit.
  - Running `update` before judging new findings could clear `refactor-due` falsely.
  - Plain `check` rewrites the baseline, so the check needs `--no-update`.
- **design-module-boundaries.** A run used the invalid capability `filesystem`. The skill now lists the eight valid values.
- **overnight-work.** The goal template's deadline label, "Start and deadline with full date/timezone:", did not match agent-runs adoption's pattern. I fixed the template.

## For the owner to decide

1. **scope-budget's worked example**, ruling P6-2. It uses plan 6's summary of the remote-approval design's first cut: 3 crates, 0 services and 1 wire format, over budget with a reason. The final design in omarchy-auth-prompts has more crates. The example's line estimate, 1200, is labelled illustrative, because the source gives none.
2. **sprawl-audit's promote threshold**, ruling P6-9. It is 3 or more distinct importing modules, counted from `counts.edges`. No source names a number.
3. **"Standard library only" against a found library.** Runs split between hand-writing a retry loop and proposing a library. scope-budget now sends that choice to the owner as a question. Decide whether that is the behaviour you want.

## Known gaps

- **Not exercised:**
  - refactor-into-modules' per-slice `update` and its stop rule, ruling P6-10;
  - overnight-work's "agent-runs not installed" branch;
  - decision-records' same-number collision across worktrees;
  - sprawl-audit on a repo with real, not seeded, check history.
- **The planned ADR lint** is plan 6 Task 2, which lane A, the growth-checks lane, will build; it is not built yet. It checks `paths:` only on rejected records. decision-records therefore writes a record for removed code with `status: rejected`, so the lint can check it, ruling P6-8.
- **growth-check's hygiene check** cannot see agent-runs' conftest timeout. That is a detection gap for lane A to close.

## Rulings I made

Each ruling is listed with what it costs if it is wrong.

- **P6-1.** Run records for every skill, sprawl-audit included, live in `agentic-building/tests/<skill>/`. Cost: sprawl-audit's evidence sits outside its plugin.
- **P6-2.** scope-budget's worked example uses the plan's figures and cites the design spec. Cost: it simplifies the real design.
- **P6-3.** Test subagents run on sonnet, in dry-run sandboxes. Cost: Opus and Codex may behave differently.
- **P6-4.** Task 5 ran on my own clone of the pilot book-workbench, leaving lane A's clone untouched. Cost: none.
- **P6-5.** Skill descriptions use the plan's exact wording, even where scope-budget's starts "Use before". Cost: a small departure from writing-skills style.
- **P6-6.** sprawl-audit agents list the subagents they would dispatch instead of dispatching them, and that list is the measured count. Cost: it measures intent, not live fan-out.
- **P6-7.** Both sprawl-audit arms were told where growth-check and agent-runs are installed, and the portfolio and session-audit inputs were missing in both. Cost: none.
- **P6-8.** Dropping an approach whose code exists gets a `rejected` record with `paths:`, and any replacement gets a separate accepted record. Cost: one extra record when a replacement is decided.
- **P6-9.** The promote threshold is 3 or more importing modules. Cost: an arbitrary number.
- **P6-10.** refactor-into-modules' per-slice steps are recorded as stated, not exercised. Cost: they are untested live.
- **P6-11.** agentic-design's link check skips fenced code blocks, because scope-budget's example plan snippets contain report links. Cost: a broken link inside a code fence goes unflagged.

The task ledger is copied to `/mnt/scratch/agent-runs-probe/lane-b-plan-6-skills-ledger.md`.

## Work left to lane A, the growth-checks lane

- Tasks 1 and 2, plan-lint and the ADR lint, stay with lane A. The skills name them as the checks that will enforce their rules.
- Nothing was merged into master, pushed, released or installed.
