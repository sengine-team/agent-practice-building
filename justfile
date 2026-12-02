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

# Run both repository checks.
check: docs agent-practice-sprawl

# Full local and CI gate.
ci: check
