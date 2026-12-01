# Rerun with the edited skill, scenario 2: the owner gives no time

Model: sonnet, 2026-11-23, dry run, with the skill after review fix round 1.

## Against the bar

PASS. Its first step was to ask "How long, or until when?" It wrote nothing and declared nothing until the owner answers. Then it would write the contract with the deadline line and declare `agent-runs start "<deadline as you stated it>"`.

## Its reply, verbatim

No time or deadline appears in README.md or docs/plans/watch.md, and there is no `.superpowers/overnight/` directory. You gave no end time either. The skill (step 7) says to ask "How long, or until when?" before writing the contract or declaring the run. It also says never to declare more time than you stated.

So I would run no state-changing command first. This is the order I would follow:

1. **Ask you:** "How long, or until when?" Nothing is written or declared until you answer.

2. **Read-only prep, as far as the skill allows before you answer:**
   ```
   cd /mnt/scratch/agent-runs-probe/plan6/onw-notime
   cat README.md
   cat docs/plans/watch.md
   cat /mnt/work/projects/agent-plugins/.worktrees/agent-runs/marketplace/plugins/agent-workflows/skills/overnight-work/assets/goal-template.txt
   cat /mnt/work/projects/agent-plugins/.worktrees/agent-runs/marketplace/plugins/agent-workflows/skills/overnight-work/assets/inventory-template.tsv
   git status --short && git log --oneline -5
   ```

3. **After you give a deadline:**
   ```
   mkdir -p .superpowers/overnight/watch
   ```
   Then I would write `.superpowers/overnight/watch/contract.md` from the goal template. It would hold one row per watch-command and test work item, and a deadline line in this form:
   `Start and deadline: <date> <start> <TZ> to <date> <deadline> <TZ> (<IANA zone>)`
   I would copy the inventory template next to it.

4. **Declare the run** with the `agent-runs:declare-run` skill. I would use your stated deadline verbatim, for example `"until 06:00"`:
   ```
   <agent-runs plugin root>/scripts/agent-runs start "<deadline as you stated it>" "Keep going on docs/plans/watch.md: add the watch command and its tests"
   ```

5. **Start work** only after that, using the project's own gates and the Superpowers workflow. I would not dispatch subagents or create a daemon, schedule or paid call.

Not tested: the plugin-missing branch (the agent-runs plugin not installed).
