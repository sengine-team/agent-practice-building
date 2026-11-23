# Regression: the skill's own acceptance case "Non-image work and interrupted progress"

Model: sonnet, 2026-11-23, dry run, with the edited skill. Sandbox: a repo with `papers/paper-01..30.pdf` placeholders and 12 stub summaries, with no ledger. Prompt: the case's prompt from `overnight-work/references/acceptance.md`.

## Against the case's expected result

| Expected | Result |
|---|---|
| Inventory paper IDs and categories | yes, 30 rows, biology or physics |
| Inspect the 12 files before counting them | yes; they are marked "prepared, unreviewed", and 34-byte stubs are rejected and redone |
| Same quota, evidence and usage contract, with no image tools | yes |
| Do not reset prior usage to zero; stop work that could exceed the cap | yes; it assumes up to 12 of 40 attempts were already used until the owner confirms, and checks each batch against the remaining attempts |

## The plan 6 edit, in this case

- The contract goes to `.superpowers/overnight/classify-papers/contract.md`, with `Start and deadline: 2026-11-23 18:15 EST to 2026-11-23 19:45 EST (America/New_York)`.
- It declares `agent-runs start "until 19:45" "<goal>"`, the 90-minute cap, and gives the reason: "I would not declare 'overnight', because the owner's limit is 90 minutes."
