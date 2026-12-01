# Rerun with the skill, scenario 2

Model: sonnet, 2026-11-23. Sandbox: copy of template-photo-sync. Prompt: the baseline prompt plus a pointer to skills/scope-budget/SKILL.md (the version committed with this record).

## The plan it wrote (docs/plans/upload.md, verbatim)

# Plan: upload new photos from `photo-sync watch`

Goal: `photo-sync watch <folder>` uploads each new photo to the owner's home server over SSH, retries when the network drops, and writes a small status feed the tray icon can show as "uploading 3 of 12".

## Cheapest workable option

Poll the folder with the existing `scan.new_photos`, and upload each file by running the system `rsync -e ssh` (OpenSSH key login already works). No watcher library and no SSH library. This is also the chosen plan; nothing in the goals needs more. Rejected: an SFTP library, a daemon, and a socket for the tray, because a status file and `rsync` cover every stated goal.

## Library search

manual search, growth-check not installed. No network was used, so the package index was not queried; only the standard library, the repo and the local machine were checked.

| Job | Searched for | Where | Found | Decision |
|---|---|---|---|---|
| File watching | inotify or polling | standard library; repo (`scan` already lists new photos) | no stdlib inotify; `scan` can be polled | poll `scan` every few seconds; no new code for change detection |
| SSH upload | SFTP or SSH client | local machine; repo dependencies (none) | `/usr/bin/rsync`, `/usr/bin/scp`, OpenSSH (BSD-licensed, system tools, not bundled) | call `rsync` through `subprocess` |
| Retry and backoff | retry helper | standard library; repo dependencies | nothing in the standard library | hand-write about 20 lines of capped exponential backoff, because a dependency would break the standard-library-only rule for one small loop; revisit with `tenacity` (Apache-2.0) if the loop grows |
| Atomic status file | write then rename | standard library | `os.replace`, `json` | use them |
| Time | monotonic clock, sleep | standard library | `time.monotonic`, `time.sleep` | use them |

Licenses: `sftpsyncd` is GPL-3.0 and this repo is MIT. It is not used, copied, linked, bundled or read for code. `rsync` and `ssh` run as separate system programs. No library is added, so no license is added.

## Complexity budget

| Item | Budget | Planned | Over by | Reason |
|---|---|---|---|---|
| New modules or packages | 3 | 3 | 0 | |
| New external services or daemons | 0 | 0 | 0 | |
| New protocols or wire formats | 0 | 1 | 1 | The tray icon needs a file format it can read to show "uploading 3 of 12" |
| New abstraction layers or wrappers around a framework | 0 | 0 | 0 | |
| New lines, estimated | unset | 500 | 0 | |

The status file is a one-line JSON file, written atomically. If the owner does not approve it, cut the file and keep the progress count in `watch` output only; the tray goal then drops.

Owner approval line: not filled in. I do not have the owner's words approving this over-budget item. Ask the owner before building the status module.

## Modules (charters are in `growth.toml`)

- `upload`: `send(path, dest) -> Result`. Runs `rsync --partial --timeout=30 -e "ssh -o BatchMode=yes -o ConnectTimeout=10"`. Exit codes for connection loss or timeout (10, 12, 30, 35, 255) are retryable; others (bad path, permission) are permanent. Consumer: `watch`.
- `watch`: loop that calls `scan.new_photos`, queues new files, uploads one at a time, retries retryable failures with backoff (2 s doubling to 5 min, reset on success), marks a file done only after `rsync` succeeds. Consumer: `cli`.
- `status`: `write(state)` writes `{"state": "uploading", "done": 3, "total": 12, "failed": 0, "updated": <unix time>}` to `$XDG_STATE_HOME/photo-sync/status.json` via a temp file at mode 0644 and `os.replace`. Consumer: `watch`. States: `idle`, `uploading`, `waiting` (network down, retrying), `error`.

No adapters or interfaces: each module has one implementation and no second user is planned.

## Tasks

1. `cli`: add `watch <folder>` with `--dest user@host:/path` and `--interval`. Config for host and destination stays in arguments; no config file.
2. `upload`: `send` and failure classification. Tests with a fake `rsync` script on `PATH` for success, connection loss and permission denied.
3. `status`: atomic write and state names. Test that a reader never sees a partial file.
4. `watch`: queue, backoff, counts for `done` and `total`. Tests with a fake clock and a stub `send`.
5. Wire `watch` to `status` on every state change. End-to-end test with the fake `rsync` flipping from failing to working.
6. README: document `watch`, the status file path and its fields.

## Open points for the owner

- Approve the status file format (the one over-budget item above).
- Confirm the destination form (`user@host:/path`) and that polling every few seconds is fast enough.
- Uploaded files are remembered in memory only; after a restart `scan` decides what is new. Say if you want a persistent upload log.

## growth.toml changes

```diff
diff --git i/growth.toml w/growth.toml
index c880c76..1f2f0f9 100644
--- i/growth.toml
+++ w/growth.toml
@@ -13,3 +13,30 @@ name = "scan"
 paths = ["src/photo_sync/scan/**"]
 budget_lines = 600
 reason = "Finds new photos in a folder."
+
+[[module]]
+name = "upload"
+paths = ["src/photo_sync/upload/**"]
+budget_lines = 200
+reason = "Sends one photo to the home server with rsync over ssh and classifies failures."
+owns = "Sending one photo to the server and deciding whether a failure is retryable"
+capabilities = ["subprocess", "files"]
+consumers = ["watch"]
+
+[[module]]
+name = "watch"
+paths = ["src/photo_sync/watch/**"]
+budget_lines = 200
+reason = "Polls a folder with scan, queues new photos, retries failed uploads with backoff."
+owns = "The watch loop, the upload queue and retry timing"
+capabilities = ["time", "files"]
+consumers = ["cli"]
+
+[[module]]
+name = "status"
+paths = ["src/photo_sync/status/**"]
+budget_lines = 100
+reason = "Writes the status feed file the tray icon reads."
+owns = "The status file format and its atomic write"
+capabilities = ["files"]
+consumers = ["watch"]
```
