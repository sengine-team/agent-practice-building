# Plan 5 pilot: reuse before building, and license checks

The reuse and license checks are ready to try in observe mode. They are not ready to turn on as a gate. Three owner items are open (below), npm packages in subfolders are not checked, and the pdomain clones were not re-run with the fixes.

On throwaway copies of book-workbench and omarchy-auth-prompts the checks flagged 44 and 25 functions as hand-written helpers that the standard library or a utilities module may already cover. No one reviewed those flags by hand in this pilot. Lane B's pdomain trial spot-checked three examples elsewhere. Each repo took under 10 seconds. The checks wrote nothing into the real repos.

The license check now says plainly when it cannot read a repo, where before it passed silently. The live library search worked, and it refused a search that named a repo.

The weekly copied-file and vulnerability proposals did not run in this pilot. They belong to the weekly portfolio scan, and osv-scanner is not installed.

Plan 5 is on agent-plugins branch `portfolio-scan`, from `fddbd88` to `4de8e21`. The pilot first ran on commit `4953e7c`, then again on `551f091` after the final fixes. Raw output is in `/mnt/scratch/portfolio-scan/pilot5/`, which is scratch and not durable. The numbers below are copied from it.

## How the pilot ran

- **Copies.** Fresh clones of book-workbench at `a8eda67` and omarchy-auth-prompts at `3371134` were made in scratch. The real repos were only read.
- **Code.** A frozen copy of the plugin was made at each commit, so in-progress edits could not affect a run.
- **Setup.** `growth-check init` ran on each copy, then `[licenses] ship = "private"` was added, then `growth-check check --full` ran.
- **Time.** `init` took 9 s and 8 s. `check --full` took 9 s and 8 s.

## Hand-written helpers the standard library covers

The first run counted too much. The final review tightened the rules in two ways, and that caused the drop:

- a finding now counts only in a function of 25 lines or fewer;
- the path-containment and file-hash rules no longer match the recommended replacements themselves.

| Repo | First run (`4953e7c`) | After the fixes (`551f091`) |
|---|---|---|
| book-workbench | 101: JSON read or write 49, path containment 26, file hashing 17, atomic write 8, argument parsing 1 | 44: JSON read or write 26, file hashing 10, atomic write 7, path containment 1 |
| omarchy-auth-prompts | 108: path containment 36, file hashing 30, JSON read or write 29, argument parsing 5, hand-written hex or base64 5, atomic write 2, TOML or YAML parsing 1 | 25: file hashing 12, JSON read or write 9, argument parsing 2, hand-written hex or base64 1, path containment 1 |

The fork-or-upstream check found 0 in both repos. The vendor-or-clean-room check reported nothing; book-workbench has no installed environment, so dependency use could not be counted.

## License check

- **On the pilot copies.** book-workbench has a Python dependency list but no installed environment, so the license check now reports "run `uv sync` first" and does not pass. The first run passed silently in this case. omarchy-auth-prompts declares no Python or npm dependencies, so its license checks have nothing to read and pass.
- **A gap the pilot showed.** The npm license check reads only a `package.json` at the repo's top folder. book-workbench's is in `frontend/`, so its npm dependencies are not checked. Reading `package.json` files in subfolders is follow-up work.
- **On lane B's four pdomain clones.** The trial is in [pdomain-trial.md](pdomain-trial.md). It found 20 license failures in each of three repos, and none was a real problem. Unit tests built from the recorded names cover all four causes. The pdomain clones were not re-checked. The fixes are:
  - common license spellings, such as `Apache 2.0 License`, are now normalised to standard license ids;
  - the NVIDIA CUDA packages torch installs are not declared by the repo, so they now warn and do not fail; a repo that ships its whole environment sets `[licenses] bundles = true` to make them fail;
  - large frameworks such as torch, huggingface_hub and modal are never proposed for vendoring;
  - a repo with no installed environment is reported as unchecked instead of passing.

  Under `ship = "permissive"` the table gives vendor-with-notice for permissive licenses, which is not a finding, and not allow.
- **Sources.** The check judges only dependencies that ship, not development tools.

## Library search

One live search used the generic phrase "retry backoff". It queried PyPI through search.ecosyste.ms, npm and crates.io. It returned five candidates, each with its license verdict, plus the fixed "standard library" and "do nothing" rows. No source failed.

A search for "series engine" was refused before any request was sent, because those words spell the repo `series-engine`. It wrote no file, so the refusal is cited from the plan 5 ledger, the "Pilot" line of `/mnt/work/projects/agent-plugins/.worktrees/portfolio-scan/.superpowers/sdd/2026-11-23-reuse-and-licenses/progress.md`.

## Self-check: growth-check on plan 5's own code

agent-plugins' own strict growth check passes except for three items that need the owner. The numbers come from the task 7r run at branch head `4de8e21`, not from the pilot output. None was raised or worked around:

- **Core module budget.** The core `growth_check` module is 5,969 lines against a budget of 5,956. The 13 extra lines are one import and one call for each place plan 5 plugs into core. Owner decision 24 forbids raising this budget.
- **Shared test budget.** The shared test budget is 33,484 lines against 26,087. Plan 4 and plan 5 tests and recorded test data account for most of the growth. growth-check counts every test file against one shared budget.
- **Module charters.** The portfolio module has no charter (a written description of the module's job), so the check that says a module is due for a refactor fails. The reuse module has none either. It now holds the library search's network access, which the next check that updates the baseline would record as accepted, so write its charter first.

Plan 5's own code has its own module budget, set at its size with a comment naming plan 5. All 1,137 growth-checks tests pass.

## Left for the owner

- **The three items above.**
- **The vulnerability scanner.** osv-scanner is not installed. It is set to run offline only. Allowing its online lookup needs the owner.
