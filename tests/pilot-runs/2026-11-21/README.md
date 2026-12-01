<!-- agent-practice-docs: ignore -->
# Recorded skill pilot comparison

Six fresh Codex CLI sessions planned and scored the keyboard and export cases. Each used Codex CLI 0.171.0 with `gpt-6.2-sol`, low reasoning, and the same dedicated scratch directory outside the repository. The CLI ran in read-only sandbox mode with approvals disabled, the user config ignored, and session persistence disabled. The full model instructions were unavailable.

- Keyboard case. The scorer saw A as guided and B as control. [Control plan](keyboard/control-output.txt) · [Guided plan](keyboard/guided-output.txt) · [Masked scores](keyboard/score-output.txt)
- Export case. The scorer saw A as control and B as guided. [Control plan](export/control-output.txt) · [Guided plan](export/guided-output.txt) · [Masked scores](export/score-output.txt)
- Keyboard retest. A seventh fresh CLI session used the same setup with a revised catalog. This additional guided response had no separate masked score. [Retest plan](keyboard/retest-output.txt) · [Revised catalog](catalog-retest.txt) · [Revised source digests](catalog-retest.sha256)
- Second keyboard retest. An eighth session used the same setup with the next catalog revision. This guided response had no separate masked score. [Second retest plan](keyboard/final-output.txt) · [Catalog](catalog-final.txt) · [Source digests](catalog-final.sha256)

## Replay the inputs

Each case directory contains the exact control and scoring inputs. The guided input begins with the control input, appends the instruction below with one newline before and after it, then appends [catalog.txt](catalog.txt) verbatim. Compare the resulting SHA-256 digest with the case's `guided-prompt.sha256`. The [source digests](catalog.sha256) identify the original skill and reference files embedded in that snapshot.

```text
Use the relevant guidance from the supplied skill catalog and reference files below. State which files you used after the plan.
```

For the keyboard retest use the same keyboard control input and reconstruction, with `catalog-retest.txt` in place of `catalog.txt`. Compare the digest with `keyboard/retest-prompt.sha256`.

For the second keyboard retest use `catalog-final.txt` with the same control input and reconstruction. Compare the digest with `keyboard/final-prompt.sha256`.

From a scratch directory outside the repo, run the CLI with an absolute path to the stored or reconstructed input.

```sh
codex --no-daemon -a never exec --ignore-user-config --ephemeral \
  --skip-git-repo-check -m gpt-6.2-sol -c 'model_reasoning_effort="low"' \
  -s read-only --color never -o output.txt - < "/absolute/path/to/prompt.txt"
```

The masked scoring inputs remove the guided plan's skill-use header and retain the plan itself. The scorer received no labels identifying control or guided. The setups test supplied guidance and plan quality. They do not test catalog discovery or run a product.
