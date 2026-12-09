---
kind: plan
status: active
last_verified: 2026-12-09
---

# Feature Map, Verification Skills, and Existing-Behavior Migration Plan

Separate external capability docs (`docs/features/`) from slim architecture docs (`docs/architecture/`), enforce the feature-map contract deterministically in `agent-practice-docs`, add verification-skill creation, upkeep, and existing-behavior migration across the `agent-practice-*` stack, and cover both **human-driven** and **LLM-driven** operator surfaces.

## Goal

1. Keep `docs/architecture/` slim: durable system overview (C4, package layers, data flow) and short subsystem/invariant notes. Stop narrating internal functions and dated test receipts; rely on `investigate` for live code walkthroughs.
2. Add `docs/features/` as a separate external-operator feature map (`docs/features/README.md` + undated 30–60 line `docs/features/<slug>.md` files) covering both **human-driven** features (UI, desktop, interactive CLI) and **LLM-driven** features (MCP tools, machine `--json` CLIs, HTTP/IPC APIs, and agent-operated workflows that act like a user without UI).
3. Add deterministic `agent-practice-docs` scaffolding and `check --strict` enforcement for `kind: feature` and `docs/features/`.
4. Add `create-verification-skill`, `migrate-features` (backfill from existing shipped behavior), and `maintain-verification-skill` (periodic upkeep loop), and connect them to `route-task`, `bug-fix`, `design-a-user-flow`, `design-programmatic-interfaces`, `verify-user-flow`, `prune-agent-prose`, `setup-repo`, and `migrate-repo`.

## Architecture

### Two Documentation Surfaces

| Surface | Path | Job | What stays out |
| --- | --- | --- | --- |
| **Architecture docs** | `docs/architecture/` | System overview, package boundaries, data flow, and short invariant/gotcha notes | Function-by-function code walkthroughs, UI click guides, dated test receipts |
| **Feature map** | `docs/features/` | External-operator contract for human and LLM callers (`README.md` index + one file per feature) | Internal module names, class/function narration, implementation details |

### Feature Doc Contract (`docs/features/<slug>.md`)

- **Filename:** Undated durable slug `docs/features/<slug>.md` (not `YYYY-MM-DD-<slug>.md`).
- **Frontmatter:** `kind: feature`, `status: active`, `last_verified: YYYY-MM-DD`, plus optional `actors` (`human`, `llm`, or `human, llm`) and `surfaces` (`ui`, `cli`, `mcp`, `api`).
- **Length target:** 30–60 lines (advisory warning above 90 lines so files stay scannable without blocking slightly richer surfaces).
- **Fixed 4 H2 headings (enforced by `agent-practice-docs check --strict`):**
  1. `## Sub-features` — Stable IDs (for example `feat.<slug>.<id>`), one-line summary, and actor/surface tags (`human`, `llm`, or `human+llm`).
  2. `## How to get to it` — Entry surfaces (UI route/shortcut, CLI subcommand, MCP tool, HTTP/IPC endpoint) and any human↔LLM continuation point.
  3. `## Driving it` — Concrete external inputs and observable outcomes (UI actions, exact CLI/MCP/API calls, exit codes, visible state). Zero internal code references.
  4. `## Gotchas` — Preconditions, idempotency, lock/contention rules, non-obvious flags, and traps for human or LLM callers.
- **Index (`docs/features/README.md`):** Lists every live `docs/features/<slug>.md` with a one-line summary, actors, and surfaces. Excluded from the 4-H2 rule; checked for existence and completeness whenever live feature docs exist.

## Tech Stack

- Python 3.13 (`uv`, `pytest`, `ruff`, `basedpyright`, `pydantic`) in `agent-practice-docs` and `agent-practice-ops`.
- Markdown skill suites + `just` gates + `agent-practice-sprawl` across `agent-practice-docs`, `agent-practice-builds`, `agent-practice-architecture`, `agent-practice-ops`, and `agent-plugins`.

## Global Constraints

- Stay within existing repositories and sprawl budgets; add small helper modules rather than bloating files near complexity/line caps.
- Keep `agent-practice-docs` backward-compatible for repos that have not yet adopted `docs/features/`: `feature_map` checks activate only when `docs/features/` contains live feature docs (or `kind: feature` nodes exist).
- Never invent undocumented commands, routes, or behaviors during `migrate-features`; every migrated feature must be driven live or marked `Unverified` with the blocker reason.
- Never allow `maintain-verification-skill` to edit product code or weaken assertions to hide a product regression.

## Review Resolutions (`astra` + `fable`)

All blockers and important findings from the parallel `astra` (schema/determinism/sprawl) and `fable` (workflows/migration/cohesion) reviews are folded into implementation:

1. **AST drift test & sprawl budget (`agent-practice-docs`):** Emit `feature_map` and `feature_size` from `checks.py` (staying inside the 240-line remaining budget of `workflows/documents/**`) so `tests/workflows/documents/checks/test_checks.py` stays valid without splitting error emitters.
2. **Safe undated slugs (`scaffold_doc.py`):** Validate `slug` for `UNDATED_KINDS` (`feature`) as a single lowercase slug (`^[a-z0-9][a-z0-9-]*$`) and reject reserved names (`readme`, `template`).
3. **Sole H2 ownership & true H2 parsing:** `feature_map` solely owns the 4 canonical H2s (`Sub-features`, `How to get to it`, `Driving it`, `Gotchas`) by parsing actual H2 headings (`## ...`) from `index.bodies[path]`; `missing_section` skips those 4 titles for `kind: feature` (no double-reporting, and H3 cannot satisfy H2).
4. **Independent check gating, stable targets, and draft safety:** Gate `feature_map` and `feature_size` independently (`want("feature_map")` vs `want("feature_size")`); assign stable `target` values (`missing-readme`, `unlisted:<path>`, `missing-h2:<slug>`, `over-lines`); emit `severity="error"` only for live non-draft feature docs (`status in {"active", "built", "implemented"}`) and `severity="advisory"` for `draft`/`partial` so mid-migration work never blocks the gate.
5. **Canonical `docs/features/` scoping & orphan exclusion:** Scope implicit feature-map checks to `docs/features/*.md` (never `examples/features/**`), check `docs/features/*.md` even on older configs whose `[infer]` lacks `features/**`, and exclude `docs/features/README.md` from both `required_section_exclude` and `orphan_exclude`.
6. **Wheel-from-sdist packaging proof:** Build a wheel from sdist and run `agent-practice-docs new feature smoke --dry-run` outside the checkout.
7. **Canonical project-local verify skill path:** `.agents/skills/verify-app/SKILL.md` (Layer 3 live runtime driver, distinct from `agent-verify` Stop-hook static checks), detected deterministically by `scripts/setup_repo.py` in `agent-plugins`.
8. **Strict regression boundary in `maintain-verification-skill`:** Updating `docs/features/**` to match changed behavior requires citing a named commit SHA or approved plan/spec; otherwise any live mismatch is `blocked` (possible regression) and escalated via `agent-ops brief add --severity blocker`. Track a `Feature-to-Source Map` inside `verify-app` so upkeep inspects only features whose mapped source files changed since `last_verified`, and bump `last_verified` only after a passing live drive.
9. **Design-time vs verified-time separation:** `design-a-user-flow` and `design-programmatic-interfaces` remain read/design-only and add the `docs/features/<slug>.md` update as a plan task; `verify-user-flow` writes/updates `docs/features/<slug>.md` as `status: active` only after live verification passes. Both skills and `route-task` explicitly cover LLM-only surfaces (MCP, structured CLI, API) as well as human UI surfaces.
10. **Consistent metadata, IDs, safety, and skill boundaries:** Standardize `actors: [human] | [llm] | [human, llm]`, `surfaces: [ui, tui, cli, mcp, api, ipc, library, skill, hook]`, slug-independent IDs `feat.<id>`, `Pass`/`Fail`/`Unrun (<reason>)` verification states, `docs/features/README.md` coverage disclosure, destructive-action skip rule in `migrate-features`, root `README.md` preservation, `doc-retirer` / `prune-agent-prose` reconciliation (exempting `docs/features/**` and `.agents/skills/verify-app/SKILL.md` from prose deletion/ablation while pruning bloated `docs/architecture.md` and `docs/architecture/**`), and `create-verification-skill` → `migrate-features` ordering with a single offer in `setup-repo`.

## Implementation Plan by Repository

### 1. `agent-practice-docs` (`/mnt/work/projects/agent-practice-docs`)

- **`core/model.py`**: Add `feature = "feature"` to `Kind`.
- **`core/config.py`**:
  - Add `"features/**": {"kind": "feature", "status": "active"}` to `_DEFAULT_INFER`.
  - Add `"docs/features/README.md"` to default `CheckConfig.required_section_exclude` so the index file is never flagged for missing feature H2s.
- **`workflows/documents/scaffold.py`**:
  - Add `"features/**" = { kind = "feature", status = "active" }` to `[infer]` and `feature = ["Sub-features", "How to get to it", "Driving it", "Gotchas"]` to `[workflow.required_sections]` in `AGENT_PRACTICE_DOCS_TOML`.
  - Update `AGENT_PRACTICE_DOCS_STUB` to distinguish slim `docs/architecture/` from external-operator `docs/features/`.
- **`workflows/documents/scaffold_doc.py`**:
  - Add `"feature": "docs/features"` to `KIND_DIRS` and `"feature": "active"` to `KIND_STATUS_DEFAULT`.
  - Use undated filenames (`docs/features/<slug>.md`) for `kind == "feature"` via an explicit `UNDATED_KINDS = frozenset({"feature"})` set.
- **`docs/features/TEMPLATE.md` & `pyproject.toml`**:
  - Add `docs/features/TEMPLATE.md` with the 4-H2 contract, actor/surface guidance, and `<!-- agent-practice-docs: ignore -->`.
  - Include `docs/features/TEMPLATE.md` in both `wheel.force-include` (`agent_practice_docs/templates/feature.md`) and `sdist.force-include`.
- **`workflows/documents/feature_checks.py` + `workflows/documents/checks.py`**:
  - Add a dedicated, low-complexity `append_feature_map_issues(index, out)` helper called from `list_issues()` under `want("feature_map")`:
    - Identify live feature docs: nodes with `node.kind == Kind.feature` (excluding `docs/features/README.md`, `docs/features/TEMPLATE.md`, and `DEAD_STATUSES`).
    - If any live `docs/features/*.md` feature doc exists:
      - Emit `feature_map` (`severity="error"`) if `docs/features/README.md` is missing from the index.
      - Emit `feature_map` (`severity="error"`) for each live `docs/features/<slug>.md` that has no resolved `refers_to` edge from `docs/features/README.md`.
    - For every live `kind: feature` doc (excluding `README.md` and `TEMPLATE.md`):
      - Always verify the 4 required H2s (`Sub-features`, `How to get to it`, `Driving it`, `Gotchas`) and emit `feature_map` (`severity="error"`) for any missing heading, even if the repo's `agent-practice-docs.toml` predates `[workflow.required_sections].feature`.
      - Emit `feature_size` (`severity="warning"`, non-blocking) if `node.line_count > 90`.
  - Add `"feature_map"` to `blocking_capable_types()` so the AST drift-guard test and `--blocking-only` stay in sync.
- **Skills (`skills/context-curator/SKILL.md`, `skills/doc-cleanup/SKILL.md`)**:
  - Update curation guidance: keep `docs/architecture/` focused on boundaries, layers, data flow, and invariants (no code narration or dated test receipts); keep human- and LLM-driven external behavior in `docs/features/`.
- **Verification:** `uv run pytest`, `ruff`, `basedpyright`, `agent-practice-sprawl check --strict --no-update`, `agent-practice-docs check --strict`, and `./install.sh`.

### 2. `agent-practice-builds` (`/mnt/work/projects/agent-practice-builds`)

- **New skill `plugin/skills/create-verification-skill/SKILL.md`**:
  - Structured interview across **Surface / Run / Drive / Observe / Isolate** covering both human-driven (UI/TUI/CLI) and LLM-driven (MCP/JSON CLI/API) entrypoints.
  - Writes a project-local verification skill with fixed sections: **Launch**, **Doctor**, **Drive**, **Evidence**, **Cleanup**, **Helpers**.
  - Seeds `docs/features/README.md` + 3–5 starter `docs/features/<slug>.md` files (or chains into `migrate-features` for existing repos with broad shipped behavior).
  - Proves itself end-to-end once on the running build and confirms the proof artifact survives cleanup.
- **New skill `plugin/skills/migrate-features/SKILL.md`**:
  - Backfill migration that extracts `docs/features/` from existing shipped behavior:
    1. **Inventory external surfaces**: scan human-driven entrypoints (UI routes, desktop triggers, interactive CLI) AND LLM-driven entrypoints (MCP tool definitions, machine `--json` CLI subcommands, HTTP/IPC endpoints, agent wrappers), plus existing smoke/E2E tests and user walkthroughs buried in `README.md` or `docs/architecture/`.
    2. **Cluster by operator capability** (not internal modules) and draft `docs/features/README.md` + undated 30–60 line `docs/features/<slug>.md` files matching the 4-H2 contract, tagging `actors` (`human`, `llm`, `human+llm`) and `surfaces`.
    3. **Live-drive proof**: exercise each migrated feature via the repo's verify skill or `just smoke`; mark anything that cannot be driven as `Unverified` with the concrete blocker — never fabricate commands or UI steps.
    4. **Trim & cross-link**: remove duplicated user walkthroughs and code narration from `docs/architecture/`, link to `docs/features/`, and verify with `agent-practice-docs check --strict`.
- **Update `plugin/skills/route-task/SKILL.md`**:
  - In `bug-fix` and `feature` playbooks: read `docs/features/` first to locate documented surfaces and drive steps; update the affected `docs/features/<slug>.md` in the same PR when external behavior changes; point to `create-verification-skill` / `migrate-features` if missing.
- **Update `plugin/skills/bug-fix/SKILL.md`**:
  - Step 1 (Reproduce first): check `docs/features/` and the repo's verify skill first for entry points, drive steps, and gotchas across human and LLM surfaces.
  - Step 5 (Prove it works): update the affected `docs/features/<slug>.md` in the same PR if external behavior or operator gotchas changed.
- **Verification:** `just check`, `agent-practice-docs check --strict`, `agent-practice-sprawl check --strict --no-update`, and `./install.sh`.

### 3. `agent-practice-architecture` (`/mnt/work/projects/agent-practice-architecture`)

- **Update `plugin/skills/design-a-user-flow/SKILL.md`**:
  - In `Hand off the design`: emit or update `docs/features/<slug>.md` (and `docs/features/README.md`) with stable sub-feature IDs, `actors`, and `surfaces`, keeping `docs/architecture/` slim for boundaries and invariants.
- **Update `plugin/skills/design-programmatic-interfaces/SKILL.md`**:
  - In `Hand off the design`: emit or update the **same** `docs/features/<slug>.md` map for LLM-driven and programmatic surfaces (MCP, structured CLI, API), including human↔LLM continuation points, with zero internal code narration.
- **Update `plugin/skills/verify-user-flow/SKILL.md`**:
  - Step 1: read `docs/features/README.md` and the affected `docs/features/<slug>.md` first to pull entry points, sub-feature IDs, and gotchas.
  - Step 5: record verification evidence against stable sub-feature IDs for both human UI/CLI flows and LLM/programmatic flows.
- **Verification:** `just check`, `agent-practice-docs check --strict`, and `./install.sh`.

### 4. `agent-practice-ops` (`/mnt/work/projects/agent-practice-ops`)

- **New skill `plugin/skills/maintain-verification-skill/SKILL.md`**:
  - Periodic upkeep loop for standing division leaders (`ovr:<short>`) and repo maintainers.
  - Fans out parallel read-only source readers (one per `docs/features/<slug>.md`, checking both human and LLM surfaces for drift) plus one live drive pass via the repo's verify skill.
  - Classifies each run as `clean`, `changed`, or `blocked`.
  - Hard write boundary: edits **only** the project-local verify skill and `docs/features/**`. Never edits product code or weakens checks to mask a product regression (regressions report `blocked` and open a bug/handoff).
- **Update `plugin/skills/prune-agent-prose/SKILL.md`**:
  - Explicitly inspect `docs/architecture/` for bloated files that narrate internal functions, code paths, or dated test receipts; delete code narration (rely on `investigate`) and move external behavior to `docs/features/` via `migrate-features`.
- **Verification:** `just ci` (`pytest`, `ruff`, `basedpyright`, `shfmt`, `shellcheck`, `agent-practice-docs check --strict`, `agent-practice-sprawl check --strict --no-update`) and `./install.sh`.

### 5. `agent-plugins` (`/mnt/work/projects/agent-plugins`)

- **Update `marketplace/plugins/repo-setup/skills/setup-repo/SKILL.md`**:
  - In Phase 6 / Offers: for app, CLI, MCP, or service repos, check for a project-local verification skill and `docs/features/README.md`; when missing, offer `create-verification-skill` alongside `just smoke`.
- **Update `marketplace/plugins/repo-setup/skills/migrate-repo/SKILL.md`**:
  - Add an explicit check/offer for `migrate-features` on existing app, CLI, MCP, or service repos so shipped human- and LLM-driven behavior is extracted into `docs/features/` and duplicated walkthroughs are trimmed from `docs/architecture/`.
- **Verification:** Run repo checks/tests in `agent-plugins` and confirm symlinked personal skills reflect updates.
