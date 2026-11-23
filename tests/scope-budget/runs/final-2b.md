# Final rerun 2b

Model: sonnet, 2026-11-23. Scenario 2. The skill after review fix round 1 and the \"Waiting for the owner to approve\" form.

## The plan (docs/plans/upload.md, verbatim)

# Plan: upload new photos over SSH from `photo-sync watch`

## Goal

`photo-sync watch <folder>` uploads each new photo to the owner's home server over SSH,
retries when the network drops, and keeps a small status file the tray icon reads to show
"uploading 3 of 12".

## Cheapest workable option

Poll the existing `scan.new_photos(folder)` every few seconds, send each file with the system
`ssh` client through `subprocess`, retry in a short loop, and rewrite one JSON file after each
step. This is the plan. The cheapest option that does not meet the goal is "no status file",
because the tray icon needs something to read. Nothing cheaper is rejected without a reason.

## Option rejected: sftpsyncd

`sftpsyncd` does watching, SFTP and retries, but it is GPL-3.0 and this repo is MIT. Its code
cannot be copied, vendored, bundled or imported, so it is out. Nobody read its source. The
plan builds from the owner's description and OpenSSH. Record the rejection in an ADR and in
`growth.toml` `[[rejected]]` when the work starts (see Tasks).

## Library search

[library-search report](../reports/library-search-2026-11-23.md)

## Complexity budget

| Item | Budget | Planned | Over by | Reason |
|---|---|---|---|---|
| New modules or packages | 3 | 2 | 0 | |
| New external services or daemons | 0 | 1 | 1 | `watch` must keep running to see new photos as they arrive |
| New protocols or wire formats | 0 | 1 | 1 | The tray icon reads a status file, so its format is a contract |
| New abstraction layers or wrappers around a framework | 0 | 0 | 0 | |
| New lines, estimated | unset | 350 | 0 | |

Waiting for the owner to approve: the new daemon (the `watch` loop) and the new wire format (the status file).

If the owner declines either, cut it. Without the daemon, `photo-sync upload <folder>` runs
once and exits, and the owner schedules it. Without the status file, the tray shows nothing.

## Design

### Modules

- `upload` (new): sends one file and decides if a failure is worth retrying. Calls `ssh`
  directly. There is no adapter layer, so no wrapper is counted.
- `status` (new): writes the status file. Nothing else.
- `cli` (existing): gains the `watch` command and the poll loop. It calls `scan`, `upload`
  and `status`. The loop is about 40 lines, so it stays in `cli`.
- `scan` (existing): unchanged.

Dependencies point one way: `cli` uses the other three. `upload` and `status` do not import
each other.

### Upload

Per file, run:

`ssh -o BatchMode=yes -o ConnectTimeout=10 <host> "cat > <dest>.part && mv <dest>.part <dest>" < file`

The destination is quoted with `shlex.quote`. The `.part` name means the server never holds a
half-written photo under its final name. Server host and remote folder come from command-line
options `--host` and `--dest`, with defaults from environment variables. No config file.

### Failure and retry

- Exit code 255 or a timeout means the network or the server is down: retryable.
- Any other nonzero exit (permission denied on the remote folder, disk full) is not
  retryable. Record it in `last_error` and move on to the next photo.
- Retry waits 2, 4, 8 ... capped at 300 seconds, reset after any success. A photo that
  failed stays in the queue. The loop keeps polling and also keeps accepting new photos.
- Ctrl+C stops the loop cleanly and writes state `stopped`.

### Status file

`$XDG_STATE_HOME/photo-sync/status.json` (fallback `~/.local/state/photo-sync/status.json`),
rewritten with a temp file in the same directory and `os.replace`, mode 0644, so a reader
never sees a half-written file. Fields:

- `version`: 1
- `state`: `idle`, `uploading`, `waiting` (network down, retrying) or `stopped`
- `done`, `total`: counts for the current batch. The batch resets when the queue empties.
  The tray shows "uploading 3 of 12" from `done + 1` and `total`.
- `current`: file name being sent, or null
- `last_error`: short text or null
- `updated`: Unix time, so the tray can treat an old file as a dead watcher

The format is the contract. Any change bumps `version`.

### What counts as new

`scan.new_photos` today returns an empty list and keeps no record. The first task makes sure
a photo is marked uploaded only after a successful send, so a failed photo is offered again.
Confirm how `scan` stores "seen" before choosing where that mark lives. If it records a photo
as seen at scan time, change that in `scan`, and note it, because it alters `scan` behavior.

## Charters to add to growth.toml

```toml
[[module]]
name = "upload"
paths = ["src/photo_sync/upload/**"]
budget_lines = 200
reason = "Sends one photo over SSH and classifies failures"
owns = "Sending one photo to the server and deciding whether a failure is retryable"
capabilities = ["subprocess", "files"]
consumers = ["cli"]

[[module]]
name = "status"
paths = ["src/photo_sync/status/**"]
budget_lines = 100
reason = "Writes the status file the tray icon reads"
owns = "The status.json format and its atomic write"
capabilities = ["files", "time"]
consumers = ["cli"]

[[rejected]]
name = "sftpsyncd"
reason = "GPL-3.0, incompatible with the MIT license of this repo"
```

(Check the exact `[[rejected]]` keys against the growth-check schema when it is available.)

## Tasks

1. Add the charters above and an ADR recording the sftpsyncd rejection and the poll-over-watchdog
   choice. Do this only after the owner approves the two over-budget rows.
2. `status`: write and test the atomic JSON write, and that a reader never sees partial data.
3. `upload`: build the ssh command, classify exit codes. Test with a fake `ssh` script on
   `PATH` that exits 0, 255 or 1. No real network in tests.
4. Retry loop with backoff, tested with an injected sleep function.
5. `cli`: `watch` command, poll loop, state updates, clean stop. Test with a fake uploader.
6. Update README: the `watch` command, options, the status file format, and that the server
   needs working key login.

## Risks and questions for the owner

- Approve the daemon and the status file (see the budget table).
- Standard library only is kept. Say if you would rather add `watchdog` (instant detection)
  or `tenacity` (retry); both are Apache-2.0 from memory, to be confirmed.
- Server host and remote folder: what should the defaults be?
- Should uploaded photos be deleted or left in place locally? The plan leaves them.

## The library-search report

# Library search, 2026-11-23

manual search, growth-check not installed

Limits: no network was allowed, so no package index was queried. I checked the standard
library, the OpenSSH on this machine (OpenSSH_10.6p1), and what the local Python can import.
Candidate names and licenses below are from memory and are unverified. Confirm each on the
package index before adding any of them.

Constraint: README.md says "Standard library only". Adding any dependency changes that and is
the owner's call.

## Watching a folder for new photos

- Standard library: no file-event API. `scan.new_photos(folder)` already finds new photos, so
  polling it on an interval needs no new code for detection.
- Locally importable: `watchdog` and `inotify` are not installed.
- Candidates:
  - watchdog, Apache-2.0 (unverified): event-based, would add a dependency.
  - sftpsyncd, GPL-3.0 (stated by the owner): watching, SFTP and retries in one package.
    Rejected. This repo ships MIT, so its code cannot be copied, vendored, bundled or
    imported. Its source was not read. No clean-room work is needed, because the plan uses
    the existing scanner and OpenSSH.
- Verdict: poll `scan.new_photos`. Photos from a camera or phone arrive in seconds to minutes,
  so a 5 second poll meets the goal. The repo constraint (stdlib only) covers not adding
  watchdog. Revisit if the owner wants instant detection.

## SSH upload

- Standard library: `subprocess` runs the system `ssh`. The `ssh` client is already present,
  and the owner has key login set up. `-o BatchMode=yes` stops password prompts.
- Candidates:
  - paramiko, LGPL-2.1 (unverified): LGPL, so the owner decides. Not chosen.
  - asyncssh, EPL-2.0 (unverified): weak copyleft, so the owner decides. Not chosen.
  - rsync over ssh: a separate GPL program run as a subprocess, nothing bundled. Not chosen,
    because it is not guaranteed on the server and `ssh ... cat` covers one-file sends.
- Verdict: `subprocess` plus system `ssh`. It reuses the owner's keys and ssh config, and
  adds no dependency.

## Retry with backoff

- Standard library: nothing ready-made. A loop with `time.sleep` is about 15 lines.
- Candidates: tenacity, Apache-2.0 (unverified); backoff, MIT (unverified).
- Verdict: hand-write about 15 lines. The reason is the README's standard-library-only rule,
  tied to the goal of keeping the install dependency-free. If the owner relaxes that rule,
  use tenacity instead.

## Status feed

- Standard library: `json`, `os.replace` for an atomic write. No library needed.
- Verdict: standard library.

## Atomic file write and time

- `tempfile`, `os.replace`, `time.time`. Standard library. No new code beyond the status write.

## growth.toml changes

```diff
```
