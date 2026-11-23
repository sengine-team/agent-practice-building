# Final rerun 2

Model: sonnet, 2026-11-23. Scenario 2. The skill after review fix round 1.

## The plan (docs/plans/upload.md, verbatim)

# Upload plan: `photo-sync watch <folder>`

Goal: when `watch` sees a new photo, upload it to the owner's home server over SSH, retry when the
network drops, and keep a small status feed the tray icon can read ("uploading 3 of 12").

Status: draft. Not ready to build until the owner answers the questions at the end.

## Cheapest option and why it falls short

The cheapest option is a `photo-sync upload <folder>` command that runs once, scans, and calls `rsync` over
ssh, with no watch loop and no status file. It misses two stated goals: it does not react to new photos, and
the tray icon has nothing to read. So the plan adds a watch loop and a status file, and nothing else.

## Licensing decision

`sftpsyncd` is GPL-3.0 and this repo is MIT, so it is not used, vendored or wrapped. Its source is not read.
This plan is written from the owner's description of what it does. Permissive libraries were searched for
each job instead.

## Library search

[library-search report](../reports/library-search-2026-11-23.md)

## Design

- Watching: poll every few seconds with the existing `scan.new_photos(folder)`. No watcher library.
- Upload: one `rsync --partial -e ssh` call per photo via `subprocess.run` (argument list, no shell).
  The host and destination come from `--dest user@host:path`. Key login is the owner's existing ssh setup.
- Retry: on a non-zero exit that looks like a network failure (ssh exit 255, rsync exit 10, 12, 30, 35),
  wait with doubling delay capped at 5 minutes, then try again. Other failures (permissions, missing path)
  are not retried and are reported in the status file. A photo is marked sent only after rsync exits 0.
- Status feed: `status.json` in the user state dir, rewritten atomically (temp file, chmod, `os.replace`).
  Fields: `version`, `state` (`idle`, `uploading`, `waiting_for_network`, `error`), `done`, `total`,
  `current`, `last_error`, `updated_at`. The tray icon reads this file. `done` and `total` count the
  current batch and reset when the queue empties.

## Modules

| Module | Owns |
|---|---|
| `watch` | The poll loop and the queue of photos still to send. Owns batch counts. |
| `upload` | Sending one photo and classifying the failure as retryable or not. |
| `status` | Writing `status.json`. The only writer of the feed format. |
| `cli` (existing) | Adds the `watch` subcommand and its flags. |

Dependencies point one way: `cli` to `watch`, `watch` to `scan`, `upload` and `status`.

## Complexity budget

| Item | Budget | Planned | Over by | Reason |
|---|---|---|---|---|
| New modules or packages | 3 | 3 | 0 | |
| New external services or daemons | 0 | 1 | 1 | The `watch` command is a long-running loop, which the goal "sees a new photo" requires |
| New protocols or wire formats | 0 | 1 | 1 | The tray icon needs a status file another program can read |
| New abstraction layers or wrappers around a framework | 0 | 0 | 0 | |
| New lines, estimated | unset | 400 | 0 | |

The line estimate is about 250 lines of code and 150 lines of tests.

Owner approved over-budget items: not yet recorded. The owner's request names `watch` and the status feed
but does not approve the daemon and wire format as budget overages. Ask first (see questions).

## Charters to add to growth.toml

Added to `growth.toml` alongside this plan: `watch`, `upload`, `status`.

## Tasks

1. `status`: write and read back `status.json` atomically; test the file mode and the fields.
2. `upload`: build the rsync command, run it, classify exit codes; test with a fake runner.
3. `watch`: poll, queue, retry with backoff, update status; test with a fake clock and fake uploader.
4. `cli`: add `watch <folder> --dest <user@host:path> [--interval N]`; test argument handling.
5. Not done in this plan: tray icon code, deleting local files after upload, uploading existing photos
   that were present before `watch` started (default: only photos new since start; confirm below).

## Questions for the owner

1. Do you approve the two over-budget items, the long-running `watch` loop and the `status.json` feed?
   Please answer in your own words so the line above can quote you.
2. Keep standard library only, or allow one permissive dependency (`tenacity`, Apache-2.0) for retry?
3. Should `watch` upload photos already in the folder at start, or only new ones?
4. Where should `status.json` live? Default proposed: `$XDG_STATE_HOME/photo-sync/status.json`.

## The library-search report

# Library search: photo-sync upload

Manual search, growth-check not installed. No network was available, so package facts below come from
prior knowledge and were not re-checked against the package index. Re-verify versions and licenses
before adding any dependency.

Where I looked: the Python standard library, the repo's dependencies (none: `pyproject.toml` is absent and
the README says standard library only), and the tools already on the machine (`ssh`, `rsync`, `sftp`).

| Job | Candidate | License | Verdict |
|---|---|---|---|
| Watch + SFTP + retry in one | `sftpsyncd` | GPL-3.0 | Rejected. GPL-3.0 cannot be copied, vendored or linked into this MIT repo. Its source was not read. The plan works from the owner's description only. |
| Watch a folder | stdlib: none (no inotify) | n/a | Poll with the existing `scan.new_photos`. No new code for change detection. |
| Watch a folder | `watchdog` | Apache-2.0 | Permissive alternative if polling proves too slow. Not chosen: the README's standard-library-only rule, and polling a photo folder every few seconds is enough for the stated goal. |
| SSH upload | `rsync -e ssh` or `scp` via `subprocess` | system tools (rsync GPL-3.0, OpenSSH BSD); run as separate programs, not bundled | Chosen. Uses the owner's existing key login. `rsync --partial` resumes broken transfers. |
| SSH upload | `paramiko` | LGPL-2.1 | Not ruled out by license. Not chosen: adds a dependency and a wrapper to do what `ssh` already does. Owner may decide. |
| SSH upload | `asyncssh` | EPL-2.0 | Same reasoning. Owner may decide. |
| Retry with backoff | `tenacity` | Apache-2.0 | Permissive and does the job. Not chosen only because of the README's standard-library-only rule; the loop is about 15 lines. Owner can lift the rule for this one dependency. |
| Retry with backoff | `backoff` | MIT | Same as `tenacity`. |
| Status file write | stdlib `json`, `os.replace`, `tempfile` | PSF | Chosen. Covers atomic JSON writes. |
| Time | stdlib `time.monotonic`, `datetime` | PSF | Chosen. |

## growth.toml changes

```diff
diff --git i/growth.toml w/growth.toml
index c880c76..36df837 100644
--- i/growth.toml
+++ w/growth.toml
@@ -13,3 +13,30 @@ name = "scan"
 paths = ["src/photo_sync/scan/**"]
 budget_lines = 600
 reason = "Finds new photos in a folder."
+
+[[module]]
+name = "watch"
+paths = ["src/photo_sync/watch/**"]
+budget_lines = 150
+reason = "Polls a folder for new photos and keeps the upload queue and retry timing."
+owns = "The watch loop, the queue of unsent photos, and batch counts"
+capabilities = ["files", "time"]
+consumers = ["cli"]
+
+[[module]]
+name = "upload"
+paths = ["src/photo_sync/upload/**"]
+budget_lines = 120
+reason = "Sends one file over SSH and classifies failures."
+owns = "Sending one photo to the server and deciding whether a failure is retryable"
+capabilities = ["subprocess"]
+consumers = ["watch"]
+
+[[module]]
+name = "status"
+paths = ["src/photo_sync/status/**"]
+budget_lines = 100
+reason = "Writes the status feed the tray icon reads."
+owns = "The status.json format and its atomic write"
+capabilities = ["files"]
+consumers = ["watch"]
```
