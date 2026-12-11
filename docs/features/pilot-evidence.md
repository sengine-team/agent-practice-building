---
kind: feature
status: active
last_verified: 2026-12-11
actors: [human, llm]
surfaces: [cli]
---

# Check a pilot claim

## Agent Index

- **Kind:** feature
- **Status:** active
- **Last verified:** 2026-12-11
- **Read when:** Identify the original case and the score for the guided plan.

## Sub-features

- `feat.check-pilot` (`human`, `llm` / `cli`) — Identify the original case and the score for the guided plan.

## How to get to it

Open the [worked decision guide](../../reports/design-decisions-from-local-cases.md) from the repository overview.
In the loan migration case, follow **Original case** and **Scored plans**.

## Driving it

Compare the prompt with the score and use the archived labels to identify plan A.

```bash
pilot=tests/pilot-runs/2026-11-22/refactor
rg -F "$pilot/control-prompt.txt" reports/design-decisions-from-local-cases.md > "$proof/pilot.txt"
rg -F "$pilot/score-output.txt" reports/design-decisions-from-local-cases.md >> "$proof/pilot.txt"
rg -in 'kiosk' "$pilot/control-prompt.txt" >> "$proof/pilot.txt"
rg -Fx "A=$pilot/guided-after-output.txt" "$pilot/score-labels.txt" >> "$proof/pilot.txt"
rg -F 'One owner | **Met.' "$pilot/score-output.txt" >> "$proof/pilot.txt"
rg -F 'Characterize first | **Partial.' "$pilot/score-output.txt" >> "$proof/pilot.txt"
cat "$proof/pilot.txt"
```

## Gotchas

Both plans earned credit for one checkout owner. The guided plan earned partial credit for describing existing behavior.
The scores measure written plans. The pilot did not run the library application.
