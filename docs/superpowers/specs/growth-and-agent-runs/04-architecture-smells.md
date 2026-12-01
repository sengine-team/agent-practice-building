# Component 4: architecture smells

**Job:** catch the structural leftovers agents produce: half-finished migrations, shims that were never removed, and abstractions nobody needed. It also flags hotspots that only show up when import structure is combined with git history, and it gates API breaks and dead code.

**Plan:** [plan 3b](../../plans/2026-11-23-architecture-smells.md). **Plugin:** `growth-checks`. **Needs:** components 1, 3 and 2. This component also provides `Definition` and `definitions()`, which run ctags; component 5 reuses them.

## What it catches

| Smell | Rule | Severity |
|---|---|---|
| v2 beside the old version | Names that differ only by `_v2`, `new_`, `old_`, `legacy` or `_compat`, where both copies still have callers. It warns once the pair is 30 days old, or if the old copy gains callers. | warn |
| Dead shim | A module that is 90% or more re-exports, or carries a compat marker, and has 0 importers. | fail when new |
| Shim still in use | The same kind of module, but with importers. | warn |
| Abstraction with one implementation | A Protocol, ABC, interface, trait or pure virtual class with exactly 1 implementation outside tests. Seams listed in `[architecture] seams` are exempt. | warn |
| Pass-through and middle man | A function that only forwards its own arguments; a class where at least half the methods delegate. | warn |
| Repeated literal | The same path, port, socket name, URL or env-var name written in 2 or more modules. An allowlist applies. | warn |
| Unstable interface, full check | More than 10 dependents that changed together with the file more than 2 times. | warn |
| Crossing, full check | Fan-in and fan-out both above 4, counting only edges that changed together more than 2 times. | warn |
| Divergent change, full check | A file whose commits form 3 or more separate change clusters. | warn |
| API break, full check | griffe for each package in `public_packages`; cargo-semver-checks, compared with the merge base. | fail when new |
| Dead code, full check | knip, vulture, deptry and cargo-machete counts, ratcheted. | fail when new |

## Later

These were cut from the plan:

- The local process graph: cycles between daemons, and two processes writing the same state file.
- Ambiguous interfaces.
- A ratchet on config, env-var and flag reads.
- hadolint, squawk and syncpack.

## Research

[research_notes/growth-checks/architecture-smells.md](../../../../research_notes/growth-checks/architecture-smells.md)
