# Component 11: evidence-guided writing

**Job:** give an editor of existing prose reproducible evidence, and prove afterwards that protected text survived the edit, without letting a prose flag act as a gate. The prose checker records findings before the edit, freezes the protected bytes, and verifies the final copy against the exact source bytes it started from. Readers, not flag counts, decide whether an edit helped.

**Plan:** [plan 11](../../plans/2026-11-23-evidence-guided-writing.md). **Plugin:** `writing-docs`, in `/mnt/work/projects/agent-plugins/marketplace/plugins/writing-docs/`, on branch `writing-checker` in `/mnt/work/projects/agent-plugins/.worktrees/writing-checker`. **Needs:** nothing from components 1–10. **Pattern:** [checking writing](../../../../references/checking-writing.md).

## What already exists

The checker was built and trialled in agent-plugins commit `75afb39`. Its command is `write-readably/scripts/check_prose.py`, with three subcommands:

| Subcommand | Result |
|---|---|
| `scan` | Advisory flags with source locations: long sentences, generic headings, bare plan IDs, unexplained references, and offline Git commit lookups. It also reports which headings other files link to. |
| `link-commits` | A preview of the document with verified commit links added. It changes nothing on disk. |
| `compare` | `pass`, `mismatch` or `indeterminate` for the protected bytes of two revisions, each bound to a contract holding its SHA-256. |

The `write-readably` skill runs it during authoring. Standalone `edit-for-readability` does not run it. The OCR cleanup proof ran the scan, the editor and the final comparison together through a one-off script, `/mnt/scratch/pdomain-ocr-readability-cleanup.iLM8NM/verify.py`. That script built each contract by hand. It turned docgraph's frozen line ranges into byte intervals and shifted the anchor lines after the edit. This component makes that work a supported part of the product.

## Evidence so far

- **The 12-excerpt pilot favoured the baseline** in both reader tallies. Fewer flags did not mean better understanding.
- **Links helped readers act.** In the focused link trial, two fresh readers answered all 8 tasks correctly. All 4 linked tasks went straight to the evidence; all 4 bare-reference tasks needed a search. The trial is in `/mnt/scratch/write-readably-link-trial.ewCJXXJD/summary.json`.
- **The OCR replay** covered pdomain-ocr-cli: 32 documents fully, 3 templates partly, and 1 symlink alias. ID and reference flags fell from 341 to 316. It proposed 21 Git links in two files, all reachable from local `origin/master`, and the README comparison went from `indeterminate` to `pass`. 14 Git-shaped strings stay unresolved. The replay is in `/mnt/scratch/pdomain-ocr-cli-prose-replay.TAQeYf/summary.json`.
- **The OCR cleanup** edited scratch copies of the README and the CLI orchestration guide. Both whole-document and limited-range comparisons passed, in `/mnt/scratch/pdomain-ocr-readability-cleanup.iLM8NM/verification.json`. The live OCR docs were not changed.

These scratch files are the only copies. Plan 11's measurement task copies the numbers it relies on into a committed measurement record in agent-plugins.

## How the shared evidence principles apply

This component follows the [design rules shared by every component](README.md#design-rules-that-apply-to-every-component), with one deliberate difference.

| Shared rule | How it applies to writing |
|---|---|
| 1. Every rule is a check | Only protected-byte integrity is a check. A `mismatch`, an `indeterminate` result or a changed source stops the transfer. Readability flags are evidence for the editor and are never pass or fail. |
| 5. Observe first | Readability flags stay advisory permanently. A flag can be promoted only on reader-task evidence that acting on it helps. The pilot showed flag counts alone do not. |
| 6. Proposals never act | Link previews and suggestions are proposals. The editor or author accepts them. |
| 8. The LLM never decides a pass | The editor rewrites. The checker decides whether protected bytes survived. |

The difference is rule 1. Code checks fail on a measure; prose checks fail only on lost protected content.

## Kept apart from the code gates

The checker belongs to the writing skills, not to `growth-checks` or `agent-runs`:

- No `growth-check` source, Stop hook or `just check` recipe runs it.
- It never fails `make test` or a repo's gate.
- Its authority is the readability standard and docgraph's frozen regions. The code gates' authority is `growth.toml` and the baseline.

Both sides share the same evidence habits: results bound to exact bytes, observe-only signals, proposals that never act, and a record of what was measured. They don't share code or configuration.

## What this component adds

`edit-for-readability` runs the checker itself, in three steps bound to one source revision.

1. **Prepare.** Read the source bytes once and record their SHA-256. Keep a snapshot. Build the contract. It holds three things: docgraph's frozen regions and the skill's own protected structure (such as Superpowers headings and checkbox lines) as byte intervals; the inbound-linked headings; and, for a limited edit, the editable range. Run the scan. Then write a brief for the editor that holds only supported suggestions: flags with their location and evidence, verified links, and known definitions. A reference with no known definition becomes a question for the author, never an instruction to explain it.
2. **Edit.** The editor rewrites a scratch candidate under the frozen contract, with the brief as input.
3. **Verify.** Check that the session's own files still match the recorded digest. Map the protected regions and linked headings into the candidate, by position for a limited edit and by exact bytes and heading slugs for a whole edit. Run the comparison. Confirm that the live source still matches the snapshot and that its inbound links have not changed. Run a final scan and record its flags as report-only. Copy the candidate onto the live file only after a `pass`, and only when the user asked for the file to be changed. The record says whether the copy happened.

**No rewrite loop.** Final flags never start a second editing pass, in the tool or in the skill. A failed verification leaves the live file untouched and reports the workflow as incomplete.

**One source of truth.** The session code lives beside the checker in `write-readably/scripts/`. `edit-for-readability` calls it there and doesn't copy it. The workflow text stays in `write-readably/references/checker-workflow.md`, and `edit-for-readability/SKILL.md` links to the section it needs.

## Measuring the effect

1. **Replay the OCR cleanup** through the new commands, in both limited and whole modes. The orchestration guide needs two sessions, as in the hand run: one adds the two Git links, at lines 197 and 215, and one edits the prose in lines 195–199. Every replay must verify as `pass`, and the diffs must match the hand-built patches.
2. **Injected faults** must fail. An edited frozen region, a renamed heading that another file links to, and an added code fence give `mismatch`. A source changed after prepare gives `source-changed`. A protected prose sentence copied into another paragraph gives `indeterminate`.
3. **Focused link cases.** The briefs for the bare link-trial cards must point to their evidence. The unknown reference must become a question, and the conflicting F7 must be left unchanged. The brief must not invent a fix for the bare review-base hash, which the checker still doesn't flag.
4. **One reader check.** Two fresh readers answer the 4 link-trial tasks from cards edited through the new flow, giving 8 answers. The result is recorded before anyone considers rollout.

## Not in this component

- Rollout, release, or a merge to `master`.
- Edits to the live OCR docs.
- Fixing the 14 unresolved Git-shaped strings, the corpus false positives, the 3 partly covered templates, or the optional NLP measures. These stay in the checker's backlog.
- The portable shell pattern. It follows the same evidence habits, and its source of truth stays in shared-devtools.
