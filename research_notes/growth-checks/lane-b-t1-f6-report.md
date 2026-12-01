# Lane B report: T1 and F6

**Both items are done and closed in the follow-ups table. T1 is agent-plugins commit `1236ea5` on branch `agent-runs`. F6 found that growth-checks' Stop hook works on Codex and Grok, and verified a Stop block on Grok for the first time. Nothing was merged into master, pushed, released or installed.**

## T1: one pytest timeout setting (decision 17)

- **Commit:** `1236ea5` (`1236ea5e2f51ec4fda6b21e2da21b2b8af10d8e5`), "agent-plugins: one pytest-timeout setting for both plugins". It is written to `/mnt/scratch/agent-runs-probe/t1-commit.txt` for lane A.
- **It sits on a merge.** First I merged growth-checks `7476305` into `agent-runs` as `0f4f26f`, because the change had to replace growth-checks' current test setup. Merging `1236ea5` brings that merge and lane B's plan 6 commits with it.
- **What changed:**
  - `timeout = 120` in the root `pyproject.toml` `[tool.pytest.ini_options]`. pytest-timeout was already in the dev dependencies, from lane A's `664e12c`.
  - growth-checks' own pytest table was removed, so both plugins' test commands use the root setting.
  - agent-runs' SIGALRM fixture and its test were removed.
  - Each plugin has a renamed timeout test: `test_agent_runs_pytest_timeout.py` and `test_growth_checks_pytest_timeout.py`. The growth-checks one also proves that a slow test fails.
- **Review:** one review. It found that both new tests had the same file name, which breaks a combined pytest run. They were renamed and the commit amended. Combined runs of both full test folders still clash on `test_cli.py` and `test_config.py`, which predate T1.
- **Checks:**
  - agent-runs: 527 tests pass. growth-checks: 534 pass.
  - The root tests have 4 failures, in `test_writing_shell_delivery.py`; they predate this work.
  - ruff and basedpyright are clean.
- **Hygiene:** `growth-check check` on each plugin, with `init --paths`, now reports 0 fails and no "pytest has no timeout". The check also passes on the text `pytest-timeout` in `pyproject.toml` alone, so it would not catch a missing setting.
- **Closed:** row T1, agentic-building `a760896`.

## F6: growth-checks' Stop hook live on Codex and Grok (decision 18)

The note is `/mnt/work/projects/agentic-building/research_notes/growth-checks/f6-stop-hooks.md`, agentic-building `2ae6aa2`. Row F6 was closed in `e7e6912`.

- **Result.** Both hosts honoured the hook's block reply and showed its summary message. The agent then fixed the failure. Codex asked the owner first; Grok removed the file itself.
- **Open items for lane A:**
  - A tree's block is remembered after a passing check, so a change identical to one already blocked gets only a message.
  - The plugin's own hook manifests and the Grok installer were not exercised; a wrapper ran the hook.
  - Grok also fires Stop at shutdown, with `reason: "shutdown"`. The hook ignores `reason`.
- **For lane B:** Grok honours a Stop block, so agent-runs can extend its block-once fix to Grok in place of `continue: false`.

## Setup and cleanup

- **Approval.** The owner approved the Grok hook returning a real Stop reply, including a block, inside the scratch repo only. Everywhere else it did nothing.
- **Removed:**
  - the herdr workspace I created, with its Codex and Grok tabs;
  - `~/.grok/hooks/f6-growth-checks-probe.json`, confirmed absent twice;
  - the F6 trust entries in `~/.codex/config.toml` and `~/.grok/trusted_folders.toml`.
- **Kept:** the evidence under `/mnt/scratch/agent-runs-probe/f6/`.

## Rulings I made

- **T1 sits on a merge of growth-checks.** The decision asked to replace growth-checks' timeout setup, which was on lane A's branch. Cost: lane A's merge of `1236ea5` also brings lane B's plan 6 commits.
- **T1 was amended after review, to stay one commit.** Its id was not yet published. Cost: none.
- **On Grok, the wrapper returned real replies in the scratch repo only,** with the owner's approval. Cost: none.
