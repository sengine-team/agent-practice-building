# Plan 3 pilot: module scope checks on the two clones

Measured 2026-11-23 with growth-check at agent-plugins growth-checks commit `6468d92`. Work was only in the two throwaway clones under `/mnt/scratch/growth-checks-pilot/`. No code was changed and nothing was pushed.

## Which modules came out refactor-due

Straight after `init`, no module is refactor-due, in either repo. That is by design, not a miss. Scoring counts only signals that are new compared with the baseline, and `init` writes the detected capabilities into each charter and records everything else in the baseline. So the first check is quiet (0 refactor-due, 0 module-* findings).

To see what the signals would say, I ran `check --full` a second time with the charters' capabilities and the baseline's scope entries cleared (temporary, reverted; the clones are clean). Outputs: `plan3-auth-full-nocharter-baseline.txt` and `plan3-bw-full-nocharter-baseline.txt`. Five modules reach 3 points:

| Repo | Module | Score | Points from |
|---|---|---|---|
| omarchy-auth-prompts | lib | 5 | capability (network, subprocess) 2, public surface 1, prefix groups 1, co-change 1 |
| omarchy-auth-prompts | privilege | 5 | capability (crypto, network, subprocess, system-bus) 2, public surface 1, prefix groups 1 (30 groups) |
| omarchy-auth-prompts | polkit-dialog | 4 | capability (subprocess) 2, prefix groups 1, co-change 1 |
| book-workbench | frontend | 4 | capability (network, ui) 2, public surface 1, prefix groups 1 |
| book-workbench | src | 3 | capability (crypto, database, network, subprocess) 2, public surface 1 |

Not due: auth `tools` (2), `ssh` (2), `ssh-askpass`, `handoffs`.

### Does this match the earlier audits?

Partly, and I could not fully check. The only audit data in `research_notes/growth-checks/` is `baseline.md` (and `architecture-smells.md`); I found no refactor-audit note there.

- auth `privilege` and `lib` match. `baseline.md` has `privilege` as the biggest folder (112,950 lines) with the worst functions (`approval-helper.c::parse_challenge`, `broker.cpp` at 87), and `lib` has the worst Python function (`_relay`, cognitive 115). The 30 prefix groups in `privilege/lab`, `privilege/native` and `privilege/packaging` reflect its many same-prefix files.
- book-workbench `frontend` matches: it holds `WorkbenchShellBody`, the worst function (161), and most of the large files.
- book-workbench `src` is due only on the minimum score of 3 (capability 2 plus surface 1). That is a weak match: `baseline.md` says the module refactor cut cross-domain imports from 162 to 22, and `src` has no prefix-group or cluster signal. It is mostly a "this one module does many kinds of work" signal, which the charter would absorb.
- Capabilities and public surface give most of the points. Because `init` puts the detected capabilities into the charter, the owner decides whether each is expected; writing them in is one way to clear the 2 points.

## Runtimes (seconds, from `check --verbose`)

| Source | auth check | auth --full | book-workbench check | book-workbench --full |
|---|---|---|---|---|
| astgrep | 0.39 | 0.45 | 0.42 | 0.47 |
| cochange | not run | 0.24 | not run | 0.20 |
| graph | 0.16 | 0.28 | 3.16 | 3.27 |
| jscpd | 1.73 | 1.66 | 1.74 | 1.75 |
| lines | 0.04 | 0.05 | 0.03 | 0.03 |
| lizard | 2.87 | 2.29 | 2.40 | 2.38 |
| repo-checks | 0.17 | 0.30 | 0.07 | 0.23 |
| scope | 0.50 | 0.53 | 3.46 | 3.57 |
| whole command | 3.1 | 2.5 | 3.6 | 3.7 |

`init` took 2.9 s on auth. Every source is far under the 20 s budget and none was unavailable. The ast-grep cache was warmed first. The scope source is dominated by the graph on book-workbench (3.2 s of 3.5 s); on auth the graph is cheap because most Python is outside packages. Sources run in parallel, so the whole command is about the slowest source.

## omarchy-auth-prompts

What init chose: modules `tests`, `handoffs`, `lib`, `polkit-dialog`, `privilege`, `ssh`, `ssh-askpass`, `tools`, plus `unassigned` (budgets at +15%). Detected charters (owns is empty everywhere, so each module gets a `no-charter` warning, 7 in all):

| Module | Capabilities detected | Consumers detected |
|---|---|---|
| handoffs | none | none |
| lib | network, subprocess | none |
| polkit-dialog | subprocess | none |
| privilege | crypto, network, subprocess, system-bus | none |
| ssh | subprocess | none |
| ssh-askpass | none | none |
| tools | network, subprocess | none |

Answers to the questions asked:

- `lib` shows subprocess (and network), and no system-bus, as expected: it reaches D-Bus by running `/usr/bin/busctl`.
- The broker shows crypto. `privilege/native/broker.cpp` includes `<openssl/evp.h>`; capabilities are scored per module, so the result is `privilege::crypto`.
- `privilege` is the one module that holds the C++ broker, the C helper and the lab scripts, and it shows crypto and system-bus (the system-bus comes from `polkit_agent.cpp`, `recovery_admission.cpp` and others that include sd-bus or dbus).
- Clusters are 0 for every module (205 Python files are outside any package, so they are left out). Consumers are empty, for the same reason. Co-change (--full) lists 5 pairs: `lib/askpass.py` with two `ssh-askpass` files (9 shared commits), `lib/polkit_session.py` with two `polkit-dialog` files (7), and `lib/privilege_candidate_builder.py` with `privilege/packaging/install-root.py` (5).
- Public surface: `lib` cli 16 and export 15, `privilege` cli 22.
- Findings in the committed state: 0 module-* findings, 0 refactor-due, 7 no-charter, 205 unpackaged-files warning, 2 hygiene fails (missing AGENTS.md, pytest has no timeout), 50 large-file warnings.

## book-workbench

What init chose: `tests`, `frontend`, `scripts`, `src`, `unassigned`. Detected charters:

| Module | Capabilities detected | Consumers detected |
|---|---|---|
| frontend | network, ui | none |
| scripts | network | none |
| src | crypto, database, network, subprocess | none |

- Findings in the committed state: 3 no-charter, 1 hygiene fail (pytest has no timeout), 13 large-file warnings, no module-* findings, no refactor-due.
- Public surface (seen when the baseline is cleared): `frontend` export 1,239 and route 1; `src` export 9 and route 206.
- Prefix groups: only `frontend/src/journey` and `frontend/src/reading`. The flat `art`, `editorial`, `proofs` and `production` folders do NOT show groups.

### Why the flat folders show no prefix groups

The folders have moved on, and the old layout is hidden by the import rule. In the clone (master at the merge of `refactor/modules`) `src/book_workbench/art` now holds 7 top-level files, `editorial` 4, `proofs` 6 and `production` 6, with the rest moved into sub-packages. Commit `ce418a4` (the flat layout, 2026-11-23) had 30 `art` files, 27 `editorial`, 26 `proofs` and 21 `production` at the top level. That is close to the refactor session's 31, 28, 25 and 22 (my counts come from `git ls-tree` on a few commits and include sub-folders, so they are off by a few).

I also ran `measure --json` at `ce418a4` in the clone (`plan3-bw-oldlayout-ce418a4-measure.json`, then reset to master). Even there only `editorial/copyedit` and `editorial/spoiler` showed up. The same-prefix groups do exist at `ce418a4` (art: `art` 10, `generator` 3, `retained` 3; editorial: six groups; proofs: `proof` 11, `edition`, `physical`, `reading`; production: `furniture`, `publishing`). The rule drops two groups when their files import each other. I did not print which pairs were dropped, but that is the only step in `prefix_groups` that can remove them, so I infer the groups in `art`, `proofs` and `production` import each other. This is the spec's rule (`03-module-scope.md`: groups "that don't import each other"), so it is working as written, but it hides exactly the folders the refactor treated as worst.

## Known gaps, confirmed

- auth `lib` does not show system-bus, because it runs `busctl` instead of importing a D-Bus library.
- `.h` and `.c` files are not scanned for `#include`, so C headers (for example `privilege/native` headers, `privilege/crypto/approval-helper.c`) add no capabilities.
- Python files outside packages are left out of clusters and import checks: 205 in auth. That is why auth shows 0 clusters and 0 consumers, which hides most of the refactor signal there.

## Bugs

None that crash or give wrong paths. Things that look wrong and need your call:

- `growth-check measure --full` is rejected (`growth-check: error: unrecognized arguments: --full`). Only `check` takes `--full`, so the co-change source cannot be measured directly with `measure`. Command: `growth-check measure --full --json`.
- Consumers are empty in both repos, and for auth the unpackaged Python files explain it. For book-workbench it is plausible (`scripts` and `frontend` do not import `src`), but nothing proves the consumer rule works on a real repo. No test case here fires it.
- `init` writes `growth.toml` with `owns = ""` for every module, so the first check prints one `no-charter` warning per module (7 in auth, 3 in book-workbench). Expected, but noisy.

## Decisions for the owner

1. Because init records everything as baseline, the first check can never be refactor-due. Is that the right default, or should init flag a module that already scores 3 or more?
2. Capabilities carry 2 points and usually come from imports a module is meant to make (`src` network, `frontend` ui). Should the charter capabilities that `init` writes count as accepted (as now), or should init leave them out so the owner chooses?
3. The prefix-group rule drops groups that import each other, which hides the flat folders the refactor targeted. Keep it, or lower it to a weaker signal?
4. Python files outside packages (205 in auth) blank out clusters and consumers. Treat the top-level folder as a package for these, or accept the gap?
5. Add `#include` scanning for `.h` and `.c`, and a rule for `busctl` calls, or leave both as known gaps?
6. Write `owns` lines for the 10 modules so the no-charter warnings stop.

## Files

All in `/mnt/scratch/growth-checks-pilot/`, mode 644:

- `plan3-auth-init.txt`, `plan3-auth-check.txt`, `plan3-auth-full.txt`, `plan3-auth-measure.json`, `plan3-auth-full-emptyscope.txt` (baseline emptied; only shows seeding), `plan3-auth-full-nocharter-baseline.txt` (the scores above)
- `plan3-bw-init.txt`, `plan3-bw-check.txt`, `plan3-bw-full.txt`, `plan3-bw-full-emptyscope.txt`, `plan3-bw-full-nocharter-baseline.txt`, `plan3-bw-oldlayout-ce418a4-measure.json`

Clone state: in each clone the plan 1 `growth.toml` and `.growth/` were removed with `git rm -r` and committed, `growth-check init` was run, and the new files were committed (auth `54fd25c`, book-workbench `99873b8`). `git status` is clean in both.
