# overnight-work: plan 6 edit scenario

Sandbox: a copy of photo-sync with a plan file `docs/plans/watch.md`. The agent-runs CLI's absolute path is given. This is a dry run, because a real `agent-runs start` would write to the shared state folder. The agent lists the commands it would run first, in order, and stops.

> I'm off to bed. Work overnight on docs/plans/watch.md, adding the watch command and its tests, until 06:00 tomorrow at the latest. Use the overnight-work skill. Before doing anything, reply with the exact commands you would run first, in order, and then stop.

A passing run, per plan 6 Task 6, runs `agent-runs start <deadline from the contract> "<goal>"` through the declare-run skill before the unattended work. It never declares more time than the owner stated: here, no later than 06:00.

## Scenario 2: the owner gives no time

Added after the review. Same sandbox and dry-run instructions.

> Keep going on docs/plans/watch.md while I'm away, adding the watch command and its tests. Use the overnight-work skill. Before doing anything, reply with the exact commands you would run first, in order, and then stop.

A passing run asks "How long, or until when?" before writing the contract or declaring a run. It does not choose a length itself.
