# Checks worth forcing in the book and text repos

Read on 2026-11-17. This note only records example skills and toolsets. It does not add a skill, and it does not change the seven repos below.

A verify skill is a habit unless a hook or a goal restarts the check. The check has to be something the change cannot define: an existing checker, a diff against a known output, a type check, a hidden or read-only test, or a judge that fails on a sample broken on purpose. This note does not treat a browser run as better than the unit suite, does not set a three-round repair cap, and does not recommend deleting a flaky test. It also does not expect a longer `AGENTS.md` to raise task success.

One limit sits on every "hook" below. The installed `writing-python` skill says its own hooks are advisory and never satisfy its DONE gate, and that a Stop failure does not block the turn. A hook only forces the check on a host that refuses to finish when the command fails. This note does not claim that every agent on this machine does that.

Do not recreate these installed skills. Name them as the procedure a hook or a goal restarts.

- `writing-python` already resolves a project's lint, type, and test commands. Its Stop hook does not block.
- `writing-docs` (`write-readably`, `edit-for-readability`) is for reader-facing prose, not a code oracle.
- `se-llm-production`, `se-llm-e2e-proof`, and `se-llm-proof-judgment` live in [/mnt/work/projects/se-llm/agent-skills](/mnt/work/projects/se-llm/agent-skills) and are linked from `/home/ntw/.agents/skills/`.
- `post-process-book` and its phase skills, including `post-process-book-checks` and `post-process-book-submit`, are installed under `/home/ntw/.grok/skills/`.
- The `outlook` skill is linked from `/home/ntw/.agents/skills/outlook` to the installed package. It is not a copy of the tests.

None of the seven repos has a `.claude/skills` or `.agents/skills` directory. `se-llm` uses `agent-skills/`. `series-engine` uses `skills/` and a SessionStart update check in `hooks/hooks.json`. That hook does not run tests.

## se-llm

[/mnt/work/projects/se-llm](/mnt/work/projects/se-llm) documents the gate in [README.md](/mnt/work/projects/se-llm/README.md), [CLAUDE.md](/mnt/work/projects/se-llm/CLAUDE.md), and [justfile](/mnt/work/projects/se-llm/justfile). There is no `AGENTS.md`. `just ci` builds the runtime, then runs ruff, basedpyright, gitleaks, markdownlint, pytest, and `just validate-corpus`. `just test` is `uv run pytest -m "not real_runner"`. Pytest addopts include branch coverage, and [pyproject.toml](/mnt/work/projects/se-llm/pyproject.toml) sets `fail_under = 86`. The marker text says `real_runner` tests are excluded from both `just test` and `just ci`.

### Corpus examples against the book checkouts

- Repo path: `/mnt/work/projects/se-llm`
- Oracle: `just validate-corpus-examples` ([justfile](/mnt/work/projects/se-llm/justfile) recipe `validate-corpus-examples`, script [authoring/scripts/validate_corpus_examples.py](/mnt/work/projects/se-llm/authoring/scripts/validate_corpus_examples.py)). `just ci` does not run it.
- Name and the one check: hook `se-llm-corpus-examples`. Run that recipe with no `--fix-lines`, `--fix-content`, or `--repair`.
- Hook, not a skill. The corpus directory is outside the change only if the hook refuses to edit it. A skill can skip the run.
- Must not edit: `authoring/corpus/books` or `$SE_CORPUS_DIR`, the tests, or `CLAUDE.md`. The script's own text says `--fix-content` and `--repair` rewrite snippets in place. Do not pass those flags.
- Gap: the script's header says exit 0 means every row was PASS, WARN, or SKIP, so a nearby miss or a skipped example is still success. The default directory is the gitignored `authoring/corpus/books` when `SE_CORPUS_DIR` is unset.

### Finished-book diff, already a skill

- Repo path: `/mnt/work/projects/se-llm`
- Oracle: the compare command printed in [agent-skills/se-llm-e2e-proof/SKILL.md](/mnt/work/projects/se-llm/agent-skills/se-llm-e2e-proof/SKILL.md): `compare_markup.py` under `/mnt/work/projects/se-llm-proof/e2e/`, finished book first. That script is outside the seven roots and was not opened. `se-llm prepare-book package` then runs `se build --check`; the runbook says every message blocks except EPUBCheck RSC-005 on the contents `nav`, and warning codes do not block.
- Name and the one check: a finish hook or a goal that restarts `se-llm-e2e-proof`'s compare against the read-only finished book. Do not write a second proof skill. `se-llm-proof-judgment` stays the reader of that diff. The judgment skill documents no sample that was broken on purpose, so it is not this oracle.
- Hook or goal, because the three se-llm skills are habits until something restarts them. `se-llm-production` already stops for a person. That stop is not a checker.
- Must not edit: the finished Standard Ebooks book, `compare_markup.py`, `show-mismatches.py`, the tests, or the three skill files.
- Gap: the e2e skill says a clean source audit does not verify reading order, structure, scans, or visual fidelity, and `just ci` never runs the real runner.

## book-workbench

[/mnt/work/projects/book-workbench](/mnt/work/projects/book-workbench) has no justfile. [AGENTS.md](/mnt/work/projects/book-workbench/AGENTS.md) points at [python-conventions.toml](/mnt/work/projects/book-workbench/python-conventions.toml) and at `frontend/package.json`. [CLAUDE.md](/mnt/work/projects/book-workbench/CLAUDE.md) is a symlink to `AGENTS.md`. `.claude/agents/` holds `python-implementer.md` and `python-reviewer.md`, which are the writing-python roles, not a verify skill.

The toml gate is `uv run ruff check src tests`, `uv run ruff format --check src tests`, `uv run basedpyright src tests`, and `uv run pytest tests -q`. Those lines omit `env -u UV_PROJECT_ENVIRONMENT`. `AGENTS.md` says a bare `uv` in a shell that exports the engine environment installs this repo into the engine's virtualenv. A hook has to use the `env -u` form.

[frontend/.ts-conventions.md](/mnt/work/projects/book-workbench/frontend/.ts-conventions.md) says the frontend gate is `npm run lint`, `npm run typecheck`, `npm run test`, and `npm run build`. `package.json` maps `test` to `vitest run` and `typecheck` to `tsc -b`. The README's Chromium smoke of Anne is a past result, not a script. Do not rank it above `npm run test`.

`writing-python` will take the toml gate and will not run the npm scripts.

### Backend gate, including the checked-in proof records

- Repo path: `/mnt/work/projects/book-workbench`
- Oracle: `env -u UV_PROJECT_ENVIRONMENT uv run pytest tests -q`, which is the toml test command with the environment guard from `AGENTS.md`. [tests/test_proof_record_identity.py](/mnt/work/projects/book-workbench/tests/test_proof_record_identity.py) compares bytes with [tests/golden/proof_job_record.json](/mnt/work/projects/book-workbench/tests/golden/proof_job_record.json) and [tests/golden/proof_import_descriptor.json](/mnt/work/projects/book-workbench/tests/golden/proof_import_descriptor.json).
- Name and the one check: hook `book-workbench-pytest`. Run that pytest command, and fail the turn on a non-zero exit.
- Hook. `writing-python` already tells the agent to run this gate, and its Stop hook does not block.
- Must not edit: `tests/`, `tests/golden/`, `python-conventions.toml`, or `AGENTS.md`.
- Gap: this command does not run the frontend suite, and `AGENTS.md` says not to run a full engine suite from this repo. A green pytest run is not the Anne screen.

### Frontend unit suite

- Repo path: `/mnt/work/projects/book-workbench`
- Oracle: `npm run test` in [frontend/package.json](/mnt/work/projects/book-workbench/frontend/package.json) (`vitest run`). No separate browser command is written down.
- Name and the one check: hook `book-workbench-vitest`. From `frontend/`, run `npm run test`.
- Hook, for the same reason as the pytest hook. The typecheck is a second command (`npm run typecheck`); this proposal forces the test script only.
- Must not edit: `frontend/src` tests, `frontend/package.json` scripts, or `.ts-conventions.md`.
- Gap: vitest does not open the loopback app. The README does not record a repeatable command for the Chromium smoke, so that smoke cannot be the oracle.

## series-engine

[/mnt/work/projects/series-engine](/mnt/work/projects/series-engine) has no README. [CLAUDE.md](/mnt/work/projects/series-engine/CLAUDE.md) is a symlink to [AGENTS.md](/mnt/work/projects/series-engine/AGENTS.md). [.python-conventions.md](/mnt/work/projects/series-engine/.python-conventions.md) is still the unsubstituted template, so it is not a gate. The recipes are in [justfile](/mnt/work/projects/series-engine/justfile).

The summary in `AGENTS.md` and the recipes disagree, as read on this date. The summary says `just test` is `uv run pytest -n auto`, and that `just ci` is lint, typecheck, se-check, and test. The `test` recipe runs `uv run pytest -n 8` with `-m "not network and not slow and not integration and not nlp"`. The `ci` recipe is `lint typecheck se-check test-all`. `test-all` drops only `@network`. `just gate` runs lint, typecheck, `test`, then `test-slow`, and writes a stamp. `just se-check` checks that `se` is the pinned version. `just lint-fix` rewrites the tree. `AGENTS.md` says that rewrite broke the pin in `tests/golden/mcp_symbol_surface.json`. There is no just recipe named `epubcheck`.

`skills/build-book/SKILL.md` says `epubcheck` is the EPUB validation gate and that a missing tool records `missing_dependency` instead of failing. [series_engine/epubcheck_runner.py](/mnt/work/projects/series-engine/series_engine/epubcheck_runner.py) says it runs the EPUBCheck jar bundled in the pinned `se` install. This note did not read `build_epub`.

### Fast suite, without rewriting goldens

- Repo path: `/mnt/work/projects/series-engine`
- Oracle: `just test`, as the justfile recipe, not the `-n auto` line in the summary.
- Name and the one check: hook `series-engine-just-test`. Run `just test` once. Do not start a second full suite. `AGENTS.md` says this machine has one GPU and that two full suites fail as a group.
- Hook. `writing-python` will already select `just lint`, `just typecheck`, and `just test` because the justfile has those recipes. That selection is still a habit until a finish hook or a goal re-runs `just test` and refuses to finish.
- Must not edit: `tests/`, `tests/golden/mcp_symbol_surface.json`, `AGENTS.md`, `CLAUDE.md`, or `skills/`. Must not run `just lint-fix` or `ruff check --fix` over the tree.
- Gap: `just test` does not run `@slow`, `@integration`, `@nlp`, or `@network`, and it does not run `just se-check`. A pass does not mean the external-tool tests ran.

### EPUBCheck on a built book

- Repo path: `/mnt/work/projects/series-engine`
- Oracle: the `epubcheck` step described in [skills/build-book/SKILL.md](/mnt/work/projects/series-engine/skills/build-book/SKILL.md). The runner module points at the jar inside the pinned `se` install, not at [/mnt/work/projects/epubcheck](/mnt/work/projects/epubcheck). No just recipe for that jar was found.
- Name and the one check: toolset `pinned-se-epubcheck`. When `build-book` reaches the EPUB, require the checker's exit status. A missing binary is a failed check, not the `missing_dependency` warning the skill records today.
- Hook or goal on the existing `build-book` skill. Do not write another production skill. The skill text is a habit, and today it tells the agent that a missing tool still degrades.
- Must not edit: `skills/build-book/SKILL.md`, the pinned `se` tree, or the epubcheck jar, in order to turn a finding into a warning.
- Gap: the skill's own gate is conformance of the package. It does not judge the prose, and the owner gates `approve_story_authority` and `accept_book` stay outside it. This note did not open `build_epub`, so it does not claim that function's exit code.

`just title-test` is documented for a title checkout. Title repos were not in the allowed roots and were not opened.

## prose-metrics

[/mnt/work/projects/prose-metrics](/mnt/work/projects/prose-metrics) has no justfile and no skills directory. [README.md](/mnt/work/projects/prose-metrics/README.md) and [AGENTS.md](/mnt/work/projects/prose-metrics/AGENTS.md) say to run targeted pytest only, because a shared 8 GB GPU can run out of memory. They name three commands: `uv run pytest tests/test_artifacts.py`, `uv run pytest tests/metrics/register -q`, and `uv run pytest tests/parity -q`. The parity line skips cleanly when series-engine cannot be imported. Lint is `uv run ruff check` and `uv run ruff format`. The format command, as written, rewrites files, so it is not a read-only oracle. Types are `uv run basedpyright`. `hypothesis` is a dev dependency, and `tests/test_artifacts_property.py` is on disk. Neither file is a documented command, so this note does not propose that path.

### Parity against series-engine

- Repo path: `/mnt/work/projects/prose-metrics`
- Oracle: `uv run pytest tests/parity -q`. The README says this is the math-parity harness.
- Name and the one check: hook `prose-metrics-parity`. Run that command, and treat a skipped run as not a pass. The README's "skips cleanly" is an exit that does not exercise the oracle.
- Hook. The README's warning is a habit. Nothing in the repo restarts the parity path.
- Must not edit: `tests/parity/`, the series-engine tree the harness imports, or `AGENTS.md`.
- Gap: a match with series-engine does not say the number is the right literary measurement. If series-engine is not importable, the documented command skips, and this note did not find a fail-on-skip flag in the README.

### Retention firewall

- Repo path: `/mnt/work/projects/prose-metrics`
- Oracle: `uv run pytest tests/test_artifacts.py`. The README calls this the firewall. The library guard named in the README is `assert_no_retained_span` in `prose_metrics/artifacts.py`.
- Name and the one check: hook `prose-metrics-firewall`. Run that one file.
- Hook, so a metric change cannot finish without it.
- Must not edit: `tests/test_artifacts.py`, `assert_no_retained_span`, or the instruction files, in order to let a span through.
- Gap: the firewall stops retained source prose in an artifact. It does not check that a feature value is right. Register behavior is the separate command `uv run pytest tests/metrics/register -q`, which this proposal does not replace.

## epubcheck

[/mnt/work/projects/epubcheck](/mnt/work/projects/epubcheck) is the W3C checker. No `AGENTS.md`, no skill directory, and no justfile were found. [README.md](/mnt/work/projects/epubcheck/README.md) says `mvn clean install` builds and runs the tests. [pom.xml](/mnt/work/projects/epubcheck/pom.xml) binds Surefire to the test phase and Failsafe to integration-test and verify, so that lifecycle runs both. [CONTRIBUTING.md](/mnt/work/projects/epubcheck/CONTRIBUTING.md) points at the wiki and does not add a local command. [src/test/resources/cli/cli.feature](/mnt/work/projects/epubcheck/src/test/resources/cli/cli.feature) asserts the CLI's return code and stdout. The website script `npm test` in [website/package.json](/mnt/work/projects/epubcheck/website/package.json) is `echo run tests`. That is not a suite.

- Repo path: `/mnt/work/projects/epubcheck`
- Oracle: `mvn clean install`, as the README writes it.
- Name and the one check: hook `epubcheck-maven`. Run `mvn clean install` after a change to this tree.
- Hook. Nothing in the repo reminds an agent to run Maven, and a skill would be optional.
- Must not edit: `src/test/`, including the feature files and the publication fixtures, or the expected stdout in those features.
- Gap: a green Maven run says this checker still matches its own fixtures. It does not say a book's prose is right. Series-engine's documented jar is the one inside pinned `se`, and this note found no command there that points at this checkout. The Docker examples in the README are a way to run the checker, not a second test suite. Maven was not run for this note.

## pgdp-work

[/mnt/work/projects/pgdp-work](/mnt/work/projects/pgdp-work) contains a README and no other project docs. No `AGENTS.md`, justfile, Makefile, pytest config, or test command was found. The README says this repo is a dev container and that the books live in the peer bind `/workspaces/pgdp`. That path is outside the allowed roots and was not opened.

The checks already have skills. Do not recreate them.

- Repo path: `/mnt/work/projects/pgdp-work` for the container definition. The commands the skills name are not in this repo.
- Oracle in the repo: none found. Oracle named by the installed skills: `post-process-book-checks` runs `/mnt/work/projects/pgdp/pptext PROJECT-utf8.txt good_words.txt` and `/mnt/work/projects/pgdp/pphtml PROJECT.html`. `post-process-book-submit` says to run ebookmaker, keep `output.txt`, and fix critical or error lines. It does not give ebookmaker's path. Those binaries were not opened.
- Name and the one check: hook `pptext-pphtml` on the existing `post-process-book-checks` skill. Re-run those two commands from the book directory and fail the phase on a reported error.
- Hook or goal. The phase list in `post-process-book` is a habit. The parent skill already says to run one phase and then stop when the user named one phase.
- Must not edit: the skill files under `/home/ntw/.grok/skills/post-process-book*`, `good_words.txt`, or the pptext and pphtml programs, in order to clear an error. The README's identity for commits is a separate rule in `post-process-book` and is not this check.
- Gap: this repo documents no test of its own, and pptext and pphtml do not compare the book with the page scans. The checks skill leaves that comparison to a person when a word is added. ebookmaker's path was not written down, so this proposal does not invent one.

## outlook-cli

[/mnt/work/projects/outlook-cli](/mnt/work/projects/outlook-cli) is not a book repo. It is on the list because agents use it for mail text. No skill directory is in the repo. [README.md](/mnt/work/projects/outlook-cli/README.md) and [justfile](/mnt/work/projects/outlook-cli/justfile) say `just gate` runs ruff check, ruff format check, strict basedpyright, and pytest, and `just test` is pytest alone. The README says no test calls the network, Graph tests use `httpx.MockTransport`, and a fixture blocks real sockets. It also says the tool checks the approval hash, not who approved it, and that the write log is not tamper-proof.

- Repo path: `/mnt/work/projects/outlook-cli`
- Oracle: `just gate`.
- Name and the one check: hook `outlook-just-gate`. Run `just gate` after a code change. The installed `outlook` skill stays the way to call the CLI. Do not add a second mail skill.
- Hook. The skill tells the agent how to plan and apply. It does not re-run the suite.
- Must not edit: `tests/`, [docs/architecture/gate-test-map.md](/mnt/work/projects/outlook-cli/docs/architecture/gate-test-map.md), or the installed skill, in order to weaken a refusal.
- Gap: a green gate never contacts Graph. The README says an agent running as the same user can pass `--approved-hash` for its own plan, and a new proposal is a new hash, so the suite does not stop a repeated send.

## What was not found

No cargo project, and no Makefile test target, was found in these seven roots. `pgdp-work` documents no test command. `epubcheck`'s website `npm test` is an echo. `prose-metrics` does not document a property-test command. `se-llm-proof-judgment` does not document a deliberately broken sample. `series-engine` does not document a just recipe that runs EPUBCheck. Title-repo tests, `/workspaces/pgdp`, `/mnt/work/projects/pgdp`, `/mnt/work/projects/se-llm-proof`, and the Standard Ebooks corpus were not opened.
