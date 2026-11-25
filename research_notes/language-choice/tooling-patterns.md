# Patterns for building the owner's tools

**Keep building tools as web apps, not native desktop apps.** Build each tool as a Python core package with three thin front doors over it. A FastAPI server serves both the API and the built React app from one process. A CLI and an MCP server call the same core. You plan to host these tools later. A web UI hosts as it is; a desktop UI would have to be rewritten or kept as a second UI. When a tool needs its own window, install it as a browser app. Reserve native code for the few jobs a browser cannot do, listed below.

This note dates from 2026-11-24. It draws on the other notes in this folder and a read of book-workbench and pdomain-ocr-labeler-spa. It is guidance for new tools and for tidying existing ones, not a plan for any one repo.

## Why the web shape beats a desktop app here

**Hosting is the deciding reason.** A FastAPI server with a React app can run on omarchy-basement, or anywhere else, without changes to the UI. A Qt or egui app would need a second, web UI before anyone could use it remotely. Two UIs means two sets of tests and two places for every feature.

**The browser already gives you a window.** Install the tool as a progressive web app in Brave. It then opens in its own window with its own icon and no tabs. You already run other web apps this way. For a single-user tool on one machine, that covers most of what people want from a "real desktop app".

**Agents write this stack best, and your gates already cover it.** React with TypeScript and FastAPI with Python have the most training data of any UI stack. Both languages have strict gates in your plugins. A Qt, C# or Rust desktop UI would mean new gates or weaker agent results. See [agent-difficulty.md](agent-difficulty.md).

**The native toolkits that fit Hyprland cost more than they give.** Tauri, Wails and Dioxus desktop use WebKitGTK, which has known black-window and rendering bugs on Hyprland with NVIDIA. Electron avoids those bugs, but it still runs the same web app inside. It also adds roughly 100 MB or more, a figure not verified here. Qt 6 is the strongest native toolkit, but it is a second UI to build and package. Details: [frameworks-and-libraries.md](frameworks-and-libraries.md).

**What the browser costs, and why it rarely matters for local tools.** A browser page cannot read your files directly, register a global hotkey, show a tray icon or draw over other windows. The first matters least. The server runs on the same machine, so it reads the files and the page asks the server. The rest are desktop-integration jobs. Small separate pieces handle them, described next.

## When a native piece is the right call

Add a small native piece beside the web app, not instead of it. Each one talks to the tool's API, so the tool keeps one core.

| The job needs | Use | Why |
|---|---|---|
| A global hotkey that triggers an action | A Hyprland bind that runs the tool's CLI | The CLI calls the same core; no new UI. |
| A bar widget, overlay or status indicator | Quickshell in QML, polling the tool's API | Quickshell already runs your shell. |
| A desktop notification when a job ends | `notify-send` from the job worker, or the browser's notification API | One line, no new process. |
| The same web app in a native window with OS file dialogs | Electron | Avoids the WebKitGTK bugs. Use only when a PWA is not enough. |
| A heavy interactive editor that will never be hosted, such as an image annotator | Qt 6 with PySide6, or egui over a Rust core | Native input and drawing speed. You already use Pinta and Tensaku for this kind of job, so build one only when they cannot do it. |

Do not use Tauri or Wails on this machine. Do not build a second UI for a tool that already has a web one.

## The standard shape of a tool

```
            ┌──────────── one Python process ────────────┐
browser ──▶ │ FastAPI: /api/...  +  built React app (/)   │
            └──────────────┬─────────────────────────────┘
CLI ───────────────────────┤
MCP server ────────────────┤
                           ▼
                  core package: rules, state, jobs
                           │
              data root (files)  +  SQLite (state)
```

1. **The core owns every rule and all state.** It is a plain Python package with no FastAPI, CLI or MCP imports. The API, CLI and MCP server are thin adapters that translate requests into core calls. This is what lets an agent do through MCP or the CLI anything you can do in the UI. The agentic-design skill `design-programmatic-interfaces` describes this split in detail.
2. **One process serves the API and the UI on one port.** Vite builds the React app into static files, and the Python wheel ships them. book-workbench and pdomain-ocr-labeler-spa both do this already. In development, Vite's dev server proxies `/api` to FastAPI.
3. **Generate the TypeScript types from FastAPI's OpenAPI document.** Use openapi-typescript, commit the output, and have the gate regenerate it and fail on any difference. Hand-written client types drift from the server. pdomain-ocr-labeler-spa regenerates its types from OpenAPI on every build, but no check was found that fails when they change. Copy pdomain-ui's `codegen:check` script instead: it regenerates the types and runs `git diff --exit-code`. A quick search found no generated types in book-workbench.
4. **Keep each kind of state in one place.** Server data lives in TanStack Query. UI-only state, such as an open panel, lives in zustand. Anything worth bookmarking or sharing, such as the book and page on screen, lives in the URL. The writing-app-state skill in the writing-typescript plugin covers this.
5. **Run long work as jobs, never inside a request.** OCR, builds and renders take seconds to hours. The endpoint writes a job record and returns its ID at once. A worker runs the job and updates its progress. The UI polls the job, or listens with server-sent events. Jobs live in SQLite, so they survive a restart and the CLI can list them. SQLite works only for a worker on the same machine, since its file cannot be shared safely over a network. A worker elsewhere, such as on the GPU machine, instead claims jobs and reports progress through the tool's API.
6. **Address data by ID, not by path.** The UI and the API never send absolute local paths. The core maps IDs to files under a data root that comes from configuration. book-workbench already takes its roots from environment variables. This is what lets the same code later read from object storage.
7. **Keep shared UI in pdomain-ui.** It already depends on Radix for dialogs and menus, on two virtual-list libraries, and on Konva for canvas drawing. New tools use it rather than copying components. It is published to a private npm index, `pdomain.github.io/pdomain-index-npm/`, so every CI and Docker build needs that registry configured. book-workbench pins 0.13.0 exactly, and pdomain-ocr-labeler-spa allows `^0.13.0`.
8. **One gate covers both sides.** A `just` recipe runs ruff, basedpyright and pytest; tsc, eslint and vitest; the OpenAPI type check; and a short Playwright smoke test against the built app. The tool is not done until that recipe passes.
9. **Install it as one Python package.** `uv tool install` puts the server, CLI and MCP server on the path. Node is needed only to build, never to run.

## Why the backend stays FastAPI, and how to run it well

**Keep FastAPI, and do not put a Rust server in front of the Python code.** Almost everything the backend does is call Python that already exists: OCR, the book tools, series-engine and pdomain. A Rust server would still need a Python worker for every useful request. That adds a second language, a second gate, a message format to keep in step, and request models written twice, once in Pydantic and once in serde. It meets none of the three reasons for a split in [decision-guide.md](decision-guide.md) step 7. Speed does not justify it either. An OCR page takes seconds and the HTTP layer adds a few milliseconds at most, so the web layer is never the limit for a household.

**Put Rust where a measured step is slow, inside the Python backend.** Splitting pages, tiling images or a hot text pass can become a Rust module that Python imports through PyO3, or a small Rust CLI the worker calls. ggengine stays Rust because it holds no Python. Revisit the backend only if a tool must serve heavy concurrent traffic or thousands of open WebSocket connections, and profile first, because a blocking call is a more likely cause of slowness than Python.

FastAPI's failure modes are known, and each has a fixed rule:

- **Never block inside an `async def` handler.** One blocking call there stalls every request. Write handlers as plain `def`, which FastAPI runs in a thread pool, unless the handler only awaits async calls.
- **Run CPU work in worker processes, not in the server.** CPU-heavy Python holds the global interpreter lock, and even native OCR code that releases it still occupies the server's threads and memory. The job pattern above already moves this work into a worker process.
- **Import heavy libraries only in the worker.** torch and the OCR models take seconds to import. The API process stays small and restarts fast.

Other backend patterns, most of which the owner's repos already use somewhere:

- **One set of Pydantic models.** The API, the CLI's JSON output and the MCP tools return the same models, so the generated TypeScript types, the CLI and the agents agree.
- **Settings through pydantic-settings.** Four pdomain apps already use it. Every path, port and endpoint comes from it.
- **Migrations from the first table.** Use SQLAlchemy 2, as coding-bot and pdomain-prep-for-pgdp do, and Alembic, as coding-bot does. A hosted tool holds data that must survive upgrades, and adding migrations later is harder than starting with them.
- **SQLite in write-ahead-log mode.** The server, the worker and the MCP server can then read while one of them writes. It allows one writer at a time and needs a local disk. Set a busy timeout so a second writer waits instead of failing.
- **Job progress over server-sent events.** They are one-way and need no extra protocol. They pass through a reverse proxy once its response buffering is off, for example with `X-Accel-Buffering: no` on nginx. pdomain-ocr-labeler-spa and pdomain-prep-for-pgdp already use sse-starlette. Use WebSockets only for two-way, real-time work.
- **One error shape.** Return every error in one JSON form, such as the problem-details format of RFC 9457, so the UI, the CLI and the MCP server handle errors in one place.
- **No API versioning for the UI.** The UI ships in the same wheel as the API. Once the `codegen:check` gate from item 3 is in place, the two cannot drift. One gap remains: a browser tab left open across an upgrade can still call the new API with the old UI, so reload the page after each upgrade. The contract to keep stable is the CLI and the MCP tools, because agents and scripts depend on them.
- **Test the core without HTTP.** Most tests call the core directly. A thinner layer of tests uses FastAPI's test client for the routes, and the Playwright smoke test covers the built app.
- **Logs that name the job.** Server and worker write structured logs that carry the job ID, so one search shows a job's whole life.
- **No Celery or Redis.** A job table in the tool's own database and one worker process are enough for one machine and a few users. A broker is another service to run and host.

## Getting ready to host, without hosting yet

Do these now. They cost little and save a rewrite later:

- Take every setting from the environment or a config file, never from a constant.
- Keep the data root, the SQLite file and any GPU endpoint behind configuration, so they can move to another machine.
- Keep jobs in the database, not in memory, so a worker can run in a separate process. A worker on another machine talks to the API, not to the database file.
- Bind to loopback only while the tool is local, and make the bind address a setting. book-workbench binds to 127.0.0.1. It accepts only `127.0.0.1:<port>` and `localhost:<port>` as the Host, with the matching `http://` Origin. It also requires a per-process `X-Workbench-Token` header on every change. Make that allowlist configurable too, or the tool will refuse requests that arrive by another name.
- Keep a Dockerfile that builds the app in two stages: Node builds the React app, then Python builds the wheel that bundles it. pdomain-ocr-labeler-spa has one to copy, with two differences. Its image listens on `0.0.0.0` inside the container, so publish the port only to loopback or Tailscale. It is CPU-only, so GPU work still goes to a separate worker.
- Check licenses with hosting in mind. PyMuPDF, EbookLib and the `mupdf` crate are AGPL. A tool built on one of them falls under the AGPL as a whole. If you serve it to other people over a network, you must offer them the tool's own source code. Serving it only to yourself carries little risk. pypdfium2 is the permissive alternative for PDF pages. Marker and Surya model weights have their own limits on use by organizations.

Do these only when you host:

- **For yourself only:** run the tool on omarchy-basement and reach it over Tailscale, for example with `tailscale serve`. Nothing is exposed to the internet, and the app needs no login of its own. Make the allowed Host and Origin full configurable strings. `tailscale serve` fronts the app over HTTPS on port 443. The browser then sends the bare Tailscale name as Host and an `https://` Origin, which the current port-bound, `http://`-only check rejects. A per-process token like book-workbench's guards against other local pages, not other people. Over Tailscale, the tailnet's own access rules decide who gets in.
- **For other people:** put an authenticating reverse proxy in front, or add login to the app. Add per-user data only then.
- **Move SQLite to PostgreSQL only when more than one machine, or more than a few processes, write to it directly.** One server with SQLite, and remote workers that go through its API, is fine for a household or a small group.
- **Send GPU work to the machine with the GPU** through the job queue, rather than moving the whole tool.

## Stacks and designs to avoid

- **Next.js or another server-rendering framework.** These tools need no search ranking or server-rendered pages, and Next.js changes its rules often.
- **A Node backend beside FastAPI.** Two servers means two runtimes to install and host.
- **SvelteKit 3 or Solid 2.** Agents do not know these versions yet.
- **GraphQL or a microservice per feature.** One REST API from one process is easier to test and host.
- **Logic that exists only in the browser.** If the UI computes something the CLI and MCP server cannot reach, agents cannot do that task and the rule exists twice.
- **htmx or server-rendered pages for a new tool.** They can work for a small form-only tool, but they cannot share pdomain-ui. Use them only for a throwaway admin page.

## When to revisit these patterns

- **A tool needs to work offline on a laptop with no server.** Then consider a local-first design, or Electron around the same app.
- **A tool needs real-time editing by several people.** Then add WebSockets and a conflict model; the request-and-job shape will not be enough.
- **A tool's UI is mostly native interaction a browser draws badly,** such as heavy pen input. Then a native editor may be worth its second UI.
