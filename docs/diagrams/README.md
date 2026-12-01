---
kind: process
status: active
---

# Triage inspector design examples

The [Agent Practices family pictures](family/README.md) show how the products fit together, the path from research to release, the hooks that fire at the end of a turn, and an agent run from start to end.

The [Salt component recipes](salt-patterns/README.md) cover native primitives, composed controls, and gaps that need another diagram or prototype.

These examples illustrate the flow skill's hypothetical triage inspector. Use the wireframe to review layout and the sequence to review the proposed interaction with the review operation.

| Example | Review question |
| --- | --- |
| [Wide and phone wireframe](triage-wireframe.svg) | Where do the queue, inspector, primary action, and focus go? |
| [Inspector sequence](sequence-triage-inspector.svg) · [PlantUML source](sequence-triage-inspector.puml) | What happens when the row opens, closes, or cannot be found? |
| [PGDP Prep Page order](pgdp-prep-page-order.svg) · [Salt source](pgdp-prep-page-order.puml) | How do the ledger, selected leaf inspector, status, and bottom controls fit on one page? |

## PGDP Prep panes in the Page order flow

The status controls, ledger, and inspector share a screen. The flagged folio keeps confirmation disabled. [Full-screen PNG](pgdp-prep-page-order.png) · [Composite source](pgdp-prep-page-order.puml)

### Find the flagged scan

![Page order ledger with the duplicate OCR folio marked on scan 019](pgdp-prep/ledger.svg)

The ledger highlights the selected scan and its duplicate flag. [Pane source](pgdp-prep/ledger.puml)

### Inspect the scan and review its folio

![Selected leaf inspector with preview, folio override, and role controls](pgdp-prep/inspector.svg)

The inspector puts the scan preview beside the edit context. The standalone render and full screen read the same pane source. [Pane source](pgdp-prep/inspector.puml) · [Salt composition guidance](/mnt/work/projects/agent-plugins/marketplace/plugins/agentic-design/skills/design-a-user-flow/references/salt-wireframes.md)
