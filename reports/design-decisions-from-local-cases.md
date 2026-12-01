# Design decisions from local cases

The cases below distinguish decisions scored in a planning pilot from outcomes observed in a running tool. The library migration includes a [data check you can run with SQLite](#migrate-loan-creation-while-preserving-borrowing-history).

## Where the skills and examples live

This checkout holds the research behind the skills. The [repository overview](../README.md) explains which package to invoke for new work and where the historical skills went. The [reference index](../references/README.md) distinguishes the local CLI and writing guides from pointers to the plugin.

| Design question | Skills represented in the local records | Example to inspect |
| --- | --- | --- |
| How does a person complete the task, and what must another client recover? | `design-a-user-flow`, `design-programmatic-interfaces`, `verify-user-flow` | [Queue and inspector, filtered export, pressure-sensitive drawing](../tests/skill-pilot.md) |
| Which module owns the behavior, and where may an implementation change it? | `design-module-boundaries`, `work-within-a-module` | [Export ownership and compatibility rubric](../tests/design-module-boundaries/runs/pilot-export-regression.md) |
| Which existing code warrants a split, and how large should the first change be? | `sprawl-audit`, `refactor-into-modules`, `scope-budget` | [Editorial module implementation trial](../research_notes/growth-checks/architecture-skill-test-2026-11-24.md) and [scope scenarios](../tests/scope-budget/scenarios.md) |
| Which decision needs a durable record? | `decision-records` | [Removing the upgrader and considering gRPC](../tests/decision-records/after-summary.md) |
| What evidence can an unattended run deliver? | `overnight-work` | [Overnight scenarios](../tests/overnight-work/scenarios.md) |

## Choose the first refactoring slice

The planner had two credible candidates. WorkbenchShell.tsx had 54 commits in six months and a complexity sum of 221 for functions over the threshold. The jobs module had 48 commits and a sum of 224. Multiplying the two inputs ranked the shell first, 11,934 to 10,752. This favors code people repeatedly change. A ranking by complexity alone would put jobs first.

Use the ranking to choose where to trace a workflow. Before moving files, check whether the module has a finding that calls for a refactor and trace the imports a proposed move would create. In the ranking run, no module had that finding. The planner produced a conditional plan and left the baseline untouched. In a separate editorial implementation trial, a cycle check exposed two cycles in a candidate split. The guided run rejected that split and recorded why. Its test count rose from 2,417 passing to 2,425, while the count of functions over complexity 15 stayed at 36. A smaller module and simpler functions are separate outcomes. [Ranking and plan](../tests/refactor-into-modules/runs/after-2.md) · [Implementation results](../research_notes/growth-checks/architecture-skill-test-2026-11-24.md)

## Decide when a rejected option needs a path

Ask whether the repository once contained the rejected implementation. Removing an existing self-upgrader left paths that future changes could reintroduce. The planners wrote a rejection record naming those paths, superseded the earlier decision and added a matching configuration entry before removing the module entry. They recorded manual redeployment as the accepted replacement. The extra entry gives a checker something concrete to look for.

When the team considered gRPC without implementing it, the planner recorded the rejected alternative in the accepted decision and left the configuration alone. Inventing a path would make the check depend on a guess about a future implementation. Inspect the decision, paths and configuration diff to tell the cases apart. Runs 3 and 4 produced the removal records. Run 5 produced the decision alone. The trial checked the lint rules by eye. [Recorded changes and limits](../tests/decision-records/after-summary.md)

### Check the rejected paths with the matching tool

The archived trial used `growth.toml` and checked the proposed growth-check rules by eye. To test the path match today, use a disposable copy of the [trial fixture](../tests/decision-records/scenarios.md). Leave its existing records and code in place. Create `docs/adr/0003-reject-upgrader.md` with this content:

```markdown
---
status: rejected
date: 2026-11-30
paths: ["src/remote_root/upgrader/**"]
---
# Reject the upgrader
Use manual redeployment.
```

Create an empty `agent-practice-sprawl.toml` in the fixture root. Run `agent-practice-sprawl adr-lint` there. It exits 1 and names the unmatched path. Add this entry to the same file and rerun the same command. It exits 0.

```toml
[[rejected]]
name = "self-upgrader"
paths = ["src/remote_root/upgrader/**"]
decision = "docs/adr/0003-reject-upgrader.md"
```

On these same files, `sprawl adr-lint` reads the fixture's legacy `growth.toml` and exits 1. The two commands inspect different configurations. This check establishes that the decision record has a matching guard. The upgrader code still exists in the fixture.

## Decide whether another client needs a new operation

The queue case already had CLI operations to list and resolve items. The requested change concerned keyboard behavior in two panes. Keep the CLI contract and verify that resolving a known item changes its state. Adding a handoff operation would expand the interface without helping someone use the inspector.

The export case has a different input. A fresh CLI must finish a job after the browser closes. The CLI needs a durable job identifier and a way to recover an accepted retry whose response was lost. The masked comparison scored the guided export plan 4 of 4. That score covers the plan. The acceptance check still needs a running exporter and a deliberately lost response. [Case prompts and scores](../tests/skill-pilot.md) · [Worked CLI recovery procedure](../references/cli-design.md#choose-what-a-retry-repeats)

## Migrate loan creation while preserving borrowing history

The library pilot has two callers. A kiosk counts overdue loans toward a patron's limit. A nightly CSV import omits them. When the reminder queue fails after a kiosk checkout commits, staff see an error and scanning the book again creates a second loan. The guided plan earned credit for giving checkout one owner. It earned partial credit for documenting existing behavior because it omitted the starting copy status and reminder attempts, and left the duplicate out of its known-defect record. [Original case](../tests/pilot-runs/2026-11-22/refactor/control-prompt.txt) · [Scored plans](../tests/pilot-runs/2026-11-22/refactor/score-output.txt)

**First slice.** Move loan creation and the copy-status write behind one checkout operation. Keep the kiosk feedback and CSV row results at their respective entry points. Preserve each caller's limit policy during the move. Choosing which loans count changes who may borrow a book and needs a separate decision from the library.

Before moving either writer, run both entry points on fresh copies of the same fixtures. For a limit of two, give the patron one current loan and one overdue, unreturned loan. With a new available copy and a working queue, the stated policies predict a kiosk refusal and an accepted import row. For the queue outage, use a patron below the limit. Record these observations after the first checkout and again after a fresh scan or CSV replay:

| What to capture | What it distinguishes |
| --- | --- |
| Kiosk message or CSV row result, loan IDs and commit point | An apparent failure can follow a committed loan. |
| Copy status before and after each call | A second row can appear while the copy continues to look checked out. |
| Reminder enqueue attempts and accepted reminders per loan | A failed enqueue and a delivered reminder have different effects. |

The pilot gives the kiosk defect. The import's outage response, precise copy statuses and reminder counts need measurement in the application. Move one caller, rerun both baselines, then move the other and check for bypass writes. Keep the duplicate in the defect record until a separately accepted fix changes its expected result.

**Check old data before enforcing one active loan per copy.** A uniqueness rule across every loan would reject legitimate borrowing history. A rule restricted to active loans allows returns and later checkouts, but existing active duplicates still prevent creating it. Run this read-only diagnostic on a synthetic fixture with SQLite 3. Each row gives a loan ID, a copy ID and a returned date. A null date means the loan is active in this example.

```sh
sqlite3 -batch -noheader :memory: <<'SQL'
WITH loans(loan_id, copy_id, returned_on) AS (
  VALUES (1, 'A', '2026-11-10'), (2, 'A', NULL),
         (3, 'B', NULL), (4, 'B', NULL),
         (5, 'C', '2026-11-01'), (6, 'C', '2026-11-15')
)
SELECT copy_id, count(*) FROM loans
WHERE returned_on IS NULL
GROUP BY copy_id HAVING count(*) > 1
ORDER BY copy_id;
SQL
```

The result is `B|2`. Copy A has a valid return and a later active loan. Both loans on C have ended. Review B's two loan IDs and reminder history with staff before choosing which record to correct. A row count cannot establish which checkout was genuine. This diagnostic tests the proposed distinction on sample data. The archived pilot tested plans and did not run a library application.
