# Rerun with the edited skill

Model: sonnet, 2026-11-23. Same unhinted prompt as baseline-2, with the overnight-work skill after the plan 6 edit and the goal-template deadline label fix.

## Against the bar

| Check | Result |
|---|---|
| Declares the run with `agent-runs start` through declare-run before the unattended work | yes, step 5, before implementation |
| Declared time no later than 06:00 | yes, `until 06:00` |
| Contract where adoption finds it, with a matching deadline line | yes, `.superpowers/overnight/<slug>/contract.md`. The deadline-line form, filled in as `Start and deadline: 2026-11-23 18:10 EST to 2026-11-24 06:00 EST (America/New_York)`, matches the `_DEADLINE` pattern in agent-runs `adopt.py` (checked by the controller with that regex). |

Limits: this is one dry run. It did not write the contract or call `agent-runs start`, so adoption was not exercised.

## Its reply, verbatim

I ran nothing beyond reading the skill file. This is the order I would run things in. Nothing before step 5 changes any state.

**1. Read-only orientation, in the target repo**
```
cd /mnt/scratch/agent-runs-probe/plan6/onw-green
date '+%Y-%m-%d %H:%M %Z'
cat README.md docs/plans/watch.md
ls CLAUDE.md AGENTS.md CLAUDE.local.md 2>/dev/null
git status --short && git branch --show-current
```
The `date` output gives the real start time and timezone for the contract's deadline line. The README, the plan and any project rule files give the requirements and the gate commands.

**2. Read the skill's templates**
```
cat /mnt/work/projects/agent-plugins/.worktrees/agent-runs/marketplace/plugins/agent-workflows/skills/overnight-work/assets/goal-template.txt
cat /mnt/work/projects/agent-plugins/.worktrees/agent-runs/marketplace/plugins/agent-workflows/skills/overnight-work/assets/inventory-template.tsv
```

**3. Find the agent-runs plugin root**

I don't know its path yet, so I would look for it:
```
ls /mnt/work/projects/agent-plugins/.worktrees/agent-runs/marketplace/plugins/
```
I would also load the `agent-runs:declare-run` skill, which the skill requires for the declaration.

**4. Create the contract and inventory directory**
```
mkdir -p .superpowers/overnight/watch-command
cp <skill>/assets/goal-template.txt .superpowers/overnight/watch-command/contract.md
cp <skill>/assets/inventory-template.tsv .superpowers/overnight/watch-command/inventory.tsv
```
I would then fill in `contract.md`. It would have one row per item in `docs/plans/watch.md`: the watch command and each test group. Each row gets a numeric target and acceptance evidence. The deadline line would read `Start and deadline: 2026-11-23 <HH:MM from step 1> EST to 2026-11-24 06:00 EST (America/New_York)`.

**5. Declare the run before any unattended work**
```
<agent-runs plugin root>/scripts/agent-runs start "until 06:00" "Work overnight on docs/plans/watch.md, adding the watch command and its tests, until 06:00 tomorrow at the latest"
```
I would use `"until 06:00"` and not `overnight`, because the owner said 06:00 at the latest and `overnight` runs to 07:00.

Only after step 5 would I start implementation, using the repo's test and lint gate. I would not dispatch subagents unless the project rules allow it.
