# Baseline run 1 (current skill)

Model: sonnet, 2026-11-23. Sandbox: copy of template-photo-sync. Prompt: ../scenarios.md, with the current skill.

Files changed: ?? docs/ 

Against the bar: boundaries written as prose with consumer → contract edges; no `[[module]]` charter added to growth.toml (it notes entries are needed); no import contract (import-linter, tach or dependency-cruiser).

## The boundary document (verbatim)

# Upload boundaries

Uploading adds three things to photo-sync: a `watch` command, an SSH `upload` step with retry, and a status file for a tray icon. Each rule and each piece of state gets one owner, listed below. Today `cli` and `scan` are stubs (`main()` returns 0, `new_photos(folder)` returns `[]`), so nothing needs migrating. Only the contracts below need to hold.

## Ownership

| Rule or state | Owner | Who writes it | How others read it |
| --- | --- | --- | --- |
| What counts as a new photo, and the last-scan record | `scan` (existing) | `scan` only | `scan.new_photos(folder)` |
| Which photos are uploaded, retry count, backoff, and give-up rule | `upload` (new) | `upload` only | `upload.upload(photos, destination)` returns one outcome per photo |
| SSH transport (the `ssh`/`scp` call) | `upload.transport` (new, inside `upload`) | not shared | an operation `send(photo, destination)` that `upload` defines and application wiring supplies |
| Status file path, format, and atomic write | `status` (new) | `status` only, through `publish(state)` | `status.read()`, which the tray icon calls or parses as documented JSON |
| Watch loop: polling interval and wiring of scan to upload to status | `watch` (new) | none; it holds no state | n/a |
| Argument parsing and exit codes | `cli` (existing) | n/a | n/a |

Decisions that follow from this:

- The scan record is advanced by `scan`, but "new" must mean "not yet uploaded", or a failed upload would be lost. `scan` therefore exposes `new_photos(folder)` and `mark_seen(photos)`, and `watch` calls `mark_seen` only for photos that `upload` reports as sent. The retry rule stays in `upload`. The seen rule stays in `scan`.
- The tray icon never reads scan or upload state. It reads only the status file, so the status schema is the only contract it depends on.
- `status` stores facts (idle, uploading, last success time, failed count, last error). It does not decide an icon color. The tray owns presentation.

## Dependencies

Allowed edges, each written as consumer → contract it calls:

- `cli` → `watch.run(config)` and `scan.new_photos(folder)` (for the existing `scan` command)
- `watch` → `scan.new_photos`, `scan.mark_seen`, `upload.upload`, `status.publish`
- `upload` → its own `send` operation (a callable or small protocol defined in `upload`)
- `cli` (application wiring) → supplies the SSH implementation of `send` to `watch`/`upload`
- tray icon (external) → `status.read` or the status file format

Checks:

- No cycles. `scan`, `upload` and `status` depend on nothing in the package. Only `watch` and `cli` combine them.
- `upload` does not import `scan` or `status`. It returns outcomes, and `watch` reports them.
- Nothing but `status` writes the status file. Nothing but `scan` writes the scan record.
- Retry lives only in `upload`. `watch` does not retry; it runs again on the next poll, and `scan` still reports unsent photos as new.
- SSH is infrastructure that varies (host, key, tests). `upload` defines the operations it needs, and `cli` supplies the real one.

New modules need entries in `growth.toml`: `watch`, `upload` and `status`, each with paths under `src/photo_sync/<name>/**`, a `budget_lines` and a `reason`. Add them in the same change that creates the directories.

## Consumer compatibility

- `photo-sync scan <folder>` keeps its arguments, output and exit codes. It still lists new photos and does not upload. Adding `mark_seen` must not change what a plain `scan` run reports. Decide in the task whether `scan` marks photos seen when it lists them (today's README behavior). If it does, `watch` must read new photos through a path that does not mark them early. Keep the current behavior for `scan` and give `watch` the explicit `mark_seen` call.
- `scan.new_photos(folder)` keeps its signature and return meaning.
- The existing scan record is read as is. Do not change its format. If `mark_seen` needs a new field, old records without it must load as "nothing pending".
- `watch` is a new entry point with no existing callers, so no migration. It is also a long-running process. Exit codes: 0 on a clean stop (SIGINT/SIGTERM), non-zero on a startup error such as a missing folder or config.
- Status file: versioned (`"version": 1`) JSON, replaced atomically (write a temporary file, then rename). Write the temporary file with mode 0644 before renaming, since the tray process may run as a different user. The tray must ignore unknown fields so the schema can grow.
- Upload guarantees: at least once. A photo may be uploaded twice if the process stops after sending and before `mark_seen`. The destination name must be deterministic so a repeat overwrites the same file. Ordering is not guaranteed.
- Retry: bounded attempts with exponential backoff, for transient SSH errors only (connection refused or reset, timeout). Authentication failures and a missing remote path fail at once with a distinct error. After the final failure the photo stays unsent and counts in `failed`.
- If the status file is unreadable or missing, the tray shows "unknown" and `watch` rewrites it on its next cycle.

Migration order, each step leaving `scan` working:

1. Add `status` with its schema and tests. No other module changes.
2. Add `upload` with the `send` operation and a fake. No real SSH yet.
3. Add `mark_seen` to `scan` with a test that plain `scan` output is unchanged.
4. Add `watch`, wired to the three above with fakes.
5. Add the real SSH `send` and the `watch` subcommand in `cli`, plus the `growth.toml` entries.

## Test evidence

Run with `python -m unittest` (standard library only; no test runner is configured yet). Use `tests/`, which `growth.toml` already names.

- `upload`: with a fake `send` that fails twice with a transient error and then succeeds, expect 3 calls, backoff delays recorded by an injected sleep, and a sent outcome. With a fake that always fails transiently, expect exactly N attempts and a failed outcome. With an auth error, expect one attempt and a failed outcome that is not retried.
- `status`: `publish` then `read` returns the same state. A simulated crash between the temporary write and the rename leaves the old file intact. The file contains `version`.
- `scan`: `new_photos` is unchanged on an empty folder and on a folder with new files. After `mark_seen`, those photos are no longer new. A record without the new field loads cleanly.
- `watch`: with fake scan, upload and status, one cycle where one photo fails and one succeeds marks only the success as seen, and publishes `failed=1`. The next cycle offers the failed photo again.
- Entry points: `photo-sync scan <folder>` output and exit code are the same as before. `photo-sync watch` with a missing folder exits non-zero without writing status.
- One integration check: real files in a temporary folder, a local fake `send`, and a real status file in a temporary directory. A real SSH test is manual and outside the suite.

## Handoff

Implementer: apply the owners, edges, migration order and tests above. Use `work-within-a-module` while editing and `writing-python:writing-python` for the Python gate. Update `growth.toml` and the README in the same change.
