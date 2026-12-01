# Evidence-Guided Writing Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make standalone `edit-for-readability` run the prose checker itself. Bind the editor's evidence, the protected regions and the final verification to the exact source bytes. Final flags must never start a rewrite loop.

**Architecture:** This plan adds `prepare` and `verify` subcommands to the existing checker, `check_prose.py`, backed by one new module, `prose_session.py`. `prepare` snapshots the source, turns docgraph's frozen line ranges into a byte contract, scans, and writes a brief for the editor. `verify` maps the protected bytes and linked headings into the edited candidate and runs the existing `compare`. It checks that the live file still matches the snapshot, and copies the candidate onto the live file only on a pass with `--apply`. The skill calls these commands and holds no checker logic of its own.

**Tech Stack:**

- Python 3.13, with Markdown-it-py as the only third-party dependency
- uv, pytest, ruff and basedpyright from the agent-plugins checkout
- the docgraph CLI, for `docgraph writing frozen-regions`
- git

**Spec:** [/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/11-evidence-guided-writing.md](../specs/growth-and-agent-runs/11-evidence-guided-writing.md), with the shared rules in [/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/README.md](../specs/growth-and-agent-runs/README.md) and the pattern in [/mnt/work/projects/agentic-building/references/checking-writing.md](../../../references/checking-writing.md).

## Global Constraints

- **Worktree:** `/mnt/work/projects/agent-plugins/.worktrees/writing-checker`, branch `writing-checker`. All paths below are relative to it. `S` is `marketplace/plugins/writing-docs/skills/write-readably/scripts`. `T` is `marketplace/plugins/writing-docs/tests`.
- **Not allowed:** merging to `master`, pushing, releasing or rolling out. Do not edit the live OCR docs. Do not touch the staged files in the primary checkout at `/mnt/work/projects/agent-plugins`.
- **Scratch:** use only `/mnt/scratch/writing-checker/`. Delete scratch files only by absolute path.
- **pytest:** always pass `--basetemp /mnt/scratch/pytest-lanes/writing-checker/<task>`, with a different `<task>` for each run that can overlap another.
- **Permissions:** session folders are `0755` and session files are `0644`. Any temporary file must be given its final mode before its rename. See `/mnt/work/projects/shared-devtools/docs/process/shared-file-permissions.md`.
- **Exit codes:** keep the checker's codes. 0 means pass. 1 means a completed check that did not pass. 2 means unavailable or a usage error.
- **Advisory only:** no readability flag changes an exit code. Only `pass`, `mismatch`, `indeterminate` and `source-changed` in `verify` do.
- **No rewrite loop:** `verify` never writes to the candidate and never calls an editor. The skill must say that final flags never start a second editing pass.
- **One source of truth:** the session logic lives only in `S`. `edit-for-readability` calls `check_prose.py` there. The workflow text lives only in `write-readably/references/checker-workflow.md`.
- **Gate:** run the writing-python gate on every touched Python file: `uv run ruff format --check`, `uv run ruff check` and `uv run basedpyright`. Run `make gate` before the final task's report.

## Review Focus

1. **CRLF line endings, or a last line with no newline,** in a frozen range must still give exact byte intervals. Task 1 tests both.
2. **Protected bytes that appear more often after the edit** must never give a false `pass`. When the editor copies a protected plain-prose sentence into another paragraph, the count changes and the result is `indeterminate`. A newly added code fence adds a protected key, so `compare` gives `mismatch`. Task 3 tests both.
3. **The live file changing between `verify` and the copy** must stop the copy. Task 3 tests that `transfer` checks the digest again immediately before the rename.
4. **A reused session folder** must be refused, so old evidence can't mix with new. Task 2 tests it.
5. **A docgraph regions file for a different document** must be refused. Task 1 tests it.

---

### Task 1: Byte contract from docgraph regions

**Files:**
- Create: `S/prose_session.py`
- Modify: `S/prose_anchors.py` (add a public `heading_slugs`)
- Test: `T/test_prose_session.py`

**Interfaces:**
- Produces:
  - `@dataclass(frozen=True) class FrozenLines: key: str; line_start: int; line_end: int`
  - `parse_protect_lines(value: str) -> FrozenLines` reads `START:END:KEY`, such as `1:3:superpowers:header`. The skill uses it for Superpowers headings, plan headers, blockquotes, checkbox lines and project freezes, which docgraph does not report. Raises `ValueError` on a bad value.
  - `load_docgraph_regions(data: dict[str, object], document: Path) -> tuple[FrozenLines, ...]`. The key is `f"{kind}:{slug}"`, or `f"{kind}:{line_start}"` when `slug` is null. A repeated key gets `#2`, `#3` and so on. Raises `ValueError` when `data["file"]` does not name `document`, checked by resolved path or by the path relative to `data["repo"]`.
  - `line_span(source: bytes, line_start: int, line_end: int) -> tuple[int, int]`. Lines are 1-based and inclusive. The result is a half-open byte interval that includes the line endings. Raises `ValueError` when the range is out of bounds.
  - `heading_slugs(source: bytes) -> dict[str, int]` in `prose_anchors.py`. It returns `_headings(_tokens(source))`.
  - `build_contract(source: bytes, frozen: tuple[FrozenLines, ...], anchors: AnchorCoverage, editable_lines: tuple[int, int] | None) -> dict[str, object]`. It returns the schema 1 contract that `check_prose._contract` reads: `schema`, `source_sha256`, `regions` as `{key, start, end}`, `anchor_lines`, `anchor_issues`, and `editable` when given. Raises `ValueError` when the editable range overlaps a frozen region, when two regions share a key, or when two regions overlap. Docgraph's regions and `--protect-lines` regions are checked together.

- [ ] **Step 1: Write the failing tests**

  - `test_line_span_includes_crlf_endings`: for `b"a\r\nb\r\nc"`, `line_span(src, 2, 2) == (3, 6)`.
  - `test_line_span_last_line_without_newline`: `line_span(b"a\nb", 2, 2) == (2, 3)`.
  - `test_line_span_rejects_out_of_range`: `line_span(b"a\n", 1, 3)` raises `ValueError`.
  - `test_docgraph_keys_are_unique`: two `frontmatter` regions with null slugs at lines 1 and 9 give keys `frontmatter:1` and `frontmatter:9`. Two `required-heading` regions with slug `goal` give `required-heading:goal` and `required-heading:goal#2`.
  - `test_docgraph_regions_for_other_file_are_refused`: `data["file"] == "other.md"` raises `ValueError`.
  - `test_contract_is_accepted_by_scan`: write `build_contract(...)` to a file, then `report("scan", doc, "--contract", path)` exits 0 and its `anchor_lines` equal the contract's.
  - `test_protect_lines_parses_key_with_colons`: `parse_protect_lines("4:6:superpowers:goal") == FrozenLines("superpowers:goal", 4, 6)`. `parse_protect_lines("4:goal")` raises `ValueError`.
  - `test_duplicate_or_overlapping_regions_are_refused`: a `--protect-lines` key equal to a docgraph key raises `ValueError`, and so do two regions covering line 4.
  - `test_editable_overlapping_frozen_is_refused`: editable lines `(1, 3)` with frontmatter on lines 1–2 raises `ValueError`.

- [ ] **Step 2: Run the tests and see them fail**

  Run: `uv run pytest T/test_prose_session.py --basetemp /mnt/scratch/pytest-lanes/writing-checker/t1 -q`
  Expected: FAIL with `ModuleNotFoundError: prose_session`.

- [ ] **Step 3: Implement the interfaces above.** Count line boundaries with `bytes.splitlines(keepends=True)`, so `\r\n` stays one ending.

- [ ] **Step 4: Run the tests and see them pass,** with the same command. Expected: all pass.

- [ ] **Step 5: Run the gate on `S/prose_session.py`, `S/prose_anchors.py` and the test file, then commit**

```bash
git add S/prose_session.py S/prose_anchors.py T/test_prose_session.py
git commit -m "writing-docs: build byte contracts from docgraph frozen regions"
```

### Task 2: `prepare` writes a session and a brief

**Files:**
- Create: `S/prose_report.py` (the scan JSON assembly, moved out of `check_prose.main`)
- Modify: `S/check_prose.py` (call `prose_report.scan_document`), `S/prose_session.py`
- Test: `T/test_prose_session.py`, `T/fixtures/scan-golden.json`, `T/fixtures/scan-golden.txt`, `T/fixtures/scan-golden.md`

**Interfaces:**
- Consumes: Task 1's `FrozenLines`, `load_docgraph_regions`, `build_contract` and `heading_slugs`.
- Produces:
  - `@dataclass(frozen=True) class ScanResult: evidence: ScanReport; groups: tuple[ReferenceGroup, ...]; git_references: tuple[GitReference, ...]; contract: ScopeContract; data: dict[str, object]` in `prose_report.py`. `data` is exactly the dict that `scan --format json` prints today. `main` renders text and Markdown from the other fields through `_scan_text`.
  - `scan_document(file: Path, source: bytes, contract: Path | None, *, repo: Path | None, reference_sources: tuple[Path, ...], git_repo: Path | None, links: GitLinks, profile: Path | None, definition_sources: tuple[Path, ...]) -> ScanResult` in `prose_report.py`.
  - `@dataclass(frozen=True) class Session: directory: Path; source: Path; source_sha256: str; snapshot: Path; contract: Path; scan: Path; brief: Path; candidate: Path`
  - `prepare(source: Path, directory: Path, *, repo: Path | None, reference_sources: tuple[Path, ...], frozen_regions: Path | None, protect_lines: tuple[FrozenLines, ...], editable_lines: tuple[int, int] | None, git_repo: Path | None, links: GitLinks, profile: Path | None, definition_sources: tuple[Path, ...]) -> Session`
  - `render_brief(scan: dict[str, object], contract: dict[str, object], source: Path) -> str`
- Session files: `manifest.json` holds `schema: 1`, the absolute `source`, `source_sha256`, `mode` (`limited` or `whole`), and the absolute `repo` and `reference_sources` or null. `verify` reads them from here, so the inbound-link recheck uses the same inputs as `prepare`. The others are `source.snapshot`, `contract.json`, `scan.json`, `brief.md`, and `candidate` with the source's suffix.

- [ ] **Step 1: Write the failing tests**

  - `test_scan_output_unchanged_by_refactor`: before moving any code, save the `scan` output for one fixture document that has every finding kind, in all three formats: `T/fixtures/scan-golden.json`, `scan-golden.txt` and `scan-golden.md`. After the move, each output must equal its file.
  - `test_prepare_writes_bound_session`: every session file exists. `source.snapshot` and `candidate` equal the source bytes. `contract.json["source_sha256"]` equals `manifest.json["source_sha256"]`. Folder mode is `0o755` and file modes are `0o644`.
  - `test_prepare_refuses_nonempty_directory`: a folder holding one file raises `ValueError`.
  - `test_prepare_refuses_source_change_during_anchor_scan`: monkeypatch `resolve_anchors` to rewrite the source, then expect `ValueError` naming "changed".
  - `test_brief_separates_suggestions_from_questions`: a fixture with one defined reference, one unresolved reference and one long sentence. `brief.md` has the headings `## Protected`, `## Suggestions`, `## Verified links and definitions`, `## Questions for the author` and `## Leave unchanged`. The unresolved reference appears only under questions. The first line names the source SHA-256.

- [ ] **Step 2: Run the tests and see them fail.** Run: `uv run pytest T/test_prose_session.py --basetemp /mnt/scratch/pytest-lanes/writing-checker/t2 -q`. Expected: FAIL on the missing `prepare` and `prose_report`.

- [ ] **Step 3: Implement.** `prepare` reads the bytes once. It resolves anchors with `resolve_anchors` when `repo` is set and `resolve_document_anchors` otherwise, then reads the file again and refuses if the bytes differ. It builds the contract and scans with `scan_document`, then writes the files. Conflicting reference groups go under "Leave unchanged". Git references with a `replacement` go under verified links, showing the preview link text.

- [ ] **Step 4: Run the tests and see them pass.** Also run the existing `T/test_prose_checker.py` and `T/test_prose_workflow.py` with basetemp `t2b`. Expected: all pass.

- [ ] **Step 5: Run the gate, then commit**

```bash
git add S/prose_report.py S/check_prose.py S/prose_session.py T/test_prose_session.py T/fixtures/scan-golden.*
git commit -m "writing-docs: prepare a byte-bound editing session with an evidence brief"
```

### Task 3: `verify` maps the candidate and copies only on a pass

**Files:**
- Modify: `S/prose_session.py`
- Test: `T/test_prose_session.py`

**Interfaces:**
- Consumes: Task 2's `Session` and its files, and `prose_integrity.compare` with `prose_scope.extract_scope`.
- Produces:
  - `map_candidate_contract(before: bytes, before_contract: dict[str, object], candidate: bytes) -> tuple[dict[str, object], tuple[str, ...]]`
  - `@dataclass(frozen=True) class Verification: status: Literal["pass", "mismatch", "indeterminate", "source-changed"]; integrity: dict[str, object] | None; issues: tuple[str, ...]; candidate_sha256: str; advisories: int | None; applied: bool`. `advisories` is None when the final scan failed.
  - `verify(directory: Path, *, apply: bool) -> Verification`
  - `transfer(target: Path, expected_sha256: str, data: bytes) -> None`

`map_candidate_contract` returns a contract that `check_prose._contract` accepts for the candidate, plus a list of issues. It follows this algorithm, because the tests alone don't fix it:

1. **Fields.** `schema` is 1. `source_sha256` is the candidate's own digest. `anchor_issues` is copied from the source contract. `regions` and `anchor_lines` come from the steps below, and `editable` from step 4.
2. **Regions in a limited edit.** With `editable` `[s, e]`, the candidate must start with `before[:s]` and end with `before[e:]`. Otherwise add `bytes outside the editable range changed`. Every frozen region lies outside `[s, e]`, so place it by position: unchanged before `s`, and shifted by `len(candidate) - len(before)` after `e`. The editable range becomes `[s, len(candidate) - (len(before) - e)]`.
3. **Regions in a whole edit.** Take the regions in order of `start`, with a cursor at 0. Find each region's exact bytes in the candidate at or after the cursor, and accept a match only at the start of a line. If found, record the new interval and move the cursor to its end. If not, leave the region out and add `protected region <key> not found`. If the region's bytes occur a different number of times in the candidate than in the source, add `protected region <key> has <n> copies, was <m>`.
4. **Linked headings.** The linked slugs are the keys of `heading_slugs(before)` whose line is in the source contract's `anchor_lines`. Map each slug to its line in `heading_slugs(candidate)`. A missing slug adds `linked heading #<slug> missing`.

`verify` runs these steps:

1. **Check the session.** The digest of `source.snapshot` must equal both `manifest.json["source_sha256"]` and `contract.json["source_sha256"]`. Otherwise `verify` raises `ValueError`, and the command exits 2.
2. **Check the live source.** If its digest differs from the snapshot's, the status is `source-changed`.
3. **Check inbound links.** When the manifest names a `repo`, resolve the anchors again from the live file with the manifest's `repo` and `reference_sources`. If the lines or issues differ from the contract, the status is `source-changed`, with `inbound links changed`. If the recheck cannot run, `verify` raises `ValueError`, and the command exits 2.
4. **Compare.** Map the candidate contract, write `candidate-contract.json`, and run `compare` on the two scopes.
5. **Set the status.** A changed source wins. Next comes `mismatch`, for a changed, removed or added region, a missing slug or a change outside the range. Then `indeterminate`, for a copy-count issue or an indeterminate comparison. Otherwise the status is `pass`.
6. **Final scan.** Scan the candidate with `repo=None` and the candidate contract, and write `final-scan.json`. `advisories` is the number of findings. A scan failure sets `advisories` to None and records the error. This step never changes the status.
7. **Copy.** With `apply` and a `pass`, call `transfer`. Two failures are possible.
   - If `transfer` refuses before `os.replace`, the status becomes `source-changed` and `applied` stays false.
   - If the read-back after `os.replace` fails, `applied` is true and the status is `mismatch` with the issue `live file differs after copy; restore it from source.snapshot`. The command exits 1.
8. **Record.** Write `verification.json` last, with `applied`.

`transfer` resolves a symlinked target and replaces the file it points to, so the link stays. It reads the target and refuses if its digest differs from `expected_sha256`. It then writes a temporary file in the same folder and gives it the target's mode. Immediately before `os.replace`, it checks the digest again. Afterwards it reads the target back and raises if the content differs from `data`. `verify` reports that case as above.

- [ ] **Step 1: Write the failing tests**
  - `test_prose_only_edit_passes`
  - `test_edited_frozen_region_is_mismatch`
  - `test_renamed_linked_heading_is_mismatch`: another file in a temporary git repo links `#install`, and the candidate renames the heading.
  - `test_source_changed_after_prepare_blocks_apply`: the status is `source-changed`, `applied` is false and the live bytes are unchanged.
  - `test_copied_frozen_bytes_are_indeterminate`: one prose sentence is protected with `--protect-lines`, and the editor copies it into another paragraph. Plain prose keeps the block structure the same, so only the copy-count rule fires.
  - `test_added_code_fence_is_mismatch`
  - `test_changed_superpowers_heading_is_mismatch`: protected with `--protect-lines`.
  - `test_damaged_snapshot_is_refused`: `verify` raises `ValueError` when `source.snapshot` no longer matches the manifest.
  - `test_verify_rechecks_links_from_manifest`: `prepare` ran with `repo`, another file then adds a link to a heading, and `verify` reports `source-changed`.
  - `test_refused_transfer_records_not_applied`: the live file changes between the check and the copy, and `verification.json` has `applied: false`.
  - `test_transfer_writes_through_symlink`
  - `test_limited_edit_outside_range_is_mismatch`
  - `test_apply_writes_candidate_and_keeps_mode`: the target starts at `0o640` and keeps it.
  - `test_transfer_refuses_when_live_changed`
  - `test_verify_never_changes_candidate`: the candidate's digest is the same before and after a `verify` that reports advisories.

- [ ] **Step 2: Run the tests and see them fail,** with basetemp `t3`.
- [ ] **Step 3: Implement the interfaces above.**
- [ ] **Step 4: Run the tests and see them pass,** with basetemp `t3`.
- [ ] **Step 5: Run the gate, then commit**

```bash
git add S/prose_session.py T/test_prose_session.py
git commit -m "writing-docs: verify an edited candidate against its source bytes"
```

### Task 4: Command-line `prepare` and `verify`

**Files:**
- Modify: `S/check_prose.py`
- Test: `T/test_prose_session.py`, using `T/prose_test_cli.py`'s `invoke` and `report`

**Interfaces:**
- Consumes: Tasks 2 and 3.
- Produces:
  - `check_prose.py prepare FILE --session DIR [--frozen-regions JSON] [--protect-lines START:END:KEY]... [--editable-lines START:END] [--repo R] [--reference-source P]... [--git-repo G] [--commit-url-template U] [--compare-url-template U] [--profile P] [--definition-source P]...` prints the `Session` paths as JSON and exits 0. It takes no `--contract` or `--format`, because it builds its own contract and always writes JSON.
  - `check_prose.py verify --session DIR [--apply] [--format text|json]` exits 0 for `pass` and 1 for any other status. It takes no `--repo`; it reads the manifest.
  - Both exit 2, as the other subcommands do, when Markdown-it-py is missing or the input is wrong.

- [ ] **Step 1: Write the failing tests**
  - `test_cli_prepare_then_verify_pass`
  - `test_cli_verify_mismatch_exits_1`
  - `test_cli_bad_editable_lines_exits_2`: `--editable-lines 5` with no colon.
  - `test_cli_apply_is_opt_in`: without `--apply`, the live file is unchanged even on a pass.
- [ ] **Step 2: Run the tests and see them fail,** with basetemp `t4`.
- [ ] **Step 3: Add both subparsers.** Give `prepare` exactly the options listed above. Split `_draft_arguments` so `prepare` gets the shared options without `--contract`.
- [ ] **Step 4: Run the tests and see them pass.** Then run the whole writing-docs suite: `uv run pytest marketplace/plugins/writing-docs/tests --basetemp /mnt/scratch/pytest-lanes/writing-checker/t4all -q`.
- [ ] **Step 5: Run the gate, then commit**

```bash
git add S/check_prose.py T/test_prose_session.py
git commit -m "writing-docs: add prepare and verify to the prose checker CLI"
```

### Task 5: Wire the session into `edit-for-readability`

**Files:**
- Modify: `marketplace/plugins/writing-docs/skills/edit-for-readability/SKILL.md`
- Modify: `marketplace/plugins/writing-docs/skills/write-readably/references/checker-workflow.md` (add a section headed "Clean up an existing document")
- Test: `T/test_skill.py`

**Interfaces:**
- Consumes: Task 4's commands.
- Produces: the skill steps, in this order:
  1. Resolve the target.
  2. Confirm the in-place rewrite.
  3. Prepare the evidence with `check_prose.py prepare`.
  4. Dispatch the editor on the session's `candidate`, with `brief.md` and the frozen contract.
  5. Run `check_prose.py verify`. Add `--apply` only for a confirmed file target.
  6. Deliver the result.

  A pasted-text or conversation-draft target uses the same session, without `--repo` and never with `--apply`. If the checker is unavailable (exit 2), the skill uses the existing read-only checks and says the checker did not run.

- [ ] **Step 1: Write the failing tests** in `T/test_skill.py`
  - `test_edit_skill_runs_prepare_and_verify`: `SKILL.md` contains `check_prose.py prepare` and `check_prose.py verify`.
  - `test_edit_skill_forbids_rewrite_loop`: `SKILL.md` contains "Final flags never start a second editing pass".
  - `test_edit_skill_links_one_workflow`: `SKILL.md` links `../write-readably/references/checker-workflow.md#clean-up-an-existing-document`, and does not contain `--before-contract`, so it can't copy the low-level workflow.
  - `test_workflow_section_exists`: `checker-workflow.md` has the heading `## Clean up an existing document`.
- [ ] **Step 2: Run the tests and see them fail,** with basetemp `t5`.
- [ ] **Step 3: Edit both files.** Keep the existing confirmation, fidelity and docgraph-authority text. Replace two passages that would bypass the session:
  - In Step 3, "apply its rewrite in place". The editor now rewrites the session's `candidate` only.
  - In Step 2, the paragraph that routes limited edits to `write-readably#append-only-and-limited-edits`. It becomes a link to the new workflow section, with `--editable-lines`.

  The skill passes the Superpowers structure from "Preserve every structural authority" as `--protect-lines`. Write the new prose to the readability rule, then run `writing-docs:edit-for-readability` on the changed sections, with its readability-editor pass.
- [ ] **Step 4: Run the tests and see them pass.** Then run `uv run pytest marketplace/plugins/writing-docs/tests --basetemp /mnt/scratch/pytest-lanes/writing-checker/t5all -q`.
- [ ] **Step 5: Commit**

```bash
git add marketplace/plugins/writing-docs/skills/edit-for-readability/SKILL.md marketplace/plugins/writing-docs/skills/write-readably/references/checker-workflow.md T/test_skill.py
git commit -m "writing-docs: run the prose checker inside edit-for-readability"
```

### Task 6: Measure with the OCR replay and the link cases

**Files:**
- Create: `docs/measurements/2026-11-23-edit-for-readability-checker.md`
- Scratch only: `/mnt/scratch/writing-checker/measure/`

**Interfaces:**
- Consumes: Task 4's commands. These inputs are read only:
  - `/mnt/scratch/pdomain-ocr-cli-prose-replay.TAQeYf/`
  - `/mnt/scratch/pdomain-ocr-readability-cleanup.iLM8NM/`
  - `/mnt/scratch/write-readably-link-trial.ewCJXXJD/`
- Produces: the measurement record, which copies every number it cites from those scratch files.

- [ ] **Step 1: Clone the OCR repo into scratch.** Clone pdomain-ocr-cli with `git clone --local` into `/mnt/scratch/writing-checker/measure/ocr`, at the commit whose `git status --porcelain=v1 -z` matches `status-before.bin`. Expected: `README.md` equals `README.before.md`, and `docs/architecture/cli-orchestration.md` equals `cli-orchestration.original.md`.
- [ ] **Step 2: Replay the orchestration guide in two sessions,** as the hand run did.
  1. **Links.** Run `link-commits` on the guide with `--git-repo` set to the clone and the GitHub commit URL template. Run `prepare` in whole mode, copy the preview over `candidate`, then `verify --apply`. Expected: `pass`, and the guide now equals `cli-orchestration.before.md`, which differs from the original only at lines 197 and 215.
  2. **Prose.** Run `prepare` with `--editable-lines 195:199`. Copy `cli-orchestration.md` from the old session over `candidate`, then `verify --apply`. Expected: `pass`, and `git -C ocr diff` matches both hunks of `cli-orchestration.patch`, at lines 192 and 212, apart from the patch labels.
- [ ] **Step 3: Replay the README** with `--editable-lines 20:31`, copying the old session's `README.md` over `candidate`. Expected: `pass`, and the diff matches `README.patch`'s one hunk at line 17.
- [ ] **Step 4: Replay both files in whole mode,** by running `prepare` without `--editable-lines` on each file's pre-prose state. Expected: `pass` for both, matching the old `whole` results in `verification.json`.
- [ ] **Step 5: Inject five faults** into fresh sessions of the README in the clone:
  1. Edit a frozen region.
  2. Rename a heading listed in the session's `anchor_lines`, which another file links to.
  3. Change the live file after `prepare`.
  4. Protect one prose sentence with `--protect-lines`, then copy it into another paragraph.
  5. Add a code fence.

  Expected: `mismatch`, `mismatch`, `source-changed`, `indeterminate` and `mismatch`, with the live file unchanged each time.
- [ ] **Step 6: Run `prepare` on the link-trial inputs.** The trial has 4 tasks: `materialization`, `revision`, `acceptance` and `review-base`. Each reader's folder holds one card per task, with 2 bare and 2 linked per reader. Use the bare cards in `/mnt/scratch/write-readably-link-trial.ewCJXXJD/reader-one/cards` and `reader-two/cards`, with the matching `evidence/archive-*.md` files as `--definition-source`. Also run it on `negative/unknown.md`, `negative/conflict.md` and `negative/cards/retired-link.md`, each with `negative/evidence/archive-a.md` as `--definition-source`. Expected:
  - Each bare `materialization`, `revision` and `acceptance` card's brief lists its evidence heading under "Verified links and definitions".
  - `negative/unknown.md`'s reference appears under "Questions for the author".
  - `negative/conflict.md`'s F7 appears under "Leave unchanged".
  - `negative/cards/retired-link.md`'s brief proposes no repair for its link to the missing `#acceptance-compliance-bridge` heading. Docgraph reported that link as dangling in the original trial. Record any coverage issue the scan reports.
  - The bare `review-base` card's hash gets no suggestion. Record this as the known gap.
- [ ] **Step 7: Run one reader check.** Rebuild the bare cards through `prepare`, the editor and `verify`. Then dispatch two fresh read-only readers on the 4 tasks, in reversed task order, as in the original trial: 8 reader answers. Record correct answers, routes and wrong turns next to the original counts: 8 of 8 correct, with 4 direct-link routes and 4 search routes.
- [ ] **Step 8: Write the measurement record** with `writing-docs:write-readably`. Record the commands, the expected and actual results, and the copied numbers from the replay summary. The replay covered 32 complete documents, 3 partial and 1 alias. Flags fell from 341 to 316. There were 21 links, and 14 strings stayed unresolved. Commit it.

```bash
git add docs/measurements/2026-11-23-edit-for-readability-checker.md
git commit -m "docs: measure edit-for-readability with the prose checker"
```

### Task 7: Gate, growth-check and report

**Files:**
- Scratch only: `/mnt/scratch/writing-checker/growth/`, and the report `/mnt/scratch/writing-checker/lane-c-build-report.md`

- [ ] **Step 1: Run `make gate`.** Then run `uv run ruff check S T`, `uv run basedpyright S` and the full writing-docs suite with basetemp `t7`. Expected: all pass.
- [ ] **Step 2: Initialise growth-check on the starting commit.** Run `git archive 0966144 | tar -x -C /mnt/scratch/writing-checker/growth/repo`, then `/mnt/work/projects/agent-plugins/.worktrees/growth-checks/marketplace/plugins/growth-checks/scripts/growth-check init --root /mnt/scratch/writing-checker/growth/repo --paths 'marketplace/plugins/writing-docs/**'`. Expected: exit 0, with `growth.toml` and `.growth/` written in the copy only.
- [ ] **Step 3: Check the changed code.** Replace the copy's `marketplace/plugins/writing-docs` with the one from `git archive HEAD`, then run `growth-check check --root /mnt/scratch/writing-checker/growth/repo`. Fix each new finding or explain it in the report. A fix goes through Tasks 1–4's gate and tests again.
- [ ] **Step 4: Write the report** for the owner. Include:
  - the commits;
  - the test and gate results;
  - the measurement numbers;
  - each growth-check finding and its outcome;
  - the staged duplicate plans and diagrams still in the primary checkout's index.

  Do not merge, push or release.
