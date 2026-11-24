# Proposals for main's config repo

These are four small changes for `/mnt/work/projects/machine-configuration-omarchy-main`. Nothing here is applied yet. The owner applies them, or asks an agent to.

They were written in the overnight build of 2026-11-23 to 24, for the overnight task "proposals for main's config repo". Each file gives the exact text to add, the reason, the risk, how to apply it and how to undo it.

| Proposal | What it does | Risk if wrong |
|---|---|---|
| [Scratch cleanup by age](scratch-age-rule.md) | systemd-tmpfiles empties two agent scratch folders of files older than 7 or 14 days | deletes scratch an agent still needs; limited to two named folders |
| [Nightly disk index](nightly-duc-index.md) | duc indexes `/mnt/scratch` and `/mnt/work` each night, and a short report lists the folders that grew most | none to data; duc is not installed yet |
| [Codex goal budget](codex-goal-budget.md) | asks a Codex `/goal` to wrap up after a token budget; advisory, not a hard stop | a long legitimate goal is asked to stop early; the owner picks the number |
| [Weekly scan timer](weekly-scan-timer.md) | runs growth-check's cross-repo scan every Sunday | none to repos (read-only); needs the plugin installed first |

## Where the proposals came from

The README of the growth-and-agent-runs specs lists all four as "changes proposed for main's config repo", and coverage.md ties them to two findings. book-workbench's own scratch tree reached 90 GiB with no cleanup. A Codex `/goal` ran for 31 hours because goals have no budget by default (research_notes/growth-checks/tools-and-limits.md).
