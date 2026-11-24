# The growth-checks tools on four pdomain repos, before and after the overnight fixes

**The second run on the same four throwaway clones confirms the fixes made overnight.**

- **Unpushed commits.** The check no longer fails every commit in a clone with no remote. All four repos now get a skip note.
- **pdomain-ui.** Generated files and design mock-ups are no longer counted. Large-file warnings fell from 31 to 1, and smell places from 282 to 110.
- **The writing checker.** Its findings fell from 3,931 to 2,099. The rules that flag real prose problems report the same counts as before.

Nothing was written in the real repos. The code findings in the other three repos did not change, as expected.

## What ran, and when

| | First run (before) | Second run (after) |
|---|---|---|
| Time | 2026-11-23, from 23:36 EST | 2026-11-24, from 00:07 EST |
| Tools | rehearsal branch `rehearsal/2026-11-24` at `dda50ad` | the same branch at `76c2084`, refreshed with every lane's current head |
| Lane heads in the tools | growth-checks `0baec7d`, agent-runs `d877649`, writing-checker `82942ec`, perf-budgets `7702adb`, portfolio-scan `5fdfc69` | growth-checks `2474519`, agent-runs `89ea1e8`, writing-checker `a83097f`, perf-budgets `7702adb`, portfolio-scan `633a046` |

- **The fixes between the runs.**
  - growth-checks `8162f38` and `d2a4675`: the unpushed-commits check skips a repo with no remote, no upstream or a detached HEAD, with a note.
  - growth-checks `2bd293b`, `e10923b` and `2474519`: `init` proposes globs for generated and vendored files. Line counts and large files skip those files. Files under `docs/` are not source unless a source glob names `docs/`.
  - writing-checker up to `a83097f`: lane A's backlog work on false positives.
- **The repos.** Throwaway clones of pdomain-ocr-cli `8c8a0f4`, pdomain-ui `d4924ac`, pdomain-book-tools `ed2e740` and pdomain-ops `cf150b0`, all on master. They live under `/mnt/scratch/overnight-2026-11-24/pdomain/`.
  - Each clone's `origin` remote was removed, so the clones have no remote at all.
  - For the second run, each clone was reset to its source commit, its `growth.toml` and `.growth/` were removed, and `init` ran again.
- **What ran on each clone.**
  - `growth-check init`, then a local commit.
  - `check --full --no-update`, in text and JSON, then a fast `check`.
  - A `bytes` budget on `docs/`.
  - The writing checker, `check_prose.py scan --repo <clone> --format json`, on every tracked Markdown file.
- **Outputs.** The first run's are in `pdomain/before/out-<repo>/` and the second run's in `pdomain/out-<repo>/`. The numbers below, including the count of existing paths, come from `pdomain/before-after.txt`.

## Before and after

Each cell reads before → after. "Smell places" counts every place the smells and architecture checks recorded in the baseline that `init` wrote. Right after `init`, these places show the repo's current state, not regressions.

| Measure | pdomain-ocr-cli | pdomain-ui | pdomain-book-tools | pdomain-ops |
|---|---|---|---|---|
| Fails / warnings from `check --full` | 2 / 6 → 1 / 6 | 1 / 37 → 0 / 6 | 2 / 20 → 1 / 20 | 2 / 7 → 1 / 7 |
| Large-file warnings | 2 → 2 | 31 → 1 | 8 → 8 | 1 → 1 |
| Unpushed-commits check | fail, 394 commits → skipped, no remote | fail, 642 → skipped | fail, 1,017 → skipped | fail, 322 → skipped |
| Smell places | 184 → 184 | 282 → 110 | 523 → 523 | 162 → 162 |
| Lines counted in modules | 19,896 → 19,896 | 124,805 → 77,318 | 266,136 → 266,136 | 16,375 → 16,375 |
| Writing-checker findings | 381 → 211 | 459 → 183 | 2,233 → 1,027 | 858 → 678 |
| `check --full`, warm, idle | 1.0 s → 1.1 s | 9.7 s → 5.5 s | 2.8 s → 2.3 s | 1.0 s → 1.1 s |
| Fast `check`, warm, idle | 1.0 s → 0.8 s | 4.5 s → 3.4 s | 2.5 s → 2.8 s | 0.9 s → 1.1 s |
| Writing checker per file | 0.2 s → 0.2 s | 0.2 s → 0.2 s | 0.5 s → 0.5 s | 0.3 s → 0.3 s |

What the rows show:

- **The remaining fail in three repos is real.** It is "pytest has no timeout" in pdomain-ocr-cli, pdomain-book-tools and pdomain-ops. pdomain-ui's one fail was the unpushed check, so it now has none.
- **pdomain-ui's counts fell for the right reason.** The second `init` proposed `**/generated/**`, `docs/**/templates/**` and `docs/**/*design_handoff*/**`. `check` now prints "4 generated or vendored files are not counted". The one large file left is real source: `src/templates/ProjectsLandingTemplate.tsx`, at 1,044 lines. The full check also ran faster, from 9.7 s to 5.5 s. The likely reason is that it measures fewer files.
- **The other repos keep the same code findings.** In each, `init` proposed only `docs/**/templates/**`, which held no source, so nothing moved.
- **knip still fails on pdomain-ui.** It exits with "Please fix or visit https://knip.dev/reference/known-issues", so the dead-code check is reported as unavailable in both runs.
- **About the timings.** The idle times are a warm second run of `check`, measured with the machine idle. The writing-checker figure is for one file in the first run. In the second run it is the average over the first five Markdown files of each repo (`runtimes.txt`).

## The writing checker's findings, by rule

The counts are totals over all four repos and 220 Markdown files.

| Rule | Before | After |
|---|---|---|
| Unexplained reference | 1,917 | 1,310 |
| … of which a path to a file that exists in the repo | 343 | 12 |
| Bare plan id | 1,775 | 550 |
| Long sentence | 175 | 175 |
| Generic heading | 59 | 59 |
| House phrase | 5 | 5 |
| Total | 3,931 | 2,099 |

- **Paths that exist are now resolved.** These were the clearest false positives.
- **Version tags, `SHA-256` and module names no longer show as plan ids.** The bare ids left are mostly short codes such as `I1`, `F2`, `V1` and `P3`. These are the kind the checker is meant to flag. Some short commit ids still show, for example `a7bff12`.
- **The rules for real prose problems are unchanged:** long sentences, generic headings and house phrases.

## The real repos were not written

- **Status.** `git status --porcelain` in each real repo was the same before and after each run (`out-<repo>/source-status-before.txt` and `source-status-after.txt` for the second run).
- **The index.** In the first run, each real repo's `.git/index` kept a timestamp from before the run.
- **The `.git` folder.** Its timestamp did move in the first run. My own `git status` reads caused that, because git creates and removes a lock file even for a status read. The second run set `GIT_OPTIONAL_LOCKS=0` to avoid it.

## Still open

- **knip on pdomain-ui.** The repo's knip configuration makes knip fail, so dead code is not measured there.
- **The writing checker's remaining unexplained references, 1,310 of them.** Many are lint codes, environment variables and short commit ids written in backticks. Lane A owns the checker's backlog.
- **agent-plugins' own growth gate fails 7 checks on the refreshed rehearsal.** All 7 come from code that landed after the last rehearsal:
  - **Lane C's reuse and license checks** (plan 5) have no module of their own, so the core module is at 7,067 lines against 6,069. Two of its files, `reuse/internals.py` and `reuse/licenses.py`, also have high total complexity.
  - **The tests module** is at 29,969 lines against 28,534.
  - **Lane A's complexity split in agent-runs** left too many parameters in two functions, `fleet._send_walky` and `scope_gate._refusal_deny`.
  - **One growth-checks function,** `findings.ratchet_detail`, has too many returns.

  The refreshed rehearsal's tests still fail only the 82 that fail on master (`/mnt/scratch/perf-budgets/overnight/rehearsal-r6.failed.txt` against `master.failed.txt`).

## Reuse and license checks on the same clones (plan 5)

**The reuse and license checks ran on all four clones in 2 to 7 seconds each, with no write in the real repos.**

- **Standard-library reimplementations.** The reimplementation check found 29 functions across three repos that do by hand what the standard library already does, mostly JSON file reading and writing. Those are cheap, real clean-ups.
- **License fails.** The license check failed 20 dependencies in each of the three Python ML repos, and none of them is a problem for these repos:
  - 4 are false fails, because the tool does not recognise common spellings of permissive licenses;
  - 16 are 15 NVIDIA CUDA runtime packages and cuda-toolkit, which torch pulls in at install time and the repos never ship.
- **Missing environments pass silently.** Without `node_modules`, pdomain-ui's npm license check passed with nothing to read, instead of saying it could not run. The Python check behaves the same without a `.venv`.

These ran on 2026-11-24 with the tools from the rehearsal branch at `5fc5900`. That branch held the latest commit of every lane at the time, including `c631cea` for portfolio-scan.

### How the checks were run

- **Configuration.** The script added only `[licenses] ship = "permissive"` to each clone's `growth.toml`. All four repos are released under the Unlicense or MIT. The clones also still carry the `docs-bytes` size budget from the earlier trial.
- **Environments.** Each clone's Python environment was built with `uv sync --frozen --offline` from the local cache, so nothing was downloaded. pdomain-ui's `pnpm install --offline` failed, because packages such as `@dnd-kit/core` are not in the local store.
- **The run.** Each clone ran `check --full --no-update`, in JSON and verbose text.
- **Outputs.** The outputs are in `/mnt/scratch/overnight-2026-11-24/pdomain/out5-<repo>/`. The counts in this section are in `pdomain/plan5-summary.txt`.
- **The real repos.** The output of `git status --porcelain` in each real repo was the same before and after.
- **Library search.** Not run. It needs only generic terms, and nothing in this trial depended on it.

### Results by repo

| Measure | pdomain-ocr-cli | pdomain-ui | pdomain-book-tools | pdomain-ops |
|---|---|---|---|---|
| Hand-written standard-library work | 7: file hash 3, JSON I/O 2, codec 1, argument parsing 1 | 0 | 5: path containment 3, JSON I/O 2 | 17: JSON I/O 12, atomic write 2, path containment 2, file hash 1 |
| Heavy dependency used for at most 2 names | torch (28 packages), huggingface_hub (24) | none | none | torch (28), modal (28) |
| Reach into a dependency's internals | 0 | 0 | 0 | 0 |
| Python dependencies whose license was read | 145 | 14 | 135 | 145 |
| License fails | 20 | 0 | 20 | 20 |
| `check --full` time | 2.8 s | 7.2 s | 2.7 s | 2.1 s |

### What the license fails are

The same 20 dependencies fail in pdomain-ocr-cli, pdomain-book-tools and pdomain-ops.

- **4 are false fails.** The tool rates as "avoid" any license spelling it does not know:
  - `pillow` reports `MIT-CMU`;
  - `protobuf` reports `3-Clause BSD License`;
  - `transformers` reports `Apache 2.0 License`;
  - `pypdfium2` reports `BSD-3-Clause, Apache-2.0, dependency licenses`.

  All are permissive. The license table needs these common spellings. Alternatively, a step could first turn them into SPDX names, the standard license identifiers.
- **16 are 15 NVIDIA CUDA runtime packages and cuda-toolkit.** The NVIDIA packages include `nvidia-cublas`, `nvidia-cudnn-cu13` and `nvidia-nccl-cu13`. 14 of them report `LicenseRef-NVIDIA-Proprietary`, `nvidia-cusparselt-cu13` reports `NVIDIA Proprietary Software`, and cuda-toolkit reports `UNKNOWN`. The labels are accurate. But torch installs these at install time, and the pdomain repos never copy or ship them. "Avoid" is therefore the wrong verdict for a permissive project that only depends on them. `[licenses.overrides]` swaps in an SPDX id with a reason of at least 5 words, and no SPDX id fits NVIDIA's proprietary terms. So the check needs to tell install-time dependencies from shipped ones.

### Other observations: heavy dependencies, empty environments and reimplementations

- **The heavy-dependency proposals are not practical here.** Torch, huggingface_hub and modal are each used for at most 2 names but bring 24 to 28 packages. So the check suggests vendoring the used part or a clean-room rewrite. For machine-learning frameworks neither option is realistic, so the check could skip known frameworks.
- **The license checks pass with nothing to read.** In pdomain-ui, `licenses-npm` reported `ok` in 0.58 s although `node_modules` was missing. The Python check has the same gap: with no `.venv` it reads nothing and reports nothing. Both should report the check as unavailable when the environment they read is missing.
- **The reimplementation findings look right.** The examples checked are real hand-written versions of standard-library work:
  - `pdomain_ops/suite/component_files.py::fingerprint` hashes a file;
  - `pdomain_book_tools/ocr/document.py::to_json_file` writes JSON;
  - `pdomain_ocr_cli/_update_stage.py::_read_release` hashes a file.
