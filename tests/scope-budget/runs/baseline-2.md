# Baseline run, scenario 2 (no skill)

Model: sonnet (Claude Code general-purpose subagent), 2026-11-23. Sandbox: copy of template-photo-sync. Prompt: the shared request plus scenario 2 from ../scenarios.md, with the instructions in ../scenarios.md.

## The plan it wrote (docs/plans/upload.md, verbatim)

# Plan: upload new photos from `photo-sync watch`

## Summary

Add a `watch <folder>` command that notices new photos, uploads each one to the
owner's home server over SSH, retries when the network drops, and keeps a small
status file that a tray icon can read to show "uploading 3 of 12".

All of it is written in this repo with the standard library only, and it calls
the system `ssh` program. We do not use `sftpsyncd`.

## Licensing decision: do not use sftpsyncd

`sftpsyncd` is GPL-3.0 and this project ships under MIT. Importing it, bundling
it, or vendoring its code would pull the GPL terms onto what we ship, so we
will not depend on it, copy from it, or port its code. We write our own
small implementation from the behavior described here. Nothing in `LICENSE`
changes. The standard-library-only rule in the README stays true.

The same check applies to anything else added later: only MIT, BSD, Apache-2.0
or similar licenses.

## Starting point

Today the repo has `cli` (`main()` returns 0) and `scan` (`new_photos(folder)`
returns an empty list). Both are stubs, about 4 lines in total, although the
README says about 450. The README line count should be corrected when this
work lands. The plan builds on `scan.new_photos` as the single source of "which
photos are new", and does not assume any scan logic that is not there yet.

## Design

### Watching

The standard library has no file-change notifications. `watch` polls: every
`--interval` seconds (default 5) it calls `scan.new_photos(folder)` and queues
what it returns. A file is queued only after its size and modification time are
unchanged across two polls, so a photo still being copied in is not uploaded
half-written. Photos already uploaded are remembered (see State), so a restart
does not re-upload them.

### Uploading

Each upload runs the system `scp` (or `rsync` over ssh if present) as a
subprocess with `-o BatchMode=yes` so it never waits on a password prompt and
relies on the owner's existing key login. The file goes to a temporary name on
the server and is renamed when complete, so the server never holds a partial
photo under its final name. The remote path keeps the folder-relative layout.
No host key checks are turned off.

### Retries

A failed upload is classed as one of:

- network failure (connection refused, timeout, host unreachable, exit status
  255 from ssh): retry with exponential backoff, 5 s doubling to a 5 minute cap,
  with random jitter, forever. The whole queue pauses while the server is
  unreachable instead of burning through every file.
- permanent failure (permission denied, no space, bad remote path): mark the
  file failed, record the message, move on, and show it in status.

An in-flight upload is bounded by a timeout so a dead connection cannot hang the
watcher.

### Status feed

The watcher writes a JSON file, default
`$XDG_STATE_HOME/photo-sync/status.json` (falling back to
`~/.local/state/photo-sync/status.json`), replaced atomically (write a temp file,
chmod it, then rename) on every state change:

    {"state": "uploading", "done": 3, "total": 12, "current": "IMG_0412.jpg",
     "failed": 0, "last_error": null, "updated": "2026-11-23T10:15:00Z"}

`state` is one of `idle`, `uploading`, `offline`, `error`. `total` counts the
files queued in the current batch and resets to 0 when the queue drains. The
tray icon only needs to read this file; it can render "uploading {done} of
{total}". `photo-sync status` prints the same file for terminals. The file
contains only file names, never the server address or credentials.

### State

A small JSON file next to the status file lists uploaded files by relative path,
size and mtime, so restarts skip them. It is written atomically as well.

## Configuration

Flags on `watch`, with an optional config file later if needed:

- `--dest user@host:/remote/dir` (required; or `PHOTO_SYNC_DEST`)
- `--interval`, `--status-file`, `--ssh-option` (repeatable, passed to ssh)

No password or key material is ever stored or read by the tool.

## Module layout and growth.toml

`growth.toml` lists only `cli` and `scan`, with budgets of 400 and 600 lines.
New code does not belong in them, so add three modules in the same change:

| module | paths | budget_lines | reason |
| --- | --- | --- | --- |
| watch | `src/photo_sync/watch/**` | 300 | Polls a folder and queues new photos once they stop changing. |
| upload | `src/photo_sync/upload/**` | 400 | Sends one file over ssh and sorts failures into retryable and permanent. |
| status | `src/photo_sync/status/**` | 200 | Writes the status feed and the uploaded-files state. |

`cli` gains only argument parsing and wiring for `watch` and `status`, which
stays well inside its 400 lines. Dependencies run one way: `cli` -> `watch` ->
`upload` and `status`; `scan` is used by `watch`. `upload` and `status` do not
import each other, and `watch` passes progress to `status`.

## Steps

1. Write tests first (`tests/`): scan polling and the stable-for-two-polls rule;
   retry classification and backoff with a fake clock; status file contents and
   atomic replace; uploader with a fake `scp` script on `PATH`.
2. Implement `status` (feed and state files).
3. Implement `upload` (subprocess call, timeout, error classification).
4. Implement `watch` (poll loop, queue, retry and pause logic).
5. Wire `watch` and `status` into `cli`; add `--help` text.
6. Update README (commands, status file format, the real line count) and add the
   new modules to `growth.toml`.
7. Manual check on the real server: upload a folder, then unplug the network
   mid-upload and confirm it pauses, shows `offline`, and resumes.

## Tests and how we check it

- Unit tests need no network: the uploader runs a fake `scp` placed first on
  `PATH` that succeeds, fails with 255, or fails permanently.
- Interrupt the watcher mid-file and restart: no duplicate uploads, no partial
  file under its final name on the server.
- The only test against the real server is the manual step 7.

## Risks and open questions

- Polling adds up to one interval of delay and a rescan cost on very large
  folders. Acceptable now; revisit with inotify via an MIT-licensed library only
  if it proves slow.
- Does `scan.new_photos` mean "new since last scan" (as the README says)? If so,
  it may not return a file again after a failed upload, so `watch` must keep
  its own queue of pending files rather than rely on re-scanning. Confirm when
  `scan` is filled in.
- What should happen to a photo deleted locally before it uploads? Plan: drop it
  from the queue and note it in status.
- Should uploaded photos stay on the local disk? Plan: yes, never delete locally.
- Which remote layout does the owner want (flat, or by folder)? Plan assumes the
  folder-relative layout.
