---
kind: reference
status: active
created: 2026-12-01
last_verified: 2026-12-01
---

# Agent Practices family pictures

These pictures show how the Agent Practices products fit together and how work moves between them. Each product's own architecture pictures live in its repository. The context picture links to them.

| Picture | What it shows | Follows |
| --- | --- | --- |
| [Family context](context.svg) | The owner, a coding agent session, this research repository, the seven shipped products and Agent Practice Shared Knowledge. Each product box links to that product's own context picture. | Each product's README and `docs/diagrams/`, and the plugins enabled in `~/.claude/settings.json` on 2026-12-01 |
| [Research to release](research-to-release.svg) | How a question becomes a report, a numbered decision, a plan, a gated build, a release and a pilot whose problems return as follow-up rows. | [decisions.md](../../superpowers/specs/growth-and-agent-runs/decisions.md), the plans, and the release-and-deploy and install steps |
| [Turn-end hooks](turn-end-hooks.svg) | Every Stop hook that fires when a Claude Code turn ends, what each one checks, and which can block. | `hooks/hooks.json` of each enabled plugin; agent-runs `hook.py`, Agent Practice Docs `completion_gate.py`, both sprawl `stop_hook.py`, writing-python `coarse_typecheck.sh` |
| [Agent run lifecycle](agent-runs-lifecycle.svg) | A declared run from `agent-runs start` through binding, progress, the stuck rules, a pause and resume, and the deadline. | agent-plugins `marketplace/plugins/agent-runs/scripts/agent_runs/hook.py`, `decide.py`, `progress.py` |
| [Parallel run with units](orchestrate-run.svg) | The orchestrate-run flow: units checked against the sprawl modules, the owner approving a changed plan, the skeleton merged first, workers held inside their modules, the integrator merging and blocking, and an early drain. | agent-runs `skills/orchestrate-run/SKILL.md`, `scope_gate.py`, `cli_parallel.py` |
| [Install layout](install-layout.svg) | The six places Claude Code loads Agent Practices plugins from. The host-providers folder serves four products' marketplaces, so six places serve nine marketplaces, including the old sprawl and the docs plugin built inside its development checkout. | `claude plugin marketplace list` and `claude plugin list` on 2026-12-01 |
| [agent-runs progress detection](agent-runs-progress.svg) | How one hook call decides whether a run made progress, with the gaps the 2026-12-01 triage found marked: HEAD-only commit reads, the worktree skip, runs with no repositories and stale stamps. | agent-plugins `agent_runs/hook.py` `_stamp_due`, `_with_repo`, `_prefetch_stamp`, and `progress.py` `progress_stamp`, `_newest_code_commit` |
| [Knowledge proposals](knowledge-proposals.svg) | How an agent's rule proposal is approved automatically every 5 minutes, alerts the owner with the commit to revert, and is reread by the 23:30 nightly review. | `/home/ntw/.local/bin/knowledge-auto-approve` and `knowledge-nightly-review`, and their systemd user timers on omarchy-main |
| [Agent Practice Docs components](docs-components.svg) | The package's modules by charter, grouped into interfaces, workflows, writing, search and memory, index and semantic layers, with arrows from their `may_import` lists. Leaves out the scripts, trial, installer and writing-fallback modules. | agent-practice-docs `agent-practice-sprawl.toml` at master `e16953c` |

`names.puml` lists every box and participant. `style.iuml` is the shared look, copied from Agent Practice Sprawl's diagrams. Each picture has its PNG and SVG beside the source.

## What the pictures show that the products' own pictures do not

- **Two sprawl plugins are enabled at once.** The old `sprawl@sprawl-local` 0.1.0 and `agent-practice-sprawl` both register a PreToolUse and a Stop hook. Each acts only in a repo with its own opt-in marker, but both start on every turn.
- **agent-runs ignores documentation commits as progress.** A commit that only changes files under `docs/` or `.superpowers/` does not count. A progress file that gains lines still does. A run in a documentation repository that commits only under `docs/`, with no progress file, can pause after its stuck limit, 45 minutes for a default run.
- **The docs plugin loads from a development checkout.** Claude Code reads Agent Practice Docs from `/mnt/work/projects/agent-practice-docs/dist/claude-repo`, a git-ignored build folder rebuilt in place. Every other product loads from a folder under `/home/ntw/.local/share` or the copied agent-plugins marketplace.
- **Blocking depends on the hook and its mode.** The Agent Practice Docs gate blocks on any new dangling link, whatever the mode. agent-runs blocks only for a rule in enforce mode, the deadline rule included. The sprawl hooks block only in enforce mode. The writing-language hook never blocks: `coarse_typecheck.sh` always exits 0.

## Render the pictures again

From this folder, after changing a `.puml` file:

```sh
plantuml -tsvg context.puml research-to-release.puml turn-end-hooks.puml agent-runs-lifecycle.puml orchestrate-run.puml install-layout.puml agent-runs-progress.puml knowledge-proposals.puml docs-components.puml
plantuml -tpng context.puml research-to-release.puml turn-end-hooks.puml agent-runs-lifecycle.puml orchestrate-run.puml install-layout.puml agent-runs-progress.puml knowledge-proposals.puml docs-components.puml
```

Commit each source with its SVG and PNG. Remove the `context.cmapx` file PlantUML writes beside the PNG.
