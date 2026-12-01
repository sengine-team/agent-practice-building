# Component 3: module scope

**Job:** notice when a module takes on a second job. The module is then due for a refactor before more is added to it.

**Plan:** [plan 3](../../plans/2026-11-23-module-scope.md). **Plugin:** `growth-checks`. **Needs:** component 1. This plan also adds the single ast-grep scan that components 2, 4, 5 and 6 reuse.

## The charter

Each `[[module]]` in `growth.toml` can say what the module is for:

```toml
[[module]]
name = "proofs"
paths = ["src/book_workbench/proofs/**"]
budget_lines = 9000
reason = "Owner set 2026-11-23"
owns = "Building and keeping proof PDFs for a title"
capabilities = ["files", "subprocess"]
consumers = ["production", "app"]
risk = "normal"            # or "security"; component 5 reads it
```

`init` fills `capabilities` and `consumers` from what it detects and leaves `owns` empty. The owner writes `owns`, and until then the module gets a `no-charter` warning. Widening a charter is the open way for a module to take on a new job, and the owner sees every such change as a `config-change` warning.

## Signals

| Signal | Points | Fires when |
|---|---|---|
| Unconnected clusters in the module's import graph | 2 | 5 or more files and clusters ÷ files above 0.2 (Designite's threshold); or a new cluster of 3 or more files |
| New capability | 2 | a new import of subprocess, network, database, UI, LLM SDK, crypto, system-bus or browser code that the charter and baseline don't list |
| New consumer | 1 | a module the charter and baseline don't list starts importing this one |
| Public surface growth | 1 | exports, routes and CLI commands grow more than 30%, or a new kind appears, such as the first HTTP route |
| File-name prefix groups | 1 | a flat folder holds 2 or more groups of 3 or more files with the same prefix that don't import each other |
| Co-change across modules, full check only | 1 | a file pair in two modules shares 5 or more commits with coupling of 30% or more. History must have 20 or more commits, and commits touching more than 30 files are skipped. |

A module that scores **3 or more is due for a refactor**. In enforce mode that is a fail; in observe mode it is a warning. The message tells the agent to stop adding to the module and use `refactor-into-modules`, or to ask the owner to widen the charter.

## Shared settings this component defines

- `[growth] generated` and `[growth] vendor` globs. These files are left out of every signal and smell.
- `rules/sgconfig.yml`, which lists every ast-grep rule folder. One scan runs per check.
- Python import rules capture the imported names. Component 6 counts them.

## Research

[research_notes/growth-checks/modules-packages-reuse.md](../../../../research_notes/growth-checks/modules-packages-reuse.md): the Designite, Arcan, Mo/Cai/Kazman and code-maat thresholds.
