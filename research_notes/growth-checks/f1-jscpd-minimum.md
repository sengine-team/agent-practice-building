# F1: jscpd minimum clone size for growth-checks

## Recommendation: keep 50 tokens, lower the minimum to 8 lines

Use `--min-tokens 50` and `dup_min_lines = 8`. Of 20 newly found pairs read by hand (new at 50 tokens / 8 lines, absent at the real default of 50 / 12), **17 were real duplication (85%)**, above the 3-in-4 bar. The other three were two noise pairs and one boilerplate pair.

Three findings shape this:

- **Lines is the lever, tokens barely matter at 12 lines.** At 12 lines the pair counts are 165 / 181 / 180 on auth for 20 / 30 / 50 tokens, and 31 / 32 / 30 on book-workbench.
- **Lowering tokens below 50 added junk.** A supplementary read of 6 pairs new at 30 tokens / 8 lines (over 50 / 8) found 0 real: import lists, object-literal tails, JSX closers, field lists. So keep 50 tokens.
- **5 lines is borderline.** A supplementary read of 8 pairs new at 50 / 5 (over 50 / 8) found 6 real (75%). That is exactly at the bar on a tiny sample, so 5 lines is not clearly safe.

The real default is 50 tokens / **12 lines**, not 5 lines. growth-check's `DEFAULT_DUP_MIN_LINES` is 12, and 50 / 12 reproduces the pilot's 180 and 30 pairs. jscpd's own default is 5 lines. "Default" below means growth-check's 50 / 12.

Measured with plugin worktree commit `d11e591` at the start of the runs. Other agents committed during the work (HEAD was `595953f` at the end of the main runs and `1790e3f` at the end). None of the later commits touched `duplication.py`, `sources.py` or `tools.py`, which hold the jscpd call.

## How it was measured

- Command: `growth-check measure --json`, cwd in each pilot clone, `[growth] dup_min_lines = N` edited temporarily in `growth.toml`, and `GROWTH_CHECK_JSCPD="npx --yes jscpd@5.4.3 --min-tokens N"`.
- The override took effect: pair counts change with `--min-tokens`, and a wrapper that logged jscpd's argv showed `--min-tokens 50 ... --min-lines 8` followed by the file list.
- Pairs are `counts.clones` entries (one per file pair, including a file paired with itself). Copied lines are the sum of its values.
- Runtime is wall time of the whole `measure --json` run. `measure --json` has no `runtimes` key yet (that is follow-up F2), so jscpd's own time is not separable.
- No source was unavailable in any run. No jscpd timeout (15 s limit) occurred.
- Both clones were restored and `git status` is clean in each.

## Results: omarchy-auth-prompts

Test share is 0 in every run because growth-check excludes test files. The direct runs with tests included are below the table.

| Min tokens / min lines | Pairs | Copied lines | Test share | Runtime (s) |
|---|---|---|---|---|
| 20 / 5 | 1148 | 25395 | 0 | 2.64 |
| 20 / 8 | 434 | 11959 | 0 | 2.24 |
| 20 / 12 | 165 | 6176 | 0 | 2.29 |
| 30 / 5 | 806 | 21293 | 0 | 2.88 |
| 30 / 8 | 425 | 12342 | 0 | 2.36 |
| 30 / 12 | 181 | 6599 | 0 | 2.46 |
| 50 / 5 | 440 | 14010 | 0 | 2.18 |
| 50 / 8 | 323 | 10702 | 0 | 2.20 |
| **50 / 12 (default)** | 180 | 6920 | 0 | 2.16 |

Test share with tests included (798 source files, 319 of them tests; direct jscpd run, same tokens, pairs where either file is a test):

| Setting | Pairs | Pairs touching a test | Both files tests | Lines in test pairs / all lines |
|---|---|---|---|---|
| 50 / 12 | 412 | 233 (57%) | 213 | 7639 / 14546 (53%) |
| 50 / 8 | 722 | 399 (55%) | 346 | 12412 / 23114 (54%) |
| 50 / 5 | 949 | 510 (54%) | 431 | 15176 / 29180 (52%) |

## Results: book-workbench

| Min tokens / min lines | Pairs | Copied lines | Test share | Runtime (s) |
|---|---|---|---|---|
| 20 / 5 | 557 | 7567 | 0 | 3.71 |
| 20 / 8 | 147 | 2450 | 0 | 4.00 |
| 20 / 12 | 31 | 857 | 0 | 4.14 |
| 30 / 5 | 297 | 4618 | 0 | 4.37 |
| 30 / 8 | 123 | 2232 | 0 | 4.49 |
| 30 / 12 | 32 | 899 | 0 | 3.67 |
| 50 / 5 | 109 | 1961 | 0 | 3.49 |
| 50 / 8 | 71 | 1494 | 0 | 3.40 |
| **50 / 12 (default)** | 30 | 819 | 0 | 3.58 |

Test share with tests included (1060 source files, 393 tests):

| Setting | Pairs | Pairs touching a test | Both files tests | Lines in test pairs / all lines |
|---|---|---|---|---|
| 50 / 12 | 103 | 73 (71%) | 71 | 3327 / 4146 (80%) |
| 50 / 8 | 221 | 150 (68%) | 146 | 5617 / 7111 (79%) |
| 50 / 5 | 325 | 216 (66%) | 209 | 8310 / 10271 (81%) |

Lowering the minimum to 8 lines at 50 tokens adds 143 pairs on auth and 41 on book-workbench, and runtime does not change. No default pair disappears at 50 / 8.

## The 20 hand-read pairs

Sampled at random (seed 7) from pairs present at 50 tokens / 8 lines and absent at 50 / 12; 10 per repo. Every one is short (6 to 18 copied lines).

### omarchy-auth-prompts

| # | File pair and lines | Verdict | Reason |
|---|---|---|---|
| 1 | `privilege/native/current_policy_witness.cpp:345-354` and `upgrade_publication.cpp:311-320` | real | Same hex-encode-random-bytes name builder with a different prefix. |
| 2 | `privilege/lab/install-image-fixture.py:79-87` and `privilege/packaging/build-policy-image.py:103-111` | real | Copied `_decode_object` JSON helper and type guard. |
| 3 | `privilege/native/origin_preflight.cpp:62-70` and `:80-88` (same file) | real | Same EINTR/short-read loop pasted twice. |
| 4 | `lib/privilege_popup_admission_wire.py:53-64` and `lib/privilege_seat_wire.py:94-105` | real | Same `_Reader` class with `take` bounds check. |
| 5 | `lib/privilege_remote_broker.py:60-68` and `lib/privilege_target_ssh.py:96-104` | noise | Matching function parameter lists only. |
| 6 | `privilege/packaging/build-policy-image.py:96-107` and `lifecycle.py:1457-1468` | real | Copied `_is_object`/`_is_list` type guards. |
| 7 | `polkit-dialog/PolkitModel.js:6-14` and `:24-29` (same file) | real | Two PAM-config scanners with the same line-parsing loop. |
| 8 | `privilege/native/launcher.cpp:43-51` and `scope.cpp:33-41` | boilerplate | `#include` lists. |
| 9 | `lib/privilege_popup_card_wire.py:55-66` and `lib/privilege_requester_status_proof_wire.py:51-62` | real | Same `_Reader` class again. |
| 10 | `privilege/native/seat_service_configuration.cpp:389-397` and `:490-498` | real | Same root-owned config file open and check. |

### book-workbench

| # | File pair and lines | Verdict | Reason |
|---|---|---|---|
| 1 | `frontend/src/notes-desk/AttachedDecision.tsx:34-44` and `ResearchPanel.tsx:27-37` | real | Same JSON `list`/`records` filter helper. |
| 2 | `frontend/src/EditorialChecks.tsx:92-100` and `ProposalCheckReview.tsx:25-33` | real | Identical `isRecord`/`isJsonArray` guards. |
| 3 | `src/book_workbench/common/actors.py:34-43` and `jobs/operations_models.py:48-57` | real | Same model fields and UTC validator. |
| 4 | `frontend/src/ArtEditionSettings.tsx:418-426` and `ArtPackageFigures.tsx:364-372` | real | Same save-status JSX block, different message text. |
| 5 | `frontend/src/ArtInventoryEditor.tsx:107-116` and `ArtSourceBindings.tsx:148-157` | real | Same mutation-error recovery update. |
| 6 | `src/book_workbench/proofs/contract/proof_editorial_models.py:92-100` and `:139-147` (same file) | real | Same box model and ordered-box validator. |
| 7 | `frontend/src/ArtProofPreparation.tsx:158-166` and `ArtWorkspaceStart.tsx:293-301` | noise | Repeated one-line `onDraft` callbacks that differ by field. |
| 8 | `frontend/src/reading-order-api.ts:61-69` and `reading-order-proof-api.ts:82-90` | real | Same `text`/`nullableText`/`count` parsers. |
| 9 | `src/book_workbench/proofs/physical/service.py:40-50` and `reading_order/lookup.py:27-37` | real | Same inventory-walk loop with job lookup. |
| 10 | `frontend/src/art-choice-frame.ts:146-155` and `art-use-api.ts:163-172` | real | Same brief-member order check. |

Totals: 17 real, 2 noise, 1 boilerplate (auth 8 of 10, book-workbench 9 of 10). Pairs 5, 7 and 8 together are the false positives. A copy that is real but trivial (tiny helpers) is still counted real, since the question is whether it is copied code.

## Supplementary reads (not part of the 20)

New at 50 / 5 over 50 / 8, 4 per repo, seed 11: 6 real, 2 noise (6 of 8, 75%). The two noise pairs were short fstat/field checks in `stale_socket_retirement.cpp` and a `Reader` decode preamble in `seat_signing_wire.cpp`.

New at 30 / 8 over 50 / 8, 3 per repo, seed 11: 0 real, 3 boilerplate or noise on each repo. Examples: `#include` runs in `authentication_settlement.cpp` and `seat_fido_census.cpp`; a trailing object literal in `hybrid-search-api.ts`; a JSX nav closer in `NotesStageTools.tsx`.

## Per-pair summed lines versus baseline.md's longest single copy

growth-check sums all copied lines for a file pair, so its number is at least the longest single clone. At 50 / 12 the top auth pair is 272 summed lines against 175 for its longest single clone, and the top book-workbench pair is 109 against 55. The pair is the same file pair in both measures. Lowering to 8 lines does not change the longest single clone (still 175 and 55) but raises summed totals: the top book-workbench pair goes 109 to 121, and the top auth pair becomes `privilege/lab/authority_suite.cpp` with itself at 341. A ratchet on summed lines will therefore move when the minimum changes, even when the longest copy does not. The minimum must be fixed before the first baseline is taken.

## Caveats

- Test share is 0 by design in `measure`. The test share comes from separate direct jscpd runs with tests included, which are also not what growth-check ratchets. About half the pairs on auth and two thirds to four fifths of lines on book-workbench involve tests, so excluding tests removes most duplication.
- Pair counts are not monotone in tokens: at 12 lines, 20 tokens gives fewer auth pairs (165) than 50 (180). jscpd merges overlapping matches differently as the token floor changes.
- One run per setting; runtimes are single wall-time samples with warm npx cache. A cold start will be slower.
- Hand verdicts are one reader's judgement from the first 6 to 12 lines of each region. A sample of 20 gives a wide margin: 17 of 20 is consistent with a true rate anywhere from about 64% to 95%.
- The clones are at their pilot commits, not the baseline commit, as noted in pilot.md.
- This file does not edit `decisions.md`. Steps 5 and 6 (default `growth.toml` keys, reconciling with plan 1b's 12-line smell) are left for the owner.
