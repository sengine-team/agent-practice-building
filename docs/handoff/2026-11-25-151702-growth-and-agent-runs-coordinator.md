---
kind: handoff
status: "active"
created: "2026-11-25"
created_at: "2026-11-25T15:17:04Z"
owner: ntw
branch: growth-checks-design
scope: growth-and-agent-runs
worktree: /mnt/work/projects/agentic-building
base_commit: b42327b7aa8af9d911b4daf955fc4d7357fddef3
supersedes: ""
handoff_reason: user_requested
host: claude-code
---

# Handoff: growth checks (sprawl) and agent runs, after the 2026-11-25 releases

## Goal

Keep agentic codebases from sprawling. Two tools do it:

- **sprawl**, renamed from growth-check, checks a repo's growth;
- **agent-runs** watches long agent runs.

Both are in agent-plugins. The design, the decisions and every follow-up live in this repo. The owner works by multiple-choice questions with a recommendation, and wants plain words, never tracking codes.

## Done

- **Every component of the roadmap is built, released and installed on Claude, Codex and Grok,** all from agent-plugins master `739e769`:
  - components 1 to 11;
  - the sprawl core split into nine modules;
  - the ceiling, soft-target and repeated-raise checks;
  - component 12, boundary rules generated from charters.

  Both tools run in observe mode. The pin is shared-devtools `77f5ce6`. See `/mnt/scratch/overnight-2026-11-25/c12-merge.md`.
- **docgraph 0.12.0 is released and installed,** with the writing engine. writing-docs calls it, and falls back to its own scan when it is missing. See `/mnt/scratch/morning-2026-11-24/release-docgraph.md`.
- **book-workbench was refactored for real overnight** on its branch `refactor/cleanup`, now at `4ec77b1`. Its master was not touched. See `/mnt/scratch/overnight-2026-11-25/bw-report.md`.
- **The `agent_runs` redesign is proposed,** with no code moved: agent-plugins branch `agent-runs-redesign`, `915466e`. See `/mnt/scratch/overnight-2026-11-25/ar-report.md`.
- **Research:** `research_notes/growth-checks/design-and-refactoring-tools.md`, which covers components 12 to 15 and Rust and shell, and `research_notes/language-choice/`, which is for later.

## Not done: waiting on the owner

1. **book-workbench:**
   - fast-forward master to `refactor/cleanup`;
   - approve the `editorial` split's three charters, which accepts its 14 dated exceptions and 13 import-linter ignores;
   - decide the `wiring.py` move into `composition`, and `editorial` being over the 4,000-line ceiling.

   The list is in the overnight report's first section, `research_notes/growth-checks/overnight-2026-11-25-report.md`.
2. **The `agent_runs` redesign:** five questions in its plan. Its ceiling sign-off expires 2026-12-24.
3. **Restart long-running sessions** to load the new plugins and docgraph.
4. **Deployment loose ends:**
   - shared-devtools' committed docgraph pin still says 0.11.1;
   - the lock's `default_plugins` omits `outlook` and `agentic-design`.

## Not done: work that is ready to start

- **Components 13 to 15:** moves with safety nets, staged refactor plans, and design before code with a repo map. Specs and plans are in `docs/superpowers/specs/growth-and-agent-runs/` and `docs/superpowers/plans/2026-11-24-*.md`. Build them after the owner says go.
- **Component 12's parked items,** in `/mnt/scratch/overnight-2026-11-25/c12-report.md`:
  - stale exceptions that mix languages are not reported;
  - the fast boundary sources run without charters;
  - `rules-stale` runs only in `check --full`;
  - Rust needs `Cargo.toml` in the source globs.
- **The docgraph sandbox defect:** `writing prepare` reports success for a session folder outside `/mnt/work`, but the caller never sees it. It is written up as an issue in docgraph-mcp's `docs/issues/`.
- **The evaluator's docgraph writing gaps,** in `/mnt/scratch/morning-2026-11-24/writing-research-evaluation.md`. The smallest is a writing step in the `using-docgraph` skill.

## Failed approaches and lessons

- **Every limit raise was allowed and logged, but nothing counted them.** The sprawl core reached 16,000 lines through 20 raises in 16 hours. The repeated-raise and ceiling checks now catch this. Don't approve a second raise; propose a redesign instead.
- **pytest's default temp folder filled `/tmp`'s inodes three times.** agent-plugins' tests now default to `/mnt/scratch`. Tell lanes to keep temp files on scratch.
- **A charter-only split shows crossing imports as new.** Under decisions 47 and 53 they become dated exceptions, and they need the owner's approval of the charters.
- **A move into an existing module is new by design.**
- **Lanes sometimes write a report before committing.** Check the commit exists before marking a row passed.

## Decisions

Owner decisions 1 to 57 are in `docs/superpowers/specs/growth-and-agent-runs/decisions.md`, newest first. Its "What is open now" section is out of date after decision 48: re-derive it from this handoff.

## State

- **agent-plugins:** master `739e769`, clean and pushed.
- **This repo:** branch `growth-checks-design`, local only with no remote.
- **Lane worktrees in agent-plugins** (`.worktrees/`) are merged except `agent-runs-redesign`. The git-cleanup skill can reap the merged ones once the owner says so.
- **book-workbench** has its own coordinator in herdr pane `w8Z:p1A` and its own lanes. They are not this session's to close.

## Pointers

- `research_notes/growth-checks/overnight-2026-11-25-report.md`: the latest report and the owner's list.
- `docs/superpowers/specs/growth-and-agent-runs/README.md`: the components table.
- `docs/superpowers/specs/growth-and-agent-runs/decisions.md`: every decision.
- `handoffs/`: briefs given to other sessions tonight.
- `/mnt/scratch/overnight-2026-11-25/`: the contract, inventory, progress log and every lane report.

## Resume steps

1. Read the overnight report's owner list and this handoff's "waiting on the owner" section.
2. Ask the owner, by multiple choice with recommendations, which of those to settle first.
3. Before starting any lane, check `/tmp` inodes with `df -i /tmp`, and tell lanes to keep temp files on `/mnt/scratch`.
