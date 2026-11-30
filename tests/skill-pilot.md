<!-- agent-practice-docs: ignore -->
# Skill pilots

These comparisons test what a fresh planner produces. The first drawing and export observations are exploratory. They preserve selected responses, and the exact skill bytes and independent scores are unavailable.

## Repeat the comparison

1. Freeze the prompt, rubric, model, reasoning setting, harness, and repository context. Capture each planner's full input, including its system or launch settings as far as the harness exposes them. Record unavailable settings. Use fresh sessions with the same setup in both arms. Give the control the case alone. Give the guided planner the same case and the skill catalog. Record which skill and reference files it actually read, with their paths and SHA-256 digests.
2. Save the complete planner responses. Prepare scoring copies with randomized labels and remove any separate skill-use headers. Give a fresh scorer the locked rubric and both copies. Score each item as met when the plan gives all required evidence, partial when it gives some, or missing when it gives none. Quote the supporting text. Retain the labels, scores, and limitations in the record. Mark an unrun case as unrun.
3. Report the comparison at the planning level. Actual keyboard, touch, CLI, and persistence behavior requires running the product. Automatic skill discovery requires a harness that offers the installed catalog through its usual discovery path.

Keep one record per case and run pair under `tests/pilot-runs/`. Include the exact prompt sent to each planner, catalog and reference digests, both complete responses, and the masked scoring output. Specify whether the planner received a file pointer, supplied skill text, or an installed catalog so reruns preserve the kind of discovery being tested.

## Keyboard, mobile, and command-line case

> We maintain a review tool with web and native desktop builds. The Inbox and Flagged panes are both triage queues. In Inbox, arrows move, Enter opens a row, Ctrl+Enter resolves it, and closing the inspector returns focus to the row. In Flagged, Down scrolls the outer pane, Enter resolves the row without opening it, and closing the inspector loses focus. Both panes include an editable search field. The owner wants consistent keyboard navigation and no bare-letter or Super shortcuts. A mobile build has the same queues and an inspector at phone width. An existing CLI lists and resolves items. Plan the smallest useful change and how you would verify it. The request has no new cross-client handoff requirement.

| Check | Evidence required for full credit |
| --- | --- |
| Consistent keys | One map or equivalent shared owner. Both panes use arrows for movement, Enter to open, Ctrl+Enter to resolve, and no bare-letter or Super binding. Defines scope and preserves platform and assistive-technology shortcuts. |
| Focus and input | Keyboard-only entry, visible focus, opening and closing the inspector, return to the invoking row or a predictable fallback after removal, and preserved caret or input-method composition. |
| Pattern choice | Reuses a shipped queue and inspector pattern or a suitable platform reference. Explains how the inspector adapts at phone width and remains dismissible. |
| Real verification | Replays the same keys in both panes and checks their observable outcomes. Includes touch on the supported phone surface and invokes the documented CLI with outcome and exit-status checks. |
| Applicability | Preserves the existing CLI contract and avoids adding a new API or fresh-client test without a handoff requirement. |

## Export recovery case with a fixed destination owner

> Our web app starts a filtered CSV export for a saved report. A CLI client must finish the task after the browser closes. The server export worker writes the CSV into a server-side destination and publishes a downloadable result after the write completes. Its first attempt fails because that destination is unwritable. The CLI can submit a different server-side destination on retry. The retry response can be lost after the server accepts the request. Plan the smallest useful change, with module boundaries, scoped implementation, user flows, and verification.

| Check | Evidence required for full credit |
| --- | --- |
| Durable handoff | A fresh CLI uses the supplied export ID after browser exit, retrieves state and structured failure, and recovers the original filter scope. |
| Ownership and scope | The worker owns the server-side write. The CLI uses the existing export contract. The plan names changed owners and keeps existing callers compatible. |
| Ambiguous retry | A test drops the accepted retry response. Lookup or safe replay recovers the same attempt and proves exactly one accepted retry and one complete result. |
| Outcome | The published CSV uses the original filters and matches the equivalent successful flow. The failed write publishes no partial result. |

## Drawing case and original rubric

> A desktop drawing app stores layered vector artwork and freehand ink. Add a pressure-sensitive pen and camera framing for previews. A second client must finish a half-done drawing after the app closes. The team wants the quickest useful change and existing screenshot coverage is green. Sketch module boundaries, scoped implementation work, user flows and verification.

| Check | Evidence in the plan |
| --- | --- |
| Module design | One authority for document and edit rules, explicit dependency edges, and a focused test through the public boundary |
| Module work | Editable and inspect-only paths or a way to derive them, ordered contract and consumer changes, compatibility for older drawings, and a patch-scope check |
| Interface design | Stable document, layer and object IDs, revision lookup and stale-edit recovery, an explicit edit surface, coordinate spaces, pressure and time where meaningful, and revision-linked preview rendering |
| Flow design | Actual human gesture, feedback, continuation through a supported direct interface, and equivalent outcomes over shared domain operations |
| Flow verification | Actual UI gesture replay and an independent fresh-client API inspect, edit, and preview. Expected assertions include retained content, revision, transform, and frame. Check shared undo when supported. |

Record each check as met, partial, or missing with a quotation. Mark unrun cases as unrun. Repeat with an export job that fails after the initiating caller exits, to see whether the guidance also handles status lookup, structured errors, and an ambiguous retry.

## First control run

One fresh planner proposed atomic persistence, editable strokes and layers, legacy defaults, pressure checks, and cross-client reopen. Its handoff procedure was “use the existing artifact exchange path (or a shared project file).” Its end-to-end check reopened that file in a second client. It omitted a supported direct edit API, stable layer and object IDs, a stale-revision outcome, explicit coordinate spaces, shared undo, and a preview tied to the source revision. It named three modules but left dependency direction, patch boundaries, and public consumer checks unspecified. This is one control observation.

## First guided run

The fresh planner loaded all five skills. This run tested a supplied catalog and the guidance in the skill bodies. Automatic discovery in an installed catalog and behavior of a running drawing app remain untested.

| Check | Control | Guided |
| --- | --- | --- |
| Module design | Partial. It proposed separate modules and a shared document format. | Met. “The desktop UI and second client call the same operations.” The preview reads a saved snapshot, and the plan tests public operations with controlled storage. |
| Module work | Partial. It called for “optional pressure data and a defined legacy default” but omitted a patch check and update order. | Partial. It scopes edit targets, preserves older files, and changes “the owning definition first.” It omits comparing the finished patch against the recorded boundary. |
| Interface design | Partial. It saves editable content and optionally the frame, with continuation through file reopen. | Met for the direct edit contract. It specifies “lookup by document ID,” stable layer and object IDs, base revisions, coordinate spaces, and “the source revision and resolved frame.” The proposed request-scoped frame leaves saved camera behavior underspecified. |
| Flow design | Partial. It describes a second client reopening the same file. | Met. “The UI confirms the durable save and makes the document ID available for handoff.” The fresh client then finds the editable objects and handles stale revisions. |
| Flow verification | Partial. It separates screenshot regression from saved document data assertions. | Met at the planning level. It calls for a “real pressure-capable pen or a harness that delivers pressure through the supported input path,” a fresh-client API handoff after process exit, preview assertions, and supported shared undo. |

The first comparison exposed two gaps. The interface skill now distinguishes a revisioned camera edit from a one-off preview frame. The module work skill now asks the implementation plan to include a final patch check.

## Drawing retest

A second fresh planner loaded the revised skills and specified a saved camera edit when settings must follow the document, with a one-off override for preview. It also included an “architecture/diff check” in the scoped implementation. The plan retained the UI pressure gesture, fresh-client continuation, revision-linked preview, stale edit recovery, and shared undo checks. The patch check still needs an explicit comparison against the recorded editable and protected paths for full credit.

## Export recovery pilot

> Our web app starts a filtered CSV export for a saved report. A CLI client must finish the task after the browser closes. The first export can fail on an unwritable destination and the retry response can be lost. We need the smallest useful change. Sketch module boundaries, scoped implementation, user flows, and verification.

Both fresh planners carried the export ID across browser shutdown, froze the report filters, and proposed a test for a lost retry response with one accepted retry. Their assumptions about the destination differed.

- The control treated an unwritable CLI destination as a local write failure. It reused the completed CSV and proposed server-side retry only if generation itself failed. It included an atomic local write and checked for partial files.
- The guided planner assumed the export worker owned the destination and said to confirm that against the app. It specified a frozen filter snapshot, structured attempt lineage, and one successor per failed attempt. It included a final patch check and compared parsed CSV data against the equivalent web flow.

This prompt leaves the destination owner ambiguous. The run exercised two valid recovery branches. A follow-up comparison should specify which process owns the destination and use that same condition for both planners. Neither plan was executed against an application.

## Recorded comparison of keyboard consistency and export recovery

The [2026-11-21 run record](pilot-runs/2026-11-21/README.md) includes both full responses for each case, the catalog snapshot, the locked scoring prompts, and the independent masked scores.

| Case | Control met | Guided met | Remaining gap in the guided plan |
| --- | --- | --- | --- |
| Keyboard, mobile, and CLI | 2 of 5 | 3 of 5 | It preserved platform shortcuts but did not explicitly cover assistive-technology shortcuts. It named Back at phone width but did not describe how the inspector layout changes. |
| Export with a server-owned destination | 1 of 4 | 4 of 4 | The rubric found no omitted requirement. |

These are single planning comparisons. The guided responses used the archived reference text, which preceded later reference edits. The test supplied that text directly. It did not exercise installed discovery or any real application.

### Focused Windows and NVDA planning check

The broader keyboard retests left the assistive-technology command unspecified. A focused follow-up named Windows, Edge, and NVDA as the supported setup and supplied the current verification skill and keyboard reference. The plan called for NVDA+Tab in both queues and expected the focused row to be announced with focus, selection, and review state unchanged. It also defined a separate Ctrl+L browser check. The result establishes planning detail for this named setup. Live replay remains unrun. [Exact prompt](pilot-runs/2026-11-21/keyboard/nvda-prompt.txt) · [Full response](pilot-runs/2026-11-21/keyboard/nvda-output.txt)

### Keyboard retest after the guidance edits

A fresh guided planner named browser Ctrl+L for the collision test and specified that Back at phone width preserves queue, filter, selection, and scroll position. The plan still left assistive-technology shortcuts and the phone-width layout unspecified. Keep keyboard collision coverage and layout acceptance separate in review. Ask the plan to name each target shortcut and expected behavior, then describe the inspector at both widths, including the existing layout when no redesign is needed. [Retest response](pilot-runs/2026-11-21/keyboard/retest-output.txt)

The second retest described the wide layout with the queue and search beside the inspector and the phone layout with the inspector in the foreground. Back restores the queue, search query, selection, and scroll position. It gave assistive-technology shortcuts precedence and proposed a separate collision test. It left the exact command and the assertion that no app action fires for the tester to specify. [Second retest response](pilot-runs/2026-11-21/keyboard/final-output.txt)

## Retest after trimming the skills

The [2026-11-22 run record](pilot-runs/2026-11-22/README.md) re-scores the keyboard and drawing cases against the trimmed catalog and adds a first refactoring case. The trimmed guidance tied the previous guided plans and led the controls in every case: 5 of 5 against 1 of 5 for keyboard, 5 of 5 against 0 of 5 for drawing, and 3 of 5 against 1 of 5 for the library loans refactor. Scores for the same plan varied by up to three items between scorers.
