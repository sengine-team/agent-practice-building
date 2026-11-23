# agentic-building

Research on how to build, verify, and supervise coding agents for the projects on this machine.

Notes for one question live under `research_notes/<kebab-case-title>/`. The written-up document lives under `reports/<kebab-case-title>.md`. Paths have no spaces, because docgraph cannot resolve link targets that contain them.

The first report is [reports/agent-verification-patterns.md](reports/agent-verification-patterns.md), from the Claude Code team's 16 November 2026 verification post and a web pass on loops, oracles, review gates, and turning misses into rules. The gap pass is [reports/verification-research-gaps.md](reports/verification-research-gaps.md). The repo match is [reports/verification-skills-for-local-repos.md](reports/verification-skills-for-local-repos.md).

This repository is local. It has no remote.

The [UI design and verification reference index](references/README.md) covers interface patterns, keyboard behavior, and optional agent-readable sources. The references work from the repository and public documentation.

Run `./install.sh` to link the six skills into `~/.agents/skills`. Pass a different skill directory as the first argument to install elsewhere. The links follow this checkout, and the installer preserves existing entries.
