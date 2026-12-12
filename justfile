# Run just to list the recipes. Run just ci for the full gate.
# No test recipe: tests/ holds skill scenarios and recorded runs, not runnable tests.
set shell := ["sh", "-eu", "-c"]
set dotenv-filename := ".env.just"
set positional-arguments

# List available recipes.
default:
    @just --list --unsorted

# Check indexed documentation.
docs:
    agent-practice-docs check --strict

# Compare the repository against the Agent Practice Sprawl baseline.
agent-practice-sprawl *ARGS:
    @agent-practice-sprawl check --no-update "$@"

# Render every diagram after changing a .puml file. Family pictures get SVG and PNG; the design examples get SVG only.
diagrams:
    #!/bin/sh
    set -eu
    cd docs/diagrams/family
    set -- context.puml research-to-release.puml turn-end-hooks.puml agent-runs-lifecycle.puml orchestrate-run.puml install-layout.puml agent-runs-progress.puml knowledge-proposals.puml docs-components.puml
    plantuml -tsvg "$@"
    plantuml -tpng "$@"
    rm -f context.cmapx
    cd ..
    # pgdp-prep-page-order.png is a separate full-screen capture, so it is not re-rendered here.
    plantuml -tsvg sequence-triage-inspector.puml pgdp-prep-page-order.puml pgdp-prep/inspector.puml pgdp-prep/ledger.puml salt-patterns/*.puml

_wait-cpu:
    @if command -v wait-for-cpu >/dev/null 2>&1; then wait-for-cpu; fi

# Run both repository checks.
check: _wait-cpu docs agent-practice-sprawl

# Full local and CI gate.
ci: _wait-cpu check
