# Component 5: portfolio of packages, libraries and repos

**Job:** run once a week across all active repos. It writes proposals backed by evidence, and never acts on them. The proposals cover:

- promoting a module to a package;
- extracting a shared library;
- syncing copies that have drifted apart;
- removing stale copies;
- declaring links between repos that already exist but are not declared;
- splitting a repo;
- watching how fast git history grows.

A "repo" can be a monorepo with several packages. Promoting a module to a package inside the same repo is usually the first step, and it is a separate decision from splitting a repo.

**Plan:** [plan 4](../../plans/2026-11-23-portfolio-scan.md). **Plugin:** `growth-checks` (`growth-check portfolio`). **Needs:** components 1, 3, 2 and 4.

## Proposals

| Proposal | Rule | Evidence over time |
|---|---|---|
| Promote to package | All four hold: the module is pure (no imports from the rest of the app); it has 2 or more consumers; its instability is 0.3 or less and lower than each consumer's; and it has tests of its own. | 4 weeks in a row |
| Extract a library | The same code is copied into 3 or more repos, or the same helper is rewritten in 3 or more repos, confirmed by a purpose rule. Component 6's library search runs first, and "use the stdlib or an existing library" beats "build a toolkit". | 4 weeks in a row |
| Sync drift | In a copied group, one copy changed in the last 30 days and the others did not. | at once |
| Remove stale copy | A copy of 500 or more lines across repos, where one side has been untouched for 90 days. | at once |
| Declare a link | A `sys.path` insert, `importlib` load or tracked symlink that points into another repo. | at once |
| Split a repo | Groups of modules where at most 10% of commits touch both, over 6 months, with 20 or more commits each, and one more difference: toolchain, fewer than 20% shared dependencies, or `risk = "security"`. | 8 weeks in a row |
| History growth | git-sizer's level of concern rises, or the repo grows more than 20% in a week. | at once |

The report leads with proposals. Each proposal names its next step: refactor-into-modules, library search, or git filter-repo or josh, which keep history. Rules that have not yet held long enough are listed as "watching (n of N weeks)".

## How it runs

- The repo list comes from `portfolio.toml`, which names roots and exclusions.
- A repo is active if it has commits in the last 60 days.
- Worktrees and clones count once.
- Each week writes a snapshot JSON, and streaks are read from those snapshots.
- The scan never writes inside a scanned repo.
- The weekly timer is proposed to main's config repo.

## Later

These were cut from the plan:

- merge-back proposals, for repos that change in lockstep;
- the wrong-abstraction rule: don't extract a copy that has grown branches for one caller.

## Research

- [research_notes/growth-checks/modules-packages-reuse.md](../../../../research_notes/growth-checks/modules-packages-reuse.md)
- [research_notes/growth-checks/crossrepo-scan.md](../../../../research_notes/growth-checks/crossrepo-scan.md)
