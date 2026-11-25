# agentic-building

Research on how to build, verify, and supervise coding agents for the projects on this machine.

Notes for one question live under `research_notes/<kebab-case-title>/`. The written-up document lives under `reports/<kebab-case-title>.md`. Paths have no spaces, because docgraph cannot resolve link targets that contain them.

The first report is [reports/agent-verification-patterns.md](reports/agent-verification-patterns.md), from the Claude Code team's 16 November 2026 verification post and a web pass on loops, oracles, review gates, and turning misses into rules. The gap pass is [reports/verification-research-gaps.md](reports/verification-research-gaps.md). The repo match is [reports/verification-skills-for-local-repos.md](reports/verification-skills-for-local-repos.md).

This repository is local. It has no remote.

The [UI design and verification reference index](references/README.md) covers interface patterns, command-line interfaces, keyboard behavior, and optional agent-readable sources. The references work from the repository and public documentation.

The skills that started here now live only in agent-plugins' `agentic-design` plugin: `/mnt/work/projects/agent-plugins/marketplace/plugins/agentic-design/skills/`. Edit and install them from there. This repo's old copies and its `install.sh` were removed on 2026-11-24, because they predated two rounds of fixes and installing them would have undone those fixes.
