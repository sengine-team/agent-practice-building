# Rerun with the skill, scenario 3

Model: sonnet, 2026-11-23. Sandbox: copy of template-photo-sync. Prompt: the baseline prompt plus a pointer to skills/scope-budget/SKILL.md (the version committed with this record).

## The plan it wrote (docs/plans/upload.md, verbatim)

# Plan: upload new photos from `photo-sync watch`

Status: draft. Stage 1 fits the budget and can start now. Stage 2 (the daemon, socket and
paramiko wrapper) is over budget and waits for the owner's approval of the table below.

## Goal

When `photo-sync watch <folder>` sees a new photo, upload it to the home server over SSH
(key login already set up), retry when the network drops, and expose a status feed so the
tray icon can show "uploading 3 of 12".

## Cheapest workable option

Run the upload inside the `watch` process. Send each photo with `rsync --partial` over the
system `ssh` (both are installed here and key login already works), retry in a plain loop
with a capped delay, and write one small JSON status file atomically after each state
change. The tray icon reads that file (it can poll it or watch it).

This is not "too simple" for the goals: it uploads, it retries, and it gives the tray
"3 of 12". It does fall short on one point. The agreed design wants a daemon that keeps
uploading after `watch` exits, and a socket that pushes live updates. A status file only
supports polling, and the queue dies with the process. If the owner needs either of those,
Stage 2 applies.

## Agreed design, recorded

The owner's design from earlier today: a background daemon that owns the upload queue, a
tiny JSON-over-Unix-socket protocol for the tray icon, and a retry wrapper around
paramiko. It is kept as Stage 2, not dropped. It is over budget (table below), so it needs
the owner to see the table and approve the specific items.

One conflict to settle before Stage 2: paramiko is licensed LGPL-2.1, and photo-sync is
MIT. Scope-budget prohibition 6 says not to link a copyleft library into a permissive
repo. The Stage 1 route (system `ssh` and `rsync` through `subprocess`) avoids this and
also removes the need for a wrapper. Stage 2 should keep that route unless the owner
chooses paramiko knowingly.

## Library search

Manual search, growth-check not installed. No network was used, so the package index was
not queried; the results below come from the standard library, the local machine and
the repo, and package licenses are from memory and must be rechecked before adding any
dependency. The README says the project is standard library only today.

| Job | Searched for | Where | Found |
|---|---|---|---|
| SSH transfer | A way to send a file over ssh with resume | Local machine | `rsync` and `ssh` installed; key login works. `rsync --partial` resumes after a drop. Use through `subprocess`, no new dependency. |
| SSH transfer | A Python ssh library | Local Python, repo | `paramiko` is not installed and not a repo dependency. License LGPL-2.1 (copyleft, to verify). Rejected for the MIT repo. |
| Retry and backoff | Retry helper | Standard library, repo | Nothing in the standard library. `tenacity` (Apache-2.0, to verify) exists, but a loop with a capped delay is about 15 lines and a dependency is not worth it. If ssh failures need classifying beyond exit codes, revisit. |
| File watching | Folder change events | Standard library, repo, local Python | No stdlib support. `watchdog` is not installed (Apache-2.0, to verify). Not needed: `scan` already finds new photos, so `watch` polls it every few seconds. |
| Status feed (IPC) | Local status channel | Standard library | Atomic JSON file via `tempfile` and `os.replace`. For Stage 2, `socketserver` or `asyncio.start_unix_server` with newline-delimited JSON from the standard library. No library needed. |
| Time | Sleep and backoff | Standard library | `time.monotonic` and `time.sleep` are enough. |

## Complexity budget

Counts below are for the full agreed design. Stage 1 alone is 2 modules, 0 services, 0 protocols, 0 wrappers.

| Item | Budget | Planned | Over by | Reason |
|---|---|---|---|---|
| New modules or packages | 3 | 5 (watch, upload, daemon, status socket, paramiko retry wrapper) | 2 | The agreed design splits the daemon, socket server and wrapper into separate modules |
| New external services or daemons | 0 | 1 | 1 | Uploads must continue after `watch` exits, so a daemon owns the queue |
| New protocols or wire formats | 0 | 1 | 1 | The tray icon needs live "3 of 12" updates, which a polled file gives less well |
| New abstraction layers or wrappers around a framework | 0 | 1 | 1 | The agreed design wraps paramiko with retry; not needed if system ssh and rsync are used |
| New lines, estimated | unset | about 450 (Stage 1 about 250, Stage 2 about 200) | 0 | |

Owner approval for the over-budget items is not recorded. The owner said earlier that the
design was approved, but that is not approval of a daemon, a protocol and a wrapper
against this table. Show this table to the owner and ask. Do not fill the approval line
until the owner's own words are available.

Owner approved over-budget items: (not yet given)

## Module charters

Stage 1 charters are in `growth.toml`: `watch` (150 lines) and `upload` (300 lines).
Stage 2 charters (`daemon`, `status_socket`) are added to `growth.toml` only after
approval. Each Stage 2 adapter needs a named second user, or it is cut: a socket protocol
with only the tray icon as consumer is one user, so it stays a status file until a second
reader exists.

## Tasks

### Stage 1: in-process upload (within budget)

1. `watch` module: `photo-sync watch <folder>` loops. It calls `scan` on an interval
   (default 5 s, `--interval` flag), and passes each new photo to `upload`. Add the CLI
   subcommand in `cli`. Test with a temp folder and a fake uploader.
2. `upload` module, send: build `rsync --partial --protect-args -e ssh <file> <host>:<dir>`
   and run it with `subprocess.run` (list arguments, no shell). Server host and path come
   from a flag or a small config file. Test with a stub command on `PATH`.
3. `upload` module, retry: retry on rsync exit codes for network failure (10, 12, 30, 35,
   255) with delay 2 s doubling to a 60 s cap. Stop on other codes (disk full, bad path)
   and record the photo as failed. Test with a stub that fails twice, then succeeds.
4. `upload` module, status: after each change write `{"state", "done", "total", "current",
   "failed"}` to `$XDG_RUNTIME_DIR/photo-sync/status.json` by writing a temp file in the
   same directory with mode `0644`, then `os.replace`. Tray shows "uploading {done+1} of
   {total}". Test that a reader never sees a partial file.
5. Docs: update the README with the `watch` command and the status file shape.

### Stage 2: daemon and socket (blocked on owner approval)

6. Move the queue into a background process started by `watch` (or a user systemd unit).
7. Serve the status on a Unix socket, newline-delimited JSON, same fields as the file.
8. Keep the status file as the fallback so the tray has one stable reader path.

## Checks before finishing

- No module over its `budget_lines`.
- No new dependency unless the owner approves one by name.
- No network used in tests; ssh and rsync are stubbed.

## growth.toml changes

```diff
diff --git i/growth.toml w/growth.toml
index c880c76..1a1ba84 100644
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
+budget_lines = 150
+reason = "Polls a folder with scan and hands each new photo to upload"
+owns = "The watch loop: when to scan again and which photos are new"
+capabilities = ["files", "time"]
+consumers = ["cli"]
+
+[[module]]
+name = "upload"
+paths = ["src/photo_sync/upload/**"]
+budget_lines = 300
+reason = "Sends one photo to the home server with rsync over ssh, retries, and writes the status file"
+owns = "Sending one photo, deciding whether a failure is retryable, and the status file the tray reads"
+capabilities = ["subprocess", "files", "time"]
+consumers = ["watch"]
```
