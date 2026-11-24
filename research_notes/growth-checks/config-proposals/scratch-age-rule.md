# Scratch cleanup by age

**Proposal:** a systemd-tmpfiles rule that empties two agent scratch folders of anything older than its age limit: `/mnt/scratch/pytest-lanes` after 7 days, and `/mnt/scratch/agent-tmp` after 14 days. It never touches the rest of `/mnt/scratch`.

## Why agent scratch needs an age limit

- `/mnt/scratch` holds 316 GB of 466 GB today (68%), in 498 top-level entries. 35 of those entries haven't changed in over 14 days.
- Agents write there by rule, because `/tmp` is a RAM-backed quota. Nothing removes their leftovers.
- `pytest-lanes` alone is 3.9 GB of pytest temp folders, which are worthless once a run ends.
- The research picked tmpfiles age rules over a custom reaper (research_notes/growth-checks/existing-tools-and-skills.md).

## The tmpfiles rule

A user-level tmpfiles file, so it runs as the owner and can only touch the owner's files:

```
# ~/.config/user-tmpfiles.d/agent-scratch.conf
# Empty agent scratch folders of entries older than the age; keep the folders.
# Only these two paths: the rest of /mnt/scratch holds pilots, mirrors and
# restic staging that must not be aged out.
e /mnt/scratch/pytest-lanes - - - 7d
e /mnt/scratch/agent-tmp    - - - 14d
```

`e` cleans the contents of an existing folder by age and never creates or removes the folder itself. The age is checked against access, modification and change times, so a folder that is still in use is kept.

User tmpfiles cleaning runs from the user manager's `systemd-tmpfiles-clean.timer`. That timer is installed but disabled for the owner's user, as of 2026-11-23 on systemd 262 (`systemctl --user list-unit-files 'systemd-tmpfiles*'`). Recheck this when applying.

Enabling the timer also runs every other user tmpfiles rule. Today the only other active rules are systemd's own `%t/varlink/registry` entries, which create links and delete nothing (`systemd-tmpfiles --user --cat-config`).

## What the rule leaves alone, on purpose

- **Pilot clones and lane folders**, such as `/mnt/scratch/growth-checks-pilot`. They carry a `.expires` file with a date, and tmpfiles can't read it. A later proposal could add a small weekly script that lists the folders whose `.expires` date has passed. It should report, not delete, until the owner trusts it.
- **`restic-tmp`, mirrors and anything else at the top level.** These are not agent scratch.

## What could go wrong

- **Anything in `pytest-lanes` untouched for 7 days goes.** Today that folder holds each lane's pytest base folder (`growth-checks`, `agent-runs`, `perf-budgets`, `portfolio-scan`, `writing-checker` and others) plus loose red/green test logs that agents saved as evidence. pytest clears and rewrites a lane's base folder on every run, so an active lane is kept. A lane idle for over 7 days loses its folder, and old logs go too. Copy any log worth keeping into the lane's report first.
- **`agent-tmp` does not exist yet** (checked 2026-11-23). The rule does nothing until the agent rules name it and agents start using it.

## Apply, check, undo

1. Add the file under the config repo, for example as `omarchy/scratch-cleanup/agent-scratch.conf` with a README. Link it to `~/.config/user-tmpfiles.d/agent-scratch.conf`.
2. Look first: `ls /mnt/scratch/pytest-lanes` and `systemd-tmpfiles --user --cat-config`, to see what is there and what else the timer would run.
3. Dry run: `systemd-tmpfiles --user --clean --dry-run` (the `-n`/`--dry-run` option is in systemd 262 here). It lists what would go, and removes nothing.
4. Enable the cleaning timer if it is not on: `systemctl --user enable --now systemd-tmpfiles-clean.timer`.
5. Undo: remove the link. Nothing else changes.
