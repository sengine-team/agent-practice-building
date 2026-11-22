---
title: Owner conventions
kind: process
status: active
---

# Owner conventions

These rules apply only to the owner's tools and projects. Paths are relative to `/mnt/work/projects` on the owner's machines. In any other repository, follow that repository's own key map and component guidance instead.

## Keys in the owner's Omarchy tools

For the owner's Omarchy tools, arrows move and Ctrl performs app actions. Keep bare-letter shortcuts and Super unbound. Book Workbench uses Enter to accept the focused choice. Use the target toolkit's standard behavior for controls, text entry, and accessibility.

- Book Workbench maintains a single key map for its views. Its tests cover composition, caret movement, focused button activation, and key repeat. See “The full key map” in `book-workbench/docs/design-notes/2026-11-09-shell-proof-viewer.md` and the tests in `book-workbench/frontend/src/key-table.test.ts`.
- The pdomain word, line, and page worklists share Up, Down, and Enter. The project reuses the same behavior across comparable panels. See `pdomain/pdomain-ui/src/worklist/README.md`.
- The owner's Herdr configuration uses Ctrl+Alt with directional arrows for pane focus. See `machine-configuration-omarchy-main/herdr/config/config.toml`.

## Shared components in the owner's projects

For owner projects that use pdomain, check its shared shell, worklists, primitives, icons, and theme tokens before adding another component. See `pdomain/pdomain-ui/README.md`.
