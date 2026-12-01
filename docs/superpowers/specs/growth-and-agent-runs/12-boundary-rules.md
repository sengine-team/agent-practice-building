# Component 12: boundary rules generated from charters

**Job:** turn each module's charter into import rules that a check enforces. A module may import only what its charter allows, other modules may use only its public entry files, and every existing violation is a dated exception that can only go away.

**Plan:** [plan 12](../../plans/2026-11-24-boundary-rules.md). **Plugin:** `sprawl`. **Needs:** component 3's charters and the merge into master with the `sprawl` rename (decisions 42 and 44). Components 13, 14 and 15 read the rules and the shell scanner this component adds.

## New charter fields

Each `[[module]]` in `sprawl.toml` gains five optional fields. The owner sets them, as with `owns`:

```toml
[[module]]
name = "proofs"
paths = ["src/book_workbench/proofs/**"]
owns = "Building and keeping proof PDFs for a title"
may_import = ["core", "production"]
public = ["src/book_workbench/proofs/__init__.py"]
external = ["pypdf"]
layer = "domain"            # optional, only in repos with real tiers
exceptions = [
  { import = "app.settings", reason = "settings move into core in plan X", expires = "2027-02-01" },
]

[layers]
order = ["app", "domain", "core"]   # top first
```

- **`may_import`** lists the modules this one may import. Every other module is denied.
- **`public`** lists the entry files other modules may import. A module with no `public` list exposes every file.
- **`external`** lists the third-party packages the module may use.
- **`layer`** is optional. A module may import only from its own layer or the layers listed after it in `[layers] order`, which runs from the top layer down.
- **`exceptions`** lists existing violations. An exception belongs to the importing module's charter. Each one names the imported target, a reason of at least five words and an expiry date. The target is written the way the language names it:
  - a dotted module in Python, such as `app.settings`;
  - a repo-relative file path in TypeScript and shell;
  - a `crate::` path in Rust;
  - a package name for a third-party import.

  An optional `from` glob narrows the exception to some of the module's files.

`consumers` must mirror the `may_import` lists of the other modules, and any mismatch is a finding. A module that doesn't set `consumers` isn't compared, and the `app` consumer keeps its existing meaning. A charter whose `paths` match no files is also a finding, an idea borrowed from ArchUnit.

Some imports and files are never checked. Imports from the standard library are never checked against `external`. Files in no module, and the `unassigned` and `tests` groups, are not checked as importers or as targets. The existing `[[boundary]]` table, which runs custom boundary commands, is unchanged.

## Rules are generated, never written by hand

`sprawl rules generate` writes each language's rule file from the charters into `.sprawl/rules/`. `--diff` prints what would change without writing, and `--charters <file>` reads the charters from a proposed file instead of `sprawl.toml`, which component 14's redesign proposal uses. The check fails when a file on disk differs from what the generator would write. A hook in Claude, Codex and Grok denies direct edits to those files. So the only way to widen a rule is to change a charter, and charter changes are owner decisions.

| Language | Rule file and tool | What sprawl checks itself |
|---|---|---|
| Python | import-linter 2.17 (BSD-2): one `forbidden` contract per module, with exceptions as `ignore_imports` and unmatched ignores reported as errors | `public`, `external`, expiry dates |
| TypeScript | dependency-cruiser 18.9 (MIT): one `forbidden` rule per module, with `pathNot` for public files | `public`, `external`, expiry dates |
| Rust | cargo-deny 0.22 (MIT/Apache) `bans` per crate; cargo-modules 0.28 (MPL-2.0) `dependencies --acyclic` and `orphans --deny` inside a crate | module edges parsed from cargo-modules' `dependencies` DOT output, read without `--acyclic`, against `may_import`, since nothing on stable Rust forbids sibling imports |
| Shell | shellcheck 0.11 with `-x`, so every `source` path resolves | the whole rule set, from `sprawl sh-scan` |

**The shell scanner.** `sprawl sh-scan` reads `shfmt --to-json` (mvdan/sh 3.14, BSD-3). For each script it records the files it sources, the functions it defines with their byte ranges, and the commands it calls. In shell a module is a sourced library file, and its interface is the functions it defines under one prefix. Components 13 and 15 reuse the scanner.

**Exceptions only shrink.** sprawl checks the exceptions in all four languages the same way. An exception past its `expires` date fails. An exception that no longer matches any import also fails, so the owner removes it. The count of imports between each pair of modules goes into a baseline section that can only fall.

## Findings

| Finding | Fails when |
|---|---|
| `boundary` | an import breaks `may_import`, `public`, `external` or `layer`, or a native tool such as `cargo modules dependencies --acyclic` reports a cycle or an orphan |
| `boundary-exception` | an exception has expired or matches nothing |
| `charter-mismatch` | `consumers` and the other charters' `may_import` lists disagree |
| `charter-empty` | a charter's `paths` match no files |
| `rules-stale` | a generated rule file differs from what the generator writes |

Each message carries the module's `owns` sentence and a fix hint, through import-linter's `broken_contract_guidance` in Python and the same wording in the other three languages. All five start in observe mode, like every other signal.

## Skill change

**design-module-boundaries** writes `may_import`, `public`, `external` and `exceptions` into the charter it proposes. For each import between two modules that the design wants gone, it sets a numeric target, and the baseline ratchets the count toward it.

## Rejected as gates

- **tach:** `tach sync` accepts violations instead of recording them.
- **Sheriff and Nx:** they assume barrel files or an Nx workspace.
- **jQAssistant:** GPL and the JVM.
- **Erode:** an LLM judges each diff, so results don't repeat, and it needs a cloud key. Its idea of proposing a model patch is kept in component 14's redesign proposal.
- **cargo_pup:** it needs nightly Rust and compiler internals, so it is a trial at most.

## Research

[research_notes/growth-checks/design-and-refactoring-tools.md](../../../../research_notes/growth-checks/design-and-refactoring-tools.md), sections 12 and "Rust and shell scripts".
