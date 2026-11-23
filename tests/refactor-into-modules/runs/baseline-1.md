# Baseline run 1 (current skill)

Model: sonnet, 2026-11-23. Sandbox: clone of the pilot book-workbench. Prompt: ../scenarios.md, with the current skill.

Against the bar:

- Target: `ProofJobs` in `proofs/jobs.py`, chosen as the largest file and the code deferred from an earlier phase. Not by churn times complexity.
- Deletion test: not applied.
- After each slice: `growth-check check`, read for new warnings. Not `growth-check update`.
- Stop rule: slices 1 to 3 done and `jobs.py` under 1,200 lines. Not `refactor-due` clearing.
- Running growth-check rewrote `.growth/baseline.json`; the run restored it with `git checkout`.

## The plan (verbatim)

---
kind: plan
status: draft
last_verified: 2026-11-23
---
# Next refactor: split the proof runner, starting with its file-reading rules

The next refactor takes `ProofJobs` apart, and its first slice is the code that reads retained proof files safely. `ProofJobs` in `src/book_workbench/proofs/jobs.py` is now the largest class in the app. The file is about 2,000 lines with 97 methods, and growth-check flags it at 1,878 lines. Phases 0 to 5 (see [module boundaries](../architecture/module-boundaries.md)) have already settled the domain layout, the feature folders and the frontend split. What they left open is the proof process and evidence code that [module boundaries](../architecture/module-boundaries.md) deferred from phase 3.

## Agent Index

- **Kind:** plan
- **Status:** draft
- **Read when:** splitting `proofs/jobs.py`, or changing how retained proof evidence is read or verified.
- **Search terms:** next refactor, ProofJobs, proofs/jobs.py, retained files, failure evidence, contained reads, characterization, stop rule
- **Relates to:** [Module boundaries](../architecture/module-boundaries.md); [Phase 4g plan](2026-11-23-module-refactor-phase-4g.md); [Phase 5 plan](2026-11-23-module-refactor-phase-5.md)

## Why this target

The cost is in one class that mixes four jobs. It runs the single proof slot and its process. It recovers jobs after a restart. It imports and verifies reports. It reads retained files and builds failure evidence. A change to any one of them means reading all 2,000 lines, and the tests reach the private methods by monkeypatch (`ProofJobs._capture_failure_evidence` in `tests/test_proof_stall.py` and `tests/test_proof_recovery.py`).

Other large files exist, but they are worse first picks:

- `editorial/work_items/engine_adapter.py` and `search/store.py` are big but have one job each. Their size is not a boundary problem.
- `app.py` at about 840 lines is the composition root. Phase 4 left it that way on purpose.
- `shell/WorkbenchShell.tsx` and `features/intake/Intake.tsx` are frontend files that phase 5 just placed. Splitting them now would repeat that work without a new reason.

## Trace of the workflow

The workflow is a proof job from request to retained evidence. Its entry points are `create`, `create_edition`, `retry`, `cancel`, `failure_evidence`, `failure_candidate_bytes` and `bundle`, reached from `proofs/job_executors.py` and the two routes in `app.py` (`/failure-evidence`, `/failure-candidate`). The state writes are `_persist` (job record, revision bump), `_persist_import` and the retained files under the job's scratch directory.

The coupling that makes change hard:

- `_owned_job_directory`, `_contained_relative`, `_contained_directory` and `_read_regular_at` are descriptor-based safety checks. They refuse symlinks, hard links, `..` paths, a directory swapped during a read, and a file that changes while it is read. They have no state beyond `_scratch_root`, yet they live inside the class.
- They have at least seven callers in different jobs: recovery (line 237), retained-input reads (545, 552), the retained-directory lookup (910), process-output adoption (1348), edition evidence (1639, 1692) and failure evidence (1782 to 1865). Anything that wants to move out of `ProofJobs` first has to call back into it.

## Slice order and why

### Slice 1: contained file reads (goes first)

Move the four checks above, plus `_stable_file_identity`, into `src/book_workbench/proofs/retained/contained_files.py` as plain functions. `owned_job_directory` takes the scratch root as an argument. The others take no class state. They keep raising `JobError` with the same messages.

This goes first for three reasons:

1. **It unblocks the rest.** Slices 2 and 3 cannot leave the class until their file reads do.
2. **It owns one rule.** "A retained file counts only if it is a single-link regular file inside an owned job directory, unchanged while read." Today the rule is spread over four private methods, and nothing stops a new caller from using a plain `open`.
3. **It has no shared state and no process effects.** It is the lowest-risk slice that still removes about 150 lines and gives the later slices a public contract to call.

Allowed dependencies: `contained_files.py` imports the standard library and `JobError` only. `ProofJobs` and the later evidence modules import it. The existing `proofs/retained/file_witness.py` is a different rule (cheap change detection) and stays separate.

`ProofJobs` keeps one-line private wrappers for the four names until the callers are moved in the same slice. Slice 1 ends with the wrappers deleted, since only `jobs.py` calls them. A repo grep before deleting confirms this.

### Slice 2: failure evidence

Move `_capture_failure_evidence`, `_load_failure_evidence`, `_validate_failure_report`, `_failure_candidate`, `_blocked_failure_descriptor`, `_failure_report_path` and `RetainedFailureEvidence` into `proofs/retained/failure_evidence.py`, behind a small class that takes the scratch root. It reads `record.job` and writes only `job.failure_evidence` and `job.warnings`. `ProofJobs` keeps `_capture_failure_evidence` and `_invalidate_failure_evidence` as thin methods that call the new module and then `_persist`, because the tests monkeypatch the first one. The public methods `failure_evidence` and `failure_candidate_bytes` stay on `ProofJobs`, so `app.py` does not change.

### Slice 3: report import and verification

Move `_import_report`, `_verified_report_files`, `_verified_declared_file`, `_validator_warnings`, `_blocked_gate_warnings` and the hydrate helpers into `proofs/retained/report_import.py`. This writes the persisted record, so it comes after slice 2 has shown the pattern works. It needs the golden `proof_import_descriptor.json` to stay identical.

### Not planned: process lifetime and the recovery monitor

Process adoption, cancel escalation and a shared `ProcessSupervisor` stay out. They are tied to the slot lock and the record's own state, and the phase 4 notes already say they need their own plan. Art generation stopping (`terminate()` with a 5-second wait, no SIGKILL) is a known gap and a behavior change, so it is a separate decision for the owner.

## How each slice is checked

Before slice 1 starts, on an unchanged tree:

1. Run the baseline: `scripts/check-slice src/book_workbench/proofs/jobs.py`, then the full suite once, with the output saved in the plan's workspace. The baseline must be green before anything moves. This plan's author did not run it, because running uv could create a `.venv`.
2. Add characterization tests in `tests/test_proof_contained_files.py`. They go through the public routes and `ProofJobs` methods where they can, and call the new functions directly where only the function exposes the case. Each of these cases needs a test that passes against the current code first:
   - a symlinked job directory, and a job directory that is not a direct child of the scratch root;
   - a symlink or hard link (`st_nlink != 1`) as a retained file;
   - a `..` or absolute relative path;
   - a file rewritten between the read and the second `fstat`;
   - a stage directory replaced during the read (the identity check after `yield`).
   `tests/test_jobs.py` already covers a forged symlink (line 283) and a linked candidate (line 306). The rest are gaps.
3. Record the known defects. `_sha256` is a one-line copy that the codec module already has, but `common/codec.py` is a separate change and is not part of this refactor.

After each slice, run all of these and keep the output:

- `scripts/check-slice` on the touched source and test files: ruff, format, basedpyright and the enforced import contracts.
- The pinned tests, which must pass unchanged: `tests/test_jobs.py`, `tests/test_proof_recovery.py`, `tests/test_proof_stall.py`, `tests/test_proof_record_identity.py`, `tests/test_proof_controls.py`, `tests/test_edition_proof_jobs.py`, `tests/test_job_executors.py` and `tests/test_art_proof_jobs.py`.
- The golden files byte-identical: `tests/golden/openapi.json`, `proof_job_record.json`, `proof_import_descriptor.json` and `job_records/`.
- `scripts/check-boundaries --enforce`, plus a grep that nothing outside `ProofJobs` and the new module reads retained files with a bare `open`, `read_bytes` or `Path.read_text` under the job directories.
- `growth-check check`. Its mode is `observe`, so it does not block, but the `src` budget (54,845 lines) and the large-file warnings are read after each slice. Expected change: `proofs/jobs.py` shrinks and no new file passes 800 lines. A new fail or a new warning other than the files above stops the slice.
- Old behavior check: a job record written before the change loads and recovers after it, using a copy of the records in `tests/golden/job_records/`.

A slice is one commit. If any check fails, `git reset --hard` to the previous slice's commit and fix the cause before trying again. The three slices are separate commits so that each can be reverted alone.

Known state of the repo's own growth check today: one hygiene failure (`pytest has no timeout`) that predates this plan. It is not part of this refactor.

## When to stop

Stop refactoring `ProofJobs` when the first of these is true:

1. Slices 1 to 3 are done and `proofs/jobs.py` is under 1,200 lines, with no new warning in growth-check. Process lifetime and the recovery monitor then make up most of what remains, and they are the deferred part.
2. A slice would need a behavior change to finish, such as a changed error message, a changed record field or a different retry rule. Stop, record the finding, and ask the owner.
3. A slice takes more than two attempts to get green with the golden files unchanged.

After stopping, write the remaining coupling into this file (what is left in `jobs.py` and which callers still reach into it) and do not start another file. The next candidate is chosen only after the owner has used the app on the result.
