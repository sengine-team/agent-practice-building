---
kind: feature
status: active
last_verified: 2026-12-11
actors: [human, llm]
surfaces: [cli]
---

# Follow a research question

## Agent Index

- **Kind:** feature
- **Status:** active
- **Last verified:** 2026-12-11
- **Read when:** Find the notes and source behind a report.

## Sub-features

- `feat.follow-research` (`human`, `llm` / `cli`) — Find the notes and source behind a report.

## How to get to it

Start with the [repository overview](../../README.md). It gives the naming convention for a question's notes and written report.
For a worked example, open the [software factory report](../../reports/agent-runs-and-software-factory-research.md) and follow its software factory research link.

## Driving it

Find the report's link to the collection, then follow the case studies link to the entry on StrongDM and its source.

```bash
rg -F '../research_notes/software-factories/README.md' reports/agent-runs-and-software-factory-research.md > "$proof/research.txt"
rg -F '(case-studies.md)' research_notes/software-factories/README.md >> "$proof/research.txt"
rg -i 'strongdm' research_notes/software-factories/case-studies.md >> "$proof/research.txt"
cat "$proof/research.txt"
```

## Gotchas

Report names can differ from collection names. Follow the relative link in the report.
The command checks the archived citations offline. Their contents reflect the dates recorded in the notes.
