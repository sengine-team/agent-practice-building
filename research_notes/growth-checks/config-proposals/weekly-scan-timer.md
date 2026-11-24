# Weekly scan timer

**Proposal:** a user timer that runs growth-check's cross-repo scan every Sunday morning and writes its proposals as a Markdown report.

## Why the scan runs weekly

The scan across repos is a weekly job by design. It compares each repo to its previous week, finds helpers copied between repos, and proposes library or package moves. The specs leave the timer to main's config repo.

## What must be in place before it can run

- **The plugin must be installed** from a release (rollout plan, step 2), so the timer runs pinned code, not a working tree.
- **The scan's config, `~/.config/growth-checks/portfolio.toml`, must list the repos.** It is the scan's default path.
- **History size** uses git-sizer through `mise x aqua:github/git-sizer@1.5.0`. It needs no install, but the timer's PATH must include mise's shims.

## The service, timer and wrapper script

```
# ~/.config/systemd/user/growth-portfolio.service
[Unit]
Description=growth-check weekly scan across repos
After=dev-base-refresh.service
OnFailure=job-failure-notify@%n.service

[Service]
Type=oneshot
Environment=PATH=%h/.local/share/mise/shims:/usr/local/bin:/usr/bin
# The installed release's plugin root, written here by the install script.
Environment=GROWTH_CHECKS_PLUGIN_ROOT=<installed release path>/growth-checks
# Keep temp files off the RAM-backed /tmp quota.
Environment=TMPDIR=/mnt/scratch/growth-portfolio-tmp
ExecStartPre=/usr/bin/install -d -m 0700 /mnt/scratch/growth-portfolio-tmp
ExecStart=%h/.local/bin/growth-portfolio-weekly
Nice=15
IOSchedulingClass=idle
TimeoutStartSec=2h
```

```
# ~/.config/systemd/user/growth-portfolio.timer
[Unit]
Description=growth-check weekly scan, Sunday 09:30

[Timer]
# Clear of dev-base-refresh (Sunday 05:00 plus up to 2 h jitter, then a long build),
# which is installed but disabled today.
OnCalendar=Sun *-*-* 09:30:00
Persistent=true
RandomizedDelaySec=30m

[Install]
WantedBy=timers.target
```

The wrapper `~/.local/bin/growth-portfolio-weekly` would be:

```bash
#!/usr/bin/env bash
set -euo pipefail
# The installed plugin root; set by the install script from the release's install path.
plugin="${GROWTH_CHECKS_PLUGIN_ROOT:?set in growth-portfolio.service}"
out="$HOME/.local/state/growth-checks"
install -d -m 0700 "$out"
report="$out/portfolio-$(date -u +%F).md"
"$plugin/scripts/growth-check" portfolio --format md > "$report.tmp"
mv "$report.tmp" "$report"
notify-send "growth-check weekly scan" "Report: $report"
```

The `portfolio` command takes `--config` (default `$XDG_CONFIG_HOME/growth-checks/portfolio.toml`), `--date` (default today, UTC) and `--format md|json`, as on agent-plugins branch `portfolio-scan` (`cli.py`). `job-failure-notify@.service` is the generic failure notice the config repo already installs (systemd/user/README.md).

## What could go wrong

- **None to repos.** The scan reads only the files tracked at `HEAD`, and writes only its own report.
- **The run is long on a cold cache.** It runs at idle priority on Sunday morning.

## Apply, check, undo

1. After the release is installed, add the units and the wrapper to the config repo, with an install script that links them. The install script writes the release's plugin path into the service's `GROWTH_CHECKS_PLUGIN_ROOT` line, and rewrites it on each upgrade.
2. Run it once by hand: `systemctl --user start growth-portfolio.service`, then read the report.
3. Enable: `systemctl --user enable --now growth-portfolio.timer`.
4. Undo: disable the timer and remove the links.
