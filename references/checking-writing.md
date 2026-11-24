---
title: Checking writing with reproducible evidence
kind: process
status: active
---

# Checking writing with reproducible evidence

Check prose the way the code checks work: bind every result to exact bytes, keep signals advisory until evidence promotes them, and let proposals wait for a person. Prose has one hard check, though. Protected text must survive an edit unchanged. Everything else a prose checker reports is evidence for the editor, not a verdict.

This page is the pattern. The commands and their options live with the product, in agent-plugins' [checker workflow](/mnt/work/projects/agent-plugins/marketplace/plugins/writing-docs/skills/write-readably/references/checker-workflow.md). Until branch `writing-checker` is merged, that file exists only in `/mnt/work/projects/agent-plugins/.worktrees/writing-checker`. The design is [component 11](../docs/superpowers/specs/growth-and-agent-runs/11-evidence-guided-writing.md).

## Use the pattern in four steps

1. **Record the source.** Read the document once, record its SHA-256 and keep a snapshot. Every later result names that digest. A report on other bytes is stale.
2. **Freeze what others depend on.** Freeze frontmatter, required headings, code, diagrams, citation identifiers, and headings that other files link to. Write them down as byte ranges in a contract tied to the snapshot.
3. **Give the editor evidence, not orders.** Pass flags with their location, verified links and known definitions. An unknown reference becomes a question for the author. The editor decides what to change.
4. **Verify once, then stop.** Compare the candidate's protected bytes with the snapshot's. Confirm the live file still matches the snapshot. Transfer only on a pass. Flags in the final scan are reported and never start another edit.

## Judge the result by readers

Flag counts don't measure understanding. In the first 12-excerpt pilot, readers favoured the unedited baseline even though the edits removed flags. A small reader task does measure it: give two fresh readers a question each form must answer, then count correct answers and how they found the evidence. In the focused link trial, every reader answered all 8 tasks correctly. Readers went straight to the evidence on all 4 linked tasks, and had to search on all 4 bare-reference tasks.

## Keep writing checks apart from code gates

A writing check must never fail a code gate, and a code gate must never judge prose. They share habits, not code:

| Habit | Code checks | Writing checks |
|---|---|---|
| Bind results to exact bytes | baseline per commit | contract per SHA-256 |
| Observe first | every signal starts as a warning | readability flags stay advisory |
| Proposals never act | splits and extractions are proposals | link previews and suggestions are proposals |
| What can fail | measures over budget | lost protected content only |

The code checks are described in [checks that keep agent-built code and agent runs under control](../docs/superpowers/specs/growth-and-agent-runs/README.md).

## Shell scripts follow the same habits

The portable shell pattern declares a target, either POSIX sh or a minimum Bash version, and verifies real behaviour: ShellSpec on portable sh and Bats on Bash. Its source of truth is `/mnt/work/projects/shared-devtools/docs/architecture/portable-shell-scripts.md`. On 2026-11-23 that file was staged in shared-devtools but not yet committed.

## Load the writing skills

| Work | Skill |
|---|---|
| A new spec, plan, runbook, report or other durable document | `writing-docs:write-readably` |
| An existing file or draft that needs cleanup | `writing-docs:edit-for-readability` |
