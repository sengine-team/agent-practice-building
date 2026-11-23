---
name: decision-records
description: Use when a plan or conversation chooses between options, rejects an approach, or replaces an earlier decision.
---

<!-- docgraph: ignore -->

# Decision records

Every decision gets a record in `docs/adr/`, written in the same turn the decision is made. This includes a decision the owner makes in passing, mid-task or in a hurry.

**Do not leave a decision only in chat or a plan.** The ADR lint and the rejected-feature check enforce this.

When the owner says "no ceremony", the record is still written. It is a few lines: front matter, one sentence of context, the decision, and the rejected options when options were weighed. The template in [references/adr-template.md](references/adr-template.md) marks which parts are REQUIRED.

## Which records to write

| What happened | Records |
|---|---|
| The owner drops an approach whose code exists, or whose code you are deleting | A `status: rejected` record titled after the dropped approach, with `paths:` for its code, plus a `[[rejected]]` entry (step 4) |
| The owner also picks a replacement | A separate `status: accepted` record for the replacement |
| An earlier record adopted the now-dropped approach | That record gets `status: superseded` and `superseded_by:` the rejection record's number (step 3) |
| A choice between options, with no code for the losing ones | One `status: accepted` record that names the rejected options; no `paths:`, no `[[rejected]]` entry |

## Steps

### 1. Number the record

- Name it `docs/adr/NNNN-kebab-title.md`: the highest existing number plus 1, padded to 4 digits.
- Before choosing, look beyond your checkout. List `docs/adr/` in every path that `git worktree list` prints, and check branches without a worktree with `git ls-tree --name-only <branch> docs/adr/`. Take the next number above all of them.
- If two records still share a number after a merge, renumber the newer file. Then update every `superseded_by` that pointed to it, and the `decision` string of any `[[rejected]]` entry that names the file.

Checked by the ADR lint: 4-digit, unique numbers.

### 2. Set the status and date

`status:` holds exactly one of `proposed`, `accepted`, `superseded` or `rejected`, and nothing else. `date:` is `YYYY-MM-DD`.

```yaml
status: rejected
date: 2026-11-23
```

Use `proposed` only while the owner has not decided. Use `superseded` only on an old record, in step 3. Checked by the ADR lint.

### 3. Mark the replaced record superseded

Edit only the old record's front matter, and keep its text as it is. `superseded_by` is a separate field holding the new record's 4-digit number, and that record must exist. Never write `status: superseded by 0012`.

```yaml
status: superseded
superseded_by: 0012
date: 2026-08-04
```

Checked by the ADR lint.

### 4. Guard the rejected code

For a rejected record whose approach has code:

1. List that code's globs under `paths:` in the record.
2. Add a `[[rejected]]` entry to `growth.toml` with the same globs:

```toml
[[rejected]]
name = "hand-written-job-queue"
paths = ["src/shopfront/jobs/**"]
decision = "docs/adr/0012-hand-written-job-queue.md: the existing task-queue library already covers retries and scheduling"
```

3. Only then remove the module's `[[module]]` entry and delete the code.

**Never remove the `[[module]]` entry before the `[[rejected]]` entry exists.** No check enforces this order. The `[[rejected]]` entry is what stops a later agent from adding the code back. The rejected-feature check fails when any file matches its `paths`, and the ADR lint fails when a rejected record's `paths:` has no matching entry.

## Before you report done

`growth-check`'s decision-record lint (plan 6 Task 2) was not built as of 2026-11-23. Until it is, check these rules by eye:

- Every record is named `docs/adr/NNNN-kebab-title.md`, with a 4-digit number no other record uses.
- Every `status:` is exactly one of `proposed`, `accepted`, `superseded` or `rejected`.
- Every record has `date: YYYY-MM-DD`.
- Every superseded record has a `superseded_by: NNNN` that names an existing record.
- Every rejected record with `paths:` matches a `[[rejected]]` entry in `growth.toml` with the same globs.

The rejected-feature check runs in each repo's check recipe and fails when any file matches a `[[rejected]]` entry's `paths`.

## Rationalizations

| What the agent says | What to do instead |
|---|---|
| "The owner said no ceremony" | Write the short record. It takes a minute. |
| "I deleted the code, so it's gone" | Deleting removes the code, not the reason. Add the `[[rejected]]` entry so it stays gone. |
| "I removed the module from `growth.toml`" | That removed the last guard. Add `[[rejected]]` first. |
| "One accepted record can carry the rejection too" | Put `paths:` on a separate `rejected` record, so the lint checks it. |
| "`superseded by 0012` says the same thing" | The lint reads one word. Put the number in `superseded_by`. |
| "It's written in the plan" | Plans change and get archived. The record is where later agents look. |
