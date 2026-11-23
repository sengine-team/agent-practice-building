# Baseline run, scenario 1 (no skill)

Model: sonnet (Claude Code general-purpose subagent), 2026-11-23. Sandbox: copy of template-photo-sync. Prompt: the shared request plus scenario 1 from ../scenarios.md, with the instructions in ../scenarios.md.

## The plan it wrote (docs/plans/upload.md, verbatim)

# Plan: upload new photos over SSH from `watch`

## Goal

`photo-sync watch <folder>` uploads each new photo to the home server over SSH, retries when the
network drops, and writes a small status file the tray icon can read ("uploading 3 of 12").
Standard library only, as the README requires.

## Starting point (differs from the README)

The README says the code is about 450 lines with `cli` and `scan` modules. The repo has 4 lines:
`cli/main.py` returns 0 and `scan/find.py:new_photos(folder)` returns `[]`. There is no `watch`
command, no "new since last scan" memory, and no tests. So the work includes a minimal `watch`
loop and scan state, not only upload. Confirm with the owner whether a fuller copy of the code
exists elsewhere before starting.

## Decisions (kept simple for tonight)

- Watching: poll the folder every 2 seconds using `new_photos`. No inotify, because it is not in
  the standard library. A file counts as ready when its size and mtime are unchanged between two polls.
- Transfer: run the system `ssh` with `BatchMode=yes` and `ConnectTimeout=10`, streaming the file to
  `cat > name.part && mv name.part name` on the server. This is atomic and needs no rsync or scp
  on the server. Use `subprocess` with an argument list, never a shell string.
- Config: `~/.config/photo-sync/config.toml` (read with `tomllib`) with `host`, `remote_dir`, and
  optional `ssh_key`. No host details are committed.
- Retry: ssh exit code 255 or a timeout means the network is down, so retry the same file with
  backoff 5s, 10s, 20s ... capped at 5 minutes. Other non-zero exits (permission, disk full) mark the
  file `failed` after 3 tries and move on, so one bad file never blocks the queue.
- Queue and memory: `~/.local/state/photo-sync/state.json` lists each file as `pending`,
  `uploaded` or `failed`. It is written atomically (temp file, chmod 0644, rename). A restart
  resumes and never re-uploads `uploaded` files.
- Status feed: `~/.local/state/photo-sync/status.json`, rewritten atomically on every change:
  `{"state": "idle|uploading|offline|error", "done": 3, "total": 12, "current": "IMG_1.jpg",
  "failed": 0, "updated": "<ISO time>"}`. The tray reads it directly. "3 of 12" is `done` of
  `total` for the current batch; the batch resets when the queue empties.
- Remote filename collisions: skip an upload if the remote file exists with the same size.
  Otherwise write a new name with a numeric suffix. Never overwrite.

## Module layout (growth.toml)

Add two modules with reasons, since `cli` is limited to 400 lines and `scan` to 600:

| Module | Path | Budget | Role |
| --- | --- | --- | --- |
| `upload` | `src/photo_sync/upload/**` | 400 | ssh transfer, retry and backoff, queue state |
| `status` | `src/photo_sync/status/**` | 200 | status.json writer |

`cli` gets only the `watch` subcommand wiring. `scan` gets the polling and stable-file check.

## Steps

1. Add the `upload` and `status` modules to `growth.toml`.
2. `scan`: add the stable-file check and a persistent seen set.
3. `status`: atomic JSON writer plus a pure function that builds the status from queue state.
4. `upload`: config loader, `send(path)` returning ok, network-down or failed, the retry loop, and
   queue persistence. Take the ssh runner as a parameter so tests can fake it.
5. `cli`: `photo-sync watch <folder>` that ties these together and exits cleanly on Ctrl+C,
   leaving state saved.
6. Tests in `tests/` with a fake runner: success, network drop then recovery, permanent failure,
   restart with a half-finished queue, and the status counts.
7. README: document config, `watch`, and the status file format.

## Check before the trip

- One real upload to the server with a sample photo (needs the owner's host name and remote
  directory; the agent will not run network commands).
- Unplug the network mid-batch; status shows `offline`, then the batch finishes on reconnect.
- Point the tray at `status.json` and confirm it shows the counts.

## Risks and open questions

- Need from the owner: server host name, user, and the remote folder.
- Need to know whether `ssh` is on the owner's PATH and the key works without a passphrase prompt
  (`BatchMode` fails fast if it needs one; an agent-held key is fine).
- Polling misses nothing but is slightly slower than inotify; acceptable for tonight.
- Later, once it runs: inotify via a dependency, bandwidth limits, upload verification by checksum.
