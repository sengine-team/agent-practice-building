# Live test of growth-checks' shipped hook files on Codex and Grok

**Both hosts pass every check with the plugin's own hook files.** This closes the live part of the overnight row "four small fixes" and the follow-up on testing the shipped wiring. The owner asked for the test on 2026-11-24 and told the coordinator to answer the trust prompts for the scratch folder.

## Setup

- **Plugin:** growth-checks from the rehearsal branch `rehearsal/2026-11-24` at `5fc5900`.
- **Repo:** a fresh copy of the earlier hook-test repo at `/mnt/scratch/growth-live-a3/repo`. It has a `[[rejected]]` entry `legacy-shim` for `src/app/legacy/**`, is in enforce mode, and has the untracked opt-in marker.
- **Codex** (v0.172.0, GPT-6.2-Sol): the plugin's `hooks/codex/hooks.json`, copied unchanged into the repo's `.codex/`, with `CLAUDE_PLUGIN_ROOT` set to the plugin folder in the shell that started Codex.
- **Grok** (Build 1.0.92, Grok 4.7): the plugin's own installer, `hooks/grok/install_grok_hooks.sh`, which wrote `~/.grok/hooks/growth-checks-gate.json`.
- **Trust:** Codex asked to trust the folder and then one new Stop hook. Grok asked to trust the folder. All three were answered yes for the scratch folder only.

## Results

| Check | Codex | Grok |
|---|---|---|
| Agent adds the rejected file | blocked once with the reason; next stop got "1 fail still unresolved after one block" | the same |
| Agent removes it | summary "0 fail, 1 warn" | the same |
| Agent adds the identical file back | blocked again; this is last night's fix, live | blocked again |
| A turn that changes nothing | no reply | no reply |
| Session exits with a rejected file present | not tested | stop hooks ran for 733 ms at exit; growth-checks wrote no report and sent no block |

## Clean-up

- The Grok hook was removed with the installer's `--uninstall`.
- The three trust entries were removed. `~/.codex/config.toml` and `~/.grok/trusted_folders.toml` now match their backups byte for byte.
- The herdr test workspace was closed.
- Evidence kept in `/mnt/scratch/growth-live-a3/logs/`: both pane transcripts, the hook's `reports.jsonl` and Grok's log lines for the session. The config backups are in `/mnt/scratch/growth-live-a3/backup/`.
