# ADR template

Copy the block below to `docs/adr/NNNN-kebab-title.md`. `NNNN` is the highest number used in any worktree or branch, plus 1, padded to 4 digits. Fill every REQUIRED part. Leave out an OPTIONAL part when it does not apply, and delete the comments.

A short record is fine: front matter, one sentence of context, and the decision outcome. That is the minimum when the owner wants no ceremony.

```markdown
---
status: accepted            # REQUIRED. Exactly one of: proposed | accepted | superseded | rejected
                            #   rejected: the owner dropped this approach. Title the record after it.
                            #   accepted: the record adopts a choice. A replacement gets its own accepted record.
date: 2026-11-23            # REQUIRED. YYYY-MM-DD, the day the decision was made
superseded_by: 0013         # OPTIONAL. Only on an old record a newer one replaces; 4 digits; that record must exist.
                            #   Set status: superseded at the same time. Never "status: superseded by 0013".
paths:                      # OPTIONAL. Only on a rejected record whose approach has code, or had code you are deleting.
  - "src/pkg/module/**"     #   Globs for that code. growth.toml needs a [[rejected]] entry with the same globs.
---
# <Title: the decision, stated as a sentence>

## Context and problem

<REQUIRED. One to three sentences: what forced a choice, and who decided.>

## Considered options

<REQUIRED whenever options were weighed: one line per option, each rejected option with its reason.
OPTIONAL only when there was a single option.>

- <Option A, chosen>
- <Option B, rejected: one-line reason>

## Decision outcome

<REQUIRED. What was chosen or rejected, and the reason in one sentence. Name the record this replaces, if any.>

## Consequences

<OPTIONAL. What gets easier, what gets harder, and what must now be done or removed.>
```

## Matching `growth.toml` entry

When a rejected record lists `paths:`, add this to `growth.toml`. Never remove the module's `[[module]]` entry or its code before this entry exists.

```toml
[[rejected]]
name = "<short name of the rejected approach>"
paths = ["src/pkg/module/**"]    # the same globs as the record's paths:
decision = "docs/adr/NNNN-kebab-title.md: <one-line reason>"
```

## Short example: rejecting a plugin system

The owner of a photo-gallery app drops the plugin loader built under an earlier record, `0007`, and keeps the two built-in exporters.

```markdown
---
status: rejected
date: 2026-11-23
paths:
  - "src/gallery/plugins/**"
---
# Plugin system for exporters

## Context and problem

Only the two built-in exporters were ever loaded. The owner dropped the plugin loader.

## Decision outcome

Rejected. Exporters stay built in. Supersedes 0007.
```

The same change sets `0007` to `status: superseded` with `superseded_by` set to this record's number. It also adds a `[[rejected]]` entry for `src/gallery/plugins/**` before removing the `plugins` module from `growth.toml`.
