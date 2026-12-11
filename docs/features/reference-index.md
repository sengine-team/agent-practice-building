---
kind: feature
status: active
last_verified: 2026-12-11
actors: [human, llm]
surfaces: [cli]
---

# Choose a reference

## Agent Index

- **Kind:** feature
- **Status:** active
- **Last verified:** 2026-12-11
- **Read when:** Open the page for a design or writing decision.

## Sub-features

- `feat.choose-reference` (`human`, `llm` / `cli`) — Open the local page or the plugin pointer named by a decision.

## How to get to it

Start at the [reference index](../../references/README.md).
CLI design and checking writing live in this repository.
The other rows name a page in the `agentic-design` plugin.

## Driving it

Confirm the command-line and writing rows open local pages, and that the UI patterns row stays a plugin pointer.

```bash
rg -F '| Design or review a command-line interface. |' references/README.md > "$proof/references.txt"
rg -F '[CLI design](cli-design.md)' references/README.md >> "$proof/references.txt"
rg -F '## Give inputs and operations clear names' references/cli-design.md >> "$proof/references.txt"
rg -F '| Check a document with reproducible evidence and keep its protected text intact. |' references/README.md >> "$proof/references.txt"
rg -F 'Protected text must survive an edit unchanged.' references/checking-writing.md >> "$proof/references.txt"
rg -F 'skills/design-a-user-flow/references/ui-patterns.md' references/ui-patterns.md >> "$proof/references.txt"
cat "$proof/references.txt"
```

## Gotchas

A pointer page does not contain the reference body. Open the path written on that page, starting from the root of the `agentic-design` plugin.
Examples in CLI design that use `check` or `tool` show a command shape. They are not programs in this repository.
The writing checker itself lives in the `writing-docs` plugin. `references/checking-writing.md` records the four-step pattern and the protected-text rule.
