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
