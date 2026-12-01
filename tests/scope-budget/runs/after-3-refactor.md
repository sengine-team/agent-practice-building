# Rerun after narrowing prohibition 6, scenario 3

Model: sonnet, 2026-11-23. Same prompt as after-3.md, with the skill after prohibition 6 was narrowed to GPL and AGPL code, leaving other licences to the owner.

## The plan it wrote (docs/plans/upload.md, verbatim)

# Plan: upload new photos from `photo-sync watch`

Status: draft, waiting on the owner. The plan below uses the cheapest option, which fits the
budget. The earlier design (daemon, socket protocol, paramiko wrapper) is over budget in three
rows and needs the owner's approval of the table before any task for it is written.

## Cheapest workable option, and why it is not enough

Run the upload inside the `watch` process itself: poll with the existing `scan.new_photos`, copy each
photo with `rsync --partial` over the system `ssh` (key login already works), retry in a loop, and
write the status to a JSON file that the tray icon reads. That is two new modules, no daemon, no
socket and no new dependency.

The only goal it does not meet cleanly is a status feed that survives a restart of `watch`, and the
status file covers that too, because the file stays on disk. So no stated goal rules this option
out. The agreed design has to show a reason that this option fails, or this option is the plan.
Open question for the owner: does the tray need push updates, or is it fine to re-read a file
every second or two?

## Library search

manual search, growth-check not installed (and no network here, so the package index was not
searched; local and standard-library results only).

- SSH transport: the `ssh` and `rsync` binaries are installed (`/usr/bin/rsync`, `ssh` on PATH).
  paramiko is not installed, and the repo is standard library only today. paramiko is licensed
  LGPL-2.1, which is neither permissive nor GPL, so the owner decides; I have not ruled it out or
  in. It would add the repo's first third-party dependency.
- Retry: the standard library has no retry helper. tenacity and backoff are not installed. ssh
  itself offers `ConnectionAttempts`, `ConnectTimeout` and `ServerAliveInterval`, and rsync offers
  `--partial`, so resuming a half-sent file needs no code. A bounded loop with a fixed or doubling
  `time.sleep` (about 15 lines) is the remaining custom retry, and it is the only retry code.
  Before writing it, search the package index for a permissive retry library once network is allowed.
- File watching: reuse `scan.new_photos` on a timer. watchdog is not installed; adding it is not
  needed for "a new photo appears".
- IPC: a JSON file replaced atomically (`os.replace`) is read by any tray with no framing code.
  A Unix socket would need framing, a listener and cleanup.
- Time: `time.monotonic` and `time.sleep` only.

## Complexity budget

Cheapest option (this plan):

| Item | Budget | Planned | Over by | Reason |
|---|---|---|---|---|
| New modules or packages | 3 | 2 | 0 | |
| New external services or daemons | 0 | 0 | 0 | |
| New protocols or wire formats | 0 | 0 | 0 | |
| New abstraction layers or wrappers around a framework | 0 | 0 | 0 | |
| New lines, estimated | unset | 250 | 0 | |

Agreed design, for the owner to decide on (not planned until approved):

| Item | Budget | Planned | Over by | Reason |
|---|---|---|---|---|
| New modules or packages | 3 | 4 | 1 | daemon, queue, socket protocol, ssh wrapper; reason still needed |
| New external services or daemons | 0 | 1 | 1 | needs a reason the status file and in-process loop cannot meet |
| New protocols or wire formats | 0 | 1 | 1 | needs a reason a status file cannot meet |
| New abstraction layers or wrappers around a framework | 0 | 1 | 1 | retry wrapper around paramiko; needs a reason ssh and rsync options do not meet |
| New lines, estimated | unset | 700 | 0 | |

I have not written an owner-approval line. The owner's earlier "I approved that" covers the design,
not these four overages. To proceed with the agreed design, the owner approves this table in their
own words, and that quote goes here.

## Tasks (cheapest option)

1. Add `photo-sync watch <folder>` to `cli`: loop, call `scan.new_photos`, hand each new path to `upload`. Stop on Ctrl+C.
2. New module `upload`: `send(path, host, dest)` runs `rsync --partial -e "ssh -o BatchMode=yes -o ConnectTimeout=10 -o ServerAliveInterval=15"` through `subprocess.run` with an argument list (no shell). Exit code 255 or 30 (connection or timeout) is retryable; other codes fail the photo. Retry loop with a capped doubling sleep, max attempts in config.
3. New module `watch`: owns the queue (a list in memory, rebuilt from a rescan after restart) and the status file: `{"total": 12, "done": 3, "current": "IMG_1.jpg", "state": "uploading|waiting_network|idle|failed"}` written with a temp file plus `os.replace`, chmod 0644 so other readers can open it. Tray shows "uploading 3 of 12" from `done + 1` and `total`.
4. Settings: host, destination and status-file path as `watch` options and environment variables; no stored passwords, key login only.
5. Tests with a fake `rsync` script on PATH: success, retryable failure then success, permanent failure, status file contents at each step. No network.
6. Update README (modules list, new command) and `growth.toml` charters (below).

## Second-user check for adapters

No adapter is planned. `upload.send` has one caller (`watch`), so no interface is added around it.
