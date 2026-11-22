# Verification hooks for the agent and desktop repos

Read on 2026-11-17. The nine repos below were read only. No skill was added and no repo was edited. Nothing here was executed.

The useful addition is a hook that reruns one command the repo already documents and fails when that command did not run. A new verify skill would be a habit. A longer instruction file would not raise the chance the check happens. The writing skills already on this machine stay the authoring rules. Their current Stop hooks do not count: those skills say a hook is advisory, silence or exit 2 is unknown, and a hook never establishes done.

No `REVIEW.md` was found in these nine trees. Where a repo has `AGENTS.md`, `CLAUDE.md`, or a plugin manifest, a pull request can change the rules that would judge it. A review has to read that file from a commit the change cannot edit. `adversarial-review` is still a skill, so it does not restart itself.

## agent-plugins

- Repo: [/mnt/work/projects/agent-plugins](/mnt/work/projects/agent-plugins)
- Oracle: [`/mnt/work/projects/agent-plugins/test-all.bash`](/mnt/work/projects/agent-plugins/test-all.bash), named in [`/mnt/work/projects/agent-plugins/AGENTS.md`](/mnt/work/projects/agent-plugins/AGENTS.md) as the full sweep. `make test` is the narrower registry run. `make gate` is lint and typecheck only.
- Name: no new skill. A fail-closed Stop hook on the existing `writing-python` plugin.
- One check: `./test-all.bash` exited 0 in this checkout. A missing result is a failure.
- Hook, not a skill. `writing-python` already tells the agent to run a gate, and that instruction does not restart the sweep. The Makefile has `gate` and `test`, not separate `lint` and `typecheck` targets, so the skill's runner can stop at `make gate` and never run the sweep.
- Must not edit: `AGENTS.md`, `components.toml`, `test-all.bash`, the Makefile, `review-policy.json`, plugin manifests, or hook templates. Those files are in the tree a change can edit, so the hook's command has to come from a pinned revision, not from the working copy of `AGENTS.md`.
- Gap: a green sweep does not show that Claude, Codex, or Grok loaded the plugin. `make discovery-smoke` is a separate documented command, and this hook does not run it.

## agent-knowledge

- Repo: [/mnt/work/projects/agent-knowledge](/mnt/work/projects/agent-knowledge)
- Oracle: `make test`, written in [`/mnt/work/projects/agent-knowledge/README.md`](/mnt/work/projects/agent-knowledge/README.md) and [`/mnt/work/projects/agent-knowledge/Makefile`](/mnt/work/projects/agent-knowledge/Makefile). It is ShellCheck, `shfmt` on the new Bash files, the `tests/test-knowledge-*.bash` scripts, then lint, typecheck, and tests for `knowledge-semantic` and `knowledge-mcp`.
- Name: no new skill. A fail-closed Stop hook beside `writing-bash` and `writing-python`. Leave `using-knowledge` as the fact skill. Its SessionStart hook only lists project facts.
- One check: `make test` exited 0. A missing result is a failure.
- Hook, not a skill. The root Makefile has `test` and no `lint`, `typecheck`, or `gate` target, so `writing-python`'s root walk does not select this command by itself.
- Must not edit: the Makefile, including `NEW_BASH` and `MOVED_BASH`, the tests, or [`/mnt/work/projects/agent-knowledge/plugin/.claude-plugin/plugin.json`](/mnt/work/projects/agent-knowledge/plugin/.claude-plugin/plugin.json) and the Codex manifest beside it. There is no root `AGENTS.md`. The plugin manifests are the rules a change can rewrite, so a review of the plugin reads them from a commit the change cannot edit.
- Gap: `make test` does not install the tools or run the basement `pre-receive` hook.

## herdr, before a commit

- Repo: [/mnt/work/projects/herdr](/mnt/work/projects/herdr)
- Oracle: `just check`, required before a commit by [`/mnt/work/projects/herdr/AGENTS.md`](/mnt/work/projects/herdr/AGENTS.md) and defined in [`/mnt/work/projects/herdr/justfile`](/mnt/work/projects/herdr/justfile). `just test` does not run formatting, Clippy, or `windows-lint`.
- Name: no new skill. A fail-closed Stop hook on `writing-rust`. `using-herdr` and `skills/herdr` are the operator manual, not this gate. `.githooks/` was not read.
- One check: `just check` exited 0. A missing result is a failure. Narrower validation counts only when the owner already accepted it, which is the exception `AGENTS.md` already states.
- Hook, not a skill. The justfile has `lint` and `test`, so `writing-rust` can accept that pair and skip `just check`.
- Must not edit: `AGENTS.md`, the justfile, or the tests. `AGENTS.md` holds the contributor and detection rules, and a pull request can change it, so a review reads that file from a base the change cannot edit. No plugin manifest was found at the top of this repo.
- Gap: `just check` does not drive a live pane. `herdr-throwaway-repro` is the documented live loop for detection work, and it is a skill, so it does not run unless a goal restarts it. It is not a substitute for `just check`.

## herdr, before a stable release

- Repo: [/mnt/work/projects/herdr](/mnt/work/projects/herdr)
- Oracle: `just pre-release-check`, named in `AGENTS.md` and defined in the justfile. It runs `just release-docs-check`, `just bench-render-scale`, and `just bench-release-smoke`.
- Name: the existing `herdr-pre-release-audit` skill, with `release-and-deploy` pointed at this recipe. Do not add a second audit skill.
- One check: `just pre-release-check` exited 0 during a release. A missing result is a failure.
- Skill, and that is the weakness. Nothing restarts it unless a release goal does. The audit file itself says not to edit during the audit unless the user asks for fixes.
- Must not edit: the justfile, `docs/next` while the audit is judging it, or [`/mnt/work/projects/herdr/skills/herdr/SKILL.md`](/mnt/work/projects/herdr/skills/herdr/SKILL.md) outside the release commit `AGENTS.md` already allows.
- Gap: the recipe does not push, tag, or watch GitHub checks. `AGENTS.md` still requires `gh pr checks --watch` after a pull request, including Greptile and CodeRabbit on the latest commit.

## docgraph-mcp, code

- Repo: [/mnt/work/projects/docgraph-mcp](/mnt/work/projects/docgraph-mcp)
- Oracle: `make test` (`uv run pytest -q`) in [`/mnt/work/projects/docgraph-mcp/Makefile`](/mnt/work/projects/docgraph-mcp/Makefile). `make typecheck` is the separate basedpyright target. `make ci` is the wider local line, and it is not fail-closed: `semantic-smoke` prints a skip when embeddings are missing, and `plugin-check` prints a skip when the Claude or Codex validator is missing.
- Name: no new skill. A fail-closed Stop hook on `writing-python`.
- One check: `make test` exited 0. A skip line is not that result.
- Hook, not a skill. The Makefile's lint target is `lint-check`, not `lint`, and there is no `gate` target, so the writing-python walk does not select this Makefile by the three names it requires. The resolver was not executed.
- Must not edit: the Makefile, the tests, or [`/mnt/work/projects/docgraph-mcp/.claude-plugin/plugin.json`](/mnt/work/projects/docgraph-mcp/.claude-plugin/plugin.json) and the Codex manifest. There is no root `AGENTS.md`. A review of plugin behavior reads those manifests from a commit the change cannot edit.
- Gap: pytest does not start the MCP server. `make mcp-startup-smoke` is the documented startup command, and this hook does not run it.

## docgraph-mcp, docs

- Repo: [/mnt/work/projects/docgraph-mcp](/mnt/work/projects/docgraph-mcp)
- Oracle: `docgraph check --strict --repo .`, shown in [`/mnt/work/projects/docgraph-mcp/README.md`](/mnt/work/projects/docgraph-mcp/README.md). [`/mnt/work/projects/docgraph-mcp/DOCGRAPH.md`](/mnt/work/projects/docgraph-mcp/DOCGRAPH.md) says every write must pass `docgraph check --strict`.
- Name: no new skill. A fail-closed hook on `using-docgraph`.
- One check: `docgraph check --strict --repo .` exited 0 after the doc edit, without `--update-baseline`. A missing result is a failure.
- Hook, not a skill. `using-docgraph` already says to run the check, and a reminder does not restart it.
- Must not edit: `docgraph.toml`, the baseline file, or the plugin manifests. Updating the baseline would hide a new failure.
- Gap: a strict doc check does not run pytest or the MCP startup smoke.

## shared-devtools

- Repo: [/mnt/work/projects/shared-devtools](/mnt/work/projects/shared-devtools)
- Oracle: [`/mnt/work/projects/shared-devtools/test-all.bash`](/mnt/work/projects/shared-devtools/test-all.bash), named in [`/mnt/work/projects/shared-devtools/AGENTS.md`](/mnt/work/projects/shared-devtools/AGENTS.md) as the full sweep. It runs the shell tests and ends with `make gate`. `make test` is only `bash scripts/tests/run.bash`. The three scripts in the README are a subset.
- Name: no new skill. A fail-closed Stop hook on `writing-bash` and `writing-python`. `remote-control-sessions` is an operator manual, not this gate. Doc edits still use `using-docgraph`: [`/mnt/work/projects/shared-devtools/DOCGRAPH.md`](/mnt/work/projects/shared-devtools/DOCGRAPH.md) requires `docgraph check --strict` on every write.
- One check: `./test-all.bash` exited 0. A missing result is a failure.
- Hook, not a skill. `writing-python` can resolve `make gate` and stop there. That target typechecks `scripts/` and does not run the shell tests.
- Must not edit: `AGENTS.md`, `test-all.bash`, the Makefile, `agent-plugins.lock.json`, or the shell tests. `AGENTS.md` is editable by the change, so a review reads it from a base the change cannot edit.
- Gap: this sweep does not run the `agent-plugins` plugin tests. The README says those stay in that repo.

## collie

- Repo: [/mnt/work/projects/collie](/mnt/work/projects/collie)
- Oracle: the pair [`/mnt/work/projects/collie/CLAUDE.md`](/mnt/work/projects/collie/CLAUDE.md) says the pre-push hook runs: `bun run test` at the root, and `cd web && bun run test`. Root `package.json` defines `test`, `lint`, and `typecheck`. `web/package.json` defines its own `test` and `typecheck`. The same file says root `bun run typecheck` does not cover `web/` test files.
- Name: no new skill. A fail-closed Stop hook on `writing-typescript`. The existing pre-push hook is the same pair, and `SKIP_TESTS=1` skips it.
- One check: both test commands exited 0. `SKIP_TESTS` is not a pass. A missing result is a failure.
- Hook, not a skill. `CLAUDE.md` is already long, and [`/mnt/work/projects/collie/AGENTS.md`](/mnt/work/projects/collie/AGENTS.md) only points at it. Another instruction file will not make the pair run.
- Must not edit: `AGENTS.md`, `CLAUDE.md`, either `package.json` scripts block, [`/mnt/work/projects/collie/herdr-plugin.toml`](/mnt/work/projects/collie/herdr-plugin.toml), `.oxlintrc.json`, or the tests. A review of those rules reads them from a commit the change cannot edit.
- Gap: these two suites do not open a browser. The Playwright browser leg is a separate check `CLAUDE.md` requires before a release tag and for harness, Surface, Send, and ask changes. This hook does not run it, and it is not a higher rank than the unit pair.

## machine-configuration-omarchy-main

- Repo: [/mnt/work/projects/machine-configuration-omarchy-main](/mnt/work/projects/machine-configuration-omarchy-main)
- Oracle: none found for the whole repo. There is no root Makefile. [`/mnt/work/projects/machine-configuration-omarchy-main/shell-conventions.toml`](/mnt/work/projects/machine-configuration-omarchy-main/shell-conventions.toml) names libraries and no gate. Area READMEs name their own scripts. For `gui-sandbox/`, the written commands are `bash tests/test-gui-sandbox-monitor-guard.bash` and `bash tests/test-gui-sandbox.bash` in [`/mnt/work/projects/machine-configuration-omarchy-main/gui-sandbox/README.md`](/mnt/work/projects/machine-configuration-omarchy-main/gui-sandbox/README.md). The live script needs a Hyprland session on this machine.
- Name: no new skill. Do not lengthen `omarchy` or `omarchy-main`. A fail-closed hook for `gui-sandbox/` edits only. Doc edits still follow [`/mnt/work/projects/machine-configuration-omarchy-main/DOCGRAPH.md`](/mnt/work/projects/machine-configuration-omarchy-main/DOCGRAPH.md), which requires `docgraph check --strict` on every write, through `using-docgraph`.
- One check: `bash tests/test-gui-sandbox-monitor-guard.bash` exited 0 when the edit is under `gui-sandbox/`. If that script did not run, the edit is not verified.
- Hook, not a skill. `omarchy-main` is a fact sheet. Adding the test line there would not restart it.
- Must not edit: [`/mnt/work/projects/machine-configuration-omarchy-main/AGENTS.md`](/mnt/work/projects/machine-configuration-omarchy-main/AGENTS.md), the gui-sandbox README, or the test script. `AGENTS.md` can be changed by the same edit, so a review reads it from a base the change cannot edit.
- Gap: the offline script does not start a nested Hyprland. The live script is documented and this hook does not run it. Other areas have no shared command, so this hook does not cover them.

## omarchy-auth-prompts

- Repo: [/mnt/work/projects/omarchy-auth-prompts](/mnt/work/projects/omarchy-auth-prompts)
- Oracle: `make test`, required before a commit by [`/mnt/work/projects/omarchy-auth-prompts/CLAUDE.md`](/mnt/work/projects/omarchy-auth-prompts/CLAUDE.md) and defined in [`/mnt/work/projects/omarchy-auth-prompts/Makefile`](/mnt/work/projects/omarchy-auth-prompts/Makefile). It sets test mode and runs pytest, the dialog model tests, `tests/test-pkexec-queued.sh`, and the offscreen QML card tests. `make gate` is ruff and basedpyright only. The README's one-line comment does not list every Makefile prerequisite.
- Name: no new skill. A fail-closed Stop hook on `writing-python`. Keep `security-keys` as the rule against touching a key during `pkexec`. It is not a test.
- One check: `make test` exited 0. A missing result is a failure. `make test-seat-agent` and `make test-privilege-native` are opt-in and are not this check.
- Hook, not a skill. The Makefile's single `gate` target is what `writing-python` can resolve, and that target does not run the suite.
- Must not edit: `CLAUDE.md`, the Makefile, the tests, or [`/mnt/work/projects/omarchy-auth-prompts/skills/security-keys/SKILL.md`](/mnt/work/projects/omarchy-auth-prompts/skills/security-keys/SKILL.md). There is no `AGENTS.md`. `CLAUDE.md` and the skill are the rules a change can weaken, so a review reads them from a commit the change cannot edit.
- Gap: the suite uses a fake `pkexec` and a fake device tree. The README says nothing in it opens a security key, so a pass does not show that a real touch still works.

## browser-driver

- Repo: [/mnt/work/projects/browser-driver](/mnt/work/projects/browser-driver)
- Oracle: `npm test`, which [`/mnt/work/projects/browser-driver/package.json`](/mnt/work/projects/browser-driver/package.json) defines as `vitest run`. The same file defines `lint` as `eslint .` and `typecheck` as `tsc --noEmit`. [`/mnt/work/projects/browser-driver/README.md`](/mnt/work/projects/browser-driver/README.md) does not mention these three commands. It shows manual `node dist/cli.js` calls only.
- Name: no new skill. A fail-closed Stop hook on `writing-typescript`.
- One check: `npm test` exited 0. A missing result is a failure. Lint and typecheck stay the other two commands that skill already requires. They are not a substitute for this one.
- Hook, not a skill. There is no `AGENTS.md` or `CLAUDE.md` to carry the habit, and the writing-typescript Stop hook is still advisory.
- Must not edit: `package.json` or the tests. There is no review-rule file and no plugin manifest in this repo.
- Gap: Vitest does not open Brave. The README does not document a smoke that does, so this hook must not invent one.
