---
name: verify-app
description: Verify the research collection, archived pilot evidence, diagram renders, reference index, and benchmark archive in Agent Practice Building.
---

# Verify the research repository

## Launch

Start Bash at the repository root. Copy the diagram sources and recipe so the render can replace files safely.
Keep this shell open through Cleanup.

```bash
repo=$(pwd -P)
proof=$(mktemp -d)
scratch=$(mktemp -d)
mkdir -p "$scratch/docs"
cp justfile "$scratch/"
cp -R docs/diagrams "$scratch/docs/"
export repo proof scratch
printf 'Evidence directory: %s\n' "$proof"
```

## Doctor

Check the tools and the feature template. Set APD to a feature-aware executable if the installed version rejects the dry run.

```bash
for tool in git just plantuml dot rg file; do command -v "$tool"; done
"${APD:-agent-practice-docs}" new feature verify-probe --dry-run >/dev/null
just --list
```

## Drive

Run the Bash block under **Driving it** in each linked feature.
Start each check at the repository root. Run each feature's block in a child shell using
`bash -eu <<'VERIFY'`, paste the block, and close it with `VERIFY` on its own line.
Check the exit status immediately. A failed command stops that check and returns control to the parent shell for recording results and cleanup.
If Doctor reports a missing prerequisite, record Unrun for the affected check.

| ID | Walkthrough |
| --- | --- |
| `feat.follow-research` | [Follow a research question](../../../docs/features/research-collection.md) |
| `feat.check-pilot` | [Check a pilot claim](../../../docs/features/pilot-evidence.md) |
| `feat.render-pictures` | [Render the diagrams](../../../docs/features/render-diagrams.md) |
| `feat.choose-reference` | [Choose a reference](../../../docs/features/reference-index.md) |
| `feat.lookup-benchmark` | [Look up a benchmark program](../../../docs/features/archived-benchmarks.md) |

## Evidence

Record the ID, the revision from `git -C "$repo" rev-parse HEAD`, and the observed result in `$proof/results.txt`.
Record Pass when the commands succeed and the transcript shows the expected content.
Record Fail for a mismatch or command error. Record Unrun with the reason when a prerequisite prevents the check.
Keep the path printed by Launch to retrieve the transcripts.

## Cleanup

```bash
cd "$repo"
rm -rf -- "${scratch:?}"
test -s "$proof/results.txt"
```

## Helpers

Use the repository's `just diagrams` recipe and the archived pilot files directly.

## Feature-to-Source Map

| Feature doc under `docs/features/` | Sources relative to the repository root |
| --- | --- |
| research-collection.md | README.md, research_notes/software-factories/, reports/agent-runs-and-software-factory-research.md |
| pilot-evidence.md | README.md, reports/design-decisions-from-local-cases.md, tests/pilot-runs/2026-11-22/refactor/ |
| render-diagrams.md | justfile, docs/diagrams/ |
| reference-index.md | references/README.md, references/cli-design.md, references/checking-writing.md, references/ui-patterns.md |
| archived-benchmarks.md | research_notes/language-choice/performance-evidence.md, research_notes/language-choice/runtime-bench/ |
