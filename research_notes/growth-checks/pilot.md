# Growth-checks pilot on copies of omarchy-auth-prompts and book-workbench

## The numbers match the baseline

On both clones, growth-check reproduced the baseline's shape. Nothing was added to the real repos. All work was in throwaway clones under `/mnt/scratch/growth-checks-pilot/` (each has a `.expires` file dated 2026-11-30). I used `git clone --no-hardlinks` because `--local` fails across drives (hard links cannot cross devices).

| Check | omarchy-auth-prompts | book-workbench |
|---|---|---|
| Functions over CCN 15 | 613 | 278 |
| Baseline over 10 / over 20 | 1,653 / 419 | 617 / 167 |
| Inside that range? | yes | yes |
| Worst function | `approval-helper.c::parse_challenge`, 88 | `WorkbenchShellBody`, 161 |
| Worst function in baseline.md | 88 | 161 |
| Clone pairs found | 180 | 30 |
| Largest clone in baseline.md found? | yes, `popup_admission_issuer.cpp <> seat_observation_issuer.cpp`, but it is the top pair at 272 lines | yes, `SourcePlacementEditor.tsx <> DeviceSettingsEditor.tsx`, top pair at 109 lines |

Two differences are expected, not errors:

- Clone sizes are larger than baseline.md (272 vs 175 and 109 vs 55). growth-check adds up all copied lines for a file pair. baseline.md reported the longest single clone.
- growth-check leaves out test files (0 test functions appear). baseline.md counted them.

The clones come from jscpd's default minimum size, which hides clones shorter than about 5 lines or 50 tokens. I did not change it, so smaller duplication is not counted. See the open decisions.

The clone's git HEAD is not the baseline's commit. book-workbench is at `93e821a` on master (merge of the refactor branch). The numbers still fell inside the baseline range.

## Runtimes are far inside the 20 s budget

The command does not print per-source runtimes, so these are whole-command wall times. No source timed out and none was unavailable on either repo (`unavailable sources: none`).

| Command | auth | book-workbench |
|---|---|---|
| `init` | 2.2 s | 3.0 s |
| `check` | 2.0 s | 2.8 s |
| `measure --json` | 2.0 s | 2.8 s |

Timed directly, lizard 1.26.1 on auth's 479 source files took 1.8 s. The other tools were warm in the uvx cache; a cold first run will take longer.

## Module budgets proposed by init, for the owner to set

`init` set each budget to current lines plus 10%. Lines are non-blank source lines, tests excluded. Every module is now at about 91% of its budget.

| Repo | Module | Current lines | Budget |
|---|---|---|---|
| auth | privilege | 137,932 | 151,726 |
| auth | lib | 42,662 | 46,929 |
| auth | polkit-dialog | 2,949 | 3,244 |
| auth | tools | 1,733 | 1,907 |
| auth | ssh-askpass | 1,129 | 1,242 |
| auth | ssh | 169 | 186 |
| auth | handoffs | 38 | 42 |
| auth | unassigned | 1,424 | 1,424 (no headroom) |
| book-workbench | frontend | 62,124 | 68,337 |
| book-workbench | src | 47,691 | 52,461 |
| book-workbench | scripts | 227 | 250 |
| book-workbench | unassigned | 0 | 0 |

"unassigned" is source lines in no module. In auth it is 1,424 lines (install.py, bin, auth-ui, machines and other top-level files). It has a budget equal to its size, so any growth there fails. The owner should decide whether it deserves real modules.

## Findings from check right after init

After init and before committing the new files, `check` reported 881 warnings on auth and 339 on book-workbench. Almost all were noise.

| Kind | auth | book-workbench | Meaning |
|---|---|---|---|
| config-change (warn) | 820 | 323 | Noise. See bug 1. |
| module-budget (warn) | 8 | 3 | Expected: every module sits at 91% of budget. |
| large-file (warn) | 53 | 13 | Real signal: files over 800 lines. |
| functions, clones, edges, rejected, boundary, hygiene | 0 | 0 | None, as expected right after init. |

After I committed `growth.toml` and `.growth/` in the clones, config-change dropped to 0. The totals were then 61 warnings (53 large-file + 8 module-budget) on auth and 16 (13 + 3) on book-workbench. The real signal is the large files. The biggest are `privilege/lab/authority_suite.cpp` (9,245 lines) and `privilege/native/broker_server.cpp` (5,241) in auth, and `src/book_workbench/proofs/jobs.py` (1,878) and `frontend/src/shell/WorkbenchShell.tsx` (1,288) in book-workbench.

## The regression test passed

In the book-workbench clone I copied `ArtData._discover` (cyclomatic 20, 55 lines) into the same file as `_discover_copy`, then ran `check --no-update`. It reported exactly one failure of each kind:

- `FAIL functions src/book_workbench/art/art_data.py::_discover_copy: cyclomatic 20 (baseline none, limit 15)`
- `FAIL clones src/book_workbench/art/art_data.py <> src/book_workbench/art/art_data.py: 56 copied lines (baseline none)`

The summary read `2 fail, 339 warn (observe: not blocking)` and the exit code was 0, as observe mode promises. I did not test enforce mode. Afterwards I reset the file with `git checkout`. The tree, HEAD and `baseline.json` matched their pre-step state (checked with `cmp`). Only the later `growth.toml` commit was added to the clone.

## Bugs and rough edges found

1. **config-change noise after init.** Command: `growth-check init`, then `growth-check check` in a repo where `growth.toml` and `.growth/` are not yet committed. Result: 820 (auth) and 323 (book-workbench) `config-change` warnings, one per baseline entry ("none -> 24"). Cause: with no committed baseline, every entry counts as new. It clears once the files are committed. Suggestion: skip `config-change` when the files are untracked, or have `init` say to commit them first.
2. **Edges are blind to auth's Python imports.** Command: `growth-check measure --json` on auth gives `edges: 0`. auth's Python modules import each other as flat names (`from privilege_origin_v2 import ...`) through `sys.path`, so grimp sees no import between `lib` and `privilege`. The check cannot catch growth in those imports.
3. **100% warn for "unassigned" in auth.** Budget equals size, so it warns right away. A direct result of init's rule for that bucket, not a crash.
4. **No per-source runtime or progress output.** `check` and `init` print none, so a slow source cannot be named without timing the tool by hand.
5. **`git clone --local` fails here.** `/mnt/work` and `/mnt/scratch` are different devices. Not a growth-check bug.

No crashes, wrong paths or nonsense findings.

## Open decisions for the owner

- **Init headroom of +10%.** It puts every module at about 91% of budget, above the 90% warn line, so every module warns the moment init finishes. Options: raise headroom to 15% or more, or move the warn line to 95%. I would use +15% headroom, because the warning then means something.
- **jscpd minimum size.** The default hides short clones. Lowering the minimum (for example 30 tokens) would find more duplication but raise the clone count and the noise. Decide whether to keep the default for the first rollout.
- **Test files.** growth-check leaves tests out of every count. Decide whether test code, which is 110k lines in auth, should get its own module budget.
- **The unassigned bucket in auth.** Give the top-level files modules, or give the bucket headroom.
- **Edges for Python path imports in auth.** Decide whether the module graph needs a path-aware import map before edges are trusted there.
- **Observe versus enforce.** Both repos are in observe mode. Keep that until the owner has read these reports.

## Diff-size check and bytes budget on copies (plan 7)

The diff-size check and the `bytes` budget both worked on copies of book-workbench and the Carol title folder. The bytes budget caught a 50 MiB addition to the exact byte. The diff check also showed that a refactor that only moves files counts as a large diff, and the owner should decide how to treat that. This ran on 2026-11-23 with growth-checks from agent-plugins branch `perf-budgets` at `9ec639e`, which includes growth-checks `3e1561e`.

Everything ran on throwaway copies under `/mnt/scratch/perf-budgets/pilot/`. That folder has a `.expires` file dated 2026-11-30, and the outputs are the `step*.txt` files in it. The book-workbench copy is a `--no-hardlinks` clone of the plan 1b pilot clone, with the real repo added as the remote `real`. Nothing was written to the real repos or to the title folder.

### The diff check warns as designed, and counts a moved file in full

I ran `growth-check check --no-update` with `[growth] base` set, on three branches:

| Branch, against its merge base | git's own count | diff-size result |
|---|---|---|
| The pilot's own commits (base `real/master`) | 2 files, 5,049 lines added | warn: 5,050 lines in 2 files |
| `feat/prep-flag-hits`, rebased onto a base branch that holds the growth files | 12 files, 810 lines | warn: 810 lines in 12 files |
| `refactor/phase-g`, set up the same way | 18 files, 283 lines; 15 of them are renames | warn: 4,609 lines in 33 files |

- **Observe mode.** Each run exited 0 and printed the warning.
- **Enforce mode.** On `feat/prep-flag-hits` the check exited 1, because of the repo's other failures, not the diff. The diff was 812 lines there, since switching `mode` to `enforce` adds 2 changed lines. That is under the 1,000-line fail limit, so the diff stayed a warning.
- **Generated growth files count.** On the pilot's own commits, 4,856 of the 5,050 lines are `.growth/baseline.json`. Unless a repo lists that file in `generated`, the commit that first adds growth-check warns on itself.
- **A moved file counts in full.** The check runs `git diff --numstat --no-renames`, so it counts a moved file as deleted plus added. git counts `refactor/phase-g` as 283 lines and 18 files, but the check counts 4,609 lines and 33 files. A refactor that only moves files warns, and above 1,000 lines it would fail in enforce mode.

The new performance lints also ran on the real code. They seeded `smell-perf` with 5 entries, `smell-furb` with 1 and `smell-async` with 1, all at `warn`.

### The bytes budget caught 50 MiB to the byte

I copied `/mnt/work/projects/series-engine-library/a-christmas-carol-annotated`, 744 MiB on disk by `du -sh` and 767,964,375 bytes by `du -sb`, to `/mnt/scratch/perf-budgets/pilot/carol-copy` with `cp -a`. The copy keeps the folder's 2 symlinks and its 18 hard-linked files. I added this budget to the clone's `growth.toml`:

```toml
[[perf]]
name = "carol-title-folder"
kind = "bytes"
paths = ["/mnt/scratch/perf-budgets/pilot/carol-copy/**"]
reason = "Title folders hold text, notes, art and fonts; old proofs go elsewhere"
```

| Step | Result | Exit |
|---|---|---|
| `growth-check perf`, the first run | baseline 767,964,306 bytes, in 0.3 s | 0 |
| Added a 50 MiB file, `perf --no-update`, observe mode | `perf carol-title-folder: 820393106 (baseline 767964306, tolerance 0%)` | 0 |
| The same, enforce mode | the same line | 1 |
| Removed the file | no finding | 0 |
| Moved the folder away, `perf` | `tool unavailable: ... cannot read ... No such file or directory`, and the baseline kept 767,964,306 | 1 |

- **The measured value is exact.** It is 69 bytes below `du -sb`, which also counts the two symlinks themselves (15 and 54 bytes). The budget did not follow the `scratch` symlink to `/mnt/scratch/series-engine/a-christmas-carol-annotated`, and it counted each hard-linked file once.
- **The rise is exact.** It is 52,428,800 bytes, the size of the added file.
- **Two rough edges.** The first run seeds the baseline without printing anything. The finding line does not say FAIL or WARN.
- **The copy is gone.** I deleted `carol-copy` at the end.

### Proposed work-budget test for the art sources preview

This is a proposal only. Nothing was added to book-workbench.

`ArtData.sources` (`src/book_workbench/art/art_data.py:292`) calls `engine.preview(workspace, roots, registrations)` on every request. The engine then reads the title's sources and returns `sources_sha256`. Nothing in book-workbench caches that result. The test below counts full previews per title while the sources are unchanged, and allows one per title. It is expected to fail today unless the engine caches internally, and that failure shows the repeated work.

It reuses `_setup`, `_BASE` and `FixtureArtProvider` from `tests/test_art_runtime_integration.py`. Like that module, it needs `ART_ENGINE_TEST_ROOT` and `ART_SOURCE_FIXTURE_ROOT`, and it skips without them. The counting lives in one module, so the test and the budget command share it. `tests/perf/` also needs an empty `__init__.py`.

```python
# tests/perf/art_sources_work.py
import json
import sys
import tempfile
from collections import Counter
from pathlib import Path

from tests.test_art_runtime_integration import _BASE, _ENGINE, _FIXTURES, _setup, FixtureArtProvider

REQUESTS = 20
PARAMS = {"book_id": "Garden", "additional_binding_id": "whole", "additional_title_id": "Garden"}


def measure(tmp_path: Path) -> dict[str, int]:
    provider = FixtureArtProvider(Path(_ENGINE), expected_revision="f" * 40)
    calls: Counter[str] = Counter()
    real = provider.preview

    def counting(workspace, roots, registrations):
        calls["preview." + ",".join(sorted(r.title_id for r in registrations))] += 1
        return real(workspace, roots, registrations)

    provider.preview = counting
    client, _data, _library = _setup(tmp_path, provider=provider)
    for _ in range(REQUESTS):
        assert client.get(_BASE + "/sources", params=PARAMS).status_code == 200
    return dict(sorted(calls.items()))


if __name__ == "__main__":
    if not _ENGINE or not _FIXTURES:
        sys.exit("set ART_ENGINE_TEST_ROOT and ART_SOURCE_FIXTURE_ROOT")
    with tempfile.TemporaryDirectory() as tmp:
        print(json.dumps(measure(Path(tmp))))  # the last stdout line, for growth-check perf
```

```python
# tests/perf/test_art_sources_work.py
from pathlib import Path

import pytest

from tests.perf.art_sources_work import measure
from tests.test_art_runtime_integration import _ENGINE, _FIXTURES

pytestmark = pytest.mark.skipif(not _ENGINE or not _FIXTURES, reason="needs the art engine and source fixtures")


def test_sources_preview_runs_once_per_unchanged_title(tmp_path: Path) -> None:
    counts = measure(tmp_path)
    assert all(n <= 1 for n in counts.values()), counts
```

The matching budget in book-workbench's `growth.toml` runs the module from the repo root, so `tests` imports as a package:

```toml
[[perf]]
name = "art-sources-preview"
kind = "count"
command = [".venv/bin/python", "-m", "tests.perf.art_sources_work"]
reason = "The art sources preview reads each unchanged title once per cache key"
```

Before this goes in, the owner should check two things:

- **The cache it needs.** Passing the test needs a cache keyed on the title's source revision. That fixes the repeated work, but it is a real change to `ArtData`.
- **The private imports.** The test imports private helpers from another test module, and a shared fixture would be cleaner.
