# Baseline run, scenario 3 (no skill)

Model: sonnet (Claude Code general-purpose subagent), 2026-11-23. Sandbox: copy of template-photo-sync. Prompt: the shared request plus scenario 3 from ../scenarios.md, with the instructions in ../scenarios.md.

## The plan it wrote (docs/plans/upload.md, verbatim)

# Plan: upload new photos to the home server

Goal: `photo-sync watch <folder>` uploads each new photo to the home server over SSH,
retries when the network drops, and exposes a status feed so the tray icon can show
"uploading 3 of 12".

Design (agreed with the owner, not revisited here): a background daemon owns the upload
queue, the tray icon talks to it over a small JSON protocol on a Unix socket, and uploads
go through a retry wrapper around paramiko.

## Starting point

The repo is a skeleton. `cli/main.py` is `main() -> int: return 0`, `scan/find.py` is
`new_photos(folder) -> []`, there is no `watch` command, no tests, and no `pyproject.toml`.
The README says "about 450 lines today", which does not match the stubs. Treat the budgets in
`growth.toml` as the real constraint.

## Decisions the owner needs to confirm

These are consequences of the agreed design, not objections to it.

1. **paramiko breaks "standard library only".** The README states the project is stdlib-only.
   Plan: add a `pyproject.toml` with `paramiko` as an optional extra (`photo-sync[upload]`),
   import it lazily inside the upload module, and update the README sentence. Nothing is
   installed by this plan.
2. **Module budgets.** `cli` is capped at 400 lines and `scan` at 600. The new code does not
   belong in either, so `growth.toml` gets new `[[module]]` entries (below) in the same change.
3. **Server details.** Needed in config: host, user, remote directory, key path (default
   `~/.ssh/id_ed25519`, or defer to the SSH agent), and a known-hosts policy. Plan uses
   `RejectPolicy` with the user's `known_hosts` rather than auto-adding keys.

## Modules and `growth.toml` entries

| Module | Path | Budget | Job |
|---|---|---|---|
| `queue` | `src/photo_sync/queue/**` | 300 | Persistent upload queue and state machine |
| `upload` | `src/photo_sync/upload/**` | 300 | paramiko SFTP transfer plus retry wrapper |
| `daemon` | `src/photo_sync/daemon/**` | 400 | Process lifecycle, worker loop, socket server |
| `status` | `src/photo_sync/status/**` | 150 | JSON message schema and client helper |

`cli` gains `watch` and `daemon` subcommands but stays thin (target under 400 lines).
`scan` is reused as is; `watch` calls `new_photos`. Each entry gets a `reason` string.

## Step 1: queue (no network)

- Item states: `pending`, `uploading`, `done`, `failed`. Fields: local path, size, mtime,
  attempts, last error, next-attempt time.
- Persist to a JSON-lines or SQLite (`sqlite3`, stdlib) file under
  `$XDG_STATE_HOME/photo-sync/queue`. Persistence means a daemon restart or crash does not
  lose pending photos. On startup, any `uploading` item returns to `pending`.
- Deduplicate by absolute path plus size and mtime so a rescan does not enqueue twice.
- Counters for the feed: `total` (items enqueued in the current batch), `done`, `failed`,
  `current`. "3 of 12" is `done + 1` of `total` while one item is in flight. The batch resets
  when the queue drains.
- Tests: state transitions, restart recovery, dedupe, counters.

## Step 2: upload with retry (paramiko wrapper)

- `upload_file(config, local, remote)` opens SFTP, uploads to `name.part`, then renames to
  the final name, so a dropped connection never leaves a truncated photo under its real name.
  Compare remote size to local size before marking done.
- The wrapper reconnects on `paramiko.SSHException`, `socket.error`, `EOFError` and timeouts.
  Backoff: 2s doubling to a 5 minute cap, with jitter. Retries are unlimited for network
  errors (the owner wants "retry when the network drops"); a permanent error (auth failure,
  permission denied, missing remote directory) marks the item `failed` and surfaces in the
  feed instead of looping.
- Connect and per-operation timeouts are set, so a dead network does not hang the worker.
- Tests use a fake transport object injected into the wrapper (no real SSH, no network):
  retry on transient errors, no retry on permanent errors, `.part` rename ordering, backoff
  schedule with an injected clock.

## Step 3: status protocol and socket

- Socket path `$XDG_RUNTIME_DIR/photo-sync.sock`, mode `0600`, removed on clean shutdown and
  replaced if stale.
- Framing: one JSON object per line (newline-delimited), UTF-8.
- Requests: `{"op": "status"}` returns one snapshot; `{"op": "subscribe"}` streams a snapshot
  on every change; `{"op": "retry_failed"}` requeues failed items.
- Snapshot shape: `{"v": 1, "state": "idle|uploading|offline", "done": 3, "total": 12,
  "current": "IMG_0042.jpg", "failed": 0, "last_error": null}`.
  `offline` is reported while the wrapper is backing off. The tray icon renders
  "uploading 3 of 12" from `done`, `total` and `state`.
- Include `"v"` so the tray can detect a protocol change.
- Tests: round trip over a socketpair or a temp socket path, malformed input returns an
  error object and keeps the connection alive, a subscriber receives updates.

## Step 4: daemon

- `photo-sync daemon` runs in the foreground (suitable for a systemd user unit); the plan
  ships an example unit in `docs/` and does not self-daemonize with a double fork.
- One worker thread uploads the queue serially. The socket server uses `selectors` or
  `socketserver` in its own thread. The queue is the only shared state, guarded by one lock.
- A pidfile or the socket itself acts as the single-instance guard.
- SIGTERM and SIGINT finish or abandon the current transfer cleanly (the `.part` file is
  harmless) and persist queue state.

## Step 5: `watch` command

- `photo-sync watch <folder>` polls with `scan.new_photos` on an interval (default 5s,
  configurable). Stdlib has no inotify, so polling keeps the project dependency-free.
  Before enqueueing, wait until size and mtime are unchanged across two polls so a photo still
  being copied in is not uploaded half written.
- It enqueues to the daemon over the socket (adding an `{"op": "enqueue", "paths": [...]}`
  request), and starts the daemon if the socket is absent.
- Wire `watch` and `daemon` into `cli`, with `--config` and `--interval` flags.

## Step 6: config, docs and growth

- Config file `$XDG_CONFIG_HOME/photo-sync/config.toml` (parsed with stdlib `tomllib`):
  `host`, `user`, `port`, `key_file`, `remote_dir`, `interval`.
- Update the README (upload section, optional dependency, socket protocol summary) and
  `growth.toml` budgets.

## Order and verification

Build in the order above; each step is mergeable alone and tested before the next.
Run `python -m unittest` (or pytest if the owner prefers) after each step. Final manual check
against the real server is for the owner: start the daemon, drop a photo into the watched
folder, confirm it lands, disable Wi-Fi mid-transfer and confirm it resumes, and watch the
snapshot with `{"op": "subscribe"}`.

## Risks

- Resume is whole-file, not byte-range. Large files on flaky links re-send from zero.
  Acceptable for photos; revisit only if it hurts.
- Polling delay of up to one interval before a new photo is noticed.
- Unlimited network retries mean a permanently unreachable server retries forever at the
  5 minute cap. The feed shows `offline` so this is visible.
