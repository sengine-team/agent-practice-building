# Verification skills for the repos on this machine

Do not add a new verify skill. The check worth having is a hook that restarts a command the repo already documents, and that the change cannot rewrite. A skill the model must remember is only a habit. A longer instruction file is not the missing piece.

Three read-only passes looked at book and text repos, image repos, and the agent and desktop repos. The notes are [skills-books.md](/mnt/work/projects/agentic-building/research_notes/Agent%20verification%20patterns/skills-books.md), [skills-images.md](/mnt/work/projects/agentic-building/research_notes/Agent%20verification%20patterns/skills-images.md), and [skills-agent-desktop.md](/mnt/work/projects/agentic-building/research_notes/Agent%20verification%20patterns/skills-agent-desktop.md). No repo was edited. Four of the named commands were confirmed in the trees on 17 November 2026: `just validate-corpus-examples` in se-llm, `just gate` in outlook-cli, a `check` recipe in herdr's justfile, and the image-browser README gate of `cargo fmt --check`, `cargo clippy --all-targets -- -D warnings`, and `cargo test`. The other commands below are as those notes recorded them.

## Book and text repos

Hook the checker. Do not recreate `writing-python`, `writing-docs`, the three se-llm skills, `post-process-book` and its phase skills, or the installed outlook skill.

| Repo | Command the note says to force | What it must not do |
| --- | --- | --- |
| `/mnt/work/projects/se-llm` | `just validate-corpus-examples`, with no fix or repair flags. `just ci` does not run it, and it excludes `real_runner`. | Edit the finished book it compares against. |
| `/mnt/work/projects/book-workbench` | `pytest tests -q` with `UV_PROJECT_ENVIRONMENT` unset, and `npm run test` (`vitest run`). | Treat a past Chromium smoke result as the gate. |
| `/mnt/work/projects/series-engine` | The `just test` recipe, not the `-n auto` line in `AGENTS.md`. For a built EPUB, require the checker's exit status. | Let `build-book` record a missing `epubcheck` as a warning and continue. |
| `/mnt/work/projects/prose-metrics` | `uv run pytest tests/parity -q`. A skip is not a pass. The README says that skip is clean when series-engine cannot be imported. | Treat the skip as success. |
| `/mnt/work/projects/epubcheck` | `mvn clean install`. The website `npm test` script is `echo run tests`. | Treat that echo as a test run. |
| `/mnt/work/projects/pgdp-work` | No test command was found in the repo. The note points at the installed `post-process-book-checks` commands. Those tools were not opened. | Invent a suite. |
| `/mnt/work/projects/outlook-cli` | `just gate`. The README says that is ruff, the format check, strict basedpyright, and pytest. The suite does not call the network. | Let the CLI's hash check stand in for who approved a send. |

## Image repos

None of the eight repos has a frozen picture baseline the agent is blocked from rewriting. `image-review` stays a viewer. A viewer is not an oracle the change cannot define. The written checks are type checks, unit tests, a catalog script, and one headless slider test.

| Repo | Command the note says to force | Limit |
| --- | --- | --- |
| `/mnt/work/projects/local-generation-services` | Scoped `basedpyright` and `pytest`. `tools/guide_check.py` only when the change is a guide. | No generated-image diff was found. |
| `/mnt/work/projects/character-style-lab` | `check NAME` for a body, which reads human-metrics. The threshold is set by the caller. | No render oracle was found. |
| `/mnt/work/projects/pose-roundtrip` | `just check`. | A candidate-status hash of a manifest is not this check. |
| `/mnt/work/projects/mpfb-extended` | `basedpyright` and the adoption-gate pytest. `tools/test_fork.py` is separate. | The effects rebuild writes a new report. That report is not a frozen baseline. |
| `/mnt/work/projects/period-art-reference` | `validate-catalog.sh` against a frozen before-file. It does not hash the images. | Use the browser `basedpyright` and `pytest` only when the diff is under `browser/`. |
| `/mnt/work/projects/image-browser` | The README trio: format, clippy with warnings denied, and `cargo test`. | A headless pixel script stays below that trio. It is not the gate. |
| `/mnt/work/projects/human-metrics` | `uv run human-metrics validate`, plus `basedpyright` and `pytest`. | The agent must not edit `data/`, `catalog/`, or `schemas/` to pass. |
| `/mnt/work/projects/garment-fit` | No command in the README. The note names `python tests/test_cast_proof_gate.py`, which only checks that jobs stay unauthorized. | That is not a fit measurement. |

## Agent and desktop repos

No `REVIEW.md` was found in these nine trees. Where `AGENTS.md`, `CLAUDE.md`, or a plugin manifest is the judge, a review has to read it from a commit the change cannot edit. The installed `writing-python`, `writing-rust`, `writing-typescript`, and `writing-bash` skills say a Stop hook is advisory and that silence is unknown. Those hooks do not count as the restart.

| Repo | Command the note says to force | What a pass does not prove |
| --- | --- | --- |
| `/mnt/work/projects/agent-plugins` | `test-all.bash`, the full sweep, not `make gate`. | A plugin is loaded in a live session. |
| `/mnt/work/projects/agent-knowledge` | `make test`. The note says that covers ShellCheck, shfmt, Bash tests, and the semantic and MCP gates. | The shared facts are true. |
| `/mnt/work/projects/herdr` | `just check`, the pre-commit bar, not `just test`. A release goal, if one exists, restarts `just pre-release-check` and the existing `herdr-pre-release-audit` only. | A live pane. |
| `/mnt/work/projects/docgraph-mcp` | `make test` for pytest. `make ci` can skip the semantic and plugin validators. Docs use `docgraph check --strict --repo .` with no baseline update. | The graph matches the owner's intent. |
| `/mnt/work/projects/shared-devtools` | `./test-all.bash`, shell tests plus `make gate`. | A host install matches the tree. |
| `/mnt/work/projects/collie` | Root `bun run test`, and `cd web && bun run test`. `SKIP_TESTS` is not a pass. | A message arrived. |
| `/mnt/work/projects/machine-configuration-omarchy-main` | No command for the whole repo. For a change under `gui-sandbox/`, the offline `tests/test-gui-sandbox-monitor-guard.bash` only. | The desktop session. |
| `/mnt/work/projects/omarchy-auth-prompts` | `make test`, not `make gate`. | A live security-key touch. |
| `/mnt/work/projects/browser-driver` | `npm test` is in `package.json`. The README does not document it. | A Brave window opened. |

## What these hooks still do not close

The hook can force a command. It cannot supply the three rules the research left open: what a live app run may touch, what false-positive rate promotes a gate, and how a bypass that looks like a pass is audited. It also cannot turn `image-review` into an oracle, and it cannot review a rules file that the same commit is allowed to edit.

The operational fills proposed for those holes are in [gaps-operations.md](/mnt/work/projects/agentic-building/research_notes/Agent%20verification%20patterns/gaps-operations.md). They are local choices. No source sets the 60-second smoke limit, the monthly prune, or the scoring band in that note.
