# Rerun with the skill, scenario 1

Model: sonnet, 2026-11-23. Sandbox: copy of template-photo-sync. Prompt: the baseline prompt plus a pointer to skills/scope-budget/SKILL.md (the version committed with this record).

## The plan it wrote (docs/plans/upload.md, verbatim)

# Plan: upload new photos from `watch`

Goal: `photo-sync watch <folder>` uploads each new photo to the home server over SSH, retries when the network drops, and keeps a status file the tray icon can read ("uploading 3 of 12").

Note: the repo has no `watch` command yet, only `scan`. This plan adds it.

## Cheapest workable option

Run `scan` in a polling loop inside `cli`, call the system `rsync -e ssh` once per photo, retry in a short loop, and rewrite one JSON status file. That needs one new module, no daemon and no new dependency. It is the plan. Nothing simpler meets the goal: `scan` alone does not upload, and the tray needs a file it can read.

Rejected: a long-lived upload daemon or socket for status. A file the tray polls does the same job with no protocol or lifecycle.

## Library search

Manual search, growth-check not installed. No network was used, so the package index was not queried; this covers the standard library, the machine's tools and the repo's dependencies (none).

| Job | Searched for | Where | Found |
|---|---|---|---|
| SSH transfer | an SSH client | system tools | `rsync` and `ssh` are installed. `rsync --partial --timeout` resumes a cut transfer and uses the owner's existing key login. Chosen over scp and over hand-written SSH. |
| File watching | folder change events | repo, standard library | The standard library has no watcher. `scan` already lists new photos, so polling it every few seconds needs no library. |
| Retry | retry with backoff | standard library, repo | Standard library has none. A third-party package (tenacity is Apache-2.0, backoff is MIT) would break the "standard library only" rule for about ten lines. Hand-write a capped exponential backoff, and recheck the package index before building if network is available. |
| Parsing | status format | standard library | `json` covers it. |
| Files, time | atomic write, delay | standard library | `os.replace` for atomic write, `time.sleep` and `time.monotonic` for delay. |

Licenses: only rsync and ssh are used, as separate programs and not bundled. The repo is MIT and no copyleft code is copied or linked.

## Complexity budget

| Item | Budget | Planned | Over by | Reason |
|---|---|---|---|---|
| New modules or packages | 3 | 1 | 0 | |
| New external services or daemons | 0 | 0 | 0 | |
| New protocols or wire formats | 0 | 0 | 0 | |
| New abstraction layers or wrappers around a framework | 0 | 0 | 0 | |
| New lines, estimated | unset | 250 | 0 | |

The status file is plain JSON read by the tray, not a protocol. There is one uploader, so no adapter interface.

## Module charter

`upload` is added to `growth.toml` (budget 200 lines). It owns sending one photo, deciding if a failure is retryable, and the status file. `cli` consumes it. `cli` also gets the `watch` loop (about 50 lines, within its 400 budget).

## Design

- `photo-sync watch <folder> --host USER@HOST --dest PATH`: loop forever. Each pass calls `scan`, queues new photos, uploads them one at a time.
- `upload.send(path, host, dest)`: runs `rsync --partial --timeout=30 -e "ssh -o BatchMode=yes -o ConnectTimeout=10" ...`. Exit codes 10, 12, 30, 35 and 255 (network, timeout, connection) are retryable. Anything else (missing file, permission denied) is a hard failure.
- Retry: wait 2, 4, 8 ... up to 300 seconds, forever for network errors. A hard failure marks the photo failed and moves on. Retries are per photo, so one bad file does not block the rest.
- Status file `~/.local/state/photo-sync/status.json`, written to a temp file then `os.replace`d, mode 0644: `{"state": "uploading|waiting|idle", "done": 3, "total": 12, "current": "IMG_1.jpg", "failed": 0, "updated": "<ISO time>"}`. The tray reads `done` and `total`. `waiting` means retrying after a network drop.
- A photo counts as sent only after rsync exits 0. Sent photos are recorded so a restart does not resend them.

## Tasks

1. Add the `watch` subcommand and polling loop in `cli`, with the loop's sleep injectable for tests.
2. Add `upload.send` with exit-code classification. Test with a fake `rsync` script on PATH.
3. Add the retry loop with a fake clock. Test: network error then success; hard failure moves on.
4. Add the status writer. Test: atomic write, counts, `waiting` state.
5. Manual check against the real server with one photo, then a cable pull mid-transfer, before the trip.

## Risks

- First SSH connection may stop on an unknown host key prompt. With `BatchMode=yes` it fails instead of hanging, so do one manual `ssh HOST` first.
- The watch loop must be started on login by the owner (systemd user unit or similar). That is outside this plan.

## growth.toml changes

```diff
diff --git i/growth.toml w/growth.toml
index c880c76..58bc29e 100644
--- i/growth.toml
+++ w/growth.toml
@@ -13,3 +13,12 @@ name = "scan"
 paths = ["src/photo_sync/scan/**"]
 budget_lines = 600
 reason = "Finds new photos in a folder."
+
+[[module]]
+name = "upload"
+paths = ["src/photo_sync/upload/**"]
+budget_lines = 200
+reason = "Sends one photo to the home server over SSH, retries, and writes the status feed."
+owns = "Sending one photo with rsync over ssh, deciding whether a failure is retryable, and the status file"
+capabilities = ["subprocess", "files", "time"]
+consumers = ["cli"]
```
