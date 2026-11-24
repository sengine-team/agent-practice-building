# qlty clean-room check for plan 1b's smell checks

Written 2026-11-24. This is an attestation, not a source comparison. It says what the records
show about who read what, shows ScanCode's result on our files, and lists what the records do not
establish.

## The answer

The records show that plan 1b's smell checks were specified from qlty's public documentation and
built without opening qlty's source. ScanCode found no license text and no copyright line in any of
our 194 smell-check files.

The records do not show who opened what at the level of a transcript, so
the "opened no qlty source" statements below rest on written claims, not on an audit trail. Nobody
compared our code with qlty's source, and no qlty checkout was made. The source comparison that
[plan-1b-pilot.md](plan-1b-pilot.md) Step 7 planned for plan 5 Task 6 was not run. The task brief
chose a written attestation with no checkout instead.

## Why this is not a copy-detection comparison

Plan 1b's code mostly configures other tools. Those are the linters ruff and ESLint, ast-grep (a
code-pattern matcher), and lizard and complexipy (complexity counters). The rules are written in
YAML and TOML. The spec says qlty's analysis is its own code and parses source
with Tree-sitter (a code parser), at least for duplication detection. The docs do not say what that code looks like.
I infer that a line-by-line comparison of our configuration files with it would match nothing
whatever the history, since configuration and a parser share no logic. That is an inference, not
something a record shows. The `clean-room` skill allows the attestation in place of the jscpd
copy-detection comparison only when the owner or controller decides the code mostly configures other
tools. The task brief made that decision here.

## What the spec writer read

The spec is [qlty-cleanroom-spec.md](qlty-cleanroom-spec.md). Its provenance section states:

- It was written from public documentation only, on 2026-11-23, against the CLI reference for
  Qlty CLI v0.671.0.
- No qlty GitHub file, plugin definition, test fixture or code snippet was opened. The git-hooks
  page links to hook files on GitHub, and that link was not followed.
- Pages were fetched as Markdown from docs.qlty.sh or through a page reader.
- It lists 48 sources, in reading order: 46 docs.qlty.sh pages, the public API schema
  `https://api.qlty.sh/openapi.json`, and one web search on qlty.sh that returned only docs pages.
  The full list is in the spec and is not repeated here.

The second input to the rules is [code-smells-naming-comments-ai.md](code-smells-naming-comments-ai.md),
which says it was "researched on 2026-11-23 by one web subagent". It covers naming, comment and
agent-written-code smells, and its smell table names lint rules from ruff, clippy and ESLint. That
note records no list of URLs, so the pages that subagent read are not recorded.

## What the implementers did

Plan 1b's pilot record ([plan-1b-pilot.md](plan-1b-pilot.md), Step 7) states: "No implementer
opened qlty, AntiSlop, sloppylint or agent-slop-lint. Every rule was written from
`qlty-cleanroom-spec.md` and `code-smells-naming-comments-ai.md`." It adds that the pilot's list of
deviations (its ledger) records each deviation from those notes with a ruling. The rulings are on
the comment and name patterns (1b-N to 1b-Q) and on parameter counts and nesting depth, which come
from lizard (1b-U).

The catalogue's decisions file,
`marketplace/plugins/growth-checks/rules/smells/DECISIONS.md`, answers the spec's open points
one by one, numbered as in the spec's section 5.

The owner's rule that governs this is in `decisions.md` (agentic-building,
`docs/superpowers/specs/growth-and-agent-runs/`): "Never use the qlty binary. Rebuild everything
qlty-like clean-room from its docs." That rule covers the binary and the clean-room method. The
choice to make no qlty checkout came from the task brief, not from the owner's rule.

## ScanCode result on plan 1b's files

ScanCode 32.5.0 (with `pluggy==1.5.0`, Python 3.12) scanned a scratch copy of the files, taken with
`git archive` from commit `a15ad67e1ba4245910138e1a818c65cc1cd80bcc` on branch `portfolio-scan` of
agent-plugins. The files are the 20 modules listed under `growth_check.smells` in that repo's
`growth.toml`, plus everything under `marketplace/plugins/growth-checks/rules/smells/`. No scan ran
inside a repo.

| Kind of file | Files scanned | License detections | Copyright lines | Scan errors |
|---|---|---|---|---|
| Python modules (`growth_check/*.py`) | 20 | 0 | 0 | 0 |
| ast-grep rules and rule tests (`*.yml`) | 171 | 0 | 0 | 0 |
| Catalogue (`catalogue.toml`) | 1 | 0 | 0 | 0 |
| ESLint template (`.mjs`) | 1 | 0 | 0 | 0 |
| Decisions file (`DECISIONS.md`) | 1 | 0 | 0 | 0 |
| Total | 194 | 0 | 0 | 0 |

The scan is of the whole folder, which covers every file. The command, run from the scratch copy's
root:

```
uvx --python 3.12 --with pluggy==1.5.0 --from scancode-toolkit==32.5.0 \
  scancode --quiet -n 4 --copyright --license --json-pp <output> .
```

The raw output is kept beside this note at
`research_notes/growth-checks/qlty-cleanroom-scancode.json`. For convenience, it is also in scratch
at `/mnt/scratch/portfolio-scan/cleanroom-scancode-dir.json`, next to the scanned copy in
`/mnt/scratch/portfolio-scan/cleanroom/`.

ScanCode finding nothing means no file carries a license notice or copyright line. It does not show
that the code is original, because ScanCode matches license text and notices, not code. That is why
the skill also requires jscpd against upstream when a source comparison is possible.

## A scan defect found during this check, now fixed

My first runs used the form the weekly supply scan used then: the files listed after `--`
(`scancode ... -- <file> <file> ...`). ScanCode scanned only the first listed file and skipped the
rest without an error. I confirmed it by planting a file with a copyright line in the list: only the
first file was read. The defect is fixed in agent-plugins commit `ffd73a9`: each batch is now
scanned as a folder, and a test that runs real ScanCode on a planted file proves every file is read.
This check itself used a folder scan, so its result does not depend on the defect. The planted test
files were removed from the scratch copy before the final scan.

## What the records do not establish

- **Who opened what.** The statements that no qlty source was opened come from the spec's provenance
  section and the pilot note. They are written claims by the agents that did the work. No
  transcript or fetch log was checked for this note.
- **The second research note's sources.** `code-smells-naming-comments-ai.md` lists no URLs, so what
  its subagent read is unknown. Its content names no qlty source and no GitHub repository.
- **Model training.** No record can show that the models never saw qlty's source in training. This
  is the limit the `clean-room` skill names.
- **Source comparison.** None was made, by design. If the owner later wants one, it needs a scratch
  checkout of qlty's source. The task brief chose not to make one; the owner has not ruled on it.
