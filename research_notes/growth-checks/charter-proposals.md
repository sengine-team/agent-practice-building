# Charter proposals for agent-plugins and the two pilot repos

These are proposals for the owner, drafted overnight on 2026-11-24 for roadmap task R8. Nothing here is applied: no `growth.toml` was edited. For each module, the tables propose an `owns` sentence and the capabilities the code really uses. They compare those capabilities with the `capabilities` line already in `growth.toml`, and give the files the evidence comes from.

## Decide the reuse charter before the next check that saves a baseline

**`growth_check.reuse` makes network calls, and its charter does not say so.** Its library search sends HTTPS requests to crates.io, registry.npmjs.org, search.ecosyste.ms, api.github.com and api.deps.dev (`reuse/fetching.py`, `reuse/library_search.py`, `reuse/depsdev.py`). PyPI searches go through search.ecosyste.ms; `pypi.org` appears only as a link in the results. Redirects are followed to any `https://` URL, so a request may end at another HTTPS host. The module's `capabilities` line is `[]`.

**The capability will be recorded silently, because `reuse` is a new module to the baseline.** The baseline has no `growth_check.reuse::clusters` entry. When a check meets a new module, seeding records all of that module's current capabilities and raises a single warning, "seeded new module". A plain `check` saves the baseline unless it is run with `--no-update`. So the first plain check on a branch with `reuse/` records `network`, and after that a charter could only accept it, not state it in advance. At the portfolio-scan tip (`c631cea`), nothing is recorded yet.

Before the first updating check on a branch that contains `reuse/`, the owner should pick one of two charters:

- **Network is expected in `growth_check.reuse`.** Write `capabilities = ["network", "subprocess"]` and an `owns` sentence that limits the network use to `growth-check library-search`. The code already keeps it there: the module's docstring says only `library-search` reaches `fetching`, and the Stop hook and `check` never do.
- **Network is not wanted in `reuse` as a whole.** Then the library-search files (`library_search.py`, `fetching.py`, `depsdev.py`, `search_command.py`, `search_terms.py`, `search_report.py`) need a place of their own before that check. This note does not propose a new module.

### Two more modules lack `subprocess`, and will warn on every check until the charter lists it

Neither of these uses the network. Both already have a cluster entry in the baseline, so they are not new modules and are not seeded. Their `module-capability` entries are empty. A capability missing from the charter is therefore reported as new on every check, and it is never recorded, because the baseline's improve step only removes entries and never adds them. Listing `subprocess` in the charter is the only way to quiet it.

- **`growth_check.portfolio`** imports `subprocess` in `portfolio/blobstream.py` and `portfolio/symlinks.py`, and its line says `[]`.
- **`growth_check.perf`** imports `subprocess` in `diffsize.py`, and its line says `[]`. Its code is only on the `perf-budgets` and `rehearsal/2026-11-24` branches so far.

Both lines were written by hand when the owner split these modules out of `growth_check` (decision 24). `init` did not detect them.

### No other module in the three repos makes outbound network calls of its own

- **agent-plugins.** Only `reuse` does. `agent_runs` sends its notifications through `notify-send` and its WalkyTalky messages through `collie`, both local commands run with `subprocess`. It drives herdr through the herdr CLI. The weekly portfolio scan runs `osv-scanner` with `--offline-vulnerabilities` and ScanCode locally, and runs git with lazy fetch off.
- **Indirect network in agent-plugins.** Some code starts tools that may download on first use. That traffic comes from the package runner or library, not from this code, and import detection cannot see it:
  - `growth_check` runs ast-grep through `uvx --from ast-grep-cli==0.51.3` (`astgrep.py`), and the other tools go through `growth_check.tools.run_tool`;
  - `growth-checks-tools/symbols_dump.py --warm` downloads tree-sitter grammars.
- **book-workbench.** `network` is detected in 16 of its 19 modules with code, but almost all of it is FastAPI routes the app serves on loopback. The outbound clients are all local:
  - `transport/mcp_http.py` uses `httpx`, and refuses any host but `localhost` or `127.0.0.1`;
  - `agents/herdr_runner.py` opens herdr's Unix socket;
  - `cli.py` and `server_port.py` bind the loopback listening socket.

  The frontend calls the app with `fetch()`, which needs no import, so detection cannot see it.
- **omarchy-auth-prompts.** `network` comes from sockets. In `lib`, `privilege` and `tools` these are mostly Unix sockets, with 69 files using `AF_UNIX` or `sockaddr_un`. The real downloads sit in lab shell scripts, which detection does not read:
  - `privilege/lab/prepare.sh` lines 128–129 run `curl` to fetch the lab VM image and its signature;
  - `privilege/lab/guest-run.sh` lines 58–59 run `curl` to fetch a package and its `.sig`.

## How to read the tables

- **Capabilities** has three parts. *Expected* is what the code does, from its imports and calls. *init* is the current `capabilities` line. *Difference* says what that line misses or gets wrong.
- **Where the `capabilities` lines came from.** Detection only reads imports, using `rules/capabilities.toml`. A call such as `os.system` after a plain `import os` is not seen.
- **What detection cannot see.** Bash files have no capability list. The ast-grep rules also skip `.js`, `.mjs`, `.c` and `.h` files, because the TypeScript and C++ rules do not parse those extensions. QML files are not source files in either pilot repo.
- **`urllib` matches as network even when only `urllib.parse` is imported.** URL quoting alone counts.
- **How I checked.** I re-ran the same import-to-capability mapping with a script over each tree. It matched every `init` line in both pilot copies.
- **`tests` and `unassigned` need no charter.** Neither holds a single job (plan 3's rule), and `config.py` rejects charter keys on them (`CHARTERLESS_MODULES` in `config.py`). Nothing below argues otherwise.

## agent-plugins: 12 modules, 10 needing a charter

Sources:

- **Module list.** `growth.toml` at the portfolio-scan tip `c631cea`, the fullest list (it adds `growth_check.reuse`).
- **Code.** Mostly read from the portfolio-scan worktree. `agent_runs` was also checked on the agent-runs worktree (`b1b5232`), with the same result. `growth_check.perf` was read from `perf-budgets`.
- **The growth-checks worktree** is in the middle of a merge with conflicts. I read only its committed branch, which has no `reuse/` and lists 11 modules.

Every source file on portfolio-scan falls in a module: tests 68, growth_check 34, agent_runs 29, portfolio 21, smells 20, reuse 18, and the four small modules 7.

| Module | Proposed owns | Capabilities (expected; init; difference) | Evidence |
|---|---|---|---|
| tests | No charter: no single job. | Not judged. | `config.py` rejects charter keys here (`CHARTERLESS_MODULES`). |
| agent-runs-hooks | Handing each host's hook call to `agent_runs.hook`; no run logic lives here. | Expected none; init `[]`; no difference. | `hooks/common/hook.py` only sets `sys.path` and imports. `hooks/grok/install_grok_hooks.sh` is bash, which detection does not read. |
| agent_runs | The lifecycle of agent runs, from binding a session to a run to merging its finished units; not the module rules, which it reads from `growth_check`. | Expected subprocess and database; init `["database", "subprocess"]`; no difference. No network: notifications use `notify-send`, and messages use `collie`. | Covers the hook's rules and replies, run state and the ledger, claims on parallel units, spawning workers in herdr, and the integrator's merge queue. `subprocess` in `commands.py`, `gitrun.py`, `integrate.py`, `cli_parallel.py` and `notify.py`. `sqlite3` in `adopt.py`, which reads Codex's `goals_1.sqlite` read-only. |
| growth-checks-hooks | Registering the Stop hook for Claude, Codex and Grok; all logic stays in `growth_check.hook`. | Expected none; init `[]`; no difference. | `hooks/common/stop_hook.py`. |
| growth-checks-rules | The data the checks read, with no executable logic. | Expected none; init `[]`; no difference. | Covers the ast-grep rule packs, the capability and license tables, the smell catalogue and the ESLint config template. Its only source file is `rules/smells/eslint.config.template.mjs` (55 lines). YAML and TOML are not source, so the budget sees only that file. |
| growth_check.portfolio | The weekly scan across all repos; not the checks inside one repo, which belong to the other modules. | Expected subprocess; `[]`, set by hand when the owner split it out (decision 24); **misses subprocess**. Network is not expected: osv-scanner runs offline, and git runs with lazy fetch off. | Covers finding the repos, copying each at `HEAD` into a farm outside every repo, running the cross-repo tools on the farm, and writing snapshots, proposals and the report. `subprocess` in `portfolio/blobstream.py` and `portfolio/symlinks.py`. jscpd, git-sizer, ScanCode and osv-scanner run through `tools.run_tool` (`clones.py`, `sizer.py`, `supply.py`, `osv.py`). Offline rule in the `osv.py` docstring. |
| growth_check.perf | Performance and diff-size budgets; not the line budgets, which belong to `growth_check`. | Expected subprocess; `[]`, set by hand when the owner split it out (decision 24); **misses subprocess**. | Covers measuring each `[[perf]]` budget, ratcheting the counts, and the Stop hook's check of size since the last pass. `perf-budgets` branch: `diffsize.py` imports `subprocess`, and `perf_measure.py` runs budget commands through `run_tool`. On portfolio-scan and growth-checks its globs match no files (budget 0). |
| growth_check.smells | Detecting code and architecture smells inside one repo. | Expected subprocess; init `["subprocess"]`; no difference. | Covers the per-language smell passes, the ast-grep smells, architecture smells and their history, dead code, API breaks and the tool gates. `subprocess` in `apibreaks.py` and `toolgates.py`. lizard, ctags and ESLint run through `run_tool` (`smells_python.py`, `smells_ts.py`, `architecture.py`). |
| growth_check.reuse | Finding code that an existing library or the standard library could replace; the network calls belong only to `growth-check library-search`. | Expected network and subprocess; `[]`, set by hand when the owner split it out (decision 24); **misses network**. Also misses subprocess, which runs only through `run_tool`, so detection will not report it. | Also covers dependency weight, reliance on a dependency's internals, and dependency licenses. Network: `http.client` and `urllib.request` in `reuse/fetching.py`, with hosts listed in `reuse/library_search.py` and `reuse/depsdev.py`. Subprocess: `uv tree`, `cargo tree` and `npm ls` in `dependencies.py`; pip-licenses, `cargo metadata` and license-checker in `license_inventory.py`. See the warning at the top. |
| growth_check | Running a growth check and ratcheting its baseline; not the smell, portfolio, perf or reuse analyses, which live in their own modules. | Expected subprocess; init `["subprocess"]`; no difference. Runs ast-grep through `uvx`, which may download on first use. | Covers config, measuring, the baseline and ratchet, findings and reports, the CLI and the Stop hook, plus the shared helpers the sub-packages use: the tool runner, file listing and JSON shape checks. `subprocess` in `cli.py`, `compare.py`, `files.py` and `history.py`. `ASTGREP_DEFAULT` in `astgrep.py`. The paths also cover `scripts/growth-check` and `growth_check_main.py`. |
| growth-checks-tools | Helper scripts that growth-check runs in their own uv environment. | Expected none; init `[]`; no difference. `symbols_dump.py --warm` downloads grammars through its library, which is not a detected capability. | The grimp import-graph dump and the tree-sitter symbol dump. `tools/grimp_dump.py`, `tools/symbols_dump.py`. |
| unassigned | No charter. It holds no source files on portfolio-scan. | Not judged. | Every file under the `source` globs matches a module. |

### Who imports whom in agent-plugins

These come from Python import statements outside the tests:

| Module | Imported by |
|---|---|
| growth_check | growth-checks-hooks; growth_check.portfolio; growth_check.reuse; growth_check.smells; and `agent_runs`, at run time through `sys.path` in `modules.py`, which the import graph does not see |
| growth_check.smells | growth_check (`cli.py`, `compare.py`, `findings.py`, `functions.py`, `measure.py`), already in the baseline as `growth_check.smells::growth_check`; growth_check.portfolio (`helper_groups.py`) |
| growth_check.reuse | growth_check (`cli.py`, `compare.py`, `config.py`, `findings.py`, `sources.py`) |
| growth_check.portfolio | growth_check (`cli.py`); growth_check.reuse (`search_command.py`, `search_terms.py`) |
| agent_runs | agent-runs-hooks (`hook.py`, through `sys.path`) |

The core and its three split-out packages import each other both ways. `growth_check` imports `reuse`, `portfolio` and `smells`, and each of them imports `growth_check`. So the split modules are not layers under the core. A `consumers` list on each split module will name `growth_check`.

### One open question: does `agent_runs` hold two jobs?

- **The two possible jobs.** One is gating a single session: `hook`, `declare`, `adopt`, `gates`, `notify`. The other is the parallel-run machinery: `units`, `claims`, `ledger`, `spawn`, `integrate`, `fleet`. The sprawl audit did not cover this repo, so there is no verdict. The evidence cell lists both, so the owner can see the choice.

## book-workbench pilot copy: 21 modules, 19 needing a charter

Source: `/mnt/scratch/sprawl-audit/book-workbench/` (copy at `1f05b59`). The `init` lines and my re-run agree for every module. The `consumers` lists `init` wrote come from the import graph. I did not recheck them, and they are not repeated here.

**The `network` category mixes two things here.** In this repo it mostly means "defines FastAPI routes the loopback app serves". Few modules make outbound calls. If the owner wants charters to tell the two apart, the category cannot, so the `owns` sentence or a note has to say it.

| Module | Proposed owns | Capabilities (expected; init; difference) | Evidence |
|---|---|---|---|
| tests | No charter: no single job. | Not judged. | `config.py` rejects charter keys here (`CHARTERLESS_MODULES`). |
| frontend | The workbench's browser UI and its end-to-end tests; no server logic. | Expected ui, network, browser, subprocess and crypto; init `["network", "ui"]`; **misses browser, subprocess and crypto**, all in `frontend/e2e/*.mjs`, which detection does not parse. Its network is detected only from the Python fixture server `e2e/fixtures/editorial-ux-server.py`. The real network use is `fetch()` in `src/api.ts`, `src/workbench-api.ts` and 4 other files, which detection cannot see. | Covers React views, route state, the API client and the Playwright journeys. `react` in 175 `src` files. In `e2e/*.mjs`: `playwright` in 12 files, `node:child_process` in 3 and `node:crypto` in 4. **Split note:** the audit's verdict is split, on 2 prefix groups such as `frontend/src/journey`. It says the bigger task is a refactor of `frontend/src`, such as `WorkbenchShellBody` at complexity 161. |
| scripts | Developer scripts run by hand against the engine and app. | Expected none at run time; init `["network"]`; **network is a false alarm**. It comes from `fastapi.testclient` in `scripts/engine_passage_coordinates.py`, which calls the app in-process. | `scripts/engine_passage_coordinates.py`. |
| book_workbench.agents | Running and accounting for agent model work for the workbench. | Expected database and network; init `["database", "network"]`; no difference. The network is the routes, plus herdr's Unix socket. | Covers model provenance and budgets, research requests, warm-up after a proof, and driving herdr panes. `sqlite3` in `engine_adapter/model_budget.py` and `research/research_requests.py`. `socket.AF_UNIX` in `herdr_runner.py`. Routes in `model_provenance_routes.py`. **Split note:** the audit's verdict is split, on 2 clusters. The evidence cell names both halves, so the split stays visible. |
| book_workbench.art | A book's art, from brief to generated image. | Expected database, network and subprocess; init `["database", "network", "subprocess"]`; no difference. It runs Codex and Grok as subprocesses but imports no LLM library, so `llm` is not detected. The owner may want to list it. | Covers briefs, covers, interior art, pre-reading reveals, exposure, and generation through the Codex, Grok and ComfyUI providers. `subprocess` in `generation/providers/codex.py`, `grok.py` and `comfy/worker.py`. The detected network is the FastAPI routes in `art_routes.py` and `generation/routes.py`. The `http://127.0.0.1:8188` string in `generation/service.py` is only a value written into the ComfyUI worker's config, not a call from this code. `sqlite3` in `cover/package_binding.py` and `interior/approval.py`. |
| book_workbench.common | The shared kernel every Workbench package may use, importing only the standard library and pydantic. | Expected database; init `["database"]`; no difference. | Covers actors, codec, file helpers, settings, the SQLite helper and the state layout. `common/sqlite.py`. `common/__init__.py` states the import rule. The audit's verdict is promote: 15 importer modules. |
| book_workbench.editorial | Editorial review of a title's text. | Expected database and network (routes); init `["database", "network"]`; no difference. | Covers annotations, copyedit, note check, the notes desk, reading order, review paging, spoiler review and work items. `sqlite3` in `engine_adapter/references.py` and `review_paging/index.py`. Routes in `annotations/coverage.py` and others. **Split note:** the audit's verdict is split, on 4 clusters. It also found an 87-line copy between `copyedit/store.py` and `note_check/store.py`. The evidence cell lists the groups, so each split can take its part. |
| book_workbench.engine | The only door to Series Engine; domain packages reach the engine through it, never directly. | Expected subprocess and network (routes); init `["network", "subprocess"]`; no difference. | Covers the pin, module origin checks, the engine environment and feature checks. It imports only `book_workbench.common`. `engine/__init__.py`. `subprocess` in `pin.py`. Routes in `routes.py`. |
| book_workbench.intake | Bringing a book into the workbench. | Expected subprocess and network (routes); init `["network", "subprocess"]`; no difference. The mirror is read from disk, not fetched. | Covers fresh books, annotated-project intake, the local Standard Ebooks mirror and scaffold bootstrap. `intake/__init__.py`. `subprocess` in `annotated_projects.py` and `fresh_book.py`. `standard_ebooks_mirror.py` reads a local clone. |
| book_workbench.jobs | Queuing and running jobs and engine operations. | Expected subprocess and network (routes); init `["network", "subprocess"]`; no difference. | Covers scheduling, executors, process groups, progress and the job list. `subprocess` in `job_executors.py`, `operation_runner.py` and `process_groups.py`. Routes in `job_list_routes.py` and `operations_routes.py`. |
| book_workbench.prep | Proof-bound editorial review for Prep. | Expected database, subprocess, network (routes) and crypto; init `["crypto", "database", "network", "subprocess"]`; no difference. Crypto is only `hmac.compare_digest` in a route, which the table counts as crypto. | Covers scan recipes, flag scans, prepared jobs, owner flag rules and delivery. `prep/__init__.py`. `sqlite3` and `subprocess` in `engine_adapter/scan.py`. `compare_digest` in `prepared_routes.py`. |
| book_workbench.production | Turning a reviewed title into a published book. | Expected database, subprocess and network (routes); init `["database", "network", "subprocess"]`; no difference. | Covers production data, furniture placement, print profiles, promotion, publishing and release. `sqlite3` in `furniture/placement.py` and `publishing/store.py`. `subprocess` in `engine_adapter/print_profiles.py` and `promotion.py`. **Split note:** the audit's verdict is split, on 2 clusters. |
| book_workbench.proofs | Making and showing proofs of a title. | Expected subprocess and network (routes); init `["network", "subprocess"]`; no difference. | Covers edition proofs, pages, physical proofs, reading order, retained proofs and the proof jobs. `subprocess` in `proofs/jobs.py` and `proof_stall.py`. Routes in `edition/routes.py`. |
| book_workbench.runtime | Running engine operations for the app. | Expected none; init `[]`; no difference. | Covers the bridge, the engine runtime and its worker. `runtime/bridge.py`, `engine_runtime.py`, `engine_worker.py`. |
| book_workbench.search | Candidate search over a title. | Expected database, subprocess and network (routes); init `["database", "network", "subprocess"]`; no difference. | Covers index construction, the vector worker, result paging and the search store. `search/__init__.py`. `sqlite3` in `store.py`. `subprocess` in `vector_process.py` and `engine_adapter.py`. |
| book_workbench.source | A title's source text as it came in. | Expected network (routes) and crypto; init `["crypto", "network"]`; no difference. Crypto is `hmac.compare_digest` on a file hash. | Covers the source HTML, reader context and original manuscripts. `source/__init__.py`. `original_routes.py` line 140. **Split note:** the audit's verdict is split, on 2 clusters. |
| book_workbench.titles | Title identity and the folders inside a title, importing only `book_workbench.common`. | Expected none; init `[]`; no difference. | `titles/__init__.py`. |
| book_workbench.transport | The MCP transport between agents and the app; the records stay owned by the app. | Expected network; init `["network"]`; no difference. This is the one outbound HTTP client, and it is restricted to localhost. | Covers the MCP server and routes, the local-only HTTP bridge for MCP tools, loopback request protection and suite integration. `httpx` in `transport/mcp_http.py`, which refuses other hosts at lines 48–49. `security.py`. |
| book_workbench.workflow | Read-only views of a title's progress across domains. | Expected network (routes); init `["network"]`; no difference. | Covers book stages, the overview, the title workflow and the job overview. `workflow/__init__.py`. Routes in `book_stage_routes.py`. |
| book_workbench | Wiring the app together; no domain logic. | Expected network; init `["network"]`; no difference. It binds the loopback socket itself. | Covers the loopback FastAPI app, the CLI, port binding and composing the domain hooks. `app.py`, `cli.py`, `server_port.py`, `operation_hooks.py`. |
| unassigned | No charter. | Not judged. | The audit found no module code here. |

## omarchy-auth-prompts pilot copy: 9 modules, 7 needing a charter

Source: `/mnt/scratch/sprawl-audit/omarchy-auth-prompts/` (copy at `a91c2fb`). The import graph has no edges, because 205 Python files are outside any package. So there are no consumers to propose. The `init` lines and my re-run agree for every module. Because the code is security-sensitive, the owner may also want `risk = "security"` on `lib`, `privilege` and `ssh`. `risk` is a charter key `config.py` accepts.

| Module | Proposed owns | Capabilities (expected; init; difference) | Evidence |
|---|---|---|---|
| tests | No charter: no single job. | Not judged. | `config.py` rejects charter keys here (`CHARTERLESS_MODULES`). |
| handoffs | Upstream bug reports and their reproductions, kept for other projects. | Expected none; init `[]`; no difference. | `handoffs/quickshell-polkit-queue-upstream-report.md`. Its one source file is `quickshell-polkit-repro/two-overlapping-pkexec.sh`. |
| lib | The Python helpers behind the local prompts. | Expected subprocess, network and system-bus; init `["network", "subprocess"]`; **misses system-bus**. `privilege_master_provider.py` calls `busctl --user` through `subprocess`, which import detection cannot see. The network is mostly Unix sockets. | Covers askpass, polkit sessions, PAM waiting, key handling and events. It also holds the client side of remote privilege approval in its 99 `privilege_*` files, which may belong with `privilege`. `socket` in `gate.py` and `privilege_inbox_*.py`. `subprocess` in `askpass.py` and `events.py`. `busctl` at `privilege_master_provider.py` line 244. **Split or merge note:** the audit's verdict is merge with `ssh-askpass`, because `lib/askpass.py` and `AskpassModel.js` changed together in 9 commits, and `lib/polkit_session.py` and `PolkitModel.js` in 7. It also found a `lib/privilege` prefix group. The evidence cell names the client-side privilege files apart, so the owner can decide where they belong. |
| polkit-dialog | The polkit authentication card. | Expected ui and subprocess; init `["subprocess"]`; **misses ui**. The UI is `PolkitAgent.qml`, and QML is not a source file here. `PolkitModel.js` is `.js`, which detection does not parse. | Covers the QML dialog, its model, and the FIDO contention and PAM U2F tracing helpers. `subprocess` in `fido-contention-watch.py` and `pam-u2f-trace.py`. `PolkitAgent.qml`, `PolkitModel.js`. **Merge note:** the audit pairs it with `lib` (7 shared commits). It also flags a `polkit-dialog/fido` prefix group. |
| privilege | Remote privilege approval on the root side. | Expected crypto, network, subprocess and system-bus; init `["crypto", "network", "subprocess", "system-bus"]`; no difference. The lab also downloads with `curl`, which detection cannot see: the VM image and its signature in `privilege/lab/prepare.sh` lines 128–129, and a package and its `.sig` in `privilege/lab/guest-run.sh` lines 58–59. | Covers the native C++ broker, polkit agent and admission code, the OpenSSH approval helper, packaging and install, systemd units, and the VM lab that tests it. `openssl/evp.h` in `native/broker.cpp`. `systemd/sd-bus.h` in `native/polkit_agent.cpp`. `sys/socket.h` and `spawn.h` in `lab/authority_suite.cpp`. `crypto/approval-helper.c` uses quoted OpenSSH headers only, so it adds nothing. **Split note:** the audit argues for a split despite its "merge" verdict. It cites 26 prefix groups, 514 functions over complexity 15, 272 copied blocks and 45 large files, with the lab, the native broker and the packaging as separate jobs. The evidence cell lists those parts, so each split can take one. |
| ssh | The SSH seat agent and the SSH settings shipped with it. | Expected subprocess; init `["subprocess"]`; no difference. | `subprocess` in `ssh/seat-agent/start.py`. `seat-agent/build.sh` is bash and is not read. |
| ssh-askpass | The SSH askpass and privilege cards for Quickshell. | Expected ui; init `[]`; **misses ui**. Its sources are `.js` and `.qml`, which detection does not read, so nothing can be detected here. | QML shells and their JavaScript models. `plugin/AskpassModel.js`, `plugin/PrivilegeCard.qml`, `privilege-plugin/TransportModel.js`. **Merge note:** the audit's verdict is merge with `lib` (9 shared commits with `lib/askpass.py`). |
| tools | One-off operator tools that are not part of any prompt. | Expected subprocess and network (a Unix socket in recovery); init `["network", "subprocess"]`; no difference. | Covers contact sheets, key surveys, PAM trials, YubiKey staging and approval recovery. `subprocess` in `contact_sheet.py`, `key_survey.py` and `pam_trial.py`. `socket` in `recover_main_approval.py`. |
| unassigned | No charter. `install.py` (1,274 lines, imports `subprocess`) sits here. The audit proposes giving it a module. If it gets one, that module needs a charter with subprocess. | Not judged. | Audit, `unassigned` row. |

## What I could not determine

- **Cluster members.** The audit's per-module output names the cluster counts for `agents`, `editorial`, `production` and `source`, but not which files are in each cluster. So the split notes cannot say where each part's charter would begin.
- **`growth_check.perf` on the branches under review.** Its code exists only on `perf-budgets` and `rehearsal/2026-11-24`. I read it there.
- **`.js` and `.mjs` files.** That the ast-grep rules skip them is inferred from the rules naming only the `typescript` and `tsx` languages, with no `languageGlobs` in `rules/sgconfig.yml`. I did not run ast-grep, because it is not installed and running it through `uvx` would download it.
- **book-workbench consumers.** I did not recompute them. The lists `init` wrote are left as they are.
