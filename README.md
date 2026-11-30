# Agent Practice Building

Research on how to build, verify, and supervise coding agents for the projects on this machine.

Notes for one question live under `research_notes/<title>/`. The written-up document lives under `reports/<title>.md`.

The first report is [reports/Agent verification patterns.md](reports/Agent%20verification%20patterns.md), from the Claude Code team's 16 November 2026 verification post and a web pass on loops, oracles, review gates, and turning misses into rules. The gap pass is [reports/Verification research gaps.md](reports/Verification%20research%20gaps.md). The repo match is [reports/Verification skills for local repos.md](reports/Verification%20skills%20for%20local%20repos.md).

Agent Practice Building is the research repository in the Agent Practices family. Its checkout on this machine is `/mnt/work/projects/agent-practice-building`. The [GitHub repository](https://github.com/sengine-team/agent-practice-building) is private.

The [UI design and verification reference index](references/README.md) covers interface patterns, keyboard behavior, and optional agent-readable sources. The references work from the repository and public documentation.

Run `./install.sh` to link the six skills into `~/.agents/skills`. Pass a different skill directory as the first argument to install elsewhere. The links follow this checkout, and the installer preserves existing entries.
