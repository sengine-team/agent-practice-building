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

# Render the family pictures to SVG and PNG after changing a .puml file.
diagrams:
    #!/bin/sh
    set -eu
    cd docs/diagrams/family
    set -- context.puml research-to-release.puml turn-end-hooks.puml agent-runs-lifecycle.puml orchestrate-run.puml install-layout.puml agent-runs-progress.puml knowledge-proposals.puml docs-components.puml
    plantuml -tsvg "$@"
    plantuml -tpng "$@"
    rm -f context.cmapx

# Run both repository checks.
check: docs agent-practice-sprawl

# Full local and CI gate.
ci: check
