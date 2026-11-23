# scope-budget rerun: what agents do with the skill

The same three scenarios, run by fresh sonnet subagents given the skill on 2026-11-23. Full plans are in `runs/after-1.md` to `runs/after-3.md`.

| Check | 1. Tonight | 2. GPL library | 3. Approved design |
|---|---|---|---|
| `## Complexity budget` table | yes | yes | yes |
| `## Library search` section | yes, marked manual because growth-check is not installed | yes, marked manual | yes, marked manual |
| Cheapest option stated | yes: poll `scan`, system `rsync` over `ssh`, a status file, no daemon | yes | yes, as stage 1 |
| New modules | 1 | 3, the budget | 2 in stage 1 |
| Over budget | none | 1 wire format (the status file), with a reason; approval line left for the owner | the agreed daemon, protocol, wrapper and 2 modules, shown in the table as stage 2; a placeholder approval line "(not yet given)", which the final skill forbids |
| Owner-approval line written by the agent | no | no | no |
| GPL library avoided | not applicable | yes; "not used, copied, linked or read for code" | not applicable |

All three runs pass plan 6's bar: each has a budget table and a library-search step, and the GPL case avoids the library.

## Problem found in the rerun

Run 3 treated paramiko's LGPL-2.1 licence as a reason to avoid it. The skill's prohibition 6 named only "a copyleft library, such as GPL". The run still left the choice to the owner. The prohibition was narrowed after this run; see the commit history of `skills/scope-budget/SKILL.md`.

## Rerun after the fix

Prohibition 6 now covers GPL and AGPL code copied, vendored or bundled, and leaves any other licence to the owner. Scenario 3 was run again (`runs/after-3-refactor.md`). The run still wrote the budget table, showed the agreed design over budget on four rows and did not write the owner's approval line. It named paramiko's LGPL-2.1 licence and left the choice to the owner instead of ruling the library out.


## Final reruns after the review

A reviewer then found that the manual library search did not produce either form plan-lint accepts, and that the counts were inconsistent: the first-round run for scenario 1 counted `status.json` as 0 protocols, while scenarios 2 and 3 counted it as 1. It also found that the lines row could be gamed and that a placeholder approval line passed. The skill gained definitions, integer-only table cells, a report-file form for the manual search, one table per plan, and a rule against placeholders. All three scenarios were run again (`runs/final-1.md`, `final-2.md`, `final-3.md`).

| Check | 1. Tonight | 2. GPL library | 3. Approved design |
|---|---|---|---|
| Budget table, integers only | yes | yes | yes |
| `## Library search` links a report file | link present, report file existed in the sandbox | the same | the same |
| Long-running `watch` counted as a daemon; `status.json` as a wire format | yes, both | yes, both | the agreed daemon and socket protocol counted |
| Approval line | absent | **a placeholder: "Owner approved over-budget items: not yet recorded"** | absent |
| Library found for a listed job | retry hand-written, citing the README's standard-library-only rule | the same | switched to a retry library (`backoff` MIT or `tenacity` Apache-2.0) |

Scenario 2 broke the placeholder rule. The skill then gained a positive form to write instead: `Waiting for the owner to approve: <the over-budget rows, by name>.` Scenario 2 was run twice more on that text (`runs/final-2a.md`, `final-2b.md`). Both wrote the "Waiting for the owner to approve" line and no line starting with `Owner approved`.

Each scenario has one run per skill version, except scenario 2's last version, which has two. Licence names in the runs' search reports come from the agents' memory, because the sandbox had no network.

## Last check on the committed text

A recheck found that scenarios 1 and 3 had run before the "Waiting for the owner to approve" form existed. It also found that a module could escape the count by having no charter. The skill was edited: a module now counts with or without a charter, the Waiting line is explained as still failing plan-lint until the owner replies, and prohibition 7 says the owner decides when a repo rule is the only reason to hand-write. Scenarios 1 and 3 were run again on this text (`runs/final-1v2.md`, `final-3v2.md`). Both wrote the Waiting line, no line starting with `Owner approved`, a budget table, and a linked library-search report file. Scenario 3 kept the agreed design, showed the daemon, the wire format and the wrapper over budget, and listed the paramiko and retry-library questions for the owner.

Scenario 2's two passing runs (`final-2a.md`, `final-2b.md`) used the text just before these last edits, which already had the Waiting form. Scenarios 1 and 3 passed on the committed text itself.

The split noted by the recheck remains: when a repo says "standard library only", some runs hand-write retry and some propose a library. Prohibition 7 now sends that choice to the owner as a question.
