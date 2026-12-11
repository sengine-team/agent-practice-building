---
kind: feature
status: active
last_verified: 2026-12-11
actors: [human, llm]
surfaces: [cli]
---

# Render the diagrams

## Agent Index

- **Kind:** feature
- **Status:** active
- **Last verified:** 2026-12-11
- **Read when:** Produce fresh family pictures and design examples.

## Sub-features

- `feat.render-pictures` (`human`, `llm` / `cli`) — Produce fresh family pictures and design examples.

## How to get to it

Open the [diagram index](../diagrams/README.md) to choose a family picture or design example.
Prepare the scratch copy described in the [verification skill](../../.agents/skills/verify-app/SKILL.md).

## Driving it

Remove the expected outputs in the scratch copy. Render them again and check each file's type.

```bash
cd "${scratch:?}"
family=docs/diagrams/family
diagrams=docs/diagrams
outputs=()
for src in "$family"/*.puml; do
  [[ $src == "$family/names.puml" ]] || outputs+=("${src%.puml}.svg" "${src%.puml}.png")
done
for src in "$diagrams"/*.puml "$diagrams"/{pgdp-prep,salt-patterns}/*.puml; do
  outputs+=("${src%.puml}.svg")
done
rm -f -- "${outputs[@]}"
if command -v wait-for-cpu >/dev/null; then wait-for-cpu; fi
just diagrams > "$proof/render.log" 2>&1
for out in "${outputs[@]}"; do
  case "$out" in *.svg) mime=image/svg+xml ;; *.png) mime=image/png ;; esac
  test "$(file -b --mime-type "$out")" = "$mime"
  file "$out" >> "$proof/diagrams.txt"
done
```

## Gotchas

Family pictures have both SVG and PNG outputs. The design examples have SVG outputs.
The full-screen Page order PNG is a separate capture. The family sources share labels from `names.puml`.
