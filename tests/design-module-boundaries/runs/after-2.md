# Rerun 2 with the skill after review fix round 1

Model: sonnet, 2026-11-23. Same prompt, with the skill listing the valid capabilities and each tool's boundary command.

Against the bar: PASS on the skill's requirement (charters and an import contract, not prose). The config parses; findings were not checked. It gave `[[module]]` charters for watch, upload and status, with `upload` holding `capabilities = ["subprocess"]` and consumers set. It added a `[[boundary]]` running `lint-imports` and a layered `.importlinter` contract. The controller merged the plan's TOML block into the sandbox `growth.toml` and parsed it with growth-check's `parse_config`. It parsed cleanly: modules `watch` (consumers cli), `upload` (capabilities subprocess, consumers watch), `status` (consumers watch), and boundary `imports` = `lint-imports`. Not checked: a real `growth-check check` might warn `module-capability`, because the plan puts the ssh transport in `cli` while `upload` holds `subprocess`. The `cli` and `scan` charter lines appear only in prose.

## The boundary document (verbatim)

# Upload boundaries

This plan adds a `watch` command, an SSH `upload` step with retry, and a status file for a tray icon. It gives each rule and each piece of state one owner. Apply it with the File Structure step of the implementation plan.

Today `cli` is a stub (`main()` returns 0) and `scan.find.new_photos(folder)` returns `[]`. The README says about 450 lines, but the code is far smaller, so every module below starts nearly empty. The `owns` lines are proposals for the owner to confirm.

## Ownership

| Rule or state | Owner | Who writes it | How others read it |
| --- | --- | --- | --- |
| What counts as a photo, and what is new since the last scan | `scan` (existing) | `scan` only | `new_photos(folder)` returns the list |
| When to poll, and the order scan, upload, status | `watch` | `watch` only | `watch.run_once(...)` and `watch.run_forever(...)` |
| How a file is sent over SSH, the retry count and backoff, and which errors are retryable | `upload` | `upload` only | `upload.send(photo, target, transport)` returns an `UploadResult` (sent, or failed with reason and attempts) |
| Status file path, JSON schema, atomic replace | `status` | `status` only | `status.read(path)` for tools and tests; the tray icon reads the file |
| Command-line flags and exit codes | `cli` (existing) | `cli` only | process interface |

Invariants:

- A photo is marked as seen only after `upload` reports it sent. A failed photo stays new, so the next pass retries it. `scan` owns the "seen" record, so `watch` must call a `scan` operation to mark sent photos. `watch` never edits the record itself.
- Retry lives only in `upload`. `watch` does not loop on a failed photo within one pass.
- The status file is replaced atomically (write a temp file in the same directory, `chmod` it to 0644, then `os.replace`). The tray reader never sees a partial file. `tempfile` creates files at 0600, so the chmod is required if the tray runs as another uid.
- The status schema carries a `version` field so the tray can ignore a newer file it does not understand.

## Dependencies

Each edge reads `consumer -> contract it calls`:

- `cli -> watch.run_once / watch.run_forever`
- `cli -> scan.new_photos` (existing `scan` command, unchanged)
- `watch -> scan.new_photos`, `scan.mark_seen`
- `watch -> upload.send`
- `watch -> status.write`
- `upload -> Transport` (a protocol defined by `upload`: `copy(local_path, remote_target)`)

The real SSH `Transport` runs `ssh` or `scp` through `subprocess`. `cli` builds it and passes it to `watch`, which passes it to `upload`. Tests pass a fake.

Checks for the three risks:

- No cycles. `scan`, `upload` and `status` import nothing from each other or from `watch` and `cli`. Only `watch` combines them.
- No writes that bypass an owner. Only `status` touches the status file. Only `scan` touches the seen record. Only `upload` runs `ssh`.
- No duplicated rules. Retry policy exists once, in `upload`. State names such as `idle`, `uploading` and `error` are defined once, in `status`. `watch` passes them in and does not redefine them.

## Consumer compatibility

| Entry point | What callers rely on | Change |
| --- | --- | --- |
| `photo-sync scan <folder>` | Lists new photos and exits 0. Does not upload and does not write a status file. | None. It must keep working with no SSH settings. |
| `scan.new_photos(folder)` | Returns a list of new photos. | Unchanged. `mark_seen` is added beside it. |
| `photo-sync watch <folder> --target <ssh-target> --status-file <path>` | New. Exit 0 on a clean stop (Ctrl-C), nonzero on bad arguments. | Added. |
| Status file | New. Written at start, after each pass, and on each failure. | Added. No older data exists. |

Calling `new_photos` and then `mark_seen` is a compatibility point: `scan` must keep treating a photo as new until `mark_seen` is called for it, which is the same as today because nothing marks anything.

Migration order, so each step leaves callers working:

1. Add `status` and its tests. Nothing calls it yet.
2. Add `upload` and its tests with a fake transport.
3. Add `scan.mark_seen` and its test. The `scan` command is unchanged.
4. Add `watch` with fakes for scan, upload and status.
5. Add the `watch` command in `cli`, wire the real SSH transport, then add the import contract and boundary command.

The `scan` command needs no other callers changed. No programmatic caller beyond the tray icon reading the status file is added, so `design-programmatic-interfaces` is not needed. The status file schema is the one public contract and is covered by the test below.

## Charters and import contract

Add these to `growth.toml`. The existing `cli` and `scan` charters stay, and `cli` gains the `consumers` line shown only if the owner wants it recorded.

```toml
[[module]]
name = "watch"
paths = ["src/photo_sync/watch/**"]
budget_lines = 300
reason = "Runs scan, upload and status in order, once or on a poll."
owns = "Poll timing and the order of one pass"
consumers = ["cli"]

[[module]]
name = "upload"
paths = ["src/photo_sync/upload/**"]
budget_lines = 300
reason = "Sends one photo over SSH with bounded retry."
owns = "Retry count, backoff and which transfer errors are retryable"
capabilities = ["subprocess"]
consumers = ["watch"]

[[module]]
name = "status"
paths = ["src/photo_sync/status/**"]
budget_lines = 150
reason = "Writes and reads the tray status file."
owns = "Status file path, schema and atomic replace"
consumers = ["watch"]

[[boundary]]
name = "imports"
command = ["lint-imports"]
```

The `upload` module holds the `subprocess` capability, because the `ssh` call lives in its real transport. The status file is a plain file write and needs no listed capability. `scan` keeps its existing charter and gains `consumers = ["watch", "cli"]` and `owns = "What counts as a photo and what is new since the last scan"`.

Add `.importlinter` at the repo root. It lets only `cli` and `watch` combine the lower modules:

```ini
[importlinter]
root_package = photo_sync

[importlinter:contract:layers]
name = cli calls watch; scan, upload and status stay independent
type = layers
layers =
    photo_sync.cli
    photo_sync.watch
    photo_sync.scan | photo_sync.upload | photo_sync.status
```

The `cli` module imports `upload` only to build the real transport. That is allowed because `cli` is above `watch` and `upload` in the layers. `import-linter` is a dev-only tool, so the runtime stays standard library only.

## Test evidence

Run these with the repo's test runner. The repo has no `tests/` directory yet, so the first test file creates it.

| Owner | Test through its public operation | Expected outcome |
| --- | --- | --- |
| `upload` | `send(photo, target, fake_transport)` where the fake fails twice, then succeeds | Result is sent with 3 attempts. The sleep function is injected so the test is instant. |
| `upload` | Fake fails every time | Result is failed with the last reason and the maximum attempts. It does not raise. |
| `upload` | Fake raises a non-retryable error (such as a missing local file) | One attempt, then failed. |
| `status` | `write` then `read` in a temp directory | Round trip is equal, `version` is present, and no temp file is left behind. |
| `status` | `write` when the target file already exists | The old file is replaced whole, and the mode is 0644. |
| `scan` | `new_photos`, `mark_seen` on one photo, `new_photos` again | The marked photo is gone and the others remain. |
| `watch` | `run_once` with fake scan returning 2 photos and fake upload that fails the second | Only the first is marked seen. Status ends in `error` with the failed file named. The second is still new on the next pass. |
| `watch` | `run_once` with no new photos | No upload call, and status is `idle`. |
| `cli` | `photo-sync scan <folder>` after the change | Same output and exit 0 as before. No status file is created. |
| wiring | One integration test runs `watch` with a real temp folder, a fake transport and a real status file | The status file on disk matches the schema after the pass. |

A boundary test runs `lint-imports` and must pass. It must fail if `upload` imports `status`, which proves the contract bites.

## Handoff

The implementer gets this plan, the charters, the `.importlinter` contract, the dependency edges, the migration order and the tests above. Use `work-within-a-module` while implementing, and load `writing-python:writing-python` and `superpowers:test-driven-development` for the code. The `status` and `upload` modules can be built in parallel because they share no edge.

Open question for the owner: confirm that `scan` should own the seen record and the new `mark_seen` operation. The alternative is a separate small `ledger` module, which is worth it only if more than one module will later need the record.
