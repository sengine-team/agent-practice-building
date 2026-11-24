# Lane C: the readability-editing skill now runs the prose checker

The build is done on branch `writing-checker` in `/mnt/work/projects/agent-plugins/.worktrees/writing-checker`, in 20 commits from `69d3772` to `82942ec`. Nothing was merged, pushed or released, and the live OCR docs were not touched.

The standalone readability-editing skill now prepares evidence for the editor and checks the edit afterwards. Both steps are bound to the exact bytes of the document. The live file is replaced only when its protected text provably survived the edit. Readability flags never block anything, and final flags never start a second edit. All 207 writing-docs tests pass, against 109 before this work, and `make gate` passes.

## What the build adds

- **`prepare`** snapshots the document and records its SHA-256. It builds a byte contract from docgraph's frozen regions and the skill's own protected structure, such as plan headings and checkbox lines. It then writes a brief for the editor. The brief holds supported suggestions, verified links and definitions, questions for the author, and items to leave alone. `prepare` also prints a digest of the whole session folder, which the caller keeps outside the folder.
- **`verify`** first checks that digest, so an editor can't loosen the contract or the offered links. It then checks that the live file hasn't changed, maps the protected bytes and linked headings into the edited copy, and runs the existing comparison. It copies the edit onto the live file only with `--apply` and a `pass`.
- **Evidence links the brief offered can be accepted**, but only in editable prose. A link that wraps protected text, sits outside a limited edit range, or sits in a linked heading or a table is refused.
- **The skill** follows six steps: find the target, confirm, prepare, edit the candidate copy, verify, deliver. If the checker can't run, the editor works on a scratch copy, the result is marked unverified, and the skill never writes the live file.
- **Two checker gaps the coordinator found** are fixed. The scanner now reads table cells for bare tracking codes, while tables stay protected. A code in parentheses right after its plain description no longer counts as bare.

## What the measurement showed

The full record is `docs/measurements/2026-11-23-edit-for-readability-checker.md` on the branch.

- **The OCR cleanup replays pass.** The README and the CLI orchestration guide both pass in limited and whole modes, and the diffs match the hand-made patches. The guide needs its Git links added first, as in the hand run, and that step now passes too.
- **Every injected fault is refused,** and the live file is never changed. The faults covered an edited frozen region, a renamed linked heading, a source changed after `prepare`, an added code fence, a copied protected sentence, and two unoffered links.
- **One serious hole was found and closed during the build.** An accepted link could carry changes to protected text onto the live file. The whole-branch review found it and the fix wave closed it. A field check now refuses it.
- **Readers could act on the edited cards.** Two fresh readers gave 8 answers on the 4 link-trial tasks, all correct, all reached by a direct link, with no wrong turns. In the original trial the 4 bare cards each needed a search. Four of the eight cards went through the new flow; the other four were the trial's existing linked cards. This is a small sample with agent readers, not people.
- **On the coordinator's `decisions.md`,** the current checker finds 26 bare codes before the rewrite, 13 of them in tables, and 0 after it. 29 unexplained references remain in its tables, mostly commit hashes in the evidence column.

## growth-check on the changed code

growth-check was initialised on a copy of the starting commit, `0966144`, with `init --paths 'marketplace/plugins/writing-docs/**'`. It was then run on the final code, in observe mode. The first run found 5 failures and 14 warnings. After fixes the final run shows 3 failures and 16 warnings. Logs: `/mnt/scratch/writing-checker/growth/check.log` and `check-final.log`.

- **Fixed:** the table-cell helper was at complexity 17 and is now 9. The scope extractor had grown from 52 to 53 and is now 44. A function that only forwarded its arguments was removed.
- **Explained, not fixed:**
  - **The pytest timeout is missing on this branch.** It arrives when the agent-runs branch is merged, under decision 17. Adding it here would conflict with that merge.
  - **Both module budgets are over:** tests at 3,158 lines against 2,044, and skills at 3,415 against 2,378. The budgets came from the starting commit, and this plan adds a whole feature. The owner should set new budgets.
  - **The session module is 819 lines,** over the 800-line warning. Moving the brief rendering into its own module is the next cleanup.
  - **The parameter-count warnings** on `prepare` and `scan_document` mirror the command-line options. An options object would clear them later.
  - **The return-count warnings** are guard-clause dispatch.
  - **The file-complexity warnings** are on small modules.
  - **The graph-coverage, no-charter and seeded-baseline warnings** come from repo configuration, not from this code.

## Rulings I made

Each ruling ends with what it costs if it's wrong.

1. Added a first task for the two checker gaps, before the session work, because they change the scan output that later tests pin. Costs one commit to revert.
2. Table-cell findings go to "Questions for the author", because tables are protected and the editor can't change them. Costs a one-line routing change.
3. Tables stay protected in the comparison, and only the scanning is new. The cost is that the editor can't fix table cells.
4. The lookup-cell exemption was widened. A cell under a column headed code, id, identifier or reference is not flagged when its row has another word. This matches your Code column convention. The cost is that a few cell codes go unflagged.
5. The same ruling as 4, recorded again when the task review flagged it against the brief.
6. The readability-editor pass on the skill text ran from the controller after review, because implementers may not dispatch subagents. No cost.
7. If the checker can't run, the editor rewrites a scratch copy, the result is marked unverified, and the skill never writes the live file. The cost is that you copy the result over yourself in that case.
8. The editor pass on the skill and workflow ran last, after the fix wave. No cost.
9. The measurement task was split, so the controller could run the editor and the readers. Only the order of work differs.
10. Adding Git links stays an author-approved step before the session, as the workflow already said. The cost is that a link-preview mode for `verify` would be later work.
11. A copied protected sentence gives `indeterminate` when it is plain prose, and `mismatch` when it carries a link, code or a list marker. Both block the copy.
12. Added a task so that `verify` accepts links the brief offered, after the measurement showed the brief's main suggestion could never pass. Costs one commit to revert.
13. No pytest timeout on this branch, as explained above. The cost is that tests can hang until the agent-runs merge.
14. Session sealing uses a digest that `prepare` prints and `verify` requires, held outside the session folder. The cost is one more value for callers to carry.
15. Parked: an added copy of an existing link placed before the original passes when it is in editable prose. The fixer's report wrongly said it is refused. The re-reviewer showed protected placements are still refused. The cost is an extra link copy in prose, never in protected text.
16. Parked: `verify` deletes its old output files before checking the digest. The cost is that a mistyped session path loses those derived files.
17. Parked: a rare cleanup error inside the copy step exits 2 instead of recording a refusal. Nothing is applied either way.
18. The ambiguous Step 6 wording in the skill was fixed in the readability pass.

## Items still open

- **Smaller deferred items** are in the ledger copy at `/mnt/scratch/writing-checker/sdd-ledger.md`, marked "can wait" by the final review. Examples are duplicated small type helpers, a missing fsync after the rename, and the final scan using the default profile.
- **Staged duplicates on master, unchanged since the plan report.** The primary checkout at `/mnt/work/projects/agent-plugins` on `master` still has 10 staged files from the old Codex session. All are byte-identical to checker commit `75afb39`. I left them alone. They are `docs/diagrams/README.md`, the two `write-readably` activity and sequence diagrams as `.puml` and `.svg`, the four `2026-11-23-write-readably-*` plans, and `docs/superpowers/specs/2026-11-23-write-readably-measurement-design.md`.
- **Scratch evidence is not durable.** The raw measurement data is under `/mnt/scratch/writing-checker/measure/`. The numbers that matter are copied into the committed record.
- **Rollout is your call.** The reader check is small. A merge also has to bring in the agent-runs branch's pytest timeout.
