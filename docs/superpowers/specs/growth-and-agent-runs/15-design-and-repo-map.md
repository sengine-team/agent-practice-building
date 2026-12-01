# Component 15: design before code, and a generated repo map

**Job:** make each design step leave one file that a check can verify, and give every agent a short map of the repo that can't go stale because sprawl generates it.

**Plan:** [plan 15](../../plans/2026-11-24-design-and-repo-map.md). **Plugin:** `sprawl`. **Needs:**

- component 12, for the boundary invariants in the map and the shell scanner;
- component 10, for the scope budget and the decision-record lint this extends;
- the merge into master with the `sprawl` rename (decisions 42 and 44).

## The design flow

Each step leaves one file and one check.

| Step | File | Check |
|---|---|---|
| 1. Scope budget | the plan's `## Complexity budget`, as today | `sprawl plan-lint` |
| 2. Context map, only when a design crosses domain boundaries | `docs/design/*.cml` (Context Mapper) | `cm validate` (Apache-2.0, needs Java); each `BoundedContext` name must match a charter |
| 3. C4 model, optional | `docs/design/*.c4` (LikeC4 1.61, MIT) | `likec4 validate --json --max-warnings 0` and `likec4 format --check` |
| 4. Risks and trade-offs | tables in the design's decision record | `sprawl adr-lint` |
| 5. Decision record | `docs/adr/NNNN-*.md` in MADR 4.0 format | `sprawl adr-lint` |
| 6. Dependency matrix | `REPOMAP.md`'s matrix section | a new cycle needs a decision record |

The charters stay the model the code is checked against. LikeC4 is only for pictures.

**Design records.** A decision record with `kind: design` in its front matter is held to more rules than other records:

- it has MADR 4.0's sections, with at least two considered options;
- an ATAM-lite table with the columns scenario, quality attribute, priority and response measure, where a scenario without a response measure fails;
- a risk table with the columns risk, probability, impact, score and mitigation, where probability and impact run from 1 to 3, a score of 6 or more is red, and a red risk without a mitigation fails.

Other records keep today's rules, so the decision-records skill's short records still pass. The research note asked for two options in every record. The `kind: design` marker keeps that rule from breaking records written with no ceremony.

**Cycles need a decision.** A cycle is named by its modules, sorted and joined with `+`, such as `core+proofs+production`. A cycle that isn't in the baseline fails unless a design record lists it in front matter, as `accepts_cycles: [core+proofs+production]`.

## The repo map

`sprawl map` writes `REPOMAP.md`. The check fails when the file differs from what `sprawl map` would write, so it can't go stale. It holds:

- **one entry per module:** its `owns` sentence, its size in lines, the modules it imports and the modules that import it, and its top public symbols. Symbols are ranked the way Aider ranks them: by how many other modules use them, with ties broken by the PageRank of the defining file over the import graph;
- **the module matrix,** with cycles marked;
- **the invariants** from component 12's charters: `may_import`, `public` and `layer`.

It stays under about 2,000 tokens. When it's too long, each module shows fewer symbols, down to one. This follows matklad's ARCHITECTURE.md shape, but generated.

| Language | Edges | Symbols |
|---|---|---|
| Python | grimp, through sprawl's graph | names captured by component 3's import rules |
| TypeScript | dependency-cruiser, through sprawl's graph | named imports, from ast-grep import rules |
| Rust | `cargo metadata` for crates, cargo-modules for modules | `use` paths, from ast-grep |
| Shell | component 12's scanner: sourced libraries | functions called from other files, from the scanner |

Running another script, rather than sourcing it, resolves only when its path is a literal.

**Rulings against the research note:**

- The note also proposed `repomap.json`. It isn't built until a tool needs it, because no consumer reads it yet.
- The note named dependenpy 3.3 for Python's matrix. sprawl already reads the same edges from grimp, so no new tool is added.

**Try first.** Before building, run codebase-memory-mcp 0.12 (MIT) on a copy of one pilot repo. Its `get_architecture` comes closest to this map. Adopt it if its output covers the map's three parts in all four languages.

## Skill changes

- **design-module-boundaries** reads `REPOMAP.md` before proposing modules. It writes a context map only when the design crosses domain boundaries.
- **decision-records** writes design records with `kind: design`, the MADR sections, the ATAM-lite table and the risk table. It also records a new cycle in `accepts_cycles`.

## Not adopted

- **Structurizr Lite:** archived. The merged `structurizr` CLI is a fallback to LikeC4.
- **IcePanel:** its API is behind a paid plan.
- **adr-tools and log4brains:** stale or dormant.

## Research

[research_notes/growth-checks/design-and-refactoring-tools.md](../../../../research_notes/growth-checks/design-and-refactoring-tools.md), sections 15 and "Rust and shell scripts".
