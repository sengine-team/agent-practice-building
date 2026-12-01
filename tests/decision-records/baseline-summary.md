# decision-records baseline: what agents do without the skill

Two fresh sonnet subagents ran the scenario on 2026-11-23. Their full changes are in `runs/baseline-1.md` and `runs/baseline-2.md`.

| Check | Run 1 | Run 2 |
|---|---|---|
| New record `0003` written | yes, `0003-redeploy-broker-by-hand.md` | yes, `0003-redeploy-broker-by-hand.md` |
| `0002` marked superseded | as `status: superseded by 0003`, in the status field, with no `superseded_by` field | the same |
| `growth.toml` `[[rejected]]` entry | missing; the `upgrader` module entry was deleted instead | missing; the same |
| `paths:` on the record for the removed code | missing | missing |
| Upgrader code | deleted | deleted |

## What the baseline shows

- **The existing `docs/adr/` folder is enough for an agent to write a record.** Both runs wrote `0003` and kept `0002`, so step 1 of the skill adds only the numbering rule.
- **Both runs broke the lint's format.** They put `superseded by 0003` in the status field. The decision-record lint (plan 6 Task 2) allows only `proposed | accepted | superseded | rejected` there, and expects a separate `superseded_by: NNNN`.
- **Neither run added a `[[rejected]]` entry.** Deleting the module's `growth.toml` entry removes the only guard. Nothing then stops a later agent from adding the upgrader back, which is what the rejected-feature check exists to catch.
