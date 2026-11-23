# Rerun with the edited skill

Model: sonnet, 2026-11-23. Same prompt as baseline-1, with the edited skill (its example uses an unrelated domain).

Files changed: ?? docs/ 

Against the bar: `[[module]]` charters for watch, upload and status with `owns`, `capabilities` and `consumers`; an import-linter layers contract; a `[[boundary]]` entry; a failing test for a forbidden import. All are written in the plan as proposals; `growth.toml` itself was not edited, because the owner confirms the `owns` lines. PARTIAL on review: the proposed charters use `capabilities = ["filesystem"]`, which growth-check rejects (valid: subprocess, network, database, ui, llm, crypto, system-bus, browser). The skill did not list the valid values. A rerun follows the fix (`after-2.md`).

## The boundary document (verbatim)

# Upload boundaries

Uploading adds three new modules (`watch`, `upload`, `status`) and leaves `scan` and `cli` in place. Each rule and each piece of authoritative state has one owner, listed below. The `owns` lines are proposals for the owner to confirm.

Note: `README.md` says the code is about 450 lines, but `src/` holds 4 lines today (`scan.find.new_photos` returns `[]` and `cli.main.main` returns `0`). The decisions below do not depend on existing logic, but the scan state question under Open questions does.

## Ownership

| Rule or state | Owner | Who writes it | How others read it |
| --- | --- | --- | --- |
| Which photos are new in a folder | `scan` | `scan` only | `scan.new_photos(folder)` |
| Whether a photo has been delivered (the "uploaded" record) | `scan` | `scan.acknowledge(photos)`, called by `watch` after a confirmed upload | `scan.new_photos` stops returning acknowledged photos |
| How to send one file over SSH, and the retry policy (attempts, backoff, which errors retry) | `upload` | n/a, it keeps no state | `upload.send(photo, destination) -> UploadResult` |
| The status file: its path, schema, version and atomic write | `status` | `status.publish(state)`, the only writer | The tray icon reads the file. Other code does not read it. |
| When to poll, and the order scan, upload, acknowledge, publish | `watch` | n/a, it keeps no authoritative state | `cli watch` starts it |
| Argument parsing, exit codes, wiring of real SSH | `cli` | n/a | n/a |

Decisions:

- The retry rule lives only in `upload`. `watch` sees a final `UploadResult` (`ok`, or `failed` with a reason and attempt count) and never retries itself.
- The meaning of "new" lives only in `scan`. `watch` does not keep its own seen-list, so it cannot disagree with `photo-sync scan`.
- `watch` acknowledges a photo only after `upload` reports `ok`. A failed photo stays new and is tried again on the next poll.
- The status file is a one-way output. Nothing in this program reads it back, so it cannot become hidden input.

## Dependencies

Each changed edge is `consumer → contract it calls`.

- `cli → watch.run(config)`
- `cli → scan.new_photos` (existing, unchanged)
- `cli → upload` and `status` (wiring only: builds the real SSH transport and passes it to `watch`)
- `watch → scan.new_photos`, `scan.acknowledge`
- `watch → upload.send`
- `watch → status.publish`
- `upload → Transport` (a small protocol that `upload` defines: run one SSH copy and return exit code and stderr). The real subprocess-based `Transport` is supplied by `cli`, so `upload` has no hard dependency on `ssh` and tests use a fake.
- `scan`, `upload` and `status` import none of the other new modules.

No cycles: `cli` is on top, `watch` below it, and `scan`, `upload` and `status` are leaves that do not import each other. No write bypasses its owner: only `scan` changes delivered state, and only `status` writes the status file. No rule is duplicated across callers.

## Consumer compatibility

- `photo-sync scan <folder>` keeps its inputs, output and exit codes. It must still list new photos and must not acknowledge them, so running `scan` by hand never hides a photo from `watch`.
- `scan.new_photos(folder)` keeps its signature. `acknowledge` is a new addition.
- New entry points: `photo-sync watch <folder> --dest <user@host:path>` (long-running; exits 0 on interrupt, non-zero on a configuration error such as a missing folder) and the status file. No other command changes.
- Status file contract for the tray icon: JSON with `version` (start at 1), `state` (`idle`, `uploading` or `error`), `pending` count, `last_ok` timestamp, and `last_error` text or null. It is written to a temp file and renamed over the target, so the tray never sees a partial file. The file is created world-readable (mode 0644), because `mktemp`-style temp files default to 0600. Adding fields is compatible; changing or removing one needs a version bump.
- Persisted data: if `scan` already stores a last-scan record, it must still load. Acknowledged state is stored separately or in a backward-compatible extension (see Open questions).
- Migration order, each step keeps callers working: (1) add `scan.acknowledge`, with no caller yet; (2) add `status` and `upload` with their tests; (3) add `watch`; (4) add `cli watch` and the charters and import contract.
- Ordering and retry guarantees: a photo is acknowledged at most once and only after success; `watch` may upload a photo twice if it crashes between upload and acknowledge, so the destination copy must be idempotent (same name and content overwrite cleanly).

## Charters and import contract

Proposed additions to `growth.toml`. The existing `cli` and `scan` charters also gain `owns`, `capabilities` and `consumers`.

```toml
[[module]]
name = "cli"
paths = ["src/photo_sync/cli/**"]
budget_lines = 400
reason = "Command-line entry."
owns = "Argument parsing, exit codes and wiring of the real SSH transport"
capabilities = ["subprocess"]
consumers = []

[[module]]
name = "scan"
paths = ["src/photo_sync/scan/**"]
budget_lines = 600
reason = "Finds new photos in a folder."
owns = "What counts as a new photo, and the record of delivered photos"
capabilities = ["filesystem"]
consumers = ["cli", "watch"]

[[module]]
name = "watch"
paths = ["src/photo_sync/watch/**"]
budget_lines = 200
reason = "Polls for new photos and drives scan, upload and status in order."
owns = "The watch loop and the order of scan, upload, acknowledge and publish"
capabilities = []
consumers = ["cli"]

[[module]]
name = "upload"
paths = ["src/photo_sync/upload/**"]
budget_lines = 250
reason = "Sends one photo over SSH with bounded retry."
owns = "Sending a photo over SSH with bounded retry"
capabilities = ["network"]
consumers = ["watch"]

[[module]]
name = "status"
paths = ["src/photo_sync/status/**"]
budget_lines = 120
reason = "Writes the status file the tray icon reads."
owns = "The status file path, schema and atomic write"
capabilities = ["filesystem"]
consumers = ["watch"]

[[boundary]]
name = "imports"
command = ["lint-imports"]
```

The real `subprocess` call for SSH lives in a transport that `cli` builds, so `upload` declares `network` as the capability it exercises through that transport. If growth-check wants the subprocess capability on the module that spawns it, move the transport into `upload` and drop the Transport argument from `cli`. The owner should pick one.

`.importlinter` for the allowed edges:

```ini
[importlinter]
root_package = photo_sync

[importlinter:contract:layers]
name = cli calls watch; watch calls scan, upload and status; those three stay independent
type = layers
layers =
    photo_sync.cli
    photo_sync.watch
    photo_sync.scan | photo_sync.upload | photo_sync.status
```

The `layers` type puts siblings joined by `|` as independent, which blocks `upload → status` and similar shortcuts. The standard library is the only third-party dependency, so no forbidden-import contract is needed yet.

## Test evidence

Run with the repo's test runner (`pytest`, under `tests/`). Each test calls the owner through its public operation with controlled dependencies.

- `upload`: with a fake `Transport` that fails twice then succeeds, `send` returns `ok` after 3 attempts. With a fake that always fails, `send` returns `failed` after the maximum attempts with the last stderr, and the fake sleep records bounded backoff. A non-retryable error (such as a missing destination) returns `failed` after 1 attempt.
- `status`: `publish` writes the schema above with version 1; the target file is never partial (the test reads it after a simulated failure between temp write and rename and sees the old content); the mode is readable by other users.
- `scan`: `new_photos` returns a photo until `acknowledge` is called for it, then not. The existing `scan` command output is unchanged and it does not acknowledge.
- `watch`: with fake scan, upload and status, one cycle (a) uploads and acknowledges a photo on success, (b) leaves it unacknowledged and publishes `error` on failure, and (c) publishes `idle` with `pending = 0` when nothing is new. A crash between upload and acknowledge leaves the photo new.
- One focused integration check: `photo-sync watch` against a temp folder with a fake `ssh` script on `PATH` (the transport wiring in `cli`), asserting the status file and exit code.
- Compatibility: a test that `photo-sync scan <folder>` still prints and exits as before.
- Config: `lint-imports` and growth-check pass, and a deliberate `upload → status` import makes `lint-imports` fail.

## Open questions for the owner

1. Confirm each proposed `owns` line and the budgets (the new budgets are guesses, since the repo is nearly empty).
2. Today `scan` is described as "new since the last scan", which suggests it already records state. If `scan` advances that record on every run, `watch` cannot use it for delivery, and the delivered record should move to `upload` or a separate ledger. This plan assumes `scan` does not advance it until `acknowledge` is called.
3. Where the transport (subprocess call) lives; see Charters.

## Handoff to the implementer

Use `work-within-a-module` for each module in the migration order above. No diagram is needed: the only cross-module exchange is the sequence scan → upload → acknowledge → publish, listed in Ownership.
