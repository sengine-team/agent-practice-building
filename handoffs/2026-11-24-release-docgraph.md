# Handoff: release and install docgraph 0.12.0 with the writing engine

**Goal:** the owner authorized releasing and installing docgraph on 2026-11-24 evening. The writing engine is built on branch `writing-engine` of docgraph-mcp, ending at `50c0398` or later. Follow the release-and-deploy skill and docgraph-mcp's own release runbook, as used for 0.11.4.

## Steps

1. **Optional, small:** if time allows before the release, add the evaluator's two smallest gaps: a short writing step in the `using-docgraph` skill and a line in `DOCGRAPH.md` naming `docgraph writing standard`, the freeze rule and `docgraph writing check` as advice. See `/mnt/scratch/morning-2026-11-24/writing-research-evaluation.md`, gap 1. Skip if it would delay the release.
2. **Release:** merge `writing-engine` into docgraph-mcp's master after its gate passes, bump the version to 0.12.0, build with the repo's release tools, record commit, version, artifact and digest. Push to `origin` (`sengine-team/docgraph-mcp`) without forcing, with its tag; verify the remote.
3. **Install** through docgraph's own install path (the docgraph-host plugin builds used by Claude, Codex and Grok). Verify each host loads 0.12.0: `docgraph --version`, and that `docgraph writing check` and the MCP writing tools work.
4. **Long-lived sessions** may need restarts to load it; list which, don't restart other sessions yourself.

## Stop and report if

a required check fails, a tag or digest conflicts, the remote has diverged, or the install would overwrite something another session owns.

Report to `/mnt/scratch/morning-2026-11-24/release-docgraph.md`, with Source, Release, Deployment, Runtime and Remaining.
