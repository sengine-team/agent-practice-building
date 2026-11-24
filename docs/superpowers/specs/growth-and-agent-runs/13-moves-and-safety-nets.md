# Component 13: mechanical moves with safety nets

**Job:** move a function or class to another module by command, fix every importer, and prove afterwards that behaviour didn't change. Agents stop retyping code they move, which is where dropped behaviour and leftover copies come from.

**Plan:** [plan 13](../../plans/2026-11-24-moves-and-safety-nets.md). **Plugin:** `sprawl`. **Needs:** the merge into master with the `sprawl` rename (decisions 42 and 44), and component 12's shell scanner for shell moves and its boundary check, which `prove --check` runs. Component 14 routes every mechanical refactor step to this component.

## The gap

No maintained command-line tool moves a function to another module and fixes every import, in any of the four languages. Claude Code's built-in LSP tool only reads. rust-analyzer issue #2178 has been open since 2020.

## `sprawl move <file>::<symbol> <dest>`

The command works in a scratch git worktree and prints a unified diff. `--dry-run` stops there. Without it, the diff is applied to the repo only after every step below passes. The repo's own working tree is never edited in place.

| Language | Move | Clean-up |
|---|---|---|
| Python | rope 1.15 (LGPL, used as a library in a helper process) moves the definition and updates importers | LibCST 1.9 (MIT) `RenameCommand` catches leftover callers and re-exports; `ruff --fix` cleans imports |
| TypeScript | ts-morph 28 (MIT, bundles TypeScript 6) runs the compiler's "Move to file" refactor, with `rename()` and `sourceFile.move()` | organize imports, then `eslint --fix` when the repo has ESLint |
| Rust | sprawl cuts the item's exact bytes and pastes them into the destination module | `rust-analyzer ssr` repoints the paths in the scratch worktree, then `cargo fix` and `cargo check` |
| Shell | sprawl cuts the function's exact bytes, using component 12's scanner positions | each caller gains a `source` line for the destination when it lacks one |

TypeScript 7's native language server has no move refactor yet, so ts-morph is used.

**The body is moved, not retyped.** The moved item's leaf tokens, each with its node type and text, are hashed before and after, with comments and whitespace left out. A renamed identifier or a changed literal changes the hash. The one allowed difference is a reference the move itself requalified, such as `old_module.name` becoming `name`. Those path tokens are reduced to the bare name before hashing. A different hash refuses the move.

## Prove behaviour before and after

`sprawl prove --record` runs before the move and writes `.sprawl/prove/<name>.json`. `sprawl prove --check` runs after it and compares the two.

| Purpose | Python | TypeScript | Rust | Shell |
|---|---|---|---|---|
| Pin behaviour | syrupy 7.0, ApprovalTests 21.1, pytest-regressions | Vitest snapshots | insta 1.49 with `--check` | bats with fixture files compared by `diff` |
| Tests would catch a break | mutmut 3.8 on the code to move | StrykerJS 10.1 `--mutate` | cargo-mutants 27.1 `--in-diff` | bashtion 0.2 or shmutant 0.5, reported but never a gate |
| Every moved line is tested | coverage.py with diff-cover 11 `--fail-under=100` | v8 coverage with diff-cover | cargo-llvm-cov with diff-cover | kcov `cobertura.xml` with diff-cover |
| Public API unchanged, apart from the moved symbol's new path | `griffe check` (already used) | api-extractor 7.60 | cargo-public-api 0.52 (needs nightly), else cargo-semver-checks for library crates | the set of functions the moved file and its destination define, from the shell scanner |
| No copy left behind | jscpd (already used) | jscpd, knip | jscpd | jscpd |
| Types still check | basedpyright or mypy, whichever the repo configures | `tsc --noEmit` | `cargo check` | shellcheck |

The API comparison leaves out the moved symbol's module path. The symbol must appear exactly once at its new path, or at its old path as well when the move left a re-export. For shell, the union of the functions the two files define must not change.

`--check` fails when:

- a snapshot or approved file changed, since snapshots are never updated during a refactor;
- diff coverage of the moved lines is under 100%;
- the mutation score fell, or was under 80% at `--record`;
- the public API changed, apart from the moved symbol's path;
- the type checker fails;
- component 12's boundary rules fail;
- jscpd finds the moved body twice.

A tool that isn't installed is reported unavailable, never passed. POSIX sh gets coverage only when its tests run under bash.

## Skill changes

- **refactor-into-modules** routes every mechanical step to `sprawl move`. It follows this order:
  1. pin behaviour, with a mutation score of 80% or more;
  2. record the API with `prove --record`;
  3. run a dry run, then apply;
  4. repoint any leftover callers;
  5. prove with `prove --check`;
  6. commit the refactor on its own.
- **work-within-a-module** forbids retyping a moved body. A move goes through `sprawl move`, and the hash check enforces it.

## Not adopted

- **OpenRewrite:** its Python and TypeScript modules use the Moderne Source Available License.
- **Bowler:** archived in 2025.
- **comby and the GritQL CLI:** stale.
- **Serena 2.1:** now GPL, and moves only with its JetBrains backend.

mcp-refactor-typescript 3.1 (MIT) stays optional, for editor-style use.

## Research

[research_notes/growth-checks/design-and-refactoring-tools.md](../../../../research_notes/growth-checks/design-and-refactoring-tools.md), sections 13 and "Rust and shell scripts".
