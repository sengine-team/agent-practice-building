# Sprawl audit of book-workbench and omarchy-auth-prompts, 2026-11-24

## The answer: a few very complex functions and one huge module

- **book-workbench.** The skill's verdicts are 5 splits, 10 promotes, 4 refactors and 2 keeps. The work that would help most is not a split, though. Three things stand out:
  - the frontend's app code, where one component reaches complexity 161;
  - the editorial module, which holds four unrelated groups and two near-copied stores;
  - a handful of functions above complexity 50 in the Python backend.
- **omarchy-auth-prompts.** Almost all the problems sit in one module, `privilege`, at 137,932 lines. The skill marks it "merge", because one of its files changes in step with a `lib` file. The evidence says something else: split it.
  - 514 functions over complexity 15, the worst at 88;
  - 272 copied blocks, 9,757 copied lines in all;
  - 45 files over 800 lines;
  - 26 groups of files that share a name prefix.

  Separately, the askpass and polkit session logic changes in step across `lib` and the two UI modules.

## How the audit was run, and one departure from the skill

The audit ran overnight, for the roadmap task "sprawl audit on copies" (R3). It used the sprawl-audit skill, with the toolset from the rehearsal branch that passed its gate (agent-plugins `rehearsal/2026-11-24` at `dda50ad`). Both repos were throwaway copies under `/mnt/scratch/sprawl-audit/`. The real repos were not touched. Raw outputs are beside the copies, and `per-module.txt` groups every finding by module.

The skill reads `check` findings. Both copies had been freshly initialised, so the baseline held every existing problem. A plain `check` reported only hygiene, `no-charter` and large files.

To see the existing problems, I emptied the copied baseline's sections for functions, copies, smells and architecture smells. I also set the stored module-scope values to 0. Then I ran `check --full --format json --no-update` once, and restored the baseline afterwards. Every finding below comes from that run, or from `measure --json` for module sizes and import edges.

One effect matters for the verdicts. With the stored scope values at 0, every existing name-prefix group and cluster shows up as "new". The split verdicts below count the groups and clusters that exist today, not growth. A plain run would not have given those split verdicts.

- **Mode:** both repos are in observe mode.
- **Roots:** each repo root, one `growth.toml` each.

## book-workbench

### The three biggest changes

1. **Refactor the frontend app code** (`frontend`, 62,124 lines). 136 of its 140 functions over complexity 15 are in `frontend/src`, and 4 in `frontend/e2e`. So are 44 of its 45 copied blocks (1,062 copied lines) and all 5 of its large files. The worst functions:
   - `frontend/src/shell/WorkbenchShell.tsx::WorkbenchShellBody`, complexity 161;
   - `frontend/src/route-state.ts::routeParameters`, 103;
   - `frontend/src/route-state.ts::scopedRoute`, 89.

   **Expected cut:** about 1,000 copied lines, and the three worst functions brought under the limit.
2. **Split `book_workbench.editorial`** (8,798 lines, imported by 8 modules). It holds 4 clusters of 3 or more files with no imports between them (`module-cluster book_workbench.editorial::clusters`). Its stores `editorial/copyedit/store.py` and `editorial/note_check/store.py` share an 87-line block (`clones`). 139 copied lines in the module, in all. It has 37 functions over complexity 15, the worst `work_items/engine_adapter.py::_new_candidate_lexical_support` at 57. **Expected cut:** the 87-line copy, and one module per cluster.
3. **Break up the backend functions above complexity 50:**
   - `src/book_workbench/proofs/jobs.py::_run` (75);
   - `editorial/work_items/engine_adapter.py::_new_candidate_lexical_support` (57);
   - `src/book_workbench/app.py::create_app` (52);
   - `proofs/pages/reader.py::text_page` (52);
   - `editorial/notes_desk/routes.py::_history` (52);
   - `editorial/engine_adapter/inventory.py::inventory_operation` (51).

   **Expected cut:** six functions under the limit. No finding says how often each changes.

### Module verdicts

The skill takes the first matching row: delete, merge, split, freeze, promote, refactor, keep. "Importer modules" counts the distinct modules that import this one, from the import edges in `measure --json`. That count includes the root module `book_workbench`, which holds `app.py` and its wiring. Without the root, `search` would have 2 importer modules and fall below the skill's threshold of 3, so it would become a refactor.

| Module | Verdict | Findings cited (1–3) | Why |
|---|---|---|---|
| tests | refactor | `smell-too-many-returns` 29 places, `smell-cognitive-complexity` 13, `smell-test-without-assertion` 5 | 84,851 lines of budget 97,579. |
| frontend | split | `module-prefixes frontend::frontend/src/journey` (2 groups), `functions` 140 (worst `WorkbenchShellBody`, 161), `clones` 45 | Two prefix groups decide the verdict. The frontend refactor above is the larger task. |
| scripts | keep | 227 lines of budget 262 | Low confidence (observe mode, no findings). |
| book_workbench.agents | split | `module-cluster` 2 clusters, `functions` 5 (worst `herdr_runner.py::create_pane`, 25), `clones` with `prep/engine_adapter` (23 lines) | 6 importer modules. |
| book_workbench.art | promote | 6 importer modules, including the root; `functions` 23 (worst `cover/package_binding.py::_capture`, 38); `arch-dead-code art/generation/providers/codex.py::exc_info` | |
| book_workbench.common | promote | 15 importer modules; `clones common/actors.py <> jobs/operations_models.py` (10 lines) | It is already the shared kernel, with no charter. |
| book_workbench.editorial | split | `module-cluster` 4 clusters, `clones copyedit/store.py <> note_check/store.py` (87 lines), `functions` 37 | The editorial split above. |
| book_workbench.engine | promote | 11 importer modules; `smell-swallowed-exception worker_bounds.py::load_run_bounds` | 240 lines. |
| book_workbench.intake | promote | 6 importer modules; `functions` 5 (worst `scaffold_bootstrap.py::_require_canonical_setup_shape`, 22); `smell-swallowed-exception` 2 | |
| book_workbench.jobs | promote | 12 importer modules; `smell-swallowed-exception` 8; `functions` 5 (worst `operations.py::_recover`, 25) | 8 of the repo's 23 swallowed exceptions, the most of any module. |
| book_workbench.prep | promote | 4 importer modules; `functions` 8 (worst `scan_recipe.py::resolve`, 26); `arch-middle-man prepared_jobs.py::PreparedPrepModelRuns` | |
| book_workbench.production | split | `module-cluster` 2 clusters, `functions` 14 (worst `engine_adapter/production.py::resolve_working_copy`, 33), `large-file production_data.py` (943) | 8 importer modules. |
| book_workbench.proofs | promote | 10 importer modules; `functions` 25 (worst `proofs/jobs.py::_run`, 75); `large-file proofs/jobs.py` (1,878) | The backend function clean-up above. |
| book_workbench.runtime | promote | 9 importer modules; `functions engine_runtime.py::dispatch_operation` (42) | |
| book_workbench.search | promote | 3 importer modules, including the root; `arch-middle-man` 2; `large-file search/store.py` (1,152) | |
| book_workbench.source | split | `module-cluster` 2 clusters, `functions` 3 (worst `html/engine_adapter.py::source_html_stage`, 30) | 5 importer modules. |
| book_workbench.titles | promote | 12 importer modules; `functions` 3 (worst `chapter_openers.py::read_chapter_opener` and `catalog.py::book`, 21 each) | |
| book_workbench.transport | refactor | `clones` inside `mcp_models.py` (33 lines), `large-file mcp_models.py` (821) | 1 importer module. |
| book_workbench.workflow | refactor | `functions` 3 (worst `workflow.py::_source`, 26), `smell-swallowed-exception` 1 | 2 importer modules. |
| book_workbench | refactor | `functions app.py::create_app` (52), `large-file app.py` (836) | The app's entry point. See the backend function clean-up above. |
| unassigned | keep | 0 lines | No module code. The repo-wide findings filed here are `arch-unused-dependency` 5, such as `pyproject.toml::pdomain-book-contracts` and `pyproject.toml::pillow`, and `arch-repeated-literal` 26. These don't set a module verdict. The unused dependencies are likely false alarms: the tool runs without the installed packages, and `pillow` is imported as `PIL`. `graph-coverage` also reports 2 Python files outside any package. |

## omarchy-auth-prompts

### The three biggest changes

1. **Split `privilege`** (137,932 lines of budget 158,622).
   - It has 26 file-name prefix groups (`module-prefixes`), such as `privilege/lab/activation`.
   - It has 514 functions over complexity 15. The worst are `privilege/crypto/approval-helper.c::parse_challenge` (88), `privilege/native/broker.cpp::Broker::verify_direct_queued_prepare_internal` (87) and `approval-helper.c::verify` (68).
   - Its 272 copied blocks hold 9,757 copied lines. They include build scripts copied into `ssh/seat-agent/build.sh`.
   - Its 45 large files include `privilege/lab/authority_suite.cpp`, at 9,245 lines.

   The lab, the native broker and the packaging are separate jobs. Splitting them into modules with their own budgets would make each visible. **Expected cut:** none measured as lines, since a split moves code without removing it. The copies are the cut that can be measured: up to about 9,700 lines.
2. **Settle where the askpass and polkit session logic lives.**
   - `lib/askpass.py` changes with `ssh-askpass/plugin/AskpassModel.js` in 9 shared commits (`module-cochange`).
   - `lib/polkit_session.py` changes with `polkit-dialog/PolkitModel.js` in 7.

   Each pair is one feature split across a Python helper and a QML model. **Expected cut:** 4 of the 5 co-change pairs between modules, by moving each helper next to its UI or giving each pair one owning module.
3. **Clean up `lib`'s copies and swallowed exceptions.**
   - It has 47 copied blocks (846 copied lines), such as `lib/privilege_borrowed_ssh.py` with `lib/privilege_ssh_client.py` (24 lines).
   - It has 30 of the repo's 54 swallowed exceptions, such as `lib/pam_waiter.py::main`.
   - It has 76 functions over complexity 15, the worst `lib/seat_supervisor.py::_run_private` (64).

   **Expected cut:** about 850 copied lines, and 30 swallowed exceptions handled.

### Module verdicts

The import graph has no edges here, because 205 Python files are outside any package (`graph-coverage python`). So no module could be judged for promotion.

| Module | Verdict | Findings cited (1–3) | Why |
|---|---|---|---|
| tests | refactor | `smell-swallowed-exception` 11 | 133,256 lines of budget 153,245. |
| handoffs | keep | 38 lines of budget 44 | Low confidence (observe mode, no findings). |
| lib | merge, with ssh-askpass | `module-cochange lib/askpass.py <> ssh-askpass/plugin/AskpassModel.js` (9 commits); also with polkit-dialog (7) and privilege (5) | The merge row comes first in the skill's table. The askpass and polkit change above says how to act on it. Its own clean-up is the `lib` clean-up above. |
| polkit-dialog | merge, with lib | `module-cochange lib/polkit_session.py <> polkit-dialog/PolkitModel.js` (7 commits), `module-prefixes polkit-dialog/fido`, `functions` 6 (worst `research/release-security-key.py::main`, 30) | |
| privilege | merge, with lib | `module-cochange lib/privilege_candidate_builder.py <> privilege/packaging/install-root.py` (5 commits) | The merge row decides the verdict, but it rests on one file pair. The 26 prefix groups, 514 functions and 272 copies argue for a split. See the `privilege` split above. |
| ssh | keep | 169 lines of budget 195 | Low confidence (observe mode, no findings). |
| ssh-askpass | merge, with lib | `module-cochange lib/askpass.py <> ssh-askpass/plugin/AskpassModel.js` (9 commits), `functions` 6 (worst `plugin/AskpassModel.js::presentation`, 47) | |
| tools | refactor | `functions` 3 (worst `tools/stage_yubikey_0408.py::_inbox_0407_routes`, 22), `smell-swallowed-exception tools/recover_main_approval.py::apply` | |
| unassigned | refactor | `functions` 8 (worst `install.py::system_check`, 42), `large-file install.py` (1,274) | `install.py` sits outside every module; give it one. |

## Missing inputs

- **The cross-repo scan's latest result** (`~/.local/state/growth-checks/portfolio/latest.json`; input 4): absent, because the weekly scan has not run. It would have shown helpers copied between repos.
- **Agent-runs events for the last 30 days (input 5):** 0 lines, because agent-runs is not installed for normal sessions. It would have shown which modules agents looped or stalled in.
- **The session-audit report (input 6):** none was named, so none was read. It would have tied agent time to modules.

## Not judged

- **Public surface growth.** It needs an earlier baseline to compare with, and the copies were freshly initialised.
- **Refactor-due.** It needs the module charters, which the owner writes. All 19 book-workbench modules with code and 7 auth modules have none (`no-charter`).
- **Promotion in omarchy-auth-prompts.** It can't be judged until its Python files are in packages, or its loose folders are listed in `[graph] python_roots`.
- **Hygiene.** It sets no verdict. book-workbench has no pytest timeout. auth has no pytest timeout and no `AGENTS.md`.

## What this run showed about the skill

- **Promote fires on most subpackages of one package.** In book-workbench, 10 of 21 modules qualify, because sibling subpackages import each other and the root wires them all. Counting the root decides `search`. The rule needs a higher bar inside one package, or should count only importers outside the package's own tree.
- **The merge row outranks strong split evidence.** In auth, `privilege` gets "merge" from one co-changing file pair, against 26 prefix groups and 514 complex functions. The table could ask for more than one co-changing pair, or rank split first when its evidence is much larger.
- **Right after `init`, the audit sees nothing.** The baseline holds every existing problem, so a plain run finds only hygiene. The skill should say to run it on a copy with the baseline emptied, as here, and warn that prefix groups and clusters then count as new.

## Subagents used

0. The checks did the scanning, and I read their output directly.
