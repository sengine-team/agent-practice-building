# Frameworks and libraries per area: what to pick, licenses, maintenance and how agents cope

Researched on 2026-11-24 by parallel research agents; versions, dates and licenses read from PyPI, crates.io, npm and GitHub that day. Versions age fast: recheck before adopting.

**Python owns OCR, documents and ML; Rust owns long-lived tools and the game server; TypeScript owns browser front ends.** The pick per area:

- **Desktop GUI:** Qt 6 through PySide6 over a Python core, or C++/QML. egui for a quick tool over a Rust core. Pulls toward Python or C++.
- **Terminal UI:** Ratatui. Textual only when the core is already Python. Pulls toward Rust.
- **Web apps:** FastAPI + Pydantic v2 behind React 19 + Vite 8 + TanStack Query, with TS types generated from FastAPI's OpenAPI. Pulls toward Python on the server and TypeScript in the browser.
- **CLIs:** cyclopts or argparse in Python, clap derive in Rust. Neutral: follow the core's language.
- **OCR and documents:** Python. pypdfium2 for pages, Tesseract or kraken for word boxes, a vision-language model for hard layouts. Pulls hard toward Python.
- **Image and ML pipelines:** Python with PyTorch and ComfyUI's API. Rust with `ort` only for a fixed inference step. Pulls hard toward Python.
- **Game engines:** keep ggengine, a Rust server with a three.js client. Godot 4 with GDScript if a native client is ever needed. Pulls toward Rust plus TypeScript.
- **IPC and RPC:** newline-delimited JSON or JSON-RPC 2.0 over stdio or a Unix socket. D-Bus only for the desktop. Language-neutral.
- **Packaging:** `uv tool install` for Python, `cargo install` for Rust, which since 1.100 honours the lockfile by default, an Arch PKGBUILD for anything system-wide.

The biggest agent risk across all areas is API churn after the models' training cutoffs. Many libraries in this note shipped breaking majors in 2026. Pin versions and keep the migration guide in the repo.

## Desktop GUI: Qt 6 is the safe pick on Hyprland

| Library | Language | License | Latest version, date | Health | Agent notes |
|---|---|---|---|---|---|
| Qt 6 / QML | C++ | LGPL-3 / GPL / commercial | 6.12.0 LTS, 2026-09-30; 6.12.1, 2026-11-23; Arch qt6-base 6.12.0 | The Qt Company plus KDE; 5-year LTS | Very good for Widgets, good for QML. Watch for Qt5 and Qt6 enum spellings mixed |
| PySide6 | Python | LGPL-3 or GPL | 6.12.0, 2026-10-08 | Official Qt binding | Very good. Sometimes mixes in PyQt5/6 imports. PyQt6 6.12.1 is GPL-3.0-only |
| cxx-qt | Rust + Qt | MIT/Apache-2.0 | 0.10.0, 2026-08-24 | KDAB, steady | Weak. Bridge macros change between 0.x releases |
| GTK 4 + libadwaita | C; gtk-rs, PyGObject | LGPL-2.1+ | gtk4 4.24.1, libadwaita 1.10.0 (Arch, 2026-10-07); gtk4-rs 0.11.5, 2026-09-20; relm4 0.11.0, 2026-04-08; PyGObject 3.58.1, 2026-10-09 | GNOME, very active | Good in Python. gtk-rs subclassing trips agents. Agents still emit GTK3 APIs |
| Tauri 2 | Rust + web | MIT/Apache-2.0 | 2.12.7, 2026-11-18 | Very active, funded | Good, but agents write Tauri 1 `allowlist` config. 2.0 shipped 2024-10-02 |
| Electron | JS/TS | MIT | 45.4.1, 2026-11-19; 46 in alpha | OpenJS, very active | Excellent. Huge training corpus |
| Wails | Go + web | MIT | v3.1.0, 2026-11-01; v3.0.0 2026-10-26; v2.17.1 | Active, mostly one lead | Poor for v3. Agents write v2 code |
| fyne | Go | BSD-3 | v2.8.2, 2026-10-12 | Active | Not assessed for agents |
| Slint | Rust, C++, JS, Python | GPL-3 or royalty-free or commercial | 1.19.1, 2026-11-24 | SixtyFPS GmbH, funded | Fair. The compiler rejects bad markup clearly, but agents invent properties |
| egui / eframe | Rust | MIT/Apache-2.0 | 0.37.0, 2026-10-15 | Rerun-funded, about every 2 months | Good for basics. Every minor release breaks something. Looks like a tool, not a native app |
| iced | Rust | MIT | 0.14.0, 2025-12-07 | One lead; no release in 11 months; COSMIC uses a fork | Poor. API changed heavily in 0.12, 0.13 and 0.14 |
| Dioxus | Rust | MIT/Apache-2.0 | 0.7.10, 2026-10-16 | Funded company; 0.8 in progress | Fair. Mixes the 0.5, 0.6 and 0.7 APIs |
| gpui (Zed) | Rust | Apache-2.0 | crate 0.2.2, 2025-10-22; standalone repo announced 2026-11-23 | Built for Zed itself | Poor. Crate is stale, docs live in forks |
| Avalonia | C# | MIT | 12.2.0, 2026-11-23; 12.0 on 2026-04-07 | Company-backed, active | Good for XAML. Mixes in WPF APIs |
| Compose Multiplatform | Kotlin | Apache-2.0 | 1.12.2, 2026-10-15 | JetBrains | Good. Runs through XWayland on Linux |
| Flutter | Dart | BSD-3 | 3.50.1, 2026-11-20 | Google; Canonical leads desktop since May 2026 | Good. Linux desktop is the least tested target |
| Dear ImGui | C++ | MIT | v1.93.0, 14 Oct, year not shown (likely 2026, unverified) | One lead, sponsored | Very good. Tools and debug UIs only. dearpygui 2.3.1, 2026-05-01 |

**Qt 6** has the most complete Wayland support: fractional scaling, IME, tray icons through QSystemTrayIcon and AT-SPI accessibility. Tray and accessibility on Hyprland specifically are unverified. 6.12 adds QML hot reload and a `QtQuick.Controls.Native` style. Ship under LGPL by linking dynamically against Arch's system Qt, and check the other obligations and module-specific licenses in Qt's LGPL guide; linking alone is not the whole duty. Immediate access to extended LTS patches is for commercial customers. A PySide6 wheel set is several hundred MB (unverified); the system Qt avoids that.

**GTK 4** renders at fractional scales since 4.14. GTK 3 does not. GTK 4 has no tray API, so a tray needs a separate StatusNotifierItem library (unverified). libadwaita looks GNOME, which can clash with Omarchy theming.

**Webview stacks carry a WebKitGTK risk on this machine.** Tauri, Wails and Dioxus desktop use WebKitGTK on Linux. Known bugs: AppImage builds show black windows on Hyprland because the hook forces `GDK_BACKEND=x11`. NVIDIA Wayland "Error 71" crashes need `WEBKIT_DISABLE_DMABUF_RENDERER=1`. Text blurs after a resize on Hyprland. The RTX 5070 Ti makes the NVIDIA bug apply here. Wails v3 uses GTK4 and WebKitGTK 6.0 but keeps the same risk.

**Electron avoids the WebKitGTK risk.** Since Electron 38 it runs as a native Wayland app through `--ozone-platform=auto`. The cost is about 100 MB or more on disk and a slow cold start (unverified figures).

**Avalonia, Compose and Flutter do not fit this stack.** Avalonia's native Wayland backend arrived in 12.1 on 2026-07-08, is experimental and opt-in through `UseWayland()`, and does not register for screen readers. Compose on Wayland runs through XWayland, so fractional scaling blurs. Flutter's multi-window support is still experimental. None of C#, Kotlin or Dart is otherwise in use here.

**gpui** may become usable: Zed said on 2026-11-23 it will publish gpui to crates.io "in the coming weeks". gpui-component 0.10.0 came out 2026-11-16. Revisit in 2027.

**Pick.** Polished app: Qt 6 through PySide6 Widgets or C++/QML. Quick tool over Rust: egui, pinned with `egui = "=0.37"` and the CHANGELOG in the repo. Rust-only shipped app: Slint, minding its licenses: GPL-3, royalty-free with attribution for desktop, mobile and web, or commercial. Over a Python core: PySide6 Widgets, not QML. Choose Tauri only when the UI must be web tech; then test on this NVIDIA card early and ship native packages, not an AppImage.

## Terminal UI: Ratatui, with Textual only over a Python core

| Library | Language | License | Latest version, date | Health | Agent notes |
|---|---|---|---|---|---|
| Ratatui | Rust | MIT | 0.30.2, 2026-06-19; 0.30.0 on 2025-12-26 | Team-run, 28M recent downloads | Good. 0.30 renames break older examples |
| crossterm | Rust | MIT | 0.29.0, 2025-04-05 | Steady | Good |
| Textual | Python | MIT | 8.2.8, 2026-06-30 | Company wound down May 2025; one maintainer; last commit 2026-10-09 | Good, but the API moved from 1.x to 8.x quickly |
| Rich | Python | MIT | 15.0.0, 2026-04-12 | Same maintainer | Excellent. Stable API. Import costs about 35 ms |
| prompt_toolkit | Python | BSD-3 | 3.0.53, 2026-07-26 | One lead, slow | Good for REPLs and prompts, not full-screen apps |
| Bubble Tea v2 | Go | MIT | v2.1.2, 2026-11-18; lipgloss v2.1.1, 2026-11-15; bubbles v2.2.2, 2026-11-20 | Charm, funded | Poor for v2. Agents write v1 code |
| Ink | TS/React | MIT | 8.0.0, 2026-10-03 | Small team | Good. Needs React 19.3+ and Node 22+ |
| OpenTUI | TS on a Zig core | MIT | @opentui/core 0.9.9, 2026-11-23 | Backs OpenCode; pre-1.0, near-daily releases | Poor. Needs Bun ≥1.3.14 or Node ≥26.4 |
| FTXUI | C++ | MIT | v7.0.3, 2026-08-06 | One lead, steady | Fair |
| notcurses | C | Apache-2.0 | 3.0.17 (Arch, 2026-08-07) | One lead, slowing (unverified) | Weak. Large, unusual API |

**Ratatui fits the key convention best.** It is a drawing library with no default keymap, so arrow and Ctrl bindings are entirely yours. 0.30 split the crate into `ratatui-core`, `ratatui-widgets` and one crate per backend. `Alignment` became `HorizontalAlignment`, and `Block::title` and the `Title` type were removed. MSRV is 1.86 with the Rust 2024 edition.

**Textual is rich but slow-maintained.** It has CSS styling, a test pilot and browser serving. Will McGugan said they will keep maintaining it, and the last commit warns that responses may be slow. Some widget bindings use bare-letter keys (unverified); check them against the arrows-move, Ctrl-acts rule.

**Bubble Tea v2 changed most of the API.** The import path is `charm.land/bubbletea/v2`. `View()` returns a `tea.View`. Alt screen and mouse are View fields. `KeyMsg` split into press and release with `key.Code`, `key.Text` and `key.Mod`. Stock Bubbles components ship j/k/q bindings (unverified) that need rebinding.

**Pick.** Ratatui with crossterm in Rust. Bubble Tea v2 for a Go core, with the upgrade guide in context. Textual for a Python core if slow maintenance is acceptable. Ink for a TS core.

## Web apps: FastAPI plus React, as today

| Library | Language | License | Latest version, date | Health | Agent notes |
|---|---|---|---|---|---|
| FastAPI | Python | MIT | 0.165.0, 2026-11-18 | Very active | Best agent fit. Dropped Pydantic v1 in 0.126–0.128 (Dec 2025); `pydantic.v1` and `orm_mode` now fail |
| Pydantic | Python | MIT | 2.14.4, 2026-11-19 | Very active | Agents still emit `.dict()` and `class Config` (unverified) |
| Litestar | Python | MIT | 2.25.0, 2026-10-18; v3 in beta | Active | v3 rewrites dependency injection. Agents mix v2 and v3 |
| Django | Python | BSD-3 | 6.1.3, 2026-11-03 | Very active | Stable, agents good. Heavy for a local tool |
| Flask | Python | BSD-3 | 3.1.3, 2026-02-19 | Slow, stable | Fluent. No typed models or OpenAPI built in |
| Axum | Rust | MIT | 0.8.9, 2026-04-14 | 0.9 milestone 75% done, no date | 0.8 paths are `/{id}`, not `/:id`; agents emit 0.7 code |
| actix-web | Rust | MIT/Apache | 4.20.0, 2026-11-17 | Active | Stable 4.x since 2022; agents rarely wrong |
| Hono | TS | MIT | 4.13.21, 2026-11-23 | Very active | Small API; Bun, Deno, Node. Agents do well |
| Express | TS/JS | MIT | 5.3.0, 2026-10-09 | Active again | Agents write Express 4 routing (unverified) |
| Fastify | TS/JS | MIT | 5.12.8, 2026-11-02 | Active | JSON Schema validation built in |
| Go net/http | Go | BSD-3 | Go 1.27.4, 2026-11-10 | Core | Router takes methods and wildcards since 1.22 |
| chi / gin / Echo | Go | MIT | chi v5.5.0, 2026-10-14; gin v1.12.0, 2026-02-28; Echo v5.4.7 and v4.16.6, 2026-11-20 | Active | Agents default to Echo v4 imports |
| React | TS | MIT | 19.3.1, 2026-10-14 | Very active | Agents still add `forwardRef` and manual `useMemo`; Compiler 1.0 shipped Oct 2025 |
| Vite | TS | MIT | 8.3.8, 2026-11-11 | Very active | Vite 8 (2026-03-12) swapped esbuild and Rollup for Rolldown; old config keys pass through a shim that can hide breakage |
| TanStack Query | TS | MIT | 5.108.4, 2026-11-23 | Very active | Knows v5; sometimes v4 `cacheTime`, now `gcTime` (unverified) |
| Next.js | TS | MIT | 16.4.6, 2026-11-09 | Very active, high churn | Mixes routers and 14/15 caching rules. Wrong fit for local tools |
| SvelteKit / Svelte | TS | MIT | 3.4.0, 2026-11-18 / 5.59.1, 2026-11-20 | Very active | Agents write SvelteKit 2 code and Svelte 4 stores |
| Solid | TS | MIT | 2.0.3, 2026-11-19 | Active | 2.0 stable 2026-11-16; almost no training data |
| Vue | TS | MIT | 3.5.46, 2026-11-20 | Very active | Fine with the Composition API |
| htmx | JS | 0BSD | 2.0.11 as `latest`; 4.0.0 under `next` | Active | `latest` stays 2.x until early 2027 |
| zod | TS | MIT | 4.6.7, 2026-10-12 | Active | Strong; runtime validation at the boundary |

**FastAPI moves fast and drops Python versions in minors.** 0.129 dropped 3.9. One secondary source says 0.162.6 dropped 3.10 (unverified). Pin a minor range and run tests on each bump.

**Pick.** FastAPI with a CLAUDE.md line: "Pydantic v2 only: `model_dump`, `model_config`, `field_validator`". React 19 + Vite 8 + TanStack Query, client-rendered. Axum 0.8 for Rust services, pinned `axum = "0.8"`. Skip Next.js for local tools. Do not adopt Solid 2 or SvelteKit 3 for agent-written code until training data catches up, probably 2027.

## CLIs: cyclopts or argparse in Python, clap in Rust

| Library | Language | License | Latest version, date | Health | Agent notes |
|---|---|---|---|---|---|
| argparse | Python | PSF | stdlib | Core | Perfect; zero churn; more boilerplate |
| Click | Python | BSD-3 | 8.5.1, 2026-11-06 | Active | Fluent; small behavior changes in 8.2 and 8.3 (unverified) |
| Typer | Python | MIT | 0.29.2, 2026-11-18 | Active, unstable API | 0.26 vendored Click; 0.29 needs Pydantic. Agents write broken custom types |
| cyclopts | Python | Apache-2.0 | 5.5.2, 2026-11-16 | Very active, one maintainer | Knows v2–v4; type-hint based, so guesses land close |
| clap (derive) | Rust | MIT/Apache | 4.6.9, 2026-11-20 | Very active | Still emits clap 3 `#[clap(...)]`; v4 uses `#[arg]` and `#[command]` (unverified) |
| cobra | Go | Apache-2.0 | v1.10.2, 2025-12-03 or 2025-12-04 (unverified) | Stable, slow | Fluent; verbose |
| urfave/cli | Go | MIT | v3.14.0, 2026-10-02 | Active | Mixes v2 and v3 |
| kong | Go | MIT | v1.17.0, 2026-10-30 | Active | Struct tags; less training data |
| commander | TS | MIT | 15.1.0, 2026-11-07 | Active | 15.0 (May 2026) is ESM-only, needs Node 22.12, changed `--no-*` defaults |
| yargs | TS | MIT | 18.2.0, 2026-09-20 | Active | ESM-only since 18 (unverified); weak types |
| citty | TS | MIT | 0.2.2, 2026-04-01 | Pre-1.0 | Agents barely know it |
| CLI11 | C++ | BSD-3 | 2.7.2, 2026-08-02 | Active | Header-only; fine |

**Pick.** cyclopts for new multi-command Python tools, argparse for single-command scripts and systemd helpers. In a repo that already uses Typer, pin `typer<0.29` or migrate on purpose. clap 4 derive in Rust. commander 15 with Node 22.12+ or Bun in TS.

## OCR and document processing: Python, with license care

| Library | Language | License | Latest version, date | Health | Agent notes |
|---|---|---|---|---|---|
| Tesseract | C++ engine, C API | Apache-2.0 | 5.5.4, 2026-10-28 | Steady, slow | Known well. Weak on layout. 5.5.3 and 5.5.4 fixed 19 security advisories |
| pytesseract | Python, calls the CLI | Apache-2.0 | 0.3.13, 2024-08-16 | Dormant thin wrapper | Trivial; one process per call |
| tesserocr | Python, C++ API binding through Cython | MIT | 2.13.0, 2026-11-12 | Active | In-process, faster |
| ocrmypdf | Python | MPL-2.0 | 17.14.2, 2026-11-16 | Active | Not assessed for agents |
| leptess / tesseract crate | Rust | MIT | 0.14.0, 2023-02-21 / 0.15.2, 2025-04-19 | Stale | Avoid |
| tesseract-rs | Rust | MIT | 0.4.0, 2026-07-31 | Small, young | Check its README before trusting agent guesses |
| ocrs | Rust | not checked | 0.14.0, 2026-11-08 | "Early preview" | Latin script only |
| gosseract | Go | MIT | v2.4.1, 2023-09-06 | No release in 3 years | Avoid |
| tesseract.js | TS (WASM) | Apache-2.0 | 7.0.0, 2025-12-15 | Active | Weak for batch work |
| PaddleOCR 3 | Python on Paddle | Apache-2.0 | 3.7.0, 2026-06-11 | Very active (Baidu) | Mixes the 2.x and 3.x APIs |
| docTR | Python on PyTorch | Apache-2.0 | 1.1.0, 2026-08-21 | Active (Mindee) | Clean API; lines only, no reading order |
| Surya | Python | Code Apache-2.0; weights modified OpenRAIL-M | 0.24.0, 2026-11-13 | Very active | On NVIDIA runs vLLM in a container |
| Marker | Python | Same as Surya | 2.2.0, 2026-11-12 | Very active | PDF to Markdown; `balanced` and `vllm` modes need Docker and the NVIDIA Container Toolkit |
| olmOCR | Python on vLLM | Apache-2.0 code | 0.4.27, 2026-03-12 | Active (AI2) | 7B model olmOCR-2-7B-1025-FP8; needs 12 GB VRAM, fits the 16 GB card |
| MinerU | Python | MinerU Open Source License: Apache-2.0 plus extra conditions | 4.2.3, 2026-11-16 | Very active | 4.1 broke the API with unified `/v1/tasks` |
| Docling | Python | MIT; each model keeps its own license | 2.152.0, 2026-11-23 | Very active (LF AI & Data, IBM) | Very frequent releases; PDF, DOCX, HTML, EPUB |
| EasyOCR | Python | Apache-2.0 | 1.7.2, 2024-09-24 | Stale | No new work |
| kraken | Python on PyTorch | Apache-2.0 | 7.2, 2026-11-20 | Active | Historical scripts, trainable, ALTO/PAGE output |
| Qwen3-VL | model weights | Apache-2.0 (repo); check each model card | 2B/4B/8B/32B dense plus MoE | Active | 32 OCR languages; 8B is the usual document pick |
| PyMuPDF | Python over MuPDF | **AGPL-3.0** or commercial | 2.1, 2026-11-02 | Very active | Fastest and complete |
| mupdf crate / go-fitz | Rust / Go | **AGPL-3.0** | 0.8.0, 2026-06-22 / no release, pushed 2026-11-13 | Active | Same AGPL issue |
| pypdf | Python | BSD-3 | 7.1.1, 2026-11-18 | Very active | Structure and splitting; slow at text |
| pdfplumber | Python | MIT | 0.11.11, 2026-11-21 | Active | Not assessed for agents |
| pypdfium2 | Python over PDFium | BSD-3 / Apache-2.0 | 5.15.2, 2026-11-09 | Active | Permissive page rendering |
| pdfium-render | Rust over PDFium | MIT or Apache-2.0 | 0.9.6, 2026-11-21 | Active, 4.2M downloads | Needs libpdfium at run time |
| lopdf | Rust | MIT | 0.47.0 | Active | Low-level |
| pdfjs-dist | TS | Apache-2.0 | 6.5.438, 2026-11-01 | Active | Good for rendering and text |
| poppler | C++ / CLI | **GPL-2.0/3.0** | system package | Steady | Fine as a CLI; linking pulls in GPL (unverified) |
| EbookLib | Python | **AGPL-3.0** | 0.21, 2026-11-01 | Revived | `zipfile` plus `lxml` 6.1.3 is often enough |
| epub crate | Rust | **GPL-3.0-or-later** | 2.1.6, 2026-11-01 | Low activity | Read-only. Other Rust EPUB crates are permissive, so its license need not force a move to Python |
| epubjs | TS | BSD-2 | 0.3.93, 2022-02-16 | Stale | Avoid |
| OpenCV | C++; `opencv-python` | Apache-2.0 | 5.1.0, 2026-11-06; opencv-python 5.1.0.95, 2026-11-17 | Very active | 5.0 removed the C API; agents know 4.x, which is largely kept (unverified) |
| scikit-image | Python | BSD-3 | 0.26.0, 2025-12-20 | Active, slower | Sauvola binarization, deskew, morphology |
| Leptonica | C | BSD-2 (unverified) | system package | Steady | Under Tesseract; rarely called directly |

**The field moved from line OCR to whole-page models.** Surya, Marker, olmOCR, MinerU, PaddleOCR-VL and Docling's GraniteDocling turn a page into Markdown or JSON. Several expect vLLM in Docker on NVIDIA. These models read layout better but can write fluent text that is not on the page, so keep confidence checks.

**Tesseract and kraken still earn their place for public-domain books.** Both run on CPU and give word boxes and confidences. kraken handles historical type and can be trained.

**PaddleOCR runs on the RTX 5070 Ti.** Paddle lists sm_120 with CUDA 12.9 and installs `paddlepaddle-gpu==3.3.x` from its cu129 index. Keep it in its own environment beside PyTorch.

**Rust OCR is thin, though not Latin-only.** `oar-ocr` and `retto` run PaddleOCR ONNX models through `ort`; `oar-ocr`'s model list includes an Eastern Slavic PaddleOCR model, and it documents a Rust interface for PaddleOCR-VL. No crate matches the Python tools on layout or reading order, and no Rust pipeline has been tested on historical type or hard pages.

**Pick.** Python, with one uv environment per tool because Paddle, vLLM and PyTorch pin different CUDA wheels. pypdfium2 for pages. Tesseract or kraken for word-level text with confidences. Qwen3-VL 8B, olmOCR-2 or PaddleOCR-VL for hard layouts. Rust only for a standalone CLI step such as pdfium-render page rendering or a fixed ONNX model.

## Image and ML pipelines: Python, with Rust for fixed inference

| Library | Language | License | Latest version, date | Health | Agent notes |
|---|---|---|---|---|---|
| PyTorch | Python, C++ core | BSD-style; PyPI shows Apache-2.0 | 2.15.0, 2026-10-28 | Very active | Best known. sm_120 needs a cu128 or newer wheel |
| transformers | Python | Apache-2.0 | 5.24.0, 2026-11-21 | Very active | v5 breaks 4.x code (details unverified) |
| diffusers | Python | Apache-2.0 | 0.43.0, 2026-11-12 | Very active | Still 0.x; APIs move often |
| ComfyUI | Python app + HTTP API | GPL-3.0 (unverified) | v0.46.0, 2026-11-18 | Very active | Already in use; drive its JSON graph API from any language |
| ONNX Runtime | C/C++; Python and others | MIT | onnxruntime 1.32.0, 2026-11-13; onnxruntime-node 1.31.1, 2026-10-26 | Very active | Stable API. CUDA and cuDNN must match the wheel |
| ort | Rust | MIT or Apache-2.0 | 2.0.0-rc.15, 2026-10-19; wraps ORT 1.31 | Active; no stable 2.0 | API shifts between rcs. Pin the exact rc |
| candle | Rust (Hugging Face) | MIT or Apache-2.0 | 0.11.1, 2026-10-31 | Active | Inference and HF model ports; set `CUDA_COMPUTE_CAP` |
| rten | Rust, pure ONNX | not checked | 0.28.0 | Active | Not assessed for agents |
| burn | Rust | MIT or Apache-2.0 | 0.22.1, 2026-10-20; 0.23 pre-releases | Active, churns | Agents write the pre-0.22 API |
| tch | Rust over libtorch | MIT/Apache-2.0 | 0.27.0, 2026-11-10 | Active | Each release pins one libtorch; fragile setup |
| llama.cpp | C/C++ | MIT | v1.0.0, 2026-11-13 | Very active | 1.0 removed 35 deprecated `llama.h` functions. Run `llama-server` |
| llama-cpp-python | Python | MIT | 0.3.38, 2026-11-23 | Active | Easier to call `llama-server` over HTTP |
| llama-cpp-2 | Rust | MIT or Apache-2.0 | 0.1.161, 2026-11-03 | Active | Tracks upstream closely, no semver; churns |
| opencv crate | Rust | MIT; OpenCV Apache-2.0 | 0.102.0, 2026-11-08 | Active | Awkward generated types; agents struggle |
| gocv | Go | Apache-2.0 | v0.43.0, 2026-01-05 | Active | Go has little else for ML |
| image crate | Rust | MIT or Apache-2.0 | 0.25.10, 2026-03-10 | Very active, 264M downloads | Easy. Already used by ggengine |
| Pillow | Python | MIT-CMU | 13.0.0, 2026-10-16 | Very active | Best known; 13.0 is a new major |
| libvips / pyvips | C; Python | LGPL-2.1 (unverified) / MIT | 8.18.7, 2026-09-26 / 3.2.0, 2026-08-29 | Active | Low memory on big scans; less known than Pillow |
| sharp | TS | Apache-2.0 | 0.35.5, 2026-09-27 | Active | Good libvips addon |
| @huggingface/transformers | TS | Apache-2.0 | 4.3.2, 2026-10-27 | Active | Inference only |

**CUDA on the RTX 5070 Ti is settled for PyTorch.** Stable PyTorch supports sm_120 since 2.7 with cu128 wheels. The CUDA tag in the wheel name decides it. The usual failure is a cu126 wheel pulled in by a dependency. candle and tch on sm_120 are unverified for this card.

**Rust ML is good for inference and weak for research.** Export to ONNX and run it with `ort`; that path reuses Python's models. burn is the only full Rust training framework, and its 0.22 rewrite shows how fast it changes.

**ComfyUI is a service, not a library.** The language that drives it hardly matters, but its custom nodes must be Python.

**Pick.** Python for anything that trains, fine-tunes or chains diffusion models. ComfyUI's API for the existing image graphs. Rust with `ort` for a fixed inference step in a long-lived tool, and `image` for pixel work. Avoid the `opencv` crate and burn unless there is a specific need.

## Game engines: keep the Rust server and three.js client

| Engine | Language | License | Latest version, date | Health | Agent notes |
|---|---|---|---|---|---|
| Bevy | Rust, ECS | MIT or Apache-2.0 | 0.20.1, 2026-10-28; 0.20.0 on 2026-10-08 | Very active; 227 contributors on 0.20 | Breaks every release; agents write old versions |
| Fyrox | Rust, with editor | MIT | 1.0.1, 2026-03-28 | Small team | 1.0 shipped 2026-03-24 with a stable-API promise; little training data |
| macroquad | Rust | MIT or Apache-2.0 | 0.4.16, 2026-07-30 | Steady | Simple; agents handle it well; 2D-focused |
| wgpu | Rust | MIT or Apache-2.0 | 30.0.2, 2026-11-12 | Very active, 54M downloads | A breaking major about every quarter |
| Godot 4 | C++; GDScript, C#, GDExtension | MIT | 4.7.2, 2026-08-18; 4.8 in development | Very active | Good GDScript, with Godot 3 syntax mixed in. C# cannot export to the web in 4.7 |
| godot (gdext) | Rust | MPL-2.0 | 0.5.6, 2026-11-22 | Active | Pre-1.0; API moves |
| raylib | C; `raylib` crate | Zlib | 6.2, 2026-10-15; crate 6.0.0, 2026-06-10 | Active | Small, stable, well known |
| SDL3 | C; `sdl3` crate | Zlib; crate MIT | 3.4.20, 2026-11-03; crate 0.22.1, 2026-11-09 | Very active | Windows, input, audio; not an engine |

**ggengine costs less than "custom engine" suggests.** It has five crates, about 10,300 lines of Rust and 71 commits. The server owns game state with tokio, axum WebSockets, `h3o` hex cells and a planet texture baker. three.js on Vite draws in `clients/web-shell`. Colony and globe-civ depend on it. That is plain server Rust, which agents write well.

**Bevy would cost an upgrade every quarter.** 0.20 moved shaders to WESL, changed BSN scene syntax and observers, and deprecated Button/Interaction. It pays off only for a native real-time 3D client. Using `bevy_ecs` alone is possible (unverified as a fit) but brings the same pace.

**Pick.** Keep the Rust server and the TypeScript three.js client. If a native client is ever needed, try Godot 4 with GDScript talking to the Rust server over WebSockets, before Bevy. Use macroquad for small Rust prototypes.

## IPC and RPC: JSON over stdio or a Unix socket

| Option | Languages | License | Latest version, date | Health | Agent notes |
|---|---|---|---|---|---|
| NDJSON / JSON-RPC 2.0 over stdio | any | spec | JSON-RPC 2.0, frozen since 2010 | Frozen | Best fit. MCP's stdio transport is this, with logs on stderr only |
| MCP | any | MIT SDKs | spec 2026-07-28; TS SDK 1.32.2, 2026-10-23; Go SDK v1.8.0, 2026-09-14 | Very active | Agents write the removed initialize handshake |
| jsonrpsee | Rust | MIT/Apache | 0.26.2, 2026-11-18 | Active | Pre-1.0; churns |
| jsonrpcserver | Python | MIT | 5.2.0, 2026-11-06 | Active | Hand-rolling is often easier |
| Unix domain sockets | any | OS | n/a | Core | Agents handle `asyncio.start_unix_server` and tokio `UnixListener` well |
| gRPC | many | Apache-2.0 / MIT | grpcio 1.85.4, 2026-11-24; grpc-go v1.85.0, 2026-10-27; tonic 0.14.9, 2026-10-29 | Very active | Heavy toolchain; tonic build code moved into new crates (unverified) |
| Connect RPC | Go, TS, Rust | Apache-2.0 | Go v1.21.1; `@connectrpc/connect` 2.3.0; Rust `connectrpc` 0.9.1 | Active | No Python server yet (unverified) |
| protobuf | many | Apache / BSD | prost 0.14.6; `@bufbuild/protobuf` 2.17.0 | Active | Fine with buf |
| Cap'n Proto | C++, Rust | MIT | C++ v1.5.0, 2026-07-09; Rust 0.28.2, 2026-11-22 | Steady | Little training data; poor Python support |
| zbus (D-Bus) | Rust | MIT | 6.5.0, 2026-11-20; 6.0.0 on 2026-10-16 | Very active | All training code is zbus 4 or 5 |
| dbus-fast | Python | MIT | 5.2.0, 2026-10-02 | Active | asyncio; replaces dbus-next |
| dbus-next | Python / JS | MIT | Py 0.2.3, 2021; JS 0.10.2, 2021 | Dead | Agents still suggest it |
| python-sdbus | Python | LGPL-2.1+ | 0.14.3, 2026-08-20 | Active | Binds sd-bus |
| godbus | Go | BSD-2 | v5.2.4, 2026-10-13 | Active | Fine |
| ZeroMQ | many | BSD / MIT+MPL / MIT | pyzmq 27.3.0; zeromq.js 6.8.0; Rust zeromq 0.7.0 | Active; Rust crate pre-1.0 | More than one machine needs |
| msgpack | many | Apache / ISC | Py 1.2.4; rmp-serde 1.3.1; JS 3.1.3 | Stable | Only if JSON shows up in profiling |
| msgspec | Python | BSD-3 | 0.22.0, 2026-09-29 | One maintainer | Fast typed JSON and msgpack |

**Sharing one schema across languages: pick one source of truth and generate the rest.**

| Tool | Direction | License | Latest version, date | Notes |
|---|---|---|---|---|
| FastAPI OpenAPI → openapi-typescript | Python → TS | MIT | 7.13.0, 2026-02-11 | Types only, plus `openapi-fetch`; simplest |
| @hey-api/openapi-ts | OpenAPI → TS client | MIT | 0.99.0, 2026-06-22 | Pre-1.0; churns between minors |
| orval | OpenAPI → TS + TanStack Query hooks | MIT | 8.49.0, 2026-11-22 | Generates React Query hooks |
| datamodel-code-generator | JSON Schema / OpenAPI → Pydantic | MIT | 0.101.0, 2026-11-24 | When the schema lives outside Python |
| json-schema-to-typescript | JSON Schema → TS | MIT | 16.0.0, 2026-08-28 | Pairs with Pydantic `model_json_schema()` |
| schemars | Rust → JSON Schema | MIT | 1.2.3, 2026-10-12 | Agents emit the 0.8 API (unverified) |
| ts-rs | Rust → TS | MIT | 12.0.1, 2026-01-31 | Derive-based; simple |
| specta | Rust → TS | MIT | 1.0.5 stable; 2.0.0-rc.28, 2026-11-05 | Long 2.0 RC used by Tauri |
| typeshare | Rust → TS, Kotlin, Swift, Go | MIT/Apache | 1.0.5, 2026-01-02 | Slow; a CLI, not a derive |

For Python to TS, go from Pydantic models to FastAPI's OpenAPI to openapi-typescript or orval. Regenerate with a `just` recipe and diff in CI. For Rust to TS, use ts-rs. For Python and Rust without HTTP, write JSON Schema from Pydantic, generate the other side with datamodel-code-generator or typify (unverified), and test both against a golden JSON file.

**Pick.** NDJSON or JSON-RPC 2.0 over stdio for parent and child processes; expose it as an MCP server with a pinned SDK if an agent calls it. HTTP+JSON or JSON-RPC on a Unix socket, started by a systemd user socket unit, for long-running daemons. D-Bus only for notifications, portals and logind, with dbus-fast in Python and zbus 6 in Rust. Skip gRPC, Cap'n Proto and ZeroMQ on one machine.

## Packaging and distribution: uv, cargo and PKGBUILDs

| Tool | Language | License | Latest version, date | Health | Notes |
|---|---|---|---|---|---|
| uv / `uv tool install` | Python | MIT/Apache | 0.13.9, 2026-11-17; 0.11.26 installed here | Very active | One env per tool, shim in `~/.local/bin`. Flags change between 0.x minors. Astral agreed to join OpenAI on 2026-03-19; closing unconfirmed |
| Python | Python | PSF | 3.15.2, 2026-10-25; 3.15.0 on 2026-10-09 | Core | The runtime uv installs |
| PyInstaller | Python | GPL-2.0+ with bootloader exception | 6.22.3, 2026-09-12 | Active | Large onefile builds unpack to `/tmp`; glibc-bound |
| Nuitka | Python | AGPL-3.0 with an exception for created binaries, since 2.8 (2025-11-15) | 4.3.5, 2026-11-08 | Very active | Compiles to C; slow builds |
| PyApp | Rust wrapper for Python | MIT/Apache (unverified) | v0.31.0, 2026-10-27 (GitHub) | Active again | Installs through uv on first run; PyPI shim stale at 4.16.1 (2024) |
| pex | Python | Apache-2.0 | 2.107.1, 2026-11-06 | Active | Zipapp; needs system Python |
| cargo install | Rust | — | Rust 1.100.0, 2026-11-12 | Core | Honours the packaged lockfile by default since 1.100; `--locked` is now a no-op |
| dist (cargo-dist) | Rust | MIT/Apache | 0.34.0, 2026-11-02 | Mostly fixes | Overkill for private tools |
| bun build --compile | TS | MIT | Bun 1.4.5, 2026-11-19 | Very active | One binary, about 60–100 MB (unverified). Anthropic owns Bun; 1.4 (2026-08-20) is written in Rust |
| deno compile | TS | MIT | Deno 2.9.8, 2026-10-21 | Active | Permission flags baked in |
| Node SEA `--build-sea` | TS | MIT | since Node 25.5; Node 26.13.1 LTS, 2026-11-10 | Docs still say experimental | Older postject recipes are obsolete |
| Go static binary | Go | — | Go 1.27.4, 2026-11-10 | Core | `CGO_ENABLED=0 go build` |
| AppImage | any | MIT | appimagetool 1.9.1, 2025-12-04, plus continuous builds | Slow | Needs FUSE; poor for CLIs |
| Flatpak | any | LGPL-2.1+ | 1.18.4 stable, 1.19.2 dev, 2026-09-28 | Active | Sandboxed GUIs; awkward for dev tools |
| Arch PKGBUILD | any | — | — | — | Best for system-wide installs on all four Arch machines |

**PKGBUILD conventions, from memory because the Arch wiki blocked fetches (unverified).** Rust: `cargo fetch --locked --target "$(rustc -vV | sed -n 's/host: //p')"` in `prepare()`, then `cargo build --frozen --release` and `cargo test --frozen`, with `RUSTUP_TOOLCHAIN=stable` and `CARGO_TARGET_DIR=target`. Python: `python -m build --wheel --no-isolation`, then `python -m installer --destdir="$pkgdir" dist/*.whl`, with makedepends `python-build`, `python-installer` and the backend such as `python-hatchling`. Use `-git` packages for your own repos, run `namcap`, and never put a network-fetching `uv sync` in `build()`. 3,338 AUR packages list `rust` as a make dependency.

**Pick.** Python tools: `uv tool install --editable` on each machine, and run systemd user units through the uv shim. Rust tools: `cargo install --path .`, plus a local PKGBUILD for anything in `/usr` or run by root. One binary for a machine without uv: PyApp before PyInstaller; Bun compile for TS. Skip AppImage and Flatpak unless the tool is a GUI for others.

## Licenses to watch

- **AGPL-3.0:** PyMuPDF (or commercial), the Rust `mupdf` crate, Go `go-fitz`, EbookLib. AGPL reaches network-served use. Use pypdfium2 or pdfium-render instead when code may be shared or served.
- **AGPL-3.0 with an exception for created binaries:** Nuitka, since 2.8 on 2025-11-15. Binaries you build are covered by the exception.
- **GPL:** poppler (GPL-2.0/3.0; fine as a CLI, linking unverified), the Rust `epub` crate (GPL-3.0-or-later), PyQt6 (GPL-3.0-only; PySide6 is LGPL), ComfyUI (GPL-3.0, unverified). Earlier Marker releases were GPL-3.0 (unverified).
- **Slint:** GPL-3, a royalty-free license, or commercial. The royalty-free license covers proprietary desktop, mobile and web apps with attribution, but not embedded systems.
- **Model weights:** Surya and Marker code is Apache-2.0, but the weights use a modified AI Pubs OpenRAIL-M license. They are free for research, personal use and organizations under $5M in funding or revenue. The owner's use fits; a client deployment for a larger organization would not.
- **MinerU:** "MinerU Open Source License", Apache-2.0 plus extra conditions. Read LICENSE.md first.
- **Per-model licenses:** Docling's models, Qwen3-VL and olmOCR-2 each carry their own. olmOCR-2's base model and weight license are not stated in its README.
- **LGPL:** Qt, PySide6, GTK, python-sdbus, libvips (unverified). Link dynamically.

## Breaking releases agents won't know about

| Release | Date | What changed |
|---|---|---|
| Typer 0.29 | 0.29.0 on 2026-11-09 | Pydantic `>=2.5.3` required; `click_type` removed; validation and help output changed. 0.26 vendored Click |
| zbus 6 | 6.0.0 on 2026-10-16 | Blocking API removed; zvariant moved into `zbus::wire`; `Value` renamed `Variant` |
| MCP spec 2026-07-28 | 2026-07-28 | `initialize`/`initialized` exchange and `Mcp-Session-Id` header retired; version and capabilities go in `_meta` on each request; optional `server/discover` |
| Bevy 0.20 | 0.20.0 on 2026-10-08, 0.20.1 on 2026-10-28 | Shaders moved to WESL; BSN scene syntax and observers changed; Button/Interaction deprecated |
| burn 0.22 | 0.22.1 on 2026-10-20 | Backend generic removed: `Tensor<B, D>` became `Tensor<D>`; Candle backend dropped |
| transformers 5 | 2026 | Major break from 4.x; scope not read (unverified) |
| llama.cpp 1.0 | 2026-11-13 | 35 deprecated functions removed from `llama.h` |
| Bubble Tea v2 | v2.0.0 on 2026-02-24 | New import path; `View()` returns `tea.View`; key messages split |
| Wails v3 | v3.0.0 on 2026-10-26 | GTK4 and WebKitGTK 6.0; multiple windows, tray, menus, generated bindings |
| Ink 8 | 2026-10-03 | Needs React 19.3+ and Node 22+; generic stream types; unknown control sequences dropped from `useInput` |
| Next.js 16 | 2026 | Turbopack default; `middleware` renamed `proxy`; sync `cookies()` and `params` removed; `use cache` added |
| SvelteKit 3 | 3.0 on 2026-10-01 | `svelte.config.js` and `$app/stores` removed; needs Vite 8 and Node 22 |
| Solid 2 | stable 2026-11-16 | `createResource`, `batch` and `startTransition` removed |
| htmx 4 | 2026-08-28 | Uses `fetch()`; attribute inheritance explicit; `latest` stays 2.x until early 2027 |
| TypeScript 7 | 2026-07-08; 7.0.2 on npm | Native Go compiler; `strict` on by default; no programmatic API, expected in 7.1 (7.1.0-beta on 2026-10-20) |
| Vite 8 | 2026-03-12 | Rolldown replaced esbuild and Rollup; `esbuild` and `rollupOptions` pass through a shim |
| commander 15 | May 2026 | ESM-only; Node 22.12; `--no-*` defaults changed |
| FastAPI 0.126–0.128 | Dec 2025 | Pydantic v1 support dropped |
| Ratatui 0.30 | 0.30.0 on 2025-12-26 | Crate split; `Alignment` renamed; `Block::title` and `Title` removed |
| egui 0.36 and 0.37 | 0.37.0 on 2026-10-15 | `Ui::id` became `Ui::scope_id`; `WidgetType` became `accesskit::Role`; `AsId` removed; 0.36 removed `Modifiers` from `RawInput` |
| cyclopts 5 | 2026 | Python 3.10 and fuzzy command names dropped; a subcommand wins clashing option names |
| Others | 2025–2026 | OpenCV 5 (C API removed), Pillow 13, Avalonia 12, Slint 1.19 editions, Echo v5, MinerU 4.1 `/v1/tasks`, `ort` release candidates |

**Agents write the old API unless the repo says otherwise, and docs in the repo close most of the gap.** RustEvo² measured 56.1% success on APIs from before the cutoff against 32.5% after, and RAG added 13.5 points. GitChameleon 2.0's best models scored 48–51% on version-specific Python problems. In Vercel's Next.js 16 eval, an agent scored 53% with no docs and 100% with an 8 KB AGENTS.md index.

**Advice.** Pin exact or minor versions in the manifest. Keep the migration guide or docs.rs page for the pinned version in the repo. List version-specific idioms in CLAUDE.md or AGENTS.md. Let the test gate catch the rest.

## Stale or dormant

- **GUI and TUI:** Textual, last release 8.2.8 on 2026-06-30. iced 0.14.0, 2025-12-07. gpui crate 0.2.2, 2025-10-22. crossterm 0.29.0, 2025-04-05, slow but not dead.
- **OCR and documents:** pytesseract 0.3.13, 2024-08-16. EasyOCR 1.7.2, 2024-09-24. leptess 0.14.0, 2023-02-21. gosseract v2.4.1, 2023-09-06. epubjs 0.3.93, 2022-02-16.
- **IPC and HTTP:** dbus-next, Python 0.2.3 and JS 0.10.2, both 2021. httpx 0.28.1, 2024-12-06; check before depending on it.
- **Tooling:** ShellSpec 0.28.1, 2021-01-11, last commit 2024-09-12; prefer bats-core v1.14.0 (2026-07-21). PyApp's PyPI shim 4.16.1, 2024, while its GitHub releases are active. cobra v1.10.2, December 2025, slow by design.

## Not verified

- Qt tray and AT-SPI on Hyprland; PySide6 install size; GTK 4 having no tray API; bare-letter default bindings in Textual widgets and Bubbles.
- How agents handle fyne, ocrmypdf, pdfplumber and rten: their rows say "Not assessed for agents".
- Electron and Bun binary sizes; Dear ImGui's release year; notcurses maintenance pace; star and contributor counts, because the GitHub API rate-limited the survey.
- From memory: Axum 0.8 `async_trait` changes, clap 3 to 4 attributes, Express 5 routing, TanStack v4 to v5 renames, yargs 18 ESM-only, schemars 1.0 changes, tonic crate moves, and the Arch packaging commands.
- Licenses of PyApp, ComfyUI, libvips, Leptonica, poppler linking, early Marker releases, olmOCR-2 weights, ocrs and rten.
- The scope of the transformers 5 and OpenCV 5 breaks; candle and tch on sm_120; Connect RPC's Python server; typify; `bevy_ecs` alone.
- FastAPI dropping Python 3.10 in 0.162.6 rests on a secondary source. cobra v1.10.2's date: one check read 2025-12-03, another 2025-12-04.

## Sources

Registries, queried 2026-11-24: https://pypi.org/pypi/NAME/json, https://crates.io/api/v1/crates/NAME, https://registry.npmjs.org/NAME, https://proxy.golang.org/MODULE/@latest, https://go.dev/dl/?mode=json, NuGet, Maven Central, archlinux.org package search, GitHub release feeds, https://www.python.org/api/v2/downloads/release/, https://static.rust-lang.org/dist/channel-rust-stable.toml.

**Desktop GUI and terminal UI**
- https://www.qt.io/blog/qt-6.12-released ; https://wiki.qt.io/Qt_6.12_Release ; https://wiki.archlinux.org/title/HiDPI ; https://wails.io/blog/wails-v3-released/ ; https://slint.dev/blog/slint-1.19-released ; https://github.com/emilk/egui/blob/main/CHANGELOG.md
- https://github.com/iced-rs/iced/blob/master/CHANGELOG.md ; https://github.com/cosmic-utils/enroll/issues/247 ; https://dioxuslabs.com/blog/release-070/ ; https://alphasignal.ai/news/zed-breaks-gpui-out-of-its-editor-monorepo-into-a-standalone-rust-package ; https://docs.rs/crate/gpui-component/latest
- https://avaloniaui.net/blog/release-12-1 ; https://github.com/AvaloniaUI/Avalonia/issues/22696 ; https://github.com/Vyxs/compose-desktop-starter ; https://www.omgubuntu.co.uk/2026/05/flutter-desktop-canonical-maintained ; https://medium.com/@flutter-app/flutter-desktop-is-getting-real-multi-window-support-heres-what-you-need-to-know-d8936ac8d98b
- https://github.com/tauri-apps/tauri/issues/10702 ; https://github.com/tauri-apps/wry/issues/1727 ; https://github.com/RongleCat/grok-app/issues/539 ; https://github.com/nashsu/llm_wiki/issues/457 ; https://zihad.com.bd/posts/fix-blurry-electron-apps-wayland-fractional-scaling/ ; https://github.com/ocornut/imgui/releases
- https://ratatui.rs/highlights/v030/ ; https://textual.textualize.io/blog/2025/05/07/the-future-of-textualize/ ; https://github.com/Textualize/textual/commits/main ; https://github.com/charmbracelet/bubbletea/releases/tag/v2.0.0 ; https://github.com/vadimdemedes/ink/releases/tag/v8.0.0 ; https://github.com/anomalyco/opentui ; https://github.com/ArthurSonzogni/FTXUI/releases

**Web apps and CLIs**
- https://fastapi.tiangolo.com/release-notes/ ; https://github.com/fastapi/fastapi/pull/14609 ; https://pocketlantern.dev/briefs/fastapi-python39-drop-upgrade-after-0-129-2026 ; https://litestar.dev/blog/v3-announcement/ ; https://github.com/tokio-rs/axum/milestone/8
- https://www.codewithseb.com/blog/react-19-2-release-guide-activity-useeffectevent-ssr-batching-and-more-explained ; https://vite.dev/blog/announcing-vite8 ; https://medium.com/@ahmadfiazjan/vite-8-swapped-your-bundler-three-config-keys-that-break-silently-46ebf2b7b99f
- https://pockit.tools/blog/nextjs-16-migration-guide-turbopack-proxy-cache-components/ ; https://versions.dev/modernize/nextjs/upgrade-to-nextjs-16 ; https://github.com/sveltejs/kit/releases/tag/%40sveltejs/kit%403.0.0 ; https://www.solidjs.com/blog/solid-2-0-rc-the-big-reveal/ ; https://www.infoq.com/news/2026/05/solidjs-2-async/
- https://four.htmx.org/announcements/2026-08-28-htmx-4.0.0-is-released/ ; https://dev.to/morellodev/htmx-4-whats-new-what-breaks-why-its-not-latest-4bld ; https://devblogs.microsoft.com/typescript/announcing-typescript-7-0/ ; https://vercel.com/blog/agents-md-outperforms-skills-in-our-agent-evals
- https://typer.tiangolo.com/release-notes/ ; https://github.com/fastapi/typer/releases ; https://github.com/BrianPugh/cyclopts/releases/tag/v5.0.0 ; https://github.com/tj/commander.js/releases

**OCR, documents, image and ML**
- https://github.com/datalab-to/marker ; https://github.com/datalab-to/surya ; https://github.com/opendatalab/MinerU ; https://github.com/PaddlePaddle/PaddleOCR ; https://www.paddlepaddle.org.cn/documentation/docs/en/install/Tables_en.html ; https://github.com/PaddlePaddle/PaddleOCR/discussions/17314
- https://github.com/allenai/olmocr ; https://github.com/docling-project/docling ; https://github.com/qwenlm/qwen3-vl ; https://localaimaster.com/blog/qwen-3-vl-local-setup ; https://github.com/tesseract-ocr/tesseract/releases/tag/5.5.4 ; https://github.com/opencv/opencv/wiki/2026
- https://github.com/pytorch/pytorch/issues/164342 ; https://discuss.pytorch.org/t/pytorch-support-for-sm120/216099?page=4 ; https://github.com/pykeio/ort ; https://github.com/ggml-org/llama.cpp/releases/tag/v1.0.0 ; https://github.com/utilityai/llama-cpp-rs
- https://github.com/Tracel-AI/burn/releases ; https://blog.redlinesoft.net/posts/burn-rust-deep-learning-framework/ ; https://rust4ai.com/blog/candle-vs-burn-benchmark ; https://arxiv.org/abs/2503.16922 (RustEvo²) ; https://arxiv.org/abs/2507.12367 (GitChameleon 2.0)

**Game engines**
- https://bevy.org/news/bevy-0-20/ ; https://bevy.org/learn/migration-guides/0-19-to-0-20/ ; https://fyrox.rs/blog/post/fyrox-game-engine-1-0-0/ ; https://indietooling.com/posts/fyrox-vs-bevy-rust-engines
- https://docs.godotengine.org/en/4.7/tutorials/scripting/c_sharp/index.html ; https://docs.godotengine.org/en/latest/tutorials/export/exporting_for_web.html ; ggengine layout: local read of /mnt/work/projects/ggengine

**IPC, RPC and packaging**
- https://modelcontextprotocol.io/specification/2025-11-25/basic/transports ; https://blog.modelcontextprotocol.io/posts/2026-07-28/ ; https://github.com/z-galaxy/zbus/releases/tag/zbus-6.0.0 ; https://github.com/z-galaxy/zbus/pull/2056
- https://nuitka.net/posts/nuitka-release-28.html ; https://github.com/axodotdev/cargo-dist/releases ; https://astral.sh/blog/openai ; https://nodejs.org/api/single-executable-applications.html ; https://nodejs.org/en/blog/release/v25.5.0 ; https://joyeecheung.github.io/blog/2026/01/26/improving-single-executable-application-building-for-node-js/
- https://bun.com/1.4 ; https://bun.com/blog/bun-joins-anthropic ; https://wiki.archlinux.org/title/Rust_package_guidelines and https://wiki.archlinux.org/title/Python_package_guidelines (not fetched)
- Corrections from outside review, 2026-11-24: https://releases.rs/docs/1.100.0/ (cargo install lockfile) ; https://slint.dev/faqs and https://slint.dev/blog/making-slint-desktop-ready (Slint licenses) ; https://doc.qt.io/qt-6/qt-releases.html#long-term-support-releases and https://www.qt.io/development/open-source-lgpl-obligations (Qt LTS and LGPL) ; https://github.com/GreatV/oar-ocr/blob/main/docs/models.md (oar-ocr models) ; https://github.com/sirfz/tesserocr/blob/master/README.rst (tesserocr)
