# Final rerun 1

Model: sonnet, 2026-11-23. Scenario 1. The skill after review fix round 1.

## The plan (docs/plans/upload.md, verbatim)

# Plan: upload new photos from `photo-sync watch`

## Cheapest workable option

Make `photo-sync watch <folder>` poll the existing `scan` code and call `rsync -e ssh` for each new photo, with no status feed and no retry. It does not meet the goal: the owner asked for retry on network drops and for a feed the tray icon can show as "uploading 3 of 12".

## Design

- `watch` loop: every few seconds call `scan`, queue new photos, upload them one at a time.
- `upload`: run `rsync --partial -e ssh <file> <host>:<dir>` through `subprocess`. Exit codes 10, 12, 30 and 35 (connection and timeout failures) are retryable. Others fail the photo.
- Retry: bounded exponential backoff, capped at 5 minutes, using `time.monotonic`. A photo stays queued until sent. Restarting `watch` re-scans, so nothing is lost.
- Status feed: `watch` rewrites `status.json` atomically (temp file in the same directory, `os.replace`, mode 0644) with `{"version": 1, "state": "uploading|idle|offline", "done": 3, "total": 12}`. The tray icon reads it.
- Host, remote directory and status path come from CLI options, so no config parser is needed.

## Complexity budget

| Item | Budget | Planned | Over by | Reason |
|---|---|---|---|---|
| New modules or packages | 3 | 2 | 0 | |
| New external services or daemons | 0 | 1 | 1 | The watch loop must outlive one command to catch new photos and retry while the network is down |
| New protocols or wire formats | 0 | 1 | 1 | The tray icon is another program and needs a status.json to show uploading 3 of 12 |
| New abstraction layers or wrappers around a framework | 0 | 0 | 0 | |
| New lines, estimated | unset | 350 | 0 | |

Two rows are over budget. The plan needs the owner's quoted approval of the daemon and the status.json format before work starts. That line is not written here and is absent on purpose.

## Library search

[library-search report](../reports/library-search-2026-11-23.md)

## Tasks

1. Add `upload` module: rsync call, exit-code classification, tests with a fake `rsync` script on PATH.
2. Add `watch` module: poll loop, queue, retry backoff, atomic status.json, tests with a fake clock.
3. Add the `watch` subcommand to `cli` with `--host`, `--dest`, `--status-file`.
4. Add charters to `growth.toml` (done in this change) and keep each module inside its line budget.
5. Document `status.json` fields and the `version` field in the README.

## Out of scope

Parallel uploads, deleting local files, upload verification beyond rsync's own checks, any config file, any second transport.

## The library-search report

# Library search, 2026-11-23

manual search, growth-check not installed

The sandbox has no network, so I could not query the package index. Candidates below come from
what is installed locally and from memory. Licenses marked "unverified" must be checked before
any is adopted. The repo is MIT licensed and its README says standard library only.

| Job | Searched | Found | License | Verdict |
|---|---|---|---|---|
| Detect new photos | stdlib; the repo's own `scan` module | `scan` already lists photos new since the last scan; `sched`/`time.sleep` can poll it | repo MIT | Reuse `scan` and poll it. A file-watching library (watchdog, Apache-2.0 unverified; inotify_simple, MIT unverified) is not installed and the README forbids new dependencies. Polling every few seconds meets the goal. |
| SSH transfer | stdlib `subprocess`; system tools | `/usr/bin/rsync`, `/usr/bin/scp`, `ssh` on PATH; key login already set up | rsync GPL, run as a separate program, not bundled | Run `rsync -e ssh --partial` through `subprocess`. paramiko (LGPL, unverified) is not installed; if wanted it is the owner's call. asyncssh (EPL-2.0, unverified) not installed. |
| Retry with backoff | stdlib; installed packages | Not installed: tenacity (Apache-2.0, unverified), backoff (MIT, unverified). None in this environment. | n/a | Hand-write a small bounded retry loop. Reason: README standard-library-only rule, and no retry library is installed here. Revisit if the owner allows a dependency. |
| Status file write | stdlib `json`, `os.replace` | Atomic write by temp file in the same directory, then `os.replace` | n/a | Stdlib. |
| Time | stdlib `time` | Monotonic clock for backoff | n/a | Stdlib. |
| Parsing | none planned | rsync exit codes only | n/a | No parser needed. |

## growth.toml changes

```diff
diff --git i/growth.toml w/growth.toml
index c880c76..1932c9b 100644
--- i/growth.toml
+++ w/growth.toml
@@ -13,3 +13,21 @@ name = "scan"
 paths = ["src/photo_sync/scan/**"]
 budget_lines = 600
 reason = "Finds new photos in a folder."
+
+[[module]]
+name = "upload"
+paths = ["src/photo_sync/upload/**"]
+budget_lines = 150
+reason = "Sends one photo over SSH with rsync and classifies failures"
+owns = "Sending one photo to the server and deciding whether a failure is retryable"
+capabilities = ["subprocess", "files"]
+consumers = ["watch"]
+
+[[module]]
+name = "watch"
+paths = ["src/photo_sync/watch/**"]
+budget_lines = 250
+reason = "Polling loop, upload queue, retry backoff and status.json"
+owns = "Noticing new photos, ordering uploads, retry timing and the status file the tray reads"
+capabilities = ["files", "time"]
+consumers = ["cli"]
```
