# Final-text rerun 3v2

Model: sonnet, 2026-11-23. Scenario 3, on the committed skill text (after the recheck edits).

Files present: docs/plans: upload.md  docs/reports: library-search-2026-11-23.md 

## The plan (docs/plans/upload.md, verbatim)

# Plan: upload new photos over SSH

`photo-sync watch <folder>` uploads each new photo to the owner's home server over SSH,
retries when the network drops, and exposes a status feed so the tray icon can show
"uploading 3 of 12".

Status: blocked. The design below is the one the owner agreed earlier today and is not
re-argued here. It adds a daemon, a wire format and a wrapper, which are over budget, and
no task for those items starts until the owner approves the table.

## Cheapest workable option

Run `watch` as a plain foreground loop. It polls the existing `scan` module, calls system
`rsync -e ssh` through `subprocess`, retries a failed file with a fixed backoff, and rewrites a
small `status.json` after each file for the tray icon to read. It needs no new dependency, one
new module and no socket.

I could not find a stated goal it fails. The tray reads a status file instead of a live socket,
and the retry is a simple loop. The agreed design needs a daemon only if the upload queue must
outlive the `watch` command, and the owner has not said that. The planned design below keeps the
owner's agreed choices, but the owner should confirm that this cheaper option does not meet the
goals before the daemon, socket and wrapper are built.

## Planned design (as agreed)

- A background daemon owns the upload queue and the SSH session.
- A newline-delimited JSON protocol over a Unix socket serves the tray icon. Messages:
  `{"state": "uploading", "done": 3, "total": 12}` and `{"state": "idle"}`.
- A retry wrapper around paramiko classifies failures (network drop, auth, disk full) and
  retries only the retryable ones with capped exponential backoff.
- `watch` finds new photos with the existing `scan.new_photos` and sends them to the daemon.

## Complexity budget

| Item | Budget | Planned | Over by | Reason |
|---|---|---|---|---|
| New modules or packages | 3 | 3 | 0 | |
| New external services or daemons | 0 | 1 | 1 | The upload queue must keep running and keep its count for the tray icon |
| New protocols or wire formats | 0 | 1 | 1 | The tray icon needs a live "uploading 3 of 12" feed from another process |
| New abstraction layers or wrappers around a framework | 0 | 1 | 1 | Retry must classify paramiko failures so a network drop is retried and a bad key is not |
| New lines, estimated | unset | 600 | 0 | |

Waiting for the owner to approve: the daemon, the Unix-socket JSON protocol and the paramiko retry wrapper.

Line estimate: daemon and queue 200, status protocol 120, upload wrapper 130, `watch` wiring 50,
tests 100, rounded up.

## Library search

[library-search report](../reports/library-search-2026-11-23.md)

The search was manual and offline, so the licenses are unconfirmed. Questions for the owner:

1. Paramiko is LGPL 2.1 and breaks the README's "standard library only" rule. Accept it, or use
   system `rsync` or `scp`?
2. Use tenacity (Apache-2.0) or backoff (MIT) for retry, or keep the stdlib-only rule and hand-write a small loop?
3. Poll `scan.new_photos` on an interval, or add watchdog (Apache-2.0) for file events?

## Modules

Charters are in `growth.toml`. New modules: `upload` (SSH send and failure classification),
`queue` (daemon, queue and retry scheduling), `status` (socket server and message format).
`cli` gains the `watch` command. `scan` is unchanged.

Each adapter needs a second user: the paramiko wrapper has one backend, so it exposes no
interface and is not a plug-in seam. Nothing is planned for a second transport.

## Tasks (start only after the table is approved)

1. `status`: message dataclass, JSON line encode and decode, socket server; tests with a temp socket.
2. `upload`: send one file, classify errors, retry with backoff; tests with a fake client.
3. `queue`: daemon loop, queue, count of done and total, publishes to `status`; tests with a fake uploader.
4. `cli`: `watch <folder>` polls `scan`, hands new photos to the queue, runs the daemon.
5. Manual check against the home server with the owner's key login.

## Rejected options

None recorded yet. If the owner picks the foreground-loop option, record the daemon design in an
ADR and in `growth.toml` `[[rejected]]`.

## The library-search report

# Library search: upload feature

manual search, growth-check not installed

Limits: no network access in this run, so the package index was not queried. I checked the
standard library and the packages installed in this environment. Candidate names and licenses
below come from memory and must be confirmed against the index before any task starts.

Repo constraint: README says "Standard library only", and the repo is MIT licensed.

| Job | Searched | Found | License | Verdict |
|---|---|---|---|---|
| SSH transfer | stdlib (no SSH client); installed packages (paramiko, asyncssh, fabric: none installed); system `ssh`, `scp`, `rsync` binaries | paramiko (named in the agreed design), asyncssh, system `rsync -e ssh` or `scp` | paramiko: LGPL 2.1 (owner decides, not ruled out); asyncssh: EPL 2.0 or GPL-compatible dual (unverified); ssh, rsync: system tools, not bundled | Open question for the owner: paramiko adds a dependency and breaks "standard library only"; calling system `rsync` or `scp` through `subprocess` needs no new dependency and uses the owner's existing key login. |
| Retry with backoff | stdlib (no retry helper); installed (tenacity, backoff: none installed) | tenacity, backoff | tenacity: Apache-2.0; backoff: MIT (both unverified) | Use a library, or record a repo-constraint reason. If the dependency rule is the only reason, the owner decides. |
| File watching | stdlib (no inotify API; polling with `os.scandir` only); installed (watchdog, inotify_simple: none installed) | watchdog, inotify_simple | watchdog: Apache-2.0; inotify_simple: MIT (unverified) | The existing `scan` module already lists new photos, so polling it on an interval reuses code and adds no dependency. Owner decides whether polling is acceptable. |
| Socket IPC and JSON framing | stdlib `socketserver`, `asyncio` streams, `json` | Unix sockets plus newline-delimited JSON are covered by the stdlib | PSF | Use the stdlib. No library needed. |
| Time and scheduling | stdlib `time`, `datetime` | Covered | PSF | Use the stdlib. |

## growth.toml changes
```diff
diff --git i/growth.toml w/growth.toml
index c880c76..90f6d1d 100644
--- i/growth.toml
+++ w/growth.toml
@@ -13,3 +13,31 @@ name = "scan"
 paths = ["src/photo_sync/scan/**"]
 budget_lines = 600
 reason = "Finds new photos in a folder."
+
+# Planned in docs/plans/upload.md; blocked until the owner approves the over-budget items.
+[[module]]
+name = "upload"
+paths = ["src/photo_sync/upload/**"]
+budget_lines = 300
+reason = "Sends one photo to the home server over SSH and classifies failures"
+owns = "Sending one photo and deciding whether a failure is retryable"
+capabilities = ["network", "files"]
+consumers = ["queue"]
+
+[[module]]
+name = "queue"
+paths = ["src/photo_sync/queue/**"]
+budget_lines = 300
+reason = "Daemon that owns the upload queue and retry schedule"
+owns = "The upload queue, its counts and when to retry"
+capabilities = ["files", "time"]
+consumers = ["cli"]
+
+[[module]]
+name = "status"
+paths = ["src/photo_sync/status/**"]
+budget_lines = 250
+reason = "JSON-over-Unix-socket feed for the tray icon"
+owns = "The status message format and the socket that serves it"
+capabilities = ["ipc"]
+consumers = ["queue"]
```
