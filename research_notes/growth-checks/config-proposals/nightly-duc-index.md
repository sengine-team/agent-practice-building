# Nightly disk index

**Proposal:** a user timer that builds a duc index of `/mnt/scratch` and `/mnt/work` each night. A short report then lists the 20 folders that grew most since the night before.

## Why a nightly index helps

- Disk growth is noticed only when something fills up. A 744 MiB title folder grew unnoticed, and a nightly diff would have shown it (research_notes/growth-checks/existing-tools-and-skills.md).
- duc (LGPL-3.0) keeps an indexed database, so later queries are instant and need no new crawl.

## What must happen before it can run

duc is not installed, and installing it is the owner's step. As of 2026-11-23 it is not in the Arch repos here (`pacman -Ss '^duc$'` finds nothing); recheck when applying. The owner picks the source, the AUR package or a release built into `~/.local`, and checks it the usual way (a signed or checksummed release).

## The service, timer and script

```
# ~/.config/systemd/user/duc-index.service
[Unit]
Description=Nightly duc index of scratch and work, and a growth report
OnFailure=job-failure-notify@%n.service

[Service]
Type=oneshot
ExecStartPre=/usr/bin/mountpoint -q /mnt/scratch
ExecStartPre=/usr/bin/mountpoint -q /mnt/work
ExecStart=%h/.local/bin/duc-nightly
Nice=19
IOSchedulingClass=idle
TimeoutStartSec=2h
```

```
# ~/.config/systemd/user/duc-index.timer
[Unit]
Description=Nightly duc index at 04:10

[Timer]
# After the 02:05 restic maintenance and the 03:00 Google Group pull.
OnCalendar=*-*-* 04:10:00
Persistent=true
RandomizedDelaySec=10m

[Install]
WantedBy=timers.target
```

The script `~/.local/bin/duc-nightly` would:

1. Run `duc index -x -d ~/.cache/duc/index.db /mnt/scratch /mnt/work`. `-x` stays on one file system, so it never walks into other mounts.
2. Write a two-level size listing for each root (`duc ls` with byte sizes; confirm the exact options against the installed duc's help) to `~/.local/state/duc/<date>.txt`.
3. Diff the result against yesterday's file, and write the 20 largest growths to `~/.local/state/duc/growth-<date>.md`. The first run has nothing to compare, so it writes the listing only. The report sees two folder levels below each root, so growth deeper down shows under its level-two folder.
4. Refuse to write a report, and fail so the failure notice fires, when a root's total shrinks by more than half overnight. That usually means a missing mount, not real cleanup.
5. Delete only its own old files: `~/.local/state/duc/*.txt` and `~/.local/state/duc/growth-*.md` older than 30 days.

The script is small, and it belongs in the config repo with a test, like `restic-sets`.

## What could go wrong

- **None to data.** duc only reads, and it writes its database under `~/.cache`.
- **The first index is slow.** `/mnt/work` is large. The timer runs at idle IO priority.
- **This follows the machine rule:** "never walk the external drives". `-x` and the two named roots keep the index off other mounts, cloud mounts and `~/B2`.

## Apply, check, undo

1. Install duc (owner). Add the units and the script to the config repo under `monitoring/duc/` with an install script that links them.
2. Run it once by hand: `systemctl --user start duc-index.service`, then read the first report.
3. Enable: `systemctl --user enable --now duc-index.timer`.
4. Undo: disable the timer, remove the links, and delete `~/.cache/duc`.
