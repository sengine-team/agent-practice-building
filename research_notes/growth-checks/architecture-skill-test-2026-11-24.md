# Architecture-skill test: the skills changed the work, but in both directions

**Two Claude sessions split book-workbench's `editorial` module in throwaway clones, one following the architecture skills and one not.** The run without the skills did more real refactoring: it moved code into 2 new modules with the repo's own move script. The run with the skills was more careful but stopped short. It wrote charters over the existing folders and moved no files. It halted at the scope budget's limit of 3 new modules. Both kept every test passing. The test surfaced eight problems in our skills and in sprawl, listed below. The owner asked for this baseline in decision 45, before components 12 to 15 exist.

The brief is `handoffs/2026-11-24-architecture-skill-test.md`. The reports are `/mnt/scratch/arch-skill-test/no-skills/report.md` and `/mnt/scratch/arch-skill-test/with-skills/report.md`. The clones and raw measurements sit beside them.

## Results

| | No skills | With skills |
|---|---|---|
| Approach | Moved copyedit, note check and spoiler review into `editorial_checks`, and the reading-order report into `reading_order`, with `scripts/dev/move_module.py`. Each new domain gets its own wiring and import-linter entries. | Three charters over existing folders, `checks`, `annotations` and `contract`, with import-linter `forbidden` contracts. The fourth, engine operations, is planned but waits for owner approval. |
| 87-line copied store block | Gone: one shared decision-log module with 8 tests | Shared in `editorial/adjudication_log.py`. 34 lines remain on purpose: each store's own narrow protocol. |
| `editorial` lines (sprawl) | 9,397 → 7,563, with 1,522 and 330 in the new modules | 9,397 → core 5,935, with 1,805, 1,302 and 358 in the new modules |
| Functions over complexity 15 | 36, unchanged | 36, unchanged |
| Tests | 2,418 → 2,428 passed, 0 failed | 2,417 → 2,425 passed, 0 failed |
| Plan, decision record | none | plan plus decision record 0001; `plan-lint` and `adr-lint` pass |
| `sprawl check --full` after | 20 failures: 18 moved import edges, 1 moved self-copy, 1 old hygiene item | 42 `edges` findings, all existing imports under new module names; 3 scope findings |
| Time | 21 minutes, no subagents | 28 minutes, no subagents. The writing-python reviewer pass was skipped. |

## What the skills changed for the better

- **sprawl-audit** made the agent re-run the audit on an emptied baseline. That showed the module had grown to 9,397 lines and 9 importers since the audit.
- **design-module-boundaries'** cycle check rejected an option that would clear `refactor-due` but create two module cycles. The rejection is recorded in the decision record.
- **refactor-into-modules** made it rank hotspots, and stopped it from running `sprawl update` to accept findings without the owner.
- **decision-records** put the charter-versus-move choice and the rejected option on record, not only in commit messages.

## Problems found

1. **sprawl reports moved code as new.** Findings are keyed by file path, so a moved file's existing imports and copies count as new failures. Both runs hit it. Every refactor will, until moves are recognised. Component 13's move command should record moves so the baseline follows them.
2. **scope-budget counts a split as new modules.** Its rule that "splitting one into several does not lower the count" put a 4-way split over the limit of 3. The agent then chose charters over moving code. A split that the audit asked for should not count as growth.
3. **The stop rule and the budget conflict.** Clearing `refactor-due` needed 4 modules, but the budget allows 3 without the owner. Neither skill says which wins when the owner is away.
4. **The cluster ratio counts empty `__init__.py` files.** Each feature folder is a package, so each empty file is a one-file cluster. The stop rule then rewards carving off packages instead of reducing coupling.
5. **A split raises false `refactor-due` on neighbouring modules.** A renamed importer counts as a new consumer of every module it imports. In the with-skills run, that pushed `agents`, `common`, `jobs` and `titles` over the line. No skill says to update their charters.
6. **New modules escape the scope signals on first check.** They are seeded as new, so their own cluster ratios, 0.38 and 0.35, don't count.
7. **Plain `plan-lint` misses a committed plan.** It lints only changed plans. Only `--all` caught the missing owner approval, and scope-budget doesn't name the flag.
8. **decision-records says the decision-record lint is not built.** `sprawl adr-lint` is on master.

## Also learned

- **book-workbench already has a move script,** `scripts/dev/move_module.py`. It rewrites imports, patch targets and test rows. The no-skills run used it, and it is a working model for component 13's `sprawl move`.
- **Two sessions running full test suites at once filled `/tmp`'s per-user quota** with pytest temp folders, and every shell call then lost its output. Both sessions moved `--basetemp` and `TMPDIR` to `/mnt/scratch` without deleting anything. Parallel test runs should default to scratch.
