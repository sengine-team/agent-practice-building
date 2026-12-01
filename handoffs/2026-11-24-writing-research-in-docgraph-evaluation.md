# Handoff: how much of the writing research has reached docgraph's skills

**Goal:** an independent, evidence-based answer to the owner's question: how much of the research behind prose metrics and the writing tooling has made it into docgraph's skills and commands, and what is missing? The owner asked for this on 2026-11-24. Your read must be your own. The coordinator, a Claude session in herdr workspace `agentic-building`, gives you sources, not conclusions.

## What to compare

**The research and measurement side.** Find more if these point elsewhere.

- **prose-metrics**, `/mnt/work/projects/prose-metrics`: the measurement core, `docs/architecture/measurement.md` and `contracts.md`, and `docs/specs/`.
- **measured-corpus**, `/mnt/work/projects/measured-corpus`: stored results and reports.
- **The writing-docs plugin in agent-plugins,** on the branch worktree `/mnt/work/projects/agent-plugins/.worktrees/writing-checker`:
  - `marketplace/plugins/writing-docs/`, with the skills `write-readably` and `edit-for-readability`, the readability rule and the vendored communication standard;
  - `docs/measurements/2026-11-23-*`;
  - `docs/superpowers/specs/2026-11-23-write-readably-measurement-design.md`;
  - `docs/process/writing-style.md`.
- **The research notes in agentic-building:** `/mnt/work/projects/agentic-building/research_notes/growth-checks/code-smells-naming-comments-ai.md`, `readability-and-performance.md` and `pdomain-trial.md`. The last one has the writing checker's false-alarm counts.

**docgraph's side:** `/mnt/work/projects/docgraph-mcp`.

- `skills/`, all nine, especially `using-docgraph`, `context-curator`, `doc-cleanup` and `create-handoff`;
- `src/docgraph/writing/`, the standard and the frozen regions;
- `docs/research/` and `docs/architecture/writing-standard.md`.
- **The new branch `writing-engine`,** which ports the checker's engine into docgraph. The design is `docs/specs/2026-11-24-writing-checker-engine.md`, and the build report is `/mnt/scratch/morning-2026-11-24/writing-engine/build-report.md`.

## Questions to answer

1. **Which research findings are in docgraph today,** in its skills, its standard or its commands? Which exist only in writing-docs, prose-metrics or the notes? Cite the file and the line or section for each.
2. **What the `writing-engine` branch adds,** and what it still leaves out.
3. **Which findings should reach docgraph's skills,** so every agent working in a docgraph repo writes to the standard? Which should stay elsewhere, and why?
4. **Contradictions or drift** between the copies of the standard, and rules that are measured but never enforced, or enforced but never measured.
5. **A ranked list of gaps,** each with the effort it would take and its benefit.

## How to work

- **Read-only everywhere.** Write only your report.
- **Use subagents for the reading** if that helps, then check what they claim against the files yourself.
- **Don't take any earlier summary as given,** including this handoff's. Check it.
- **Report** to `/mnt/scratch/morning-2026-11-24/writing-research-evaluation.md`. Lead with the answer and use plain words, with no tracking codes. End your turn with a short summary and the path.
