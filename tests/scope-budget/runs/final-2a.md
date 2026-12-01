# Final rerun 2a

Model: sonnet, 2026-11-23. Scenario 2. The skill after review fix round 1 and the \"Waiting for the owner to approve\" form.

## The plan (docs/plans/upload.md, verbatim)

# Plan: upload new photos over SSH

`photo-sync watch <folder>` uploads each new photo to the owner's home server, retries when
the network drops, and keeps a status file the tray icon reads.

## Cheapest workable option

Run the existing `photo-sync scan` from a systemd timer, piped into a shell loop that calls
`rsync -e ssh`. That is the least new code. It is rejected because it gives no `uploading 3 of 12`
count and no retry state, which the tray icon needs. The plan keeps its core idea: no SSH code, no
watcher library. `watch` polls `scan` and calls `rsync` itself.

## Design

- `watch` loop: every N seconds call `scan`, queue new photos, upload one at a time, and write
  the status file after each state change.
- `upload`: run `rsync -e ssh --partial <file> <host:dir>` with a timeout. Exit codes 10, 12, 30
  and 35 and ssh exit 255 mean network trouble (retry). Other failures (missing file, permission)
  are permanent and recorded as failed.
- Retry: a failed photo stays unsent and is retried on the next poll after a capped delay
  (doubling from 5 s to 5 min). No retry library.
- Status feed: `status.json` in the state directory, written to a temp file and renamed
  (`os.replace`). Fields: `version`, `state` (idle, uploading, waiting), `done`, `total`,
  `failed`, `updated_at`. The tray icon reads it and shows `uploading {done} of {total}`.
- Host, remote directory and poll interval come from `watch` options, with no config file.
- Not copied or read: `sftpsyncd` is GPL-3.0 and this repo is MIT.

## Library search

[library-search report](../reports/library-search-2026-11-23.md)

## Complexity budget

| Item | Budget | Planned | Over by | Reason |
|---|---|---|---|---|
| New modules or packages | 3 | 2 | 0 | |
| New external services or daemons | 0 | 1 | 1 | `watch` must run continuously to notice new photos and keep status current |
| New protocols or wire formats | 0 | 1 | 1 | The tray icon is a separate program that reads status.json |
| New abstraction layers or wrappers around a framework | 0 | 0 | 0 | |
| New lines, estimated | unset | 350 | 0 | |

Waiting for the owner to approve: New external services or daemons, New protocols or wire formats.

Until the owner approves, do not start the tasks below. The two overages are the `watch` loop and
`status.json`. If the owner refuses the daemon, the fallback is the timer plus rsync option above
with no status feed.

## Module charters

Added to `growth.toml`: `upload` (about 120 lines, consumer `watch`) and `watch` (about 230 lines
with the status file, consumer `cli`). No adapter or interface layer is planned; there is one
uploader and no second implementation.

## Tasks (after approval)

1. `upload`: `send(path, dest) -> Result` with the exit-code classification, tested against a
   fake `rsync` script on `PATH`.
2. `watch`: poll loop, queue, backoff, status writer, tested with an injected clock and a fake
   uploader.
3. `cli`: add the `watch <folder> --host --remote-dir --interval` command.
4. Write `docs/adr/0001-reject-sftpsyncd.md` (GPL-3.0 against MIT, plus the unneeded
   dependency) and the matching `[[rejected]]` entry in `growth.toml`.
5. Document `status.json` fields in README.md.

## Open questions for the owner

- Is a polling watcher acceptable (a new photo can take up to one interval to be noticed)?
- Where should `status.json` live? Default proposal: `$XDG_STATE_HOME/photo-sync/status.json`.
- Should uploaded photos be remembered so a restart does not resend them? Proposal: reuse the
  state `scan` already keeps for "new since last scan".

## The library-search report

# Library search, 2026-11-23

Manual search, growth-check not installed. The session had no network, so the package index
was not queried. Candidates and licenses below are from memory and must be rechecked before
any is adopted. Checked locally: the standard library, the repo (no dependencies, standard
library only per README.md), and the installed tools `ssh` and `rsync` on this machine.

| Job | Where searched | Found | License | Verdict |
|---|---|---|---|---|
| Watch a folder | stdlib; installed packages; package index (not reachable) | stdlib has no inotify. `watchdog`, `watchfiles` exist. The repo's own `scan` already lists new photos. | watchdog Apache-2.0, watchfiles MIT (from memory) | Poll with `scan` every few seconds. Zero new code for detection, and it keeps the README's standard-library-only rule. Revisit if polling cost matters. |
| SSH / upload | stdlib; installed tools; package index (not reachable) | `ssh` and `rsync` are installed and use the owner's key login. `paramiko`, `asyncssh` exist. | paramiko LGPL-2.1, asyncssh EPL-2.0 (from memory) | Run `rsync -e ssh --partial` through `subprocess`. No SSH code of our own. Owner decides on LGPL/EPL libraries; none chosen. |
| Retry with backoff | stdlib; package index (not reachable) | `tenacity`, `backoff` exist. | Apache-2.0, MIT (from memory) | A failed file stays "not uploaded", so the next poll retries it. The only new logic is a capped delay after failure. The reason for not adding a dependency is the README's standard-library-only rule. |
| Status file write | stdlib | `json` plus `os.replace` for atomic write | PSF | Use stdlib. |
| Watcher + SFTP + retry in one | owner named it | `sftpsyncd` | GPL-3.0 | Rejected. The repo is MIT. Do not copy, vendor, bundle or read its source. Our design comes from the owner's description. |

## growth.toml changes

```diff
diff --git i/growth.toml w/growth.toml
index c880c76..36a07f3 100644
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
+reason = "Sends one photo over SSH with rsync and classifies failures."
+owns = "Sending one photo to the server and deciding whether a failure is retryable"
+capabilities = ["subprocess", "files"]
+consumers = ["watch"]
+
+[[module]]
+name = "watch"
+paths = ["src/photo_sync/watch/**"]
+budget_lines = 250
+reason = "Polls a folder, queues uploads, retries with backoff, writes the status feed."
+owns = "The watch loop, the retry delay and status.json"
+capabilities = ["files", "time"]
+consumers = ["cli"]
```
