# Handoff: move the writing checker's engine into docgraph

**Goal:** docgraph gains the deterministic half of the evidence-guided writing checker: the prose scan, path and link resolution, and the protected-text verify. writing-docs keeps the agent workflow and calls docgraph. The owner decided this on 2026-11-24 (agentic-building decision 46). The coordinator of the agentic-building work, a Claude session in herdr workspace `agentic-building`, coordinates with you.

## Why

- **docgraph already owns the rules.** `docgraph writing standard` serves the communication standard, and `docgraph writing frozen-regions` gives each document's protected spans. The checker calls both. writing-docs also keeps a vendored copy of the standard, `communication-standard.vendored.md`, which can drift.
- **The checker's worst false alarms come from not knowing the repo's documents.** On throwaway copies of four pdomain repos it flagged 343 file paths that exist, before a fix brought that to 12. It still can't offer a link to a path it could resolve. docgraph indexes every document, heading and link, so it can answer both directly.

## What moves, and what stays

| Moves into docgraph | Stays in writing-docs |
|---|---|
| The prose scan: long sentences, generic headings, bare tracking codes, unexplained references, house phrases | The skills edit-for-readability and write-readably |
| Path and link resolution: which references are real files or headings, and which link to offer | The readability-editor agent and its brief |
| The byte contract and verify: protected text and linked headings survive an edit; the session digest | A fallback scan for repos without docgraph |
| The standard itself, so the vendored copy goes away | Hooks and output styles |

Suggested commands: `docgraph writing check <file> [--json]` and `docgraph writing verify <session>`, plus the existing `standard` and `frozen-regions`. The names and shapes are yours to settle.

## Where the code is now

- **Branch:** `writing-checker` of agent-plugins, worktree `/mnt/work/projects/agent-plugins/.worktrees/writing-checker`.
- **Scripts:** `marketplace/plugins/writing-docs/skills/write-readably/scripts/`.
  - `check_prose.py` is the entry point.
  - `prose_rules.py`, `prose_paths.py`, `prose_links.py`, `prose_known.py`, `prose_definitions.py` and `prose_anchors.py` hold the scan and resolution.
  - `prose_session.py`, `prose_integrity.py`, `prose_transfer.py`, `prose_scope.py` and `prose_brief.py` hold prepare and verify.
  - `prose_git.py` and `prose_git_refs.py` handle git.
- **Tests:** `marketplace/plugins/writing-docs/tests/`. 207 tests pass.
- **What it does, and how it was measured:**
  - the lane C build report, `/mnt/scratch/writing-checker/lane-c-build-report.md`;
  - `docs/measurements/2026-11-23-edit-for-readability-checker.md` on the branch;
  - the pdomain trial, `research_notes/growth-checks/pdomain-trial.md` in agentic-building.
- **docgraph's side today:** `src/docgraph/writing/`, in `standard.py` and `payload.py`.

## Constraints

- **The writing-checker branch merges into agent-plugins as it is,** in the one-step merge the owner approved. Don't change that branch. The move is follow-up work.
- **Work in docgraph-mcp on a branch.** No push, release or install without the owner. The owner rolls docgraph out, as with 0.11.4.
- **Keep the checker advisory.** Readability flags never block, and verify only refuses an edit that broke protected text.
- **Every injected fault the checker refuses today must still be refused:**
  - an edited frozen region;
  - a renamed linked heading;
  - the source changed after prepare;
  - an added code fence;
  - a copied protected sentence;
  - links the brief didn't offer.

  Port those tests.
- **Owner-facing reports name things in plain words,** not tracking codes.

## First steps

1. Read the lane C build report and the scripts listed above.
2. Propose a design to the coordinator: the docgraph commands and their JSON, which modules port, and how writing-docs calls them with a fallback. Write it to `docs/superpowers/specs/` in docgraph-mcp and tell the coordinator through herdr. The owner approves the design before you build.
3. After approval, build with tests, then report what changed and what writing-docs must change to call it.
