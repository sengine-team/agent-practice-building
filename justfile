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

# Remove local caches, bytecode, and Cargo target directories. Tracked files, .env.just, and .worktrees stay.
clean:
    #!/bin/sh
    set -eu
    tracked_under() {
        files=$(git ls-files -- "$1")
        [ -n "$files" ]
    }
    remove_untracked() {
        path=$1
        if [ ! -e "$path" ] && [ ! -L "$path" ]; then
            return 0
        fi
        if tracked_under "$path"; then
            printf 'clean: skipped tracked path: %s\n' "$path" >&2
            return 0
        fi
        rm -rf -- "$path"
    }
    remove_untracked .agent-practice-docs
    remove_untracked .complexipy_cache
    remove_untracked .ruff_cache
    remove_untracked .pytest_cache
    find . \( -path './.git' -o -path './.worktrees' \) -prune -o \
        -type d \( -name '__pycache__' -o -name '.pytest_cache' -o -name '.ruff_cache' -o -name '.complexipy_cache' -o -name 'target' \) \
        -exec sh -eu -c '
            tracked_under() {
                files=$(git ls-files -- "$1")
                [ -n "$files" ]
            }
            for path do
                if tracked_under "$path"; then
                    printf "clean: skipped tracked path: %s\n" "$path" >&2
                    continue
                fi
                rm -rf -- "$path"
            done
        ' clean-find {} +
