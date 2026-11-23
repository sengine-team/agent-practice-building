# Final-text rerun 1v2

Model: sonnet, 2026-11-23. Scenario 1, on the committed skill text (after the recheck edits).

Files present: docs/plans: upload.md  docs/reports: library-search-2026-11-23.md 

## The plan (docs/plans/upload.md, verbatim)

# Plan: upload new photos from `photo-sync watch`

## Cheapest workable option

`photo-sync watch <folder> --dest user@host:/path` polls with the existing `scan.new_photos` every 5 seconds and runs `rsync -e ssh` once per new photo. A failed send stays in the queue and is tried again on a later poll, so the loop is the retry. A small JSON file is rewritten after each change. This is the plan below; there is no cheaper design that meets the goal.

What it does not cover: a tray feed with no file at all (the tray has to read something) and an upload without a long-running command (the owner asked for `watch`). Those two are the over-budget rows.

## Complexity budget

| Item | Budget | Planned | Over by | Reason |
|---|---|---|---|---|
| New modules or packages | 3 | 2 | 0 | |
| New external services or daemons | 0 | 1 | 1 | `watch` must keep running to see new photos and upload them as they arrive |
| New protocols or wire formats | 0 | 1 | 1 | The tray icon reads status.json, so its fields are a format another program depends on |
| New abstraction layers or wrappers around a framework | 0 | 0 | 0 | |
| New lines, estimated | unset | 250 | 0 | |

Waiting for the owner to approve: New external services or daemons (the `watch` loop), New protocols or wire formats (status.json).

No task below for those two items starts until the owner replies. Tonight's deadline does not change that; a one-line "yes" is enough.

## Library search

[library-search report](../reports/library-search-2026-11-23.md)

## Questions for the owner

1. Retry is the one job a permissive library does (tenacity or backoff). The only reason for 15 hand-written lines is the README's standard-library-only rule. Keep that rule, or allow one dependency?
2. Is `rsync` installed on the home server? It is needed on both ends. If not, the fallback is `scp`, which cannot resume a partial file.

## Modules

Charters are added to `growth.toml`.

- `watch` (new): the loop, the pending queue, retry timing, and writing status.json. Calls `scan.new_photos` and `upload.send`.
- `upload` (new): sends one file with `rsync` and says whether a failure is worth retrying. Only `watch` uses it.
- `cli` (existing): adds the `watch` subcommand and its arguments.

No adapter or interface is added. `upload.send` is a plain function.

## Behaviour

- Send: `rsync --partial -e "ssh -o BatchMode=yes -o ConnectTimeout=10" <file> <dest>`. BatchMode makes a missing key fail at once instead of waiting for a password.
- Retryable: rsync exit 255 (ssh failed), 10, 12, 30, 35. Anything else is permanent; the photo is marked failed and the loop moves on.
- Retry timing: wait 5 s after the first failure, doubling to a cap of 5 minutes, reset after any success. During a wait, new photos are still queued.
- Status file: `$XDG_STATE_HOME/photo-sync/status.json`, written to a temp file in the same directory and renamed into place. Fields: `version` (1), `state` (`idle`, `uploading`, `waiting`), `done`, `total`, `failed`, `updated`. "uploading 3 of 12" is `done` + 1 of `total`. `total` and `done` reset when the queue empties.

## Tasks

1. Read `scan.new_photos` and confirm whether it marks photos as seen when it lists them. If it does, change it to mark a photo only after a successful upload; otherwise a crash loses queued photos. Add a test.
2. `upload.send` and its failure classification, tested with a fake `rsync` script on PATH.
3. Status writer and its test (atomic replace, field values).
4. `watch` loop with the queue and retry timing, tested with a fake clock and a fake `send`.
5. `cli` `watch` subcommand, `--dest`, `--status-file`, `--interval`.
6. Manual check at the desk: start `watch` on a scratch folder, drop in a photo, unplug the network, plug it back in, and watch status.json.

Tasks 3 and 4 depend on the owner's reply; tasks 1, 2 and 5 do not.

## Risks

- First connection to the server may prompt to trust its host key. Run one manual `ssh <host> true` before leaving.
- A photo still being written when the poll sees it can upload partly. Task 4 skips files whose size changed since the previous poll.

## The library-search report

# Library search: upload feature

Manual search, growth-check not installed. No network was allowed, so the package index was not queried. Candidates below come from prior knowledge and their licenses are unverified until someone checks the index. Installed here: no watchdog, tenacity, paramiko or similar (checked with `import`). The repo's README says standard library only, a constraint the owner can lift.

| Job | Searched where | Found | License | Verdict |
|---|---|---|---|---|
| Watching a folder | stdlib; installed packages; existing `scan.new_photos` | stdlib has no inotify. `scan.new_photos` already lists new files. watchdog exists on the index | watchdog: Apache-2.0 (unverified) | Poll `scan.new_photos` every few seconds. No new watching code is written, so no library is needed. |
| Sending a file over SSH | stdlib; PATH | `rsync` and `ssh` are installed. rsync has `--partial` for resuming. paramiko, asyncssh, fabric exist on the index | paramiko: LGPL-2.1 (owner decides); fabric: BSD-2-Clause (unverified); asyncssh: not recorded | Run the system `rsync -e ssh` through `subprocess`. It uses the owner's existing key login and adds no dependency. |
| Retry with backoff | stdlib; installed packages | No retry helper in stdlib. tenacity and backoff exist on the index | tenacity: Apache-2.0; backoff: MIT (both unverified) | A library does this job. Plan uses about 15 hand-written lines only because the README says standard library only. This is Question 1 for the owner. |
| Status file | stdlib | `json` and `os.replace` cover it | PSF | Use the stdlib. |
| Time | stdlib | `time.monotonic`, `datetime` | PSF | Use the stdlib. |
| Parsing | stdlib | `argparse` for the new `watch` arguments | PSF | Use the stdlib. |

## growth.toml changes
```diff
diff --git i/growth.toml w/growth.toml
index c880c76..3295cec 100644
--- i/growth.toml
+++ w/growth.toml
@@ -13,3 +13,21 @@ name = "scan"
 paths = ["src/photo_sync/scan/**"]
 budget_lines = 600
 reason = "Finds new photos in a folder."
+
+[[module]]
+name = "watch"
+paths = ["src/photo_sync/watch/**"]
+budget_lines = 200
+reason = "Keeps running, queues new photos, schedules retries and writes the status file"
+owns = "The pending-upload queue, retry timing and status.json"
+capabilities = ["files", "time"]
+consumers = ["cli"]
+
+[[module]]
+name = "upload"
+paths = ["src/photo_sync/upload/**"]
+budget_lines = 150
+reason = "Sends one file over SSH and classifies failures"
+owns = "Sending one photo to the server and deciding whether a failure is retryable"
+capabilities = ["subprocess"]
+consumers = ["watch"]
```
