---
name: scope-budget
description: Use before approving a design or writing an implementation plan that adds modules, packages, services, protocols, wrappers or more than about 150 lines of new code.
---

<!-- docgraph: ignore -->

# Scope budget

Every plan that grows the code carries a complexity budget and a library search, even when the owner is in a hurry and even when the design was already agreed. Do this before `superpowers:writing-plans` writes the tasks.

**Skipping a step because the plan is short, urgent or pre-approved is the failure this skill exists to stop.**

## What counts

- **Module or package:** any new package, directory, crate or top-level source file with a job of its own, whether or not it has a charter. Splitting one into several does not lower the count.
- **Service or daemon:** any process that outlives one command, including a long-running `watch` loop.
- **Protocol or wire format:** anything another program or a later version reads or writes: status files, JSON on a socket, stdout formats meant for other programs. A `status.json` the tray icon reads is a wire format.
- **Wrapper:** any layer whose job is to adapt a library or framework for the rest of the code.

## Prohibitions

1. **Do not plan more than 3 new modules or packages, or any new service, protocol or wrapper, without the budget table showing the overage and a reason.** Checked by `growth-check plan-lint`.
2. **Do not plan custom code for parsing, IPC, auth, retry, files or time until `growth-check library-search` has run and its report is linked.** Checked by `growth-check plan-lint`.
3. **Do not build for imagined future needs.** One adapter is a hypothetical seam; two is a real one. Name each adapter's second user in the charter's `consumers`, or in one plan line per adapter, or cut the adapter. No lint catches this; sprawl-audit or review may.
4. **Do not leave rejected options in the code.** Record each one in an ADR and in `growth.toml` `[[rejected]]`. Checked by the rejected-feature check.
5. **Do not write the owner-approval line yourself, and do not write a placeholder for it** such as "(not yet given)". It holds the owner's actual words, quoted, or it is absent. `growth-check plan-lint` warns the owner every time the line is added or changed.
6. **Do not copy, vendor or bundle GPL or AGPL code into a permissively licensed repo.** Choose a permissive library, a clean-room implementation, or no feature. A clean-room implementation works from a written description taken from the library's public documentation or from the owner; do not read the library's source. Name the license of each library you choose in the search report. For any other license, such as LGPL or MPL, name it and let the owner decide; do not rule the library out yourself. No lint catches this.
7. **Do not hand-write a job a permissive library already does.** Use the library, or record in the search report a concrete reason tied to a stated goal or repo constraint, such as the README's standard-library-only rule. When that constraint is the only reason, list it as a question for the owner in the plan; the owner decides. Checked by review of the search report.

## Steps

### 1. State the cheapest workable option and why it was rejected

Write one or two sentences in the plan: the option with the least new code, and the concrete reason it does not meet a stated goal. "Too simple" is not a reason. If no reason holds, the cheapest option is the plan.

An approved design still gets this step. Approval covers what to build; it does not record what it costs.

### 2. Run the library search

Run `growth-check library-search` for every job the plan would otherwise hand-write: parsing, IPC, auth, retry, file watching, time. The `## Library search` section takes one of two forms, and `growth-check plan-lint` decides whether it is valid:

```markdown
## Library search

[library-search report](../reports/library-search-2026-11-23.md)
```

```markdown
## Library search

not needed: the plan only edits existing CLI argument parsing
```

The `not needed:` reason has at least 5 words.

If `growth-check` is not installed yet, search by hand and write the result as a report file, such as `docs/reports/library-search-<date>.md`. For each job, list what you searched for, where (the package index, the standard library, the repo's existing dependencies), what you found, each candidate's license, and the verdict. Mark it `manual search, growth-check not installed`, and link it from `## Library search` as above.

"Standard library only" is a search result only after you have looked.

### 3. Fill in the budget table

A plan has exactly one `## Complexity budget` table, with exactly these columns and rows. Put a deferred or alternative design in prose or in a separate document, not in a second table.

```markdown
## Complexity budget

| Item | Budget | Planned | Over by | Reason |
|---|---|---|---|---|
| New modules or packages | 3 | 2 | 0 | |
| New external services or daemons | 0 | 0 | 0 | |
| New protocols or wire formats | 0 | 0 | 0 | |
| New abstraction layers or wrappers around a framework | 0 | 0 | 0 | |
| New lines, estimated | unset | 400 | 0 | |
```

- `Planned` and `Over by` hold bare integers, never prose.
- The lines row uses the budget the owner set, or `unset`. Estimate it from the task list, counting tests, and round up. With `unset`, the estimate is still required and `Over by` is 0.
- Every row with `Over by` above 0 gives a reason of at least 5 words that says which goal needs it.
- When any row is over budget, the plan also carries the owner's line:

```markdown
Owner approved over-budget items: <date>: "<the owner's words, quoted>"
```

Without the owner's words approving these specific overages, write this line instead, and nothing that starts with `Owner approved`:

```markdown
Waiting for the owner to approve: <the over-budget rows, by name>.
```

plan-lint still fails such a plan ("over-budget rows but no Owner approved line"). That is expected: the plan stays blocked, and no task for an over-budget item starts, until the owner's quoted line replaces the Waiting line.

Then cut the item, or stop and ask. A general "I approved the design" is not approval of a daemon, a protocol and a wrapper you have not yet shown in a table: show the table, then ask.

### 4. Write the module charters

For each new module the design implies, add a `[[module]]` entry to `growth.toml` with its charter:

```toml
[[module]]
name = "upload"
paths = ["src/photo_sync/upload/**"]
budget_lines = 400
reason = "Sends one file over SSH and classifies failures"
owns = "Sending one photo to the server and deciding whether a failure is retryable"
capabilities = ["subprocess", "files"]
consumers = ["cli"]
```

Use `design-module-boundaries` when ownership or dependency edges are unclear.

### 5. Hand off to superpowers:writing-plans

Pass the cheapest option, the library-search result, the budget table, any owner-approval line and the charters. The tasks the plan writes stay inside them.

## Worked example: remote approval

This is the plan's summary of the first cut of the remote-approval design in omarchy-auth-prompts (`/mnt/work/projects/omarchy-auth-prompts/docs/superpowers/specs/2026-11-22-remote-approval-design.md`, "Approaches considered"). The final design has since grown. The cheapest option, stock `pam_rssh` with `ssh -A`, was rejected because the approval card can't show which program asked. A separate approval service was rejected because it brings back protocol versions, lifecycle and upgrade work. The chosen design is two small binaries and one message crate.

The source gives no line estimate. The 1200 below is illustrative only: three small crates at about 400 lines each, tests included.

```markdown
## Complexity budget

| Item | Budget | Planned | Over by | Reason |
|---|---|---|---|---|
| New modules or packages | 3 | 3 | 0 | |
| New external services or daemons | 0 | 0 | 0 | |
| New protocols or wire formats | 0 | 1 | 1 | The card must show the signed program, which stock forwarding cannot carry |
| New abstraction layers or wrappers around a framework | 0 | 0 | 0 | |
| New lines, estimated | unset | 1200 | 0 | |

Owner approved over-budget items: <date>: "<ILLUSTRATION ONLY: the owner's own quoted words go here>"

## Library search

[library-search report](../reports/library-search-2026-11-22.md)
```

The totals are 3 new crates, 0 services and 1 wire format: over budget with a reason. In a real plan, the approval line quotes the owner or is absent.

## Rationalizations

| What the agent says | What to do instead |
|---|---|
| "I kept your agreed design as written and didn't re-argue it" | Keep the design, and still fill in the table. Each over-budget row needs a reason and the owner's quoted approval. |
| "Keep the planning short; we can tidy later" | The table and the search report take minutes. Later tidying of a daemon never happens. |
| "Standard library only, as the README requires" | Search anyway and record the result. The search may confirm the hand-written path. |
| "We write our own small implementation" of retry, polling or status | That is the custom code prohibition 2 covers. Search first. |
| "Not worth a dependency for ten lines" | Not a reason by itself. Use the library, or tie the refusal to a stated goal or repo constraint in the report. |
| "It's just a status file, not a protocol" | Another program reads it, so it is a wire format. Count it. |
| "It's GPL, so we'll write it ourselves" | Right to avoid it. Work from its public docs or the owner's description, never its source, and still search for a permissive library. |
| "The owner approved it, so I can write the approval line" | Only the owner's quoted words fill that line. |

## Red flags: stop and fill in the budget

- A plan with new modules and no `## Complexity budget` section, or with two of them.
- Hand-written retry, backoff, file watching, socket framing or SSH handling with no linked search report.
- A daemon, socket protocol or wrapper planned because "the design was already approved".
- An owner-approval line you composed, or a placeholder for one.
- An adapter or interface with only one implementation "for later".
