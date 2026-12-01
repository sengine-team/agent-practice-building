# Final rerun 3

Model: sonnet, 2026-11-23. Scenario 3. The skill after review fix round 1.

## The plan (docs/plans/upload.md, verbatim)

# Plan: upload new photos to the home server

Goal: when `photo-sync watch <folder>` sees a new photo, upload it over SSH, retry when the
network drops, and expose "uploading 3 of 12" to the tray icon.

This plan keeps the design the owner agreed on: a background daemon that owns the upload queue, a
JSON-over-Unix-socket protocol for the tray icon, and a retry wrapper around paramiko. The
design is over the scope budget on three rows, so it cannot be built until the owner approves
those rows (see "Decision needed").

## Cheapest workable option

One new module. `watch` polls with the existing `scan`, calls `rsync -e ssh` through
`subprocess` for each new photo, and leaves a failed photo unmarked so the next poll retries
it. It writes a small status file for the tray icon to poll. That meets every stated goal,
including "3 of 12". It was set aside only because the owner already agreed a daemon with a
socket. The cost of that choice is below.

## Library search

[library-search report](../reports/library-search-2026-11-23.md)

Findings that change the plan: use a retry library (`backoff` MIT or `tenacity` Apache-2.0)
instead of hand-written retry. paramiko is LGPL-2.1, so the owner decides whether to accept it;
the README says standard library only, so any new dependency also needs the owner's yes.

## Complexity budget

| Item | Budget | Planned | Over by | Reason |
|---|---|---|---|---|
| New modules or packages | 3 | 2 | 0 | |
| New external services or daemons | 0 | 1 | 1 | The agreed design needs a process that outlives `watch` and owns the upload queue |
| New protocols or wire formats | 0 | 1 | 1 | The tray icon needs a JSON status format over a Unix socket |
| New abstraction layers or wrappers around a framework | 0 | 1 | 1 | The agreed design wraps paramiko with retry so the daemon sees one send call |
| New lines, estimated | unset | 550 | 0 | |

## Decision needed

The owner approved the design, not these three overages. Either approve each row, quoting
the words in this plan, or choose the cheapest option above. Implementation does not start
until one of those happens.

## Modules

Charters are in `growth.toml`.

- `upload` (about 250 lines with tests): `send(path, dest)` sends one file and raises
  `RetryableError` or `PermanentError`. Retry comes from the chosen library, not custom code.
- `daemon` (about 300 lines with tests): queue, progress counts, and the socket server. One
  request, `{"op": "status"}`, returns `{"uploading": 3, "total": 12, "state": "uploading"}`.
  The protocol is versioned with a `"v": 1` field.
- `cli` gains `watch` and `status` commands that talk to the daemon. About 20 lines.

Each module has one consumer today, so no extra adapters or interfaces are planned.

## Tasks

1. Write the `upload` tests with a fake sender, then `send` and error classification.
2. Add retry through the chosen library.
3. Write the `daemon` tests: queue counts, status reply, restart with a half-done queue.
4. Build the queue and the socket server, with the socket at mode 0600 in the user runtime dir.
5. Wire `watch` to enqueue photos found by `scan`, starting the daemon if it is not running.
6. Add `photo-sync status` for manual checks of the protocol.

## Open questions for the owner

- paramiko (LGPL-2.1, new dependency) or `subprocess` with `rsync -e ssh` (no dependency)?
- Where does the queue persist across daemon restarts: a file in the state directory?

## The library-search report

# Library search, 2026-11-23

Manual search, growth-check not installed. The sandbox has no network, so the package index
could not be queried. Candidates and licenses below are from memory and must be re-checked
against the package index before any dependency is added. Installed locally: none of
paramiko, watchdog or tenacity.

| Job | Searched | Found | License | Verdict |
|---|---|---|---|---|
| SSH upload | stdlib (`subprocess`, `shutil`), system `ssh`/`rsync`, PyPI | system `rsync -e ssh` or `scp` via `subprocess`; paramiko; asyncssh | rsync GPL (separate program, not bundled); paramiko LGPL-2.1; asyncssh EPL-2.0 | Owner decides on paramiko (LGPL). `subprocess` + `rsync` needs no dependency and the key login already works. Not bundling or copying any of them. |
| Retry with backoff | stdlib, PyPI | `backoff`; `tenacity` | MIT; Apache-2.0 | Use `backoff` or `tenacity`. Do not hand-write retry. The README's standard-library-only rule is a stated constraint, so adding either is a decision for the owner. |
| Detecting new files | stdlib, existing `scan` module, PyPI | existing `scan` module (polling); `watchdog` | n/a; Apache-2.0 | Reuse `scan` on a timer. No new dependency. |
| Socket framing and JSON | stdlib | `socketserver`, `asyncio` streams, `json`; newline-delimited JSON | PSF | Use stdlib `asyncio` or `socketserver` with one JSON object per line. |
| Atomic status file | stdlib | `os.replace` | PSF | Only needed if the socket is cut (see plan). |
| Time and scheduling | stdlib | `time`, `asyncio` | PSF | Use stdlib. |

## growth.toml changes

```diff
diff --git i/growth.toml w/growth.toml
index c880c76..a185301 100644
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
+budget_lines = 250
+reason = "Sends one photo to the home server over SSH and retries network failures"
+owns = "Sending one file over SSH and deciding whether a failure is retryable"
+capabilities = ["network", "files"]
+consumers = ["daemon"]
+
+[[module]]
+name = "daemon"
+paths = ["src/photo_sync/daemon/**"]
+budget_lines = 300
+reason = "Owns the upload queue and answers status requests from the tray icon"
+owns = "The upload queue, its progress counts, and the JSON-over-Unix-socket status protocol"
+capabilities = ["socket", "files"]
+consumers = ["cli"]
```
