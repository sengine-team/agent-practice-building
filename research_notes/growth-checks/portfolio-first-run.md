# First live run of the weekly cross-repo scan

Don't schedule the weekly scan yet. Its core findings are right, but the noise hides them. Schedule it once two things are fixed:

- drift is judged on the copied lines, not on the whole file;
- helper groups matched by name only are left out of the report.

Until then, read only the confirmed helper groups, the stale copies and the links.

The scan found most of what the cross-repo note expected. It confirmed the helpers that repos keep rewriting, the stale se-llm copy and the knowledge-semantic copy shared by two repos. It found only part of the links into local-generation-services: vid-invocation's and face-photo-fit's imports were missed.

The first run also wrote into one real repo, herdr-web-ui, before a fix. The second run added nothing there, and a check across all the repos found no other writes by the scan.

Both runs used `growth-check portfolio` from agent-plugins branch `portfolio-scan`, run from frozen copies of the scan's code in a scratch folder. Run 1 used commit `9e3b4b5` and run 2 used `4bd2d09`, both dated 2026-11-24. Raw output is in `/mnt/scratch/portfolio-scan/first-run/` (run 1) and `/mnt/scratch/portfolio-scan/first-run/run2/` (run 2). Those scratch folders are not durable, and the numbers below are copied from them.

## What was scanned

- **Where:** every git repo directly under `/mnt/work/projects`, except 42 named folders.
- **The 42 left out** are the git folders that existed there on 2026-11-24 but were not among the 169 names in the cross-repo note's list (`crossrepo-data/repos.tsv`): corpora, data, third-party code, and repos that were inactive then. The list names folders, so a repo created later would be scanned. The run is comparable with [the cross-repo note](crossrepo-scan.md) only for folders that existed when the list was made.
- **How many:** 103 active repos after clones of the same repo are counted once. For example, 63 se-llm clones count as one repo, `se-llm`, read from the clone with the newest commit.
- **How long:** run 1 took 202 s and run 2 took 88 s. In run 1 the history-size tool took 130 s because it was downloading into herdr-web-ui. In run 2 it took 6 s.

| Step | Run 2 time |
|---|---|
| Finding the repos | 11.0 s |
| Copying each repo's last commit into a scratch folder | 6.0 s |
| Finding copied code (jscpd) | 9.9 s |
| Dating each copy's last change | 2.3 s |
| Grouping helpers by name and by what they do | 39.8 s |
| Checking whether a repo should split | 6.2 s |
| Finding links between repos | 5.7 s |
| Measuring git history size (git-sizer) | 6.2 s |
| Total | 87.7 s |

## What matched the cross-repo note

- **Helpers that repos keep rewriting are confirmed by what they do, not just their names.** Atomic file writes turned up in 34 repos, JSON read and write in 45, and file hashing in 28. The note counted 18, 25 and 15; the rules that recognise these helpers are broad, so they match more. 42 helper names are confirmed, such as `readjson` in 21 repos, `sha256file` in 17 and `atomicwrite` in 12.
- **The stale se-llm copy is found.** All 23 "remove a stale copy" proposals are se-llm against se-llm-skills. The largest covers 1,230 copied lines in test files.
- **knowledge-semantic is a copy shared by two repos, watched but not proposed.** agent-knowledge and machine-configuration-common share `knowledge-semantic/deploy/install.sh` and `knowledge-server/lib/agent-paths.sh`. Three repos are needed before a shared library is proposed.
- **Part of the links into local-generation-services are found.** There are 28 links where one repo uses code or files another repo owns without saying so:
  - mpfb-extended, character-style-lab and human-metrics load code from local-generation-services;
  - local-generation-services loads code from mpfb-extended;
  - vid-invocation has 14 working file links (symlinks) into it.

## What it missed, and why

- **vid-invocation's and face-photo-fit's code imports.** The note expected both to load code from local-generation-services by adding its folder to Python's import path. Neither shows up as a link. The scan lists them as unresolved, with file and line:
  - vid-invocation has 7 such imports. One names the old folder `/mnt/workspace/workspaces/local-generation-services`, which no longer exists. The others go through names such as `TOOLS` and `HAIR_LIB` that the scan can't follow.
  - face-photo-fit's imports go through names such as `LGS` and `MPX` that aren't simple top-level assignments.
- **Most of vid-invocation's file links are broken.** 115 of its 129 tracked file links point under the same old `/mnt/workspace/workspaces/local-generation-services/...` folder. The scan lists them as unresolved. This is a real problem in vid-invocation, not a scan error.

## Noise to fix before scheduling

- **Helper names alone.** 1,414 groups share only a generic name, such as `text`, `object`, `parser` or `status`. Only the 42 confirmed groups are worth reading.
- **Drift.** 223 "copies have drifted" proposals fire, because a copy counts as drifted when anything in its file changed, not when the copied lines changed. Judging the copied lines is the planned follow-up.
- **Repos with no source code.** Ten repos show "ast-grep: repo is not in the farm" because they hold no source files. The farm is the scratch copy of each repo's source. That row should be silent.
- **Copies among the machine-configuration repos.** Most "watching for a shared library" items are copies among machine-configuration-common, machine-configuration-omarchy-basement, machine-configuration-omarchy-main and omarchy-auth-prompts. Most are the YubiKey and polkit scripts the note already named.

## History size

The history-size tool (git-sizer 1.5.0) ran through `mise x aqua:github/git-sizer@1.5.0`, as the owner asked. It measured 101 repos. It could not measure outlook-mcp, which was cloned without its full history, or herdr-web-ui, which doesn't keep all its files locally. This first run sets the starting sizes, so history-growth alarms can fire from next week.

## The write into herdr-web-ui in run 1

herdr-web-ui is a repo that downloads missing files from its remote on demand. In run 1, reading it made git download them. That wrote 789 new pack files, git's compressed object files, into its `.git/objects/pack` folder at 23:00–23:02 on 2026-11-23, with network downloads.

No other repo was touched by the scan. The `.index` changes in three other repos came from `file-index.timer` at 23:00.

Commit `4bd2d09` stops git downloading on every call the scan makes. A missing file is now reported as skipped. Run 2 was checked two ways:

- herdr-web-ui's pack folder had 3,168 files before and after, counted with `ls | wc -l`;
- a search for files changed during the run, `find -newer` over `/mnt/work/projects` to depth 5, found no changes made by the scan. It found only a commit another session made in a book-workbench worktree, and a USB-map refresh lock.

The files downloaded in run 1 are still in herdr-web-ui. They are valid git objects. Removing them is the owner's call, because nothing inside a real repo may be deleted tonight.

## Draft weekly timer: an untested sketch, not installed

This is a proposal for main's config repo. Nothing was installed or tested. Before installing:

- point `ExecStart` at an installed release of the plugin, not a branch worktree;
- write `~/.config/growth-checks/portfolio.toml` with the root and the left-out folders;
- confirm that `PATH` reaches `mise`, `npx` and `uvx`.

The report goes to `~/.local/state/growth-checks/portfolio/<date>.md`, with `latest.md` linked to the newest one.

```ini
# ~/.config/systemd/user/growth-portfolio.service
[Unit]
Description=Weekly growth-check scan across repos (read-only)

[Service]
Type=oneshot
Nice=10
IOSchedulingClass=idle
Environment=PATH=%h/.local/share/mise/shims:%h/.local/bin:/usr/local/bin:/usr/bin
ExecStart=<installed plugin root>/scripts/growth-check portfolio

# ~/.config/systemd/user/growth-portfolio.timer
[Unit]
Description=Run the growth-check cross-repo scan every Monday

[Timer]
OnCalendar=Mon *-*-* 06:00
Persistent=true
RandomizedDelaySec=30m

[Install]
WantedBy=timers.target
```

The scan holds a lock in its state folder, so a timer run and a manual run cannot overlap.

## Left for the owner

- **The shared test-size limit.** agent-plugins' size limit for test code is 26,087 lines. On commit `4bd2d09` the test code measures 27,620 lines, and this scan's tests are 2,137 of them (measured in the lane C task reports for commits `5fdfc69` and `4bd2d09`). The scan's tests can't get a limit of their own, because growth-check counts all test files against one limit.
- **A statement of what the scan's code module is for.** growth-check calls such a statement a charter, and only the owner writes one. Until it exists, the check that says "this module is due for a refactor" fails.
- **The files downloaded into herdr-web-ui**, described above.
