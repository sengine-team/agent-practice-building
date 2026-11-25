# Handoff: release and install agent-plugins with sprawl and agent-runs

**Goal:** the owner authorized building, releasing and installing agent-plugins on 2026-11-24 evening. Today's master is `6a4fe50`. sprawl and agent-runs join the default install in observe mode (decision 31). Follow the release-and-deploy skill and the repos' own runbooks. Report each stage with evidence.

## Steps

1. **Small cleanup first, on a branch merged into master after its gate:**
   - agent-plugins' `make test` puts pytest temporary files under `/mnt/scratch` by default (for example `--basetemp` from an env var defaulting to `/mnt/scratch/pytest-agent-plugins`), so test runs stop filling `/tmp`;
   - fix the fragile `test_explicit_commands_win_over_every_runner`, which checks that the word "make" is absent from its output and so fails when the temp path contains "make". It should check the real output, not any substring.
2. **Release:** follow agent-plugins' release process: `make release-contract` from the clean master commit, record commit, archive and filesystem digests. Push master to `origin` (private GitHub, `ntwest/agent-plugins`) without forcing; verify the remote. Use a tag only if the repo's process uses one.
3. **Pin:** in `/mnt/work/projects/shared-devtools`, update `agent-plugins.lock.json` to the new commit and digests, and add `sprawl` and `agent-runs` to `default_plugins`. The lock file already has an uncommitted change from 2026-11-21 pinning `3adb16c`, an ancestor of master; the new pin replaces it. Commit only the lock file: other dirty files there belong to other sessions; leave them untouched. Push shared-devtools if its process does.
4. **Install:** reseed the mirror if needed (`make agent-plugins-mirror`), then `make install` from shared-devtools. Verify on each host (Claude, Codex, Grok) that the installed agent-plugins matches the pin and that sprawl and agent-runs are present, in observe mode. Check the hooks are registered.
5. **Verify behavior:** run the installed `sprawl check` on agent-plugins and on a throwaway clone of one other repo, and confirm agent-runs' hook logs events in observe mode.

## Stop and report if

- a required check fails, a tag or digest conflicts, the remote has diverged, or anything outside the lock file would need to change in shared-devtools;
- the install would overwrite something another session owns.

Report to `/mnt/scratch/morning-2026-11-24/release-agent-plugins.md`, with Source, Release, Deployment, Runtime and Remaining.
