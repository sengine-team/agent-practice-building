# Checks worth hooking in the image repos

Read on 2026-11-17. None of the eight repos has a frozen picture baseline the agent is blocked from rewriting. The commands that are written down are type checks, unit tests, catalog hashes, a control-guide preflight, and one headless slider test. Each proposal below is a hook that restarts one of those commands. It is not a new skill, and it is not a render gate.

The trees were not walked. Commands were not run. A file is cited only where a README, an agent file, a skill, or a check those files name was opened. If a command is not in those places, the oracle is "none found".

## What a proposal is allowed to be

A skill that says to run a check is a habit. A hook or a goal is what starts the check again. The pass condition has to be a command or a file the change cannot rewrite. A person looking at a picture is not that, and neither is `image-review`. A pixel compare, a silhouette mask, or a frozen metric can be, and the agent must not be able to update the baseline to pass.

The inner loop is a type check or a unit test the agent cannot edit. An end-to-end render is not ranked above that. A longer instruction file is not the proposal.

Hook these existing skills instead of copying them: `writing-python`, `headless-blender`, `comfyui-graphs`, `blender-to-comfy-guides`, `prompt-rules`, `pipeline-experiments`, `agent-coordination`, and `image-review`. The last four stay habits for prompting, sweeps, the shared GPU, and looking. They are not the oracle in any proposal below. Their skill files were not opened. What they force is taken from the repo text that names them.

[`/mnt/work/projects/local-generation-services/.python-conventions.md`](/mnt/work/projects/local-generation-services/.python-conventions.md) and the same heading in [`/mnt/work/projects/mpfb-extended/.python-conventions.md`](/mnt/work/projects/mpfb-extended/.python-conventions.md) both say hooks are advisory and never proof of DONE. A hook that restarts a command does not become picture acceptance.

## Local generation services

Repo: [`/mnt/work/projects/local-generation-services`](/mnt/work/projects/local-generation-services).

Oracle: the four scoped commands in [`/mnt/work/projects/local-generation-services/AGENTS.md`](/mnt/work/projects/local-generation-services/AGENTS.md) and [`/mnt/work/projects/local-generation-services/.python-conventions.md`](/mnt/work/projects/local-generation-services/.python-conventions.md). They are `uv run --no-sync ruff check`, `ruff format --check`, `basedpyright --project pyrightconfig.json`, and `pytest` on the affected test. The debt file those conventions say not to expand is [`/mnt/work/projects/local-generation-services/docs/reviews/repo-management/python-debt-baseline.json`](/mnt/work/projects/local-generation-services/docs/reviews/repo-management/python-debt-baseline.json). For a control guide, [`/mnt/work/projects/local-generation-services/tools/guide_check.py`](/mnt/work/projects/local-generation-services/tools/guide_check.py) refuses the wrong sampler size, too few 8-bit levels inside the subject, a failed `--min-fill`, or depth guides that do not share the manifest's near/far range. [`/mnt/work/projects/local-generation-services/skills/README.md`](/mnt/work/projects/local-generation-services/skills/README.md) says the image-pipeline skills call that script. No command was found that freezes a generated image and diffs it. The README says project acceptance criteria stay outside `tools/measure_figure.py`. [`/mnt/work/projects/local-generation-services/docs/measurement-verification.md`](/mnt/work/projects/local-generation-services/docs/measurement-verification.md) is a dated record of one session, not a command that re-runs those numbers.

Skill or toolset: `writing-python` for the four commands. `comfyui-graphs` and `blender-to-comfy-guides` already point at `guide_check.py`. Do not add a skill.

One check: on a Python edit, re-run `basedpyright` and the scoped `pytest` from the conventions file. That is the inner loop. Run `guide_check.py` as well only when the change is a guide, and do not rank it above the type check and the tests.

Hook or skill: hook. `writing-python` is already the habit, and this repo's hook opt-in is off. A Stop hook or a goal is what runs the commands again.

Must not edit: the tests it is graded against, the debt baseline, and `tools/guide_check.py`, including the default level thresholds.

Gap: a green type check, a green unit test, and a clean guide check do not say the generated picture matches the body.

## Character style lab

Repo: [`/mnt/work/projects/character-style-lab`](/mnt/work/projects/character-style-lab).

Oracle: none found for a render. The README's only test command is for the abandoned engraving tools: `uv run --no-sync --project /mnt/work/projects/local-generation-services python -m pytest tests/<file>`. It names `test_engrave_sparse::test_marks_stay_in_their_tone_band` as a strict xfail. That test body was not opened, so this note does not call it a pixel compare. [`/mnt/work/projects/character-style-lab/.agents/skills/generate-character/SKILL.md`](/mnt/work/projects/character-style-lab/.agents/skills/generate-character/SKILL.md) writes `check NAME` on `tools.character_body`, which compares a finished build with the stated ranges and with human-metrics population ranges. The same skill's `RR score` takes `--threshold T` from the caller, so that bar is not independent. Owner approval and the image-reviewer are viewers. [`/mnt/work/projects/character-style-lab/docs/roadmap.md`](/mnt/work/projects/character-style-lab/docs/roadmap.md) says the render-in-the-loop likeness check was not built. No render gate is added here.

Skill or toolset: the existing `generate-character` skill, plus `writing-python` for the README pytest. Keep loading `image-review` before a person-facing look, as that skill already says. Do not make the look the pass.

One check: for a body build, `check NAME`. For a change to the engraving tests the README names, the README pytest instead. The hook picks from the diff. It does not attach a command to a render round.

Hook or skill: hook. `generate-character` already tells the agent to run `check NAME`. That is a habit unless something restarts it and rejects a session that also rewrote the ranges.

Must not edit: canonical files under [`/mnt/work/projects/human-metrics`](/mnt/work/projects/human-metrics), the population lookup the skill names, the stated ranges in the same turn as `check NAME`, and the strict xfail when the pytest runs. The same change must not set `--threshold` and then treat that score as the oracle.

Gap: `check NAME` flags a range miss for the owner and does not accept a picture. The likeness loop the roadmap names was not built, and this proposal does not build it.

## Pose roundtrip

Repo: [`/mnt/work/projects/pose-roundtrip`](/mnt/work/projects/pose-roundtrip).

Oracle: `just check`, which the justfile defines as lint, format check, `basedpyright`, `pytest`, and `shellcheck` on `scripts/doctor`, `scripts/lgs`, and `scripts/catalog`. The README and [`/mnt/work/projects/pose-roundtrip/AGENTS.md`](/mnt/work/projects/pose-roundtrip/AGENTS.md) also write `scripts/catalog candidate-status --manifest library/candidates/starter-evidence-20261113.json`. That command checks file hashes and does not apply a pose or submit a job. AGENTS.md says no fitting runtime is validated by this repo. There is no skills directory at the repo root.

Skill or toolset: `writing-python` for the host gate. `headless-blender` and `agent-coordination` stay the way Blender and the shared queue are already supposed to run. Do not add a pose skill.

One check: `just check`.

Hook or skill: hook. The commands are already in AGENTS.md, generation is paused there, and a skill that repeats them would not restart them.

Must not edit: `tests/`, the `check` recipe in the justfile, and [`/mnt/work/projects/pose-roundtrip/library/candidates/starter-evidence-20261113.json`](/mnt/work/projects/pose-roundtrip/library/candidates/starter-evidence-20261113.json). Rewriting that manifest to bless a candidate is a baseline update.

Gap: the README says a successful generation label is not an accepted reference, and fitting and corrected-render acceptance are still future work. This hook does not add them.

## MPFB extended

Repo: [`/mnt/work/projects/mpfb-extended`](/mnt/work/projects/mpfb-extended).

Oracle: the four adoption-gate commands in [`/mnt/work/projects/mpfb-extended/.python-conventions.md`](/mnt/work/projects/mpfb-extended/.python-conventions.md), with pytest pointed at `library/<area>/tests`. The debt file is [`/mnt/work/projects/mpfb-extended/docs/repo-management/python-debt-baseline.json`](/mnt/work/projects/mpfb-extended/docs/repo-management/python-debt-baseline.json). The README's fork command is `tools/blender-mpx -b --python-exit-code 1 --python tools/test_fork.py`. The opened header of [`/mnt/work/projects/mpfb-extended/tools/test_fork.py`](/mnt/work/projects/mpfb-extended/tools/test_fork.py) checks slider registration, opposed and sided target values, symmetrize, and a serialize round trip. It is not a picture compare. [`/mnt/work/projects/mpfb-extended/test/README.md`](/mnt/work/projects/mpfb-extended/test/README.md) documents `test/execute_tests_headless.bash` and requires `BLENDER_EXE`. [`/mnt/work/projects/mpfb-extended/library/README.md`](/mnt/work/projects/mpfb-extended/library/README.md) writes a rebuild that runs `measure_effects.py` and replaces the effects report. No command was found that fails when a new report disagrees with a frozen `library/reports/effects.json`. There is no skills directory at the repo root.

Skill or toolset: `writing-python` for the adoption gate, and `headless-blender` for the existing fork command. Do not add a measurement skill.

One check: `basedpyright` and the scoped `pytest` from the conventions file. Run `tools/test_fork.py` as well when the change is fork registration or `src/mpfb`, and do not treat that Blender run as a render gate or as a substitute for the type check.

Hook or skill: hook. Hook opt-in is already on for an empty local marker, and the conventions file still says a hook is not proof of DONE. The Stop hook re-runs the type check and the scoped tests. A longer AGENTS.md would not.

Must not edit: the debt baseline, the tests under `library/`, `tools/test_fork.py`, and the installed pipeline MPFB that AGENTS.md forbids touching, `/mnt/workspace/tools/local-generation/blender-user/extensions/user_default/mpfb`.

Gap: a clean type check and a passing fork test do not lock a measured body effect. The rebuild writes a new report, so the agent can update that report to match the change.

## Period art reference

Repo: [`/mnt/work/projects/period-art-reference`](/mnt/work/projects/period-art-reference).

Oracle: [`/mnt/work/projects/period-art-reference/skills/collecting-period-art/scripts/validate-catalog.sh`](/mnt/work/projects/period-art-reference/skills/collecting-period-art/scripts/validate-catalog.sh), as invoked from [`/mnt/work/projects/period-art-reference/skills/collecting-period-art/references/importing-and-gallery.md`](/mnt/work/projects/period-art-reference/skills/collecting-period-art/references/importing-and-gallery.md). It compares a candidate catalog with a frozen before file and an allowlist. Its header says it does not hash image files. The same page then writes `sha256sum --check` on hashes taken from the catalog. [`/mnt/work/projects/period-art-reference/browser/README.md`](/mnt/work/projects/period-art-reference/browser/README.md) writes `uv run ruff check gallery tests`, `ruff format --check`, `basedpyright gallery tests`, and `uv run pytest`, plus two Playwright `node --test` commands. No root AGENTS.md was found. The skill directory is `skills/collecting-period-art/`.

Skill or toolset: the existing `collecting-period-art` skill. `writing-python` covers the browser gate. Do not add a second collecting skill.

One check: `validate-catalog.sh` with the before snapshot and the allowlist fixed before the edit. When the diff is under `browser/`, the one check is `uv run basedpyright gallery tests` and `uv run pytest` from that README, not a new gallery screenshot.

Hook or skill: hook. The skill already says to validate. Its host guide also says to check an agent's decisions rather than a recital of the instructions. A hook is what runs the script again.

Must not edit: the before snapshot, the changed-id allowlist, `validate-catalog.sh`, and the live `catalog/items.jsonl` used by the page's `cmp` step. Widening the allowlist to hide an old-row change is a baseline update.

Gap: the catalog script does not hash image bytes, and `sha256sum --check` only checks that the catalog's hash fields match the files. Neither says the plate is the right work.

## Image browser

Repo: [`/mnt/work/projects/image-browser`](/mnt/work/projects/image-browser).

Oracle: the README gate, `cargo fmt --check`, `cargo clippy --all-targets -- -D warnings`, and `cargo test`. [`/mnt/work/projects/image-browser/docs/plans/06-validation-and-release.md`](/mnt/work/projects/image-browser/docs/plans/06-validation-and-release.md) writes a stricter clippy line, `cargo test -p image-browser`, and `cargo +1.99.0 check --lib --bins --all-features`, and it says not to invent an application test for documentation-only work. [`/mnt/work/projects/image-browser/docs/live-checklist.md`](/mnt/work/projects/image-browser/docs/live-checklist.md) documents [`/mnt/work/projects/image-browser/scripts/test-headless-help.sh`](/mnt/work/projects/image-browser/scripts/test-headless-help.sh). The checklist says preview checks wait for expected pixels. It also says that script does not establish color accuracy, and the roadmap says desktop-GPU pixels remain separate. Only the script header was opened. No pixel threshold from inside it is claimed. AGENTS.md names no test command. There is no skills directory at the repo root.

Skill or toolset: none of the Python or image-pipeline skills. The plan names a writing-Rust review. That skill was not opened, so it is not described here. Do not point `image-review` at the window and call that the gate.

One check: the README trio, `cargo fmt --check`, `cargo clippy --all-targets -- -D warnings`, and `cargo test`. `cargo test` is the inner loop. The headless script is a separate written pixel wait, and it is not ranked above the Rust tests.

Hook or skill: hook. Nothing in AGENTS.md restarts the README gate.

Must not edit: `tests/`, and `scripts/test-headless-help.sh` if that script is the pixel wait. Loosening it to go green is a baseline update.

Gap: the README gate does not certify desktop pixels. The live checklist and the roadmap already leave color accuracy and desktop-GPU pixels open, and this proposal does not close them.

## Human metrics

Repo: [`/mnt/work/projects/human-metrics`](/mnt/work/projects/human-metrics).

Oracle: `uv run human-metrics validate` from the README. The opened `validate` function in [`/mnt/work/projects/human-metrics/src/human_metrics/validation.py`](/mnt/work/projects/human-metrics/src/human_metrics/validation.py) says it validates canonical files without mutating them, then checks catalogs, observations, distributions, and joint distributions. The individual rules inside those checks were not read. AGENTS.md and [`/mnt/work/projects/human-metrics/.python-conventions.md`](/mnt/work/projects/human-metrics/.python-conventions.md) also write `uv run ruff check src tests`, `ruff format --check`, `basedpyright`, and `pytest`. There is no skills directory at the repo root. The owner note [`/home/ntw/.agents/projects/human-metrics.md`](/home/ntw/.agents/projects/human-metrics.md) says numerical sampling does not validate rendered face geometry. That is an instruction, not a command.

Skill or toolset: `writing-python`, which both agent files already name.

One check: `uv run basedpyright` and `uv run pytest` on a Python edit. When the diff touches `data/`, `catalog/`, or `schemas/`, the check is `uv run human-metrics validate` as well. The unit tests do not replace validate, and validate does not replace the tests.

Hook or skill: hook. The four commands are already in AGENTS.md. A skill that repeats them is the habit the hook has to restart.

Must not edit: `tests/`, `data/`, `catalog/`, and `schemas/`. Changing a canonical file so validate agrees with the new code is the agent writing its own oracle.

Gap: validate and the unit tests do not measure a mesh or a picture. No render command is written in the README.

## Garment fit

Repo: [`/mnt/work/projects/garment-fit`](/mnt/work/projects/garment-fit).

Oracle: none found in the README. The README says the fitter is not built and authorizes no Blender job and no GPU job. The written commands are in [`/mnt/work/projects/garment-fit/docs/superpowers/plans/2026-11-12-garment-fitter.md`](/mnt/work/projects/garment-fit/docs/superpowers/plans/2026-11-12-garment-fitter.md): `python tests/test_cast_proof_gate.py`, `python tests/test_routes.py`, and `python tests/test_rubric.py`. The opened gate test reads the README and [`/mnt/work/projects/character-style-lab/docs/architecture/cast-proof.md`](/mnt/work/projects/character-style-lab/docs/architecture/cast-proof.md), and it expects `assert_jobs_allowed()` to raise `cast-proof is a draft, not a job; the fitter is not built`. [`/mnt/work/projects/garment-fit/src/garment_fit/gate.py`](/mnt/work/projects/garment-fit/src/garment_fit/gate.py) still raises that sentence. There is no AGENTS.md and no skills directory.

Skill or toolset: none. Do not add one, and do not borrow `headless-blender` to start a fit. The README and the gate both refuse that job.

One check: `python tests/test_cast_proof_gate.py`, run from this repo.

Hook or skill: hook. The README does not mention the test, so a skill in this repo would be a new habit. The hook is what runs the file that already exists.

Must not edit: `tests/test_cast_proof_gate.py`, the two README sentences that test quotes, the draft lines that test reads from the cast-proof page, and the raise in `src/garment_fit/gate.py`.

Gap: a passing gate test means jobs stay unauthorized. It does not check ease, cloth, or pixels. The plan says not to create a mesh or a render, and this proposal does not add that check.

## What was not turned into a gate

`image-review` is named by the local-generation-services house rules for a minor body-study render, and by the generate-character skill before any look. Both uses are a viewer. A viewer can miss a wrong picture, and the same session can rewrite the question it is answering. It stays a habit.

`prompt-rules`, `pipeline-experiments`, and `agent-coordination` are named in the local-generation-services and character-style-lab agent files as skills to load. No pass command for them was opened. They are not proposed as oracles.

No silhouette diff, no frozen render hash, and no end-to-end render gate was found in the files opened above. None is invented here.
