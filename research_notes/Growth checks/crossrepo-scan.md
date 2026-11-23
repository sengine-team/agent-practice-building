# Code shared between the owner's repos

Scanned on 2026-11-23 by a subagent with jscpd 5.4.3, looking for copies of at least 15 lines. No repo was edited. The raw outputs are in [/mnt/work/projects/agentic-building/research_notes/Growth checks/crossrepo-data](/mnt/work/projects/agentic-building/research_notes/Growth%20checks/crossrepo-data).

## The answer: the same helpers are written again, not copied

The case for a shared library rests on small helpers that agents write afresh in each repo. Each version is different code, so clone detection can't find them. They have to be found by name, or by what they do.

| Helper | Definitions | Repos |
|---|---|---|
| Atomic file write (`atomic_write`, `write_atomic`, `atomic_json` and similar) | about 64 | 18 |
| JSON read and write (`read_json`, `write_json`, `load_json` and similar) | about 180 | 25 |
| File hashing (`sha256_file`, `file_sha256`) | 67 | 15 |

Some repos already have their own module for these helpers: book-workbench `common/{codec,files,sqlite}.py`, public-domain-mirror-tool `shared/atomicio.py` and household `finances/atomic_write.py`.

## What was scanned

154 repos have commits in the last 60 days. Clones and worktrees were counted once each, and third-party repos were left out. The 20 most recently active code repos hold 8,032 source files. jscpd took 2.3 s on them, given a folder of symlinks; a command line listing every path was too long for it.

## Copies between repos are few

The 20-repo run found 39 copies that span two repos, 2,306 lines in all:

| Repo pair | Clones | Lines |
|---|---|---|
| machine-configuration-omarchy-basement and omarchy-auth-prompts | 21 | 1,775 |
| machine-configuration-omarchy-basement and machine-configuration-omarchy-main | 7 | 259 |
| book-workbench and series-engine | 5 | 106 |
| local-generation-services and mpfb-extended | 4 | 123 |
| agent-plugins and shared-devtools | 2 | 43 |

- The basement and auth-prompts copies are whole YubiKey and polkit scripts.
- The book-workbench and series-engine copy is `scan_recipe.py` against `prep_scan/contracts.py`.

A wider run over 42 repos found 920 copies, 66,130 lines. Most of that is two stale copies, not live sharing:

- **se-llm-skills and se-llm: 57,317 lines.** se-llm was extracted from se-llm-skills on 2026-10-29, but both repos still carry `review_pipeline.py` and its tests.
- **machine-configuration-common `sources/office-tower-2026-10-03/` and basement: 3,833 lines.** The common side is an archived snapshot.

The rest of the wider run's copies:

- **agent-knowledge and machine-configuration-common, 1,577 lines.** The `knowledge-semantic/` package and `knowledge-server/lib/*.sh` exist in both repos.
- **prose-metrics `_dialogue.py` and series-engine `checks/prose/dialogue.py`, 287 lines.**

## How repos depend on each other

| Kind of link | Where |
|---|---|
| Declared dependency | series-engine needs prose-metrics through a uv path dependency |
| Declared dependency | globe-civ needs ggengine through Cargo path dependencies |
| Declared dependency | book-workbench needs four pdomain packages and `@pdomain/pdomain-ui` |
| Pinned checkout | book-workbench compares series-engine's HEAD with a reviewed revision, then imports it |
| `sys.path` imports | vid-invocation imports local-generation-services and mpfb-extended |
| `sys.path` imports | face-photo-fit and mpfb-extended import local-generation-services |
| Tracked symlinks | 40 from vid-invocation into `local-generation-services/skills/` |
| Hardcoded paths | thousands between the image-pipeline repos, mostly data paths |

There are no git submodules and no `file:` npm dependencies.

## Shared libraries that already exist

- **pdomain-book-contracts and pdomain-book-tools:** used by about 12 pdomain repos and book-workbench.
- **pdomain-ops:** used by 6 repos.
- **ggengine:** used only by globe-civ, which was last committed on 2026-09-17.
- **prose-metrics:** used by series-engine.
- **agent-plugins `marketplace/shared/hooks`:** renders `gate_discovery.py` (1,232 lines) and other hook files into 6 plugins from one source.
- **dev-base images:** used by 14 devcontainers.

## What this means for the checks

1. **Helper sprawl needs a name-and-purpose scan alongside clone detection.** The scan should flag a helper that has 3 or more definitions across repos. Then it should ask whether the standard library or one small library already covers it, before anyone builds a shared toolkit.
2. **Stale copies are the biggest duplication.** A finding for code that "moved out but was never deleted" belongs with the rejected-feature check: se-llm-skills after its extraction, and the archived snapshot in machine-configuration-common.
3. **Copied whole packages fit the extraction rule directly.** knowledge-semantic and the YubiKey scripts are each copied into exactly two places, so they fall one short of the rule of three. Their drift is still worth watching now.
4. **Links through `sys.path` and symlinks between repos are undeclared dependencies.** The repo-placement check should report them, because they act as packages without being declared as packages.
