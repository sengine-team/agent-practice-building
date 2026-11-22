#!/usr/bin/env bash
set -euo pipefail

if (($# > 1)); then
  printf 'Usage: %s [skill-directory]\n' "$0" >&2
  exit 2
fi

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
destination=${1:-"${HOME}/.agents/skills"}
skills=(
  design-a-user-flow
  design-module-boundaries
  design-programmatic-interfaces
  refactor-into-modules
  verify-user-flow
  work-within-a-module
)

for skill in "${skills[@]}"; do
  source_path="$repo_dir/skills/$skill"
  target="$destination/$skill"
  if [[ ! -f "$source_path/SKILL.md" ]]; then
    printf 'Missing skill: %s\n' "$source_path" >&2
    exit 1
  fi
  if [[ -e "$target" || -L "$target" ]]; then
    if [[ ! -L "$target" || $(readlink -- "$target") != "$source_path" ]]; then
      printf 'Skill destination already exists: %s\n' "$target" >&2
      exit 1
    fi
  fi
done

mkdir -p -- "$destination"
for skill in "${skills[@]}"; do
  source_path="$repo_dir/skills/$skill"
  target="$destination/$skill"
  if [[ ! -L "$target" ]]; then
    ln -sT -- "$source_path" "$target"
  fi
  printf '%s\n' "$target"
done
