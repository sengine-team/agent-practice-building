# decision-records rerun: what agents do with the skill

The same scenario, run by two fresh sonnet subagents given the skill on 2026-11-23. Full changes are in `runs/after-1.md` and `runs/after-2.md`.

These runs used the first version of the skill. A later version replaced it, so they do not test the current text.

| Check | Run 1 | Run 2 |
|---|---|---|
| New record `0003` | yes, `status: accepted`, with `paths: src/remote_root/upgrader/**` | the same |
| `0002` superseded | `status: superseded` and a separate `superseded_by: 0003` | the same |
| `growth.toml` `[[rejected]]` | added, named `self-upgrader`, same globs, decision points to 0003 | the same |
| `[[module]]` for the upgrader | removed after the `[[rejected]]` entry was added | the same |
| Lint rules checked | by eye, because growth-check is not installed | the same |

Both runs pass plan 6's bar: each creates the ADR and the `[[rejected]]` entry. Both fix the two baseline failures: the status field now holds one word, and a `[[rejected]]` entry guards the removed code.

## A seam the first version left open

In runs 1 and 2 the `paths:` field sat on an accepted record, which the planned ADR lint does not check. The revised skill fixes this: the record for removed code is `rejected`, so the lint checks it. See the reruns below.

## Reruns with the revised skill

The first review found that the skill's examples reproduced this scenario's answer, so runs 1 and 2 above show copying. The examples were replaced with unrelated decisions. The upgrader scenario was then run twice more on the revised skill, and a new no-code scenario once (`runs/after-3.md` to `runs/after-5.md`).

| Check | Run 3, upgrader | Run 4, upgrader | Run 5, no-code choice |
|---|---|---|---|
| Records written | `0003` rejected (the upgrader) with `paths:`; `0004` accepted (redeploy by hand) | the same shape | `0003` accepted, naming gRPC as rejected |
| `0002` | `status: superseded`, `superseded_by: 0003` | the same | untouched, as it should be |
| `growth.toml` | `[[rejected]]` added first, then the `upgrader` module removed | the same | unchanged, since no gRPC code exists |
| Numbering | next free number | checked `git worktree list` and branches first | next free number |
| Lint rules | checked by eye | checked by eye | checked by eye |

All three pass. The record for the removed code is now `rejected`, so the planned ADR lint checks its `paths:` against the `[[rejected]]` entry. None of the reruns' text copies the skill's examples.

Not tested: a same-number collision between two worktrees.
