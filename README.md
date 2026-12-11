# Agent Practice Building

Research on how to build, verify, and supervise coding agents for the projects on this machine.

Notes for one question live under `research_notes/<kebab-case-title>/`. The written-up document lives under `reports/<kebab-case-title>.md`. Use kebab-case paths without spaces.

The first report is [reports/agent-verification-patterns.md](reports/agent-verification-patterns.md), from the Claude Code team's 16 November 2026 verification post and a web pass on loops, oracles, review gates, and turning misses into rules. The gap pass is [reports/verification-research-gaps.md](reports/verification-research-gaps.md). The repo match is [reports/verification-skills-for-local-repos.md](reports/verification-skills-for-local-repos.md).

Agent Practice Building is the research repository in the Agent Practices family. Its checkout on this machine is `/mnt/work/projects/agent-practice-building`. The [GitHub repository](https://github.com/sengine-team/agent-practice-building) is private.

The [diagram index](docs/diagrams/README.md) links the Agent Practices family pictures, the Salt wireframe recipes and the design examples. Run `just diagrams` to re-render them after editing a `.puml` file.

The [UI design and verification reference index](references/README.md) covers interface patterns, command-line interfaces, keyboard behavior, and optional agent-readable sources. CLI design and the writing check live here. Each other reference page gives a path relative to the root of your `agentic-design` plugin.

For new design work, use Agent Practice Architecture. For example, ask for `agent-practice-architecture:decision-records` when deciding whether to preserve a design choice. Its skill honors a request to keep advice in chat and surfaces any project requirement for a written record. The older local trials used the skills developed here and later collected in `agentic-design`. That package has eight overlapping skill names and different recording rules. Use the archived inputs when reproducing a pilot. [Architecture skill list and installer instructions](https://github.com/sengine-team/agent-practice-architecture/blob/main/README.md#get-started) · [Installer](https://github.com/sengine-team/agent-practice-architecture/blob/main/install.sh) · [Pilot records](tests/skill-pilot.md)

Use the [worked decision guide](reports/design-decisions-from-local-cases.md) to choose a refactoring slice, check a rejected feature, recover a failed export or migrate loan creation while preserving borrowing history.

The [feature walkthroughs](docs/features/README.md) cover research, pilot evidence, diagram rendering, the reference index, and the archived language benchmarks.
