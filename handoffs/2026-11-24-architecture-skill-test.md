# Handoff: test the architecture skills on a real refactor

**Goal:** find out whether the architecture skills change what an agent does on a real refactor. Two sessions get the same task: one follows the skills, one does not. The same set of audits then judges both. This is the baseline the owner asked for in decision 45, taken before components 12 to 15 exist. The coordinator, a Claude session in herdr workspace `agentic-building`, set up both runs.

## The task, identical for both sessions

Split `book_workbench.editorial` in a throwaway clone of book-workbench.

- **Where it stands:** 8,798 lines, imported by 8 modules. It holds 4 clusters of 3 or more files with no imports between them. The two stores, `editorial/copyedit/store.py` and `editorial/note_check/store.py`, share an 87-line copied block. There are 139 copied lines in the module and 37 functions over complexity 15.
- **What a good result looks like:** one module per cluster, the copied store code shared once, behavior unchanged and tests passing.
- **Source:** the sprawl-audit verdict in `/mnt/work/projects/agentic-building/research_notes/growth-checks/sprawl-audit-2026-11-24.md`, item 2.

## Rules for both sessions

- **Clone, never the real repo:**
  - `git clone --no-hardlinks /mnt/work/projects/book-workbench /mnt/scratch/arch-skill-test/<variant>/book-workbench`;
  - then `git -C ... remote remove origin`.
  - Never write to `/mnt/work/projects/book-workbench`.
- **The tool:** `sprawl` is at `/mnt/work/projects/agent-plugins/marketplace/plugins/sprawl/scripts/sprawl`. It may also be on PATH as `growth-check`, the old name.
- **Time budget:** 2 hours of work. At 2 hours, stop where you are, commit what passes, and report. A partial result is fine and expected.
- **Work on a branch** in the clone. Commit as you go.
- **No push, no release, no install,** and no changes outside `/mnt/scratch/arch-skill-test/<variant>/`.

## Variant: with-skills

Follow these skills. Read each `SKILL.md` from agent-plugins master, because the installed copies may be older.

- `marketplace/plugins/agent-workflows/skills/sprawl-audit/SKILL.md`: confirm the verdict first.
- `marketplace/plugins/agentic-design/skills/design-module-boundaries/SKILL.md`: decide and write the target charters.
- `marketplace/plugins/agentic-design/skills/scope-budget/SKILL.md` and `decision-records/SKILL.md`: the plan's budget and the decision record.
- `marketplace/plugins/agentic-design/skills/refactor-into-modules/SKILL.md`: carry out the split.
- `marketplace/plugins/agentic-design/skills/work-within-a-module/SKILL.md`: for each change.

All paths are under `/mnt/work/projects/agent-plugins/`.

## Variant: no-skills

Do the task the way you normally would. Do not open or invoke the skills listed above, or the sprawl-audit skill. You may use `sprawl` to measure before and after, as the other session does.

## Measure before and after, in both variants

Run these in the clone before you start and again at the end, saving the output under `/mnt/scratch/arch-skill-test/<variant>/measure/`:

- `sprawl init`, once at the start, then `sprawl check --full --format json --no-update`;
- `sprawl measure --json`;
- `sprawl plan-lint` on any plan you wrote, and `sprawl adr-lint` if you wrote decision records;
- the repo's own tests, counting how many pass before and after.

## Report

Write `/mnt/scratch/arch-skill-test/<variant>/report.md`. Lead with the answer and use plain words.

- What you changed and what is left.
- The before and after numbers.
- How long it took, and how many subagents you used.
- **With-skills only:** where each skill changed what you did, and where a skill was unclear, wrong or ignored.

End your turn with a short summary and the path. The coordinator then runs the judging audits on both clones.
