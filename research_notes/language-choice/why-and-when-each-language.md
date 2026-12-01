# Why and when each language

Researched on 2026-11-24 by parallel research agents; versions checked against registries that day.

Pick the language whose libraries do the component's main work, then check start-up, distribution and who will maintain it. For this owner that gives:

- **Rust** is the default for new CLIs, terminal UIs, daemons, parsers, image code and the game engine: anything that must start instantly, run in parallel or ship as one binary.
- **Python** is for components whose main work sits in a Python-first library: OCR, PDF and document processing, PyTorch, data wrangling. It suits batch pipeline steps and personal tools installed with `uv tool install`.
- **TypeScript** is for components with a UI: web, the front end of an Electron or Tauri app, or a React-style terminal UI. It is also fine for small I/O glue next to the existing TypeScript front ends.
- **Go** is for network daemons, services and Bubble Tea terminal UIs with no C dependencies. It is a normal choice for a standalone network daemon that shares no types with the Rust engine. It adds a third toolchain beside Rust and Python and has no gate yet, so build the gate before the first Go component.
- **C++** is only for code that runs inside a C++ host, such as Quickshell or Qt/QML, or that needs a C++-only API.
- **C** is only for patching existing C code or writing a tiny C ABI shim.
- **Zig** the language is not for owner projects now. Its `zig cc` toolchain is still a good cross-compiler for C and C++.
- **Bash** is for short glue with no data model, state or retries. **POSIX sh** is only for targets without Bash: busybox, an initramfs or `/bin/sh` hooks.
- **C#** is for Linux desktop apps that need many standard controls, through GTK4 with Gir.Core or through Avalonia. It is also a strong pick for a typed HTTP or gRPC service that wants auth, OpenAPI and container publishing in one framework.
- **Java** is narrow but real. Pick it when a JVM-only library does the main work, such as PDFBox, Tika, Lucene or Kafka, or for a long-lived typed service. Do not pick it for CLIs, terminal UIs, OCR, ML or Hyprland desktop apps.
- **Kotlin** is for Android apps, for UI or a Kotlin-only data model shared with one through Kotlin Multiplatform, and for JVM services with Ktor or Spring. It is not limited to Android.
- **The rest are narrow tools or ruled out.** Lua is right wherever a host program embeds it, SQL through DuckDB suits corpus statistics, and GDScript only a native Godot client. The short list is in [Narrow tools and languages ruled out](#narrow-tools-and-languages-ruled-out); depth is in [other-languages.md](other-languages.md) and [jvm-and-dotnet-languages.md](jvm-and-dotnet-languages.md).

Agent benchmark evidence is summarized here in one or two lines per language. The full evidence is in [agent-difficulty.md](agent-difficulty.md), and evidence from industry use is in [industry-evidence.md](industry-evidence.md). Library detail per area is in [frameworks-and-libraries.md](frameworks-and-libraries.md); this note names only the libraries that decide the language. Android, iOS and microcontroller targets are in [mobile-and-embedded.md](mobile-and-embedded.md).

## Comparison table

Start-up times marked "here" were measured on omarchy-main on 2026-11-24. The rest come from published tests.

| Language | Pick it for | Avoid it for | Start-up | Distribution | Main cost |
|---|---|---|---|---|---|
| Rust | CLIs, TUIs, daemons, parsers, image code, game engine | ML training, non-Latin OCR, native-widget GUIs, throwaway scripts | 0.5 ms minimum, 0.9 ms mean here; 1–4 ms published | One binary, linked to glibc by default; fully static with a `musl` target, if its native dependencies allow | Slow incremental builds; churn in 0.x crates |
| Python | OCR, PDF, ML, data, batch pipeline steps | Hot loops, per-keystroke tools, single-binary shipping | 6.6 ms minimum and about 7–9 ms mean with site-packages, about 5–7 ms with `-I -S`, here; heavy imports add tens to hundreds of ms | `uv tool install`; no good single static binary | Slow pure-Python loops; packaging; runtime errors without a gate |
| TypeScript | Web and desktop UIs, Ink TUIs, I/O glue | OCR, ML, CPU-bound batch work, tools left alone for years | Bun binary 7 ms, Deno 20 ms, Node SEA 24 ms, on macOS | Bun binary 81 MB, Deno 105 MB, Node SEA 150 MB on Linux x64 | Unsound types; npm worm attacks; framework churn |
| Go | Daemons, network services, Bubble Tea TUIs | ML, OCR, GUIs, game loops | 0.9 ms minimum, 1.3 ms mean here | 2.35 MB static binary; trivial cross-compiling without cgo | A third toolchain; no sum types; cgo makes a static binary and cross-compiling harder |
| C++ | Quickshell, Qt/QML, C++-only APIs | New stand-alone tools, untrusted-input parsers | Native; loader plus static initializers, not measured | Build per distro and ABI; Qt updates force rebuilds | Memory safety is opt-in; agents make about twice as many runtime memory errors |
| C | Patching C projects, ABI shims | Anything new and larger than a shim | Native | Same as C++ | Manual strings and buffers; no owner gate |
| Zig | `zig cc` as a cross-compiler only | Agent-written code, long-lived code | Native | One-binary toolchain | Pre-1.0 breaking releases; project bans LLM contributions |
| Bash / POSIX sh | Short glue, hooks and wrappers that run commands in order | JSON, untrusted file names, retries, anything that grows | bash 1.2 ms, dash 0.78 ms, busybox sh 0.45 ms here | Nothing to install | Quoting, unreliable `set -e`, no data structures |
| C# | Linux desktop apps with many standard controls; typed HTTP and gRPC services | CLIs that Rust or Python already cover; OCR, ML, PDF generation | About 7 ms for a Native AOT hello world, published | AOT console about 1.06 MB; Avalonia AOT app 15–44 MB; AOT service container 11.60 MB compressed | Avalonia's native Wayland is experimental; AOT needs care; a major release every November |
| Java | JVM-only libraries such as PDFBox, Tika, Lucene, Kafka; long-lived typed services | CLIs, TUIs, OCR, ML, Hyprland desktop apps, pixel loops | 11.6 ms minimum, 17.4 ms mean with default CDS, here; 13–14 ms with an AOT cache and 29 ms with CDS off in earlier spot checks | Fat JAR plus a JDK; jlink runtime 56 MB for `java.base`; or a Native Image binary | JVM memory; heavy builds; framework magic; mainline JDK toolkits run through XWayland; java-gi, still a release candidate, is the native Wayland route |
| Kotlin | Code shared with Android; JVM services with Ktor or Spring | Often-run CLIs, OCR, ML, Linux-only UIs | About 0.5–2 s for a JVM tool, one issue's estimate (unverified) | JVM bundle about 120–180 MB, one issue's estimate (unverified); Kotlin/Native binaries much smaller | Gradle; JVM size; Compose Desktop runs under XWayland |

The Rust, Python, Go and Java start-up cells quote the round-robin runs in [performance-evidence.md](performance-evidence.md). The other cells marked "here" come from earlier spot checks, run as single loops under different load; the round-robin runs supersede them, and the gap is unexplained beyond load and caching. Native binaries all start in under about 1 ms, so do not choose among them on start-up.

## Rust

Rust is the default for new compiled components here. Current stable is Rust 1.100.0, released 2026-11-12, and Arch `extra/rust` is 1.100.0-1.

**Good at**

- **Speed near C.** In the Pereira et al. study, Rust used 1.03x the energy and 1.04x the time of C. C++ took 1.56x the time and Java 1.89x; the time figures come from a 2024 critique's reproduction. The critique says the study ranks languages, not programs, and oversimplifies.
- **Memory and thread safety in safe code.** Android reports about 1 potential memory-safety vulnerability per 5 million lines of Rust, against about 1,000 per million lines of C/C++. Google calls this a 1000x reduction, though those two figures divide to about 5,000x. Its medium and large Rust changes are rolled back about 4x less often, spend 25% less time in review and need about 20% fewer revisions. The one near-miss was in `unsafe` Rust: CVE-2025-48530 in CrabbyAVIF.
- **Real parallelism.** `rayon` 1.12.0 makes data-parallel loops safe, and the compiler rejects data races. That suits per-page OCR and image batches, though no measured speedup for these workloads was found (unverified).
- **One binary to ship.** A `*-musl` target gives a fully static Linux binary. `cargo-zigbuild` cross-compiles and can pin the minimum glibc, for example `--target x86_64-unknown-linux-gnu.2.17`, but cannot make a static glibc build. A default Rust build links glibc and libgcc_s dynamically, and C libraries it links decide whether the binary travels alone. `cargo-dist` 0.34.0, released 2026-11-02, builds release archives and installers.
- **Stable language.** Editions let old crates compile next to new ones; edition 2024 has been stable since 1.85.0 on 2025-02-20. Cargo's MSRV-aware resolver has been stable since 1.84.0, but projects must opt in.
- **Developers like it.** It was Stack Overflow's most admired language again in 2026, at 67.4% of 14,099 respondents, down from 72% in 2025. Use rose from 14.8% to 18%.

**Costs**

- **Slow builds, especially incremental ones.** The 2025 compiler performance survey had over 3,700 responses. Slow rebuilds after a small change were "by far the most common complaint", and 55% wait more than 10 s. About 45% of people who stopped using Rust gave compile times as a reason. About 33% of editor users call the wait for inline errors a big blocker, and over 35% say rust-analyzer and Cargo blocking each other is a big problem.
- **Build speed-ups exist but are underused.** LLD has been the default linker on x86_64 Linux since 1.90.0, on 2025-09-18. Fewer dependencies and features, split crates, `debug = "line-tables-only"` (2–30% faster) and a separate rust-analyzer target directory also help. About 42% of survey respondents had tried none of these.
- **Disk use.** The `target/` directory gets large, and each parallel agent worktree builds its own copy. A shared `CARGO_TARGET_DIR` or sccache may help (unverified for this setup).
- **The 2025 State of Rust survey** had 7,156 responses, published 2026-03-02. Its top worries were too little industry use, at 42.1%, and growing language complexity, at 41.6%, down from 45.2%.
- **Async is hard.** In tokio's default multi-threaded runtime, spawned futures must be `Send + 'static`, and that bound spreads through generic code. `select!` cancellation is a classic trap, and tokio is in practice the only runtime (opinion sources).
- **Pre-1.0 crates break often.** ratatui went from 0.23 to 0.30 between 2023-08 and 2025-12 and is now 0.30.2. egui is 0.37, bevy 0.20.1, candle 0.11 and burn 0.22. wgpu is at major version 30, and ort 2.0 is still release candidate 15.
- **New crates need new compilers.** bevy 0.20.1 needs Rust 1.97.1; egui/eframe 0.37, slint 1.19 and burn 0.22 need 1.95. Arch's rolling Rust hides this; a pinned toolchain will not. Rare small breaks also happen, such as 1.100.0 changing never-type fallback in older editions.

**Libraries that decide it.** Strong: clap 4.6.9 for CLIs, ratatui 0.30.2 for terminal UIs, winnow and nom for parsing, axum 0.8.9 on tokio for servers, image and fast_image_resize for pixels, polars for dataframes, wgpu and bevy for games.

Weak areas are three. In OCR, ocrs 0.14.0 is an "early preview" for Latin script only; `oar-ocr` runs PaddleOCR models, including an Eastern Slavic one, and has a Rust interface for PaddleOCR-VL, but no Rust pipeline has been tested on hard pages. The Tesseract bindings are stale (leptess 0.14.0 dates from 2023-02-21). In ML training, burn exists but the models and tools are in Python. For native desktop GUIs, areweguiyet.com still warns that a mature, fully Rust GUI will likely disappoint.

Watch licences: the `mupdf` crate is AGPL-3.0. Slint is GPL-3.0, royalty-free with attribution for desktop, mobile and web apps, or commercial; the royalty-free license does not cover embedded use.

**Agents.** Claw-SWE-Bench found Rust the best language for 7 of 11 current models; GPT 5.5 scored 93.0 on Rust against 78.0 on Python. Agents still invent crates: 22.23% of crate recommendations named crates that do not exist, so check every `Cargo.toml` change against crates.io.

**Choose it when**

- The component is a CLI, daemon or terminal UI that runs often, so start-up and a single binary matter.
- It parses or transforms text, files or images, and must be fast or run in parallel.
- It must handle untrusted input, such as book files, without memory-safety bugs.
- It is long-lived, and you want the compiler to keep agent refactors safe for years.
- It is part of the game engine or must share types with it.
- It wraps a fast core for Python through PyO3 and maturin while Python keeps the orchestration.

**Avoid it when**

- The core work is ML training, model experiments, OCR quality tuning or non-Latin OCR. Use Python and call Rust only for hot spots.
- It is a throwaway script or one-off data job, where build time costs more than run time.
- It needs a polished native desktop GUI with accessibility and platform widgets quickly.
- It needs heavy async with shared mutable state and you do not want to fight `Send + 'static` bounds.
- The key crate is pre-1.0, churns often and no one will feed the agent current docs.
- The only good library is AGPL or GPL and that licence does not fit.

## Python

Python wins whenever the component's main work happens inside a Python-first library. Python 3.15.0 was released 2026-10-09 and the latest is 3.15.2, released 2026-10-25. This machine has system Python 3.14.8 and 3.15.2 through mise or uv.

**Good at**

- **Libraries no other language matches.** PyTorch, transformers, Docling, Surya, PaddleOCR and OCRmyPDF are Python first. Native code does the heavy work, so speed is fine where it matters.
- **A fast check loop.** There is no compile step. By Astral's own numbers, ty checks home-assistant in 2.19 s against mypy's 45.66 s, and rechecks after a PyTorch edit in 4.7 ms against pyright's 386 ms.
- **Modern tooling.** uv manages interpreters, lockfiles and tool installs. The latest uv is 0.13.9, released 2026-11-17; 0.11.26 is installed here.
- **Memory safety** at the language level. Crashes come from C extensions.
- **Wide use.** In the 2025 Stack Overflow survey, 57.9% of respondents used Python, up from 51% in 2024, ranking it 4th; these figures come from a secondary summary.

**Costs**

- **Slow single-thread code.** Pure-Python loops are often said to be 10–100x slower than Rust (unverified). The JIT does not change that. In 3.14 it made code about 7% slower over 12 benchmarks in one blog test. In 3.15 it gains about 7–8% geometric mean on x86-64 Linux but stays experimental and off by default, behind `PYTHON_JIT=1`. Independent results range from about 3% to about 20%. One blog citing LWN says the JIT may leave CPython main after 3.15 (unverified).
- **Limited CPU parallelism in one process.** The default build runs one thread of bytecode at a time. The free-threaded 3.14t build is officially supported but optional under PEP 779, Final on 2025-06-16. PEP 779 allows at most 15% single-thread slowdown and targets 20% extra memory; it measured about 10% slowdown and 15–20% more memory. The newer Python 3.14 free-threading guide puts the single-thread cost at about 1% on macOS ARM64 to 8% on x86-64 Linux on pyperformance, depending on workload and hardware, and a C extension that does not declare support turns the GIL back on. Blogs report about 4x on 4 threads for CPU-bound work.
- **Thin free-threaded wheel coverage.** An audit of the top 500 PyPI packages on 2026-10-20 found 108 with compiled wheels; 73 of those install on 3.14t, and only 14 declare a thread-safety level. numpy has supported free-threading since 2.1 and torch since 2.6. Treat it as usable for a contained component you test yourself.
- **Concurrency trade-offs.** asyncio suits I/O fan-out but makes every caller async (opinion). multiprocessing gives real CPU parallelism but pays pickling and memory costs. Most pipelines here are batch, so a process pool or one GPU worker is usually enough.
- **Start-up.** Measured here: `python3 -c pass` took 14–19 ms with site-packages loaded, and `python3 -I -S`, which skips them, took 7–9 ms. A recheck on 2026-11-24, as a mean of 30 runs of Python 3.14.8, gave 14.2 ms and 7.0 ms, and 51.6 ms for `python3 -c "import asyncio"`. These were single loops under different load; the round-robin runs in [performance-evidence.md](performance-evidence.md) supersede them: 6.6 ms minimum and 9.2 ms mean with site-packages, 5.0 ms minimum and 7.4 ms mean with `-I -S`, and 8.7 ms in a separate mean of 30. The 14 ms figure is retired, and the gap is unexplained beyond load and caching. Importing argparse, json and pathlib took 16 ms, `import rich.console` 35 ms and `import asyncio` 40 ms. Heavy imports are the real cost: one data CLI fell from 850 ms to 120 ms by not importing pandas and numpy up front. Python 3.15 adds the `lazy import` keyword under PEP 810, which claims 50–70% start-up cuts.
- **No good single binary.** `uv tool install` is the clean path on the owner's machines. PyInstaller 6.22.3, released 2026-09-12 under GPLv2+ with a bootloader exception, starts a onedir hello world in about 0.03 s and pandas in 0.21 s. Its onefile mode unpacks to a temp directory on every launch; one benchmark measured 32–36 s per launch for onefile pandas builds from both PyInstaller and Nuitka. Nuitka moved to AGPLv3 in release 2.8 on 2025-11-15, "granting an exception for created binaries". PyOxidizer is stale, last released 0.24.0 on 2022-12-30. shiv 1.0.8 and pex 2.107.1 still need Python on the target.
- **Arch breakage.** Each minor Python bump breaks AUR and system-pip installs until they are rebuilt. uv-managed Python avoids this with python-build-standalone builds for 3.11–3.16, but those have portability quirks, and their static OpenSSL waits on Astral's rebuilds.
- **Runtime errors without a gate.** Khan et al. studied 400 bugs in 210 Python projects and found mypy could have prevented 15% of corrective defects, or 11% of all defects. Tests must catch the rest.
- **Dependency drift.** pandas is at 3.x, numpy 2.x and pydantic 2, torch releases often, and ty is still 0.0.x. Pin with `uv.lock` and budget upgrade work at each Python minor release.
- **Tooling ownership.** On 2026-03-19 Astral announced an agreement to join OpenAI, covering uv, ruff and ty; no source confirms the deal has closed. All three are MIT or Apache, so they can be forked.

**Libraries that decide it.** torch 2.15.0, transformers 5.24.0, docling 2.152.0, surya-ocr 0.24.0, paddleocr 3.7.0, ocrmypdf 17.14.2, opencv-python 5.1.0.95, polars 2.1.0 and duckdb 2.0.1. Watch licences: PyMuPDF is AGPL-3.0 or commercial, and PyQt6 is GPL-3.0-only where PySide6 is LGPL-3.0.

**Agents.** In April 2025, Python had the highest resolve rate of the 8 languages on Multi-SWE-bench: 52.2% for Claude 3.7 Sonnet at best, against at most 23.4% for any other language, across agent setups. That lead has closed for 2026 models: on Claw-SWE-Bench, GPT 5.5 scored 78.0 on Python against 93.0 on Rust, and Claude Opus 4.7 82.0 against 88.4. Claw-SWE is one harness, OpenClaw, on 42–50 tasks per language, and its Python tasks differ from Multi-SWE-bench's, so the two do not measure the same closing. See [agent-difficulty.md](agent-difficulty.md). Code that runs is not always right, so keep the strict ruff, basedpyright and pytest gate.

**Choose it when**

- The core work calls PyTorch, transformers, Docling, Surya, PaddleOCR, OCRmyPDF, OpenCV, Pillow, polars or duckdb. Glue around them belongs in the same language.
- It is a batch pipeline step where start-up and single-thread speed do not matter because the GPU or C code does the work.
- It is a personal CLI installed with `uv tool install`, with light imports or `lazy import` on 3.15.
- It is an internal web or API service with FastAPI or Django, or a Textual terminal UI over a Python core, if slow maintenance is acceptable.
- It replaces a shell script that has started parsing data, keeping state or retrying; use `uv run --script` with inline dependencies.

**Avoid it when**

- It runs in a hot loop, a real-time frame budget or the engine core.
- It must ship as one small binary to others, or start in under about 10 ms on every call, such as prompts, per-keystroke hooks or status-bar widgets.
- It needs CPU parallelism in one process and depends on C extensions without free-threaded wheels.
- It is a long-lived desktop app that needs polished packaging (opinion).
- It must survive years untouched on Arch system Python. If Python is still right, use uv-managed Python and a lockfile.

## TypeScript

TypeScript is the language for UIs. Its UI libraries are the best of any language, and the owner already runs TypeScript/React front ends over Python APIs. Two 2026 changes cut its old costs: a much faster type checker and small-enough single binaries from Bun.

**Good at**

- **UI libraries.** React 19.3.1, Next.js 16.4.6, Vite 8.3.8 and the browser ecosystem. Desktop apps reuse them through Electron 45.4.1 or a Tauri 2.12 webview with a Rust back end.
- **One language across the stack.** The same types can cover the UI, a small server and shared schemas such as Zod 4.6.7.
- **Fast type checking.** TypeScript 7.0, a port to Go, shipped on 2026-07-08; npm `latest` is 7.0.2. Microsoft reports 8–12x faster full builds: the VS Code repo went from 125.7 s to 10.6 s, and time to first editor error fell from about 17.5 s to under 1.3 s. `strict` is now on by default.
- **Even faster checking in Bun.** `bun check`, added in Bun 1.4.3 on 2026-10-10, is a port of typescript-go. Bun's own benchmarks put it 3–6.4x faster than tsc 7.0.2, and it passes all 51,210 conformance tests. It only checks: no JS output and no language server.
- **Running .ts directly.** Node's type stripping is stable since v24.12.0, and Bun and Deno run TypeScript directly. Node's stripping does no type check, ignores tsconfig path aliases and refuses .ts inside dependencies.
- **Usable start-up for compiled CLIs.** One October 2026 test of the same small CLI on Apple Silicon measured Bun at 7 ms, falling from 6.8 to 5.7 ms with `--bytecode`, Deno at 20 ms and Node SEA at 24 ms. This was not checked on Linux.
- **Lots of training data.** GitHub's Octoverse 2025 reports TypeScript became the most-used language in August 2025, with about 2.64 million monthly contributors, up 66.6% year on year.

**Runtimes.** Node is the safe default. Node 26.13.1 is LTS, Active LTS since 2026-10-28, with 24 and 22 also in LTS. Node moves to annual majors from v27.

Bun 1.4.5, released 2026-11-19, is the best target for single binaries. Anthropic announced it acquired Bun on 2025-12-02, and Bun stays MIT. Bun 1.4.0 shipped on 2026-08-20 rewritten from Zig to Rust. Deno 2.9.8 has `deno compile` and a permission sandbox, not checked here.

Opinion: on this machine use Bun for compiled CLIs and Node LTS for servers and Electron.

**Costs**

- **The type system is unsound by design**, as the handbook says, for example through parameter bivariance. `any`, `as` casts and untyped JSON at boundaries add more holes. Accept outside data as `unknown`, validate it with a schema such as Zod, and pass typed values inward. `noUncheckedIndexedAccess` sits outside `strict` (unverified for TypeScript 7).
- **No real CPU parallelism by default.** One event loop per process; CPU work needs `worker_threads` or child processes with message passing (not rechecked). That is a poor fit for image or OCR pipelines.
- **The worst supply-chain record of any mainstream ecosystem in 2026.** The TanStack worm on 2026-05-11 compromised 42 `@tanstack/*` packages, then over 200 across npm and PyPI, and shipped with valid signed provenance through a hijacked release workflow. The node-gyp/Miasma waves in June 2026 hit 57 packages. ChainDrop on 2026-08-04 hit at least 444 packages and 1,381–2,212 versions in under four hours, starting from the keyv maintainer's account, with a second stage that runs under Bun.
- **Partial defences.** npm 12, released 2026-07-08, turns dependency install scripts off by default and adds an `approve-scripts` allowlist. `min-release-age`, added in npm 11.10.0, is off by default. Payloads that run at import time get past the script block. pnpm has blocked scripts by default since v10, and Bun has a release-age gate.
- **Framework churn.** TypeScript 7 made `baseUrl`, `moduleResolution: node`, ES5 targets and AMD/UMD hard errors. Ink 8 needs React 19.3 or later and Node 22 or later.
- **No compiler API in TypeScript 7.** typescript-eslint, webpack loaders and the Vue, Svelte, Astro, MDX and Angular template checkers stay on `@typescript/typescript6`. Version 7.1 is expected to bring a new API; its beta shipped 2026-10-20. Expect two compilers in some repos during 2026–27.
- **ESM edges.** `require(esm)` is stable since Node 25.4.0 and backported to 22.12+ and 24.15+, but fails on top-level await and on cycles. New code should be ESM-only.
- **Large binaries and apps.** A compiled CLI on Linux x64 is 81 MB with Bun, 105 MB with Deno and 150 MB with Node SEA, which is still "Stability 1.1 – Active development". Blog comparisons put Electron bundles at about 80–200 MB with 120–400 MB idle memory, and Tauri at about 2–15 MB, with WebKitGTK rendering quirks on Linux.
- **A cautionary case.** In June 2025 OpenAI announced it was moving Codex CLI from TypeScript and Node to Rust, citing the Node 22+ install as "frustrating or a blocker", native sandbox bindings, memory use and an extension protocol. Claude Code stayed on TypeScript, React and Ink, shipped as a Bun-compiled binary according to one analyst's reading of the binary.

**Libraries that decide it.** For: React, Next.js, Vite, Electron, Tauri's front end, Ink 8.0.0 and pdfjs-dist 6.5.438 for showing PDFs. Against: OCR and ML. tesseract.js 7.0.0 is a WASM port; onnxruntime-node 1.31.1 and transformers.js 4.3.2 run exported models but cannot train them. The EPUB library epubjs has not released since 2022-02-16. Use TypeScript to show OCR or ML results, not to produce them.

**Agents.** A PLDI 2025 study of 2B–34B models found 94% of compile errors in generated TypeScript were failed type checks, so `tsc --strict` catches most compile-time breakage. Vercel's Next.js 16 eval scored 53% with no docs and 100% with an 8 KB docs index in AGENTS.md, so pin versions and index docs for post-cutoff frameworks.

**Choose it when**

- The component is a web UI or the UI of a desktop app.
- It extends or shares types with the existing TypeScript/React front ends.
- It is an interactive terminal UI where Ink's or OpenTUI's React model fits and a Bun binary is acceptable.
- It is I/O glue: a small server, webhook, file watcher or MCP server.

**Avoid it when**

- The work is OCR, image processing, ML or numerics. Use Python or Rust.
- The work is CPU-bound and parallel, such as batch book processing or engine code. Use Rust.
- The tool must run unattended for years with few updates.
- A small binary matters; Rust or Go give a few MB.
- It needs a stable compiler API today; wait for TypeScript 7.1.
- If you do choose it, set `min-release-age`, keep install scripts off, commit lockfiles and keep dependencies few.

## Go

Go is a strong language for daemons, network services and terminal UIs, but here it competes with Rust, which already has the owner's engine, gate and tooling. Go 1.27 was released 2026-08-19, and the latest point release is go1.27.4 on 2026-11-10. Go 1.27.3 is installed here through mise.

**Good at**

- **Small static binaries that start fast.** Here a go1.27.3 hello world built to a 2.35 MB static ELF. Twenty runs took 22 ms in total, about 1.1 ms each; the later round-robin runs gave 0.9 ms minimum and 1.3 ms mean. A cold build that also compiled the needed standard library took 1.5 s.
- **Easy cross-compiling.** Without cgo, set `GOOS` and `GOARCH` and build.
- **Built-in concurrency.** Goroutines and channels make daemons, watchers and worker pools simple. The `-race` detector and, since 1.27, a generally available `goroutineleak` profile help find concurrency bugs.
- **Fast compiles and one standard toolchain.** `gofmt`, `go vet`, `go test`, native fuzzing, `govulncheck` and, since 1.26, `go fix` modernizers ship with the language. Google's Go team calls its compile speed "orders of magnitude faster than Java, C#, or Rust", which is marketing, not a benchmark.
- **Long-term stability.** The Go 1 promise says programs "will continue to compile and run correctly, unchanged". Since 1.21, behaviour changes are gated by GODEBUG settings tied to the `go` line in `go.mod`. Russ Cox wrote: "There will not be a Go 2 that breaks Go 1 programs".
- **Falling runtime costs.** The Green Tea garbage collector became the default in 1.26, cutting GC overhead 10–40% for GC-heavy programs; cgo call overhead fell about 30% in the same release.
- **A fit for porting tree-walking code.** Microsoft ported the TypeScript compiler to Go, not Rust, because idiomatic Go "strongly resembles" the existing code, a GC is acceptable and Go makes walking a tree up and down over polymorphic nodes easy (typescript-go discussion 411).

**Costs**

- **A third language for the owner.** Each Go component adds a toolchain, idioms and a dependency ecosystem to review beside Rust and Python. For a solo developer this is the largest cost (opinion).
- **A weaker type system than Rust's.** Go has no sum types and no exhaustive match. Nil pointers and nil maps panic at run time, and the compiler does not force error checks (not rechecked).
- **Data races compile.** The memory model says races on interfaces, maps, slices and strings "can in turn lead to arbitrary memory corruption". The race detector finds only races that happen during a test run.
- **cgo removes most of the distribution story.** cgo is off by default when cross-compiling and needs a C cross-compiler. A cgo binary usually links to system C libraries, so it is no longer one portable file. Static cgo linking is possible, and Go's own tests exercise it, but it needs static C libraries and care. Any Go component that needs OpenCV, Tesseract, MuPDF or a GPU library pays this.
- **GC pauses** are fine for tools and services but wrong for a frame-timed game loop (opinion).
- **Weak GUI and ML.** Fyne v2.8.2 uses cgo and OpenGL; Wails v3.1.0 is a webview needing WebKitGTK 6; Gio has a small widget set. There is no PyTorch, no Hugging Face stack and no mature tensor library.

**Libraries that decide it.** For: Bubble Tea v2.1.2, released 2026-11-18, with Lip Gloss v2.1.1 and Bubbles v2.2.2; cobra v1.10.2; grpc-go v1.85.0; `encoding/json/v2` in 1.27; anthropic-sdk-go v2.14.0 and the MCP go-sdk v1.8.0. Against: gosseract v2.4.1 has not released since 2023-09-06, go-fitz wraps MuPDF under AGPL-3.0, and gocv v0.43.0 binds OpenCV through cgo.

**Agents.** Claw-SWE-Bench found "Go is the worst language for all 11 models without exception", at 33.3–64.3%; GPT 5.5 scored 61.9% on Go against 93.0% on Rust, on about 42 Go tasks from a few repositories. Claims that Go is the best agent language rest on opinion, such as one blogger's unmeasured "95% of the time".

**Choose it when**

- It is a long-running daemon, proxy or gRPC/HTTP service with no C dependencies.
- It is an app-style terminal UI, where Bubble Tea v2 and Lip Gloss are a more complete stack than ratatui (opinion).
- It is mostly I/O and concurrency glue: watchers, queues, pollers, fan-out workers.
- An existing Go ecosystem does the heavy lifting, such as the MCP Go SDK, container APIs or Charm tools.

**Avoid it when**

- It needs ML, OCR, PDF rendering or image processing.
- It is a desktop GUI app, or part of the game engine.
- Rust already covers the same niche in the owner's stack (opinion).
- Correctness depends on making invalid states unrepresentable with sum types.
- It is a quick script or data munging job; Python is shorter.

## C++

Pick C++ only when the code must live inside a C++ host or needs an API that exists only in C++. A library being written in C or C++ is not, by itself, a reason: Tesseract, Leptonica, ONNX Runtime and llama.cpp all expose C APIs that Rust and Python already bind.

**Good at**

- **Host frameworks.** Qt 6 and QML are C++, and Quickshell is a C++/Qt/QML shell, so patches to it are C++. Qt 6.12 LTS was released 2026-09-30 with a 5-year LTS promise, and 6.12.1 shipped 2026-11-23; immediate access to extended LTS patches is for commercial customers; Qt 6.8 LTS runs until 8 Oct 2029, and Qt 6.11.3 shipped 2026-10-26.
- **Direct library access.** OpenCV, Tesseract, ONNX Runtime, llama.cpp and most game engines are C++ or C, so no binding layer or binding lag is involved.
- **Native performance.** No runtime and no GC. In practice C++, Rust and Zig run at about the same speed (opinion).
- **Mature tooling for the owner's gate.** clang-format, clang-tidy, ctest, ASan, UBSan, TSan and hardened standard library modes are free and mature.
- **Very stable code over time.** Code keeps compiling across compiler versions; the long-term cost is in build files and keeping undefined behaviour out.

**Costs**

- **Memory safety is opt-in and partial.** C++26 adds a hardened standard library (P3471) and contracts (P2900). Safety profiles were left out, and SG23 continues them with C++29 as the target.
- **C++26 is not final.** The ISO DIS ballot concluded on 22 Oct 2026 and failed. WG21 paper P4433R0, dated 23 Oct, was written before its authors knew the result and gives no percentage. Later secondary accounts give 12 of 20 P-members in favour, 60% against the two-thirds needed, and 9 of 22 votes negative, about 41% against a 25% cap, mostly over contracts. ISO does not publish the breakdown, so the tally is medium confidence. Technical fixes were finished on 21 Nov 2026, and a new ballot is pending.
- **Hardening is available today.** In libc++, set `_LIBCPP_HARDENING_MODE=_LIBCPP_HARDENING_MODE_FAST`, which is off by default. In libstdc++, use `-D_GLIBCXX_ASSERTIONS`, or `-fhardened` on GCC 14+, which also sets `_FORTIFY_SOURCE=3`, PIE and RELRO. Google reports about 0.3% overhead and more than 1000 bugs found. Sanitizers still catch only paths that tests run.
- **Government direction.** CISA and FBI guidance calls it dangerous for an existing memory-unsafe product to lack a published memory-safety roadmap by 1 Jan 2026. It is non-binding, targets critical-infrastructure vendors and exempts products whose support ends before 2030. For a solo desktop developer it signals direction, not a requirement (opinion).
- **No single package manager.** CMake is the de facto build system; 4.2.0 shipped 2025-11-20, and Wikipedia lists 4.5.0 on 2026-11-12 (unverified). vcpkg's latest tag is 2026.10.16, and Conan is at 2.26 or later. On Arch, pacman packages plus CMake `find_package` usually work best for desktop code (opinion).
- **Per-distro builds.** libstdc++ and Qt version coupling is real. On Arch a Qt update can force a rebuild, which is why `/mnt/work/projects/quickshell-arch/` exists.

**Libraries that decide it.** Qt and QML, where patching Qt or Quickshell means C++. OpenCV 5.1, released 2026-11-06, needs C++17 and removed its old C API in 5.0, so its full class surface is C++-only, though Python's cv2 is first-class.

Libraries with C APIs do not decide it. Tesseract 5.5.4, released 2026-10-28, has `capi.h`. ONNX Runtime has a C API wrapped by Rust `ort` 2.0.0-rc.15, which should be pinned exactly. llama.cpp has `llama.h`, wrapped by Rust `llama-cpp-2` 0.1.161 of 2026-11-03, which does not follow semver.

Tesseract 5.5.3 and 5.5.4 fixed 19 security advisories in total, a reminder that C++ parsers keep having memory bugs.

**Agents.** A study of 8,918 C++ programs on 851 tasks found code from Gemma 3 27B, Llama 3.3 70B and Qwen 2.5 Coder 32B about twice as likely as human code to trigger a confirmed ASan or UBSan violation, while static analysis rated both equally safe. The gate should include an ASan and UBSan build; the size of the gap for frontier agents is unverified.

**Choose it when**

- You are patching or extending Quickshell, a Qt/QML app or another existing C++ codebase.
- The component runs inside a C++ process, such as a Qt plugin, a QML type or a C++ engine module.
- The useful API is C++-only and no maintained binding covers it.
- You need control of a C++ library's lifetime and threading that a binding hides, such as a custom ONNX Runtime execution provider (unverified example).

**Avoid it when**

- The only reason is that the library is C or C++ and it has a C API with maintained Rust or Python bindings.
- It is a new stand-alone CLI, pipeline stage or service that parses untrusted input such as book files, images or OCR output.
- It is new game-engine code; the engine is Rust.
- An agent would write it largely unsupervised and you cannot afford a sanitizer CI job.

## C

C is the universal way for languages to call each other, and little else here. It has the most stable ABI, small toolchains and fast builds, and the language changes little.

Its costs are all of C++'s memory-safety exposure with fewer abstractions, so strings and buffers are manual. Its standard library is thin, and builds and dependencies work as in C++. GCC 15, released April 2025, changed the default dialect from `-std=gnu17` to `-std=gnu23`, which broke code using `bool` as a typedef or `()` for an unspecified parameter list; one packager saw about 4% of packages break. Pin `-std=` explicitly. The owner has no C gate, because the `writing-cpp` skill excludes pure C.

The libraries are ones you call, not write around: Leptonica, the llama.cpp/ggml core, and the C APIs of Tesseract and ONNX Runtime. Agents writing C copy buffers without size checks (CWE-120) even more often than in C++.

- **Choose it when** you patch an existing C project upstream, such as Leptonica, or need a tiny `extern "C"` shim or a plugin interface a host expects in C.
- **Avoid it when** the code is new and larger than a shim. Use Rust for safety, or C++ inside a C++ host.

## Zig

Do not write owner components in Zig now, but do use its toolchain. The current stable release is 0.17.1, from 2026-11-02, and master is 0.18.0-dev.

**Good at**

- **`zig cc` and `zig c++` as a cross-compiler.** One binary bundles Clang, LLVM, libc headers, musl and glibc stubs, and cross-compiles C and C++ with no sysroot setup. Zig 0.17 ships LLVM 22.1.8, musl 1.2.5 and glibc 2.44. Uber reportedly uses it for hermetic C/C++ cross-compiling (secondary source only).
- **A credible "better C"** that calls C directly, makes allocation explicit, uses `comptime` in place of templates and has safety-checked build modes (opinion). Ghostty and TigerBeetle are written in it, and TigerBeetle and Synadia pledged $512K to the Zig Software Foundation.

**Costs**

- **A breaking release every time.** 0.15 in 2025 replaced all std.io readers and writers, forcing a rewrite of code that touched them. 0.16 in April 2026 added the `std.Io` interface with async I/O, removed `@Type` and moved package storage into `zig-pkg/`. 0.17, on 2 Oct 2026, split the build runner so 0.16 `build.zig` files fail to compile, removed `@cImport` in favour of an external translate-c package, and changed `@bitCast` semantics, some of it silently. ZLS, the language server, did not work with 0.17.0 at release. No 1.0 date is set.
- **No upstream help for agent users.** Zig's code of conduct bans LLM-made code, prose, editing, bug finding and even discussion of LLM use across its Codeberg organization, #zig on Libera and its Zulip.
- **Its best-known program left.** Bun ported 535,496 lines of Zig to about 780,000 lines of Rust, using a pre-release Claude model running about 50 workflows plus Claude Code Security for review. The port merged in 11 days, 3 to 14 May 2026; its landed diff was +1,009,272 lines because it counted rewrites along the way. It shipped as Bun 1.4.0 on 2026-08-20 and fixed 128 long-standing bugs, including memory leaks. Andrew Kelley disputes that Zig was the cause.
- **Not memory-safe.** Use-after-free is not prevented; ReleaseSafe adds bounds and overflow checks (unverified detail). The ecosystem is small, so you wrap C libraries anyway.

**Agents.** Three breaking releases in 14 months mean models trained before mid-2026 write the wrong I/O API, the wrong `build.zig` shape and `@cImport`, which no longer compile. No measured study was found.

- **Choose it when** you need to cross-compile existing C or C++, for example to static musl binaries, without managing sysroots. Set `zig cc` as `CC` and `CXX`; no Zig code is needed.
- **Avoid it when** agents will write most of the code, the code must be kept for years without upgrade work, or memory safety is the goal.

## Bash and POSIX sh

Shell is right when the job is mostly running other programs in order and passing files, exit codes and short strings between them. Its costs grow with length: Google's style guide says to rewrite any script over 100 lines, or with non-trivial control flow, "now". No measured basis for the 100-line figure was found, so treat it as a prompt to look again. The real tests are structured data, state, retries, heavy branching and deleting files; a 30-line stateful script can already warrant Python.

**Good at**

- **Glue and orchestration.** Pipes, redirects, `exec`, traps, `&` and `wait` are built in. Google: "If you're mostly calling other utilities and are doing relatively little data manipulation, shell is an acceptable choice."
- **Start-up.** Mean of 50 runs of an empty program here: busybox sh 0.45 ms, dash 0.78 ms, bash 5.3.20 1.2 ms, `just --version` 1.1 ms, `python3 -I -S` 8.8 ms, `python3` 3.14.8 18.7 ms and a cached `uv run --script` file 29 ms. This matters for git hooks, agent hooks run on every tool call, status-bar polling and keybinds, not for anything run once a minute.
- **Nothing to install.** Bash is on every Arch machine; `sh` is everywhere, including busybox rescue shells and initramfs.
- **Ops fit.** systemd units, pkexec wrappers and hooks take a command line, and a script is the thinnest one.
- **POSIX caught up a little.** POSIX.1-2024, Issue 8, published 14 June 2024, added `set -o pipefail`, `$'...'` quoting, `;&` and `read -d`. dash 0.5.13.4 and busybox 1.36.1 here both accept `set -o pipefail`.

**Costs**

- **Quoting and word splitting.** Every unquoted `$var` is split and globbed. In a study of about 1.3 million GitHub Bash scripts, quoting and word-splitting were the most common ShellCheck reports. Only about 20% of scripts were free of such problems, about 50% in the top 1,000 repos, and problems grew with script size (r = 0.38). Quoting caused 9 of 57 hand-checked bugs.
- **Unreliable error handling.** `set -e` is skipped inside `if` and `while` tests, `&&` and `||` lists, after `!`, and in functions called as conditions. `local v=$(cmd)` hides the failure, command substitution drops `-e` unless `inherit_errexit` is set (Bash 4.4+), `((i++))` with i=0 aborts the script, and `pipefail` plus a `grep` with no match kills it. Opinion: use `set -euo pipefail` as a safety net and still check important commands explicitly.
- **No data structures.** Bash has only indexed and associative arrays, which cannot nest or be returned and do not exist in POSIX sh. JSON means calling `jq`.
- **Awkward testing and portability.** Tests run through subprocesses with commands stubbed on PATH. GNU and BSD/busybox flags differ for `sed -i`, `date`, `readlink -f` and `grep -P`. Loops that fork per item are slow; Google: "If performance matters, use something other than shell."

**Tools.** ShellCheck v0.11.0, released 2025-08-04, is still the latest; use `-s sh` for POSIX files. shfmt v3.14.1 and bats-core v1.14.0 are current; ShellSpec 0.28.1 from 2021 is nearly dormant but tests many shells. `just` 1.59.0 organizes entry points but its recipes still run in sh or bash. nushell 0.117.0 has structured data but is pre-1.0 and changes syntax between releases.

**Agents.** In BashCoder-R1's 179 multi-line tasks, Claude Sonnet 4.5 passed 91.1% of functional tests, yet 40.0% of its scripts triggered robustness warnings. Claude Code issues #10077, #75859 and #88462 record `rm -rf` deleting home directories through quoting and state mistakes that ShellCheck cannot see, so put `"${var:?}"` on every path passed to `rm` and inspect script contents before running them.

**Choose it when**

- The task is mostly running commands in sequence: wrappers, hooks, systemd `ExecStart`, pkexec shims or launcher binds.
- It stays short, with linear control flow and no state.
- Start-up matters: per-keystroke, per-tool-call or polling scripts.
- It must run where nothing else exists. Use POSIX sh and test it in dash and busybox.

**Avoid it, or rewrite, when**

- Input or output is JSON, CSV, nested config or anything with a schema.
- You need retries, timeouts with clean-up, concurrency limits or structured logging.
- File names may contain spaces or newlines and the script deletes or moves things.
- It parses structured data, keeps state, retries, gains nested conditionals or starts emulating data structures, or grows past about 100 lines.
- You add `|| true` and `set +e` islands, or the second quoting bug appears.

Rewrite into Python with `uv run --script` and inline dependencies by default; it costs about 20–30 ms of start-up. Use Go or Rust for a long-lived tool or daemon that needs a static binary. Google links a "Deshell Playbook" for the migration.

## C#

C# earns a place for two jobs. The first is Linux desktop apps with many standard controls, such as data grids, forms and editors, where Rust GUI toolkits are thin. The second is a typed HTTP or gRPC service that wants one framework with everything built in. .NET 10 is the LTS line, at 10.0.15 from 2026-11-10 with support until 2028-11-14. .NET 11 shipped the same day as STS, and .NET 8 and 9 reached end of life that day.

**Good at**

- **Two real Linux GUI routes.** Gir.Core 0.8.0 provides generated GTK4 and libadwaita bindings for GNOME 50, meaning GTK 4.22 and libadwaita 1.9, and is native on Wayland because GTK is. Pinta, the owner's image editor, is built on it. Avalonia 12.2.0, MIT, published 2026-11-23, is a cross-platform XAML toolkit drawn with Skia; it adds .NET 11 support and a Fluent2 theme.
- **Small fast binaries with Native AOT.** A .NET 10 console hello world is about 1.06 MB and starts in about 7 ms; Microsoft's own .NET 8 figure was 1.84 MB stripped on Linux x64.
- **A mature, funded runtime** with a stable LTS line.
- **Batteries-included services.** ASP.NET Core ships minimal APIs, gRPC, SignalR, auth, rate limiting, output caching, health checks and OpenAPI 3.2 in the box, and `dotnet publish` builds container images without a Dockerfile. Grpc.AspNetCore 2.85.0, Apache-2.0, is fully supported under Native AOT. In TechEmpower Round 23, the last round before the project was archived on 2026-03-24, the bare `aspnetcore` entry ranked 35th in Fortunes at 741,878 responses per second, 55.9% of the top. That puts it among the fastest mainstream frameworks, behind the top Rust and C++ entries.
- **Small service containers.** The official dotnet-docker sample API on `noble-chiseled` is 52.81 MB framework-dependent, 21.86 MB self-contained and trimmed, and 11.60 MB with Native AOT, all compressed.
- **A new release with union types.** .NET 11 and C# 15 shipped on 2026-11-10. C# 15 adds union types with exhaustive `switch`, `closed` classes, extension indexers and labeled `break` and `continue`. System.CommandLine 3.0.0 shipped the same day and is stable.

**Costs**

- **Avalonia's Wayland support is experimental.** It arrived in 12.1 on 2026-07-08, is opt-in through the `Avalonia.Wayland` package and `UseWayland()`, and X11 through XWayland stays the default. Mouse, touch, keyboard, clipboard and drag-and-drop work; tray support is not mentioned, and v2rayN calls the tray a risk on Wayland.
- **Size.** An Avalonia app with Native AOT is about 15–44 MB because Skia, HarfBuzz and Avalonia's native libraries are bundled; one app was 18 MB compressed and 44 MB unpacked. Without AOT, a self-contained build is about 95 MB or more.
- **AOT needs care.** Reflection breaks trimming, so compiled bindings and source-generated System.Text.Json are needed, and the default ViewLocator needs rewriting.
- **Install size on Arch.** `dotnet-sdk` 10.0.13 in [extra] installs at 358 MiB and `dotnet-runtime` at 74 MiB; the runtime is already installed, probably for Pinta. A new C# 15 project needs the .NET 11 SDK, which Arch's [extra] did not carry on 2026-11-24.
- **AOT services lose part of ASP.NET Core.** gRPC, health checks, JWT auth and rate limiting work; minimal APIs and SignalR work in part; MVC, Blazor Server and OData do not. Every JSON body type needs the System.Text.Json source generator.
- **Churn after model cut-offs.** .NET ships a major release every November. A model trained in mid-2026 knows .NET 10 but not C# 15 unions, System.CommandLine 3.0 or Microsoft Agent Framework, which replaced Semantic Kernel. Pin the target framework and give the agent the release notes.
- **Thin OCR, ML and PDF libraries.** The Tesseract wrappers lag, and QuestPDF is source-available, not open source. Python stays better for those pipelines.

**Agents.** On AutoCodeBench's small tasks, Claude Opus 4 scored 74.9 on C# in reasoning mode. On SWE-Sharp-Bench's 150 repository tasks the best score was 47.3%, by OpenHands with GPT-5, because C# fixes average 10.0 hunks and 131 lines against 2.4 hunks and 14 lines in Python.

**F# is not recommended for agent-written code.** F# 11 shipped with .NET 11, and FSharp.Core 11.0.101 is MIT. On Longtail-SWE (Nov 2026), Opus 5.5 scored 66.7 on F#, its weakest of 13 languages, on 13–16 tasks; no benchmark gives a small-task score for current models. The community is small, and source files must be listed in compile order in the `.fsproj`. C# 15's union types remove one of F#'s main advantages. Detail is in [jvm-and-dotnet-languages.md](jvm-and-dotnet-languages.md).

- **Choose it when** a Linux desktop app needs many standard controls. Prefer GTK4 through Gir.Core when Wayland must be native today, and Avalonia when cross-platform matters and XWayland is acceptable.
- **Choose it when** a typed service needs auth, OpenAPI, gRPC or SignalR in one framework. Here it beats TypeScript on throughput and types, and beats Rust on time to build.
- **Choose it when** the component extends .NET code already in use, such as Pinta plugins or a Godot desktop game.
- **Avoid it when** the component is a CLI or pipeline tool that Rust or Python already covers. A Native AOT CLI starts in about 7 ms published, against under 1 ms for Rust here, but `dotnet run app.cs` scripts take about 130 ms cached and `dnx` about 500 ms.
- **Avoid it when** OCR, ML or PDF generation is the core work, or a game must run in the browser, since Godot C# has no web export.

## Java

Java is narrow but real for this owner. It wins when a JVM-only library does the main work, or for a typed service that should still compile in ten years. The earlier version of this note ruled Java out on desktop grounds alone, because the JDK is an X11 client on Hyprland. That was too narrow: desktop is one job among many, and Java is strong on several others. JDK 25 is the LTS, GA on 2025-09-16, and Temurin 25.0.4.1 is installed here through mise. JDK 27 went GA on 2026-09-15, and JDK 28 is due on 2027-03-09.

**Good at**

- **Library depth in four areas.** Documents: PDFBox 3.0.8 and Tika 4.2.0. Search: Lucene 10.6.0, the library under Elasticsearch, OpenSearch and Solr. Streaming: the Kafka 4.4.0 reference client, Flink and Spark. Enterprise backends: Spring Boot 4.2.0 of 2026-11-19 and Quarkus 4.0.0 of 2026-11-18.
- **A modern language.** Records, sealed interfaces and pattern matching in `switch` give sum types with exhaustive matching. Virtual threads scale blocking code without async colouring (from memory, unverified). Structured concurrency, JEP 543, is integrated as final for JDK 28.
- **Backward compatibility and a fixed cadence.** Old JARs usually run unchanged, and a feature release ships every six months by date.
- **Fast enough start-up for small programs.** Measured here with Temurin 25.0.4.1 as a mean of 20 runs, a hello world took 15 ms with the default CDS archive, 13–14 ms with a JDK 25 AOT cache of 9.0 MB, and 29 ms with CDS off. A framework app loads thousands of classes, so a hello world tells little about it.
- **Free JDKs and good Arch packaging.** OpenJDK is GPLv2 with Classpath Exception. Arch ships `jdk-openjdk` 27, `jdk25-openjdk`, Maven 3.10.0 and Gradle 9.8.1.

**Costs**

- **Desktop is still X11.** Mainline OpenJDK has no native Wayland toolkit; Project Wakefield's prototype lives in a branch with no target release. JetBrains' runtime uses its Wayland toolkit by default in IntelliJ 2026.1, but without fractional scaling. java-gi 1.0.0-RC3 gives GTK4 through the FFM API and needs JDK 25 or newer; it is the only native Wayland route.
- **Value classes are not here yet.** JEP 401 arrives as a first preview in JDK 28. Until it is final, arrays of small objects cost a pointer and a header each, so pixel and numeric loops are weaker than in Rust or C#.
- **Native binaries need extra work.** GraalVM Native Image builds one executable but needs reflection metadata and minute-long builds. Oracle reportedly moved Native Image out of its Java SE products in September 2025; that page blocked direct fetching, so this is not checked. The Leyden AOT cache is the long-term path inside OpenJDK but still needs a JVM.
- **Memory, build tools and framework magic.** A JVM service idles at tens to hundreds of MB (unverified). Each `mvn` call starts a fresh JVM. Spring wiring mistakes compile and then fail at start-up.
- **A sixth language** to review beside Rust, Python, TypeScript, C++ and Bash (opinion).

**Agents.** Agents write Java well. On Claw-SWE-Bench, GPT 5.5 and Claude Opus 4.7 both scored 86.0 on Java, and Java was the best language for 3 of 11 models against Rust's 7; the two tie for DeepSeek-V4 Pro at 79.1. Java was second to Rust on SWE-bench Multilingual at 23/43, or 53.49%, and ahead of JavaScript and TypeScript for 6 of 8 agents on SWE-PolyBench. The Stack v2 holds 154.28 million Java files against Python's 56.93 million.

Two hazards apply. Long Maven and JUnit stack traces filled the retry context in one Aider run, so keep test output short. Spring Boot 4, Quarkus 4.0 and Helidon's jump to version 27 all post-date most training data.

- **Choose it when** the job needs a JVM-only library such as Lucene, Tika, PDFBox, Kafka Streams or Flink; when a long-running typed service with many integrations fits Spring Boot or Quarkus; or when a document pipeline needs PDFBox and Tika in one process with threads and Python's speed is the problem.
- **Avoid it when** the component is a CLI, TUI or small daemon, where Rust wins on start-up and one-binary shipping. Avoid it for a Hyprland desktop app, for OCR, ML or quick data scripts, where Python has the examples, and for pixel or numeric hot loops.

Detail, including libraries, build tools and Native Image, is in [jvm-and-dotnet-languages.md](jvm-and-dotnet-languages.md).

## Kotlin

Kotlin is worth more than "Android only". It is the first-class Android language with Jetpack Compose. Kotlin Multiplatform is one of two routes to share code between the owner's Android phones and the desktop. The other is a Rust core exposed through UniFFI, which is preferred when the desktop side is Rust. On the JVM, pick Java when agents write most of the code, since its agent evidence is stronger; pick Kotlin when the code is shared with Android or brevity matters. Kotlin 2.4.21 and Compose Multiplatform 1.12.2 came out in October 2026, and Kotlin 2.5.0 is planned for December 2026.

**Good at**

- **Shared code across targets.** Kotlin Multiplatform is stable for Android, iOS, desktop JVM, server JVM and Kotlin/JS. Compose Multiplatform UI is stable on Android, iOS and desktop.
- **Services.** Ktor 3.6.1 and Spring Boot 4 both treat Kotlin as first-class; Spring Boot 4 sets Kotlin 2.2 as its minimum. Kotlin calls every Java library directly, so PDFBox, Tika and Lucene are all in reach.
- **Strong agent scores.** JetBrains' Kotlin Benchmark 1.0, July 2026, had Claude Code with Opus 4.7 resolve 90 of 105 tasks, 85.7%. Version 2.0, updated 2026-11-20, has 100 harder tasks, 30 of them from private repositories; Claude Code with Opus 5.5 high topped it at 75.3%. Both are vendor benchmarks. On the independent AutoCodeBench, Opus 4 in reasoning mode scored 72.5 on Kotlin against a 52.4 average, though those problems were machine-translated and not hand-checked.
- **Editor support outside IntelliJ.** An official Kotlin LSP went Alpha on 2026-05-28, which helps agents that use LSP diagnostics.

**Costs**

- **Gradle is required in practice.** Gradle builds are slow (opinion). Kotlin 2.4.20 tests Gradle only up to 9.7.0, so Arch's Gradle 9.8.1 is already ahead of the tested range; use the pinned wrapper.
- **JVM size and start-up.** Apps bundle a JVM at about 120–180 MB, and a JVM tool starts in about 0.5–2 s, both one GitHub issue's estimates (unverified). Kotlin/Native gives JVM-free binaries but has a thin Linux library choice.
- **Compose Desktop runs under XWayland.** It runs on AWT; forcing WLToolkit crashed on the first window with Compose 1.11.1 and Skiko 0.144.6.

- **Choose it when** the code is an Android app, UI or a Kotlin-only data model shared with one through Kotlin Multiplatform, or a new Ktor or Spring service. For shared logic such as sync or a protocol client, a Rust core exposed through UniFFI is preferred.
- **Avoid it when** the component is an often-run CLI, OCR or ML, or a Linux-only UI. Use Rust, Python, or TypeScript and GTK instead.

Scala 3 and Clojure are covered in [jvm-and-dotnet-languages.md](jvm-and-dotnet-languages.md).

## Narrow tools and languages ruled out

Each language below either wins one narrow job or is ruled out for this owner. Depth is in [other-languages.md](other-languages.md), [jvm-and-dotnet-languages.md](jvm-and-dotnet-languages.md) and [mobile-and-embedded.md](mobile-and-embedded.md).

**Narrow tools that win one job**

- **Lua: wherever a host program embeds it.** That covers Hyprland config since 0.55 moved it to Lua, Yazi plugins, Neovim, Pandoc filters and `mlua` hooks in Rust. Lua 5.5 was released 2025-12-22 and 5.5.1 is current; lua, luajit and luarocks are already installed. The `mlua` crate, 0.12 under MIT, embeds Lua 5.5, LuaJIT or Luau in Rust with async support. It is not a language for standalone tools. See [other-languages.md](other-languages.md).
- **SQL with DuckDB: corpus statistics.** DuckDB 2.0.1 runs from Python with no extra runtime, and SQL files plus a thin Python wrapper are shorter and easier for agents to check than the same work in pandas. See [other-languages.md](other-languages.md).
- **R: statistics Python lacks.** Use it for models such as lme4 mixed models or brms Bayesian models, and for ggplot2 figures, as an analysis script that reads files the Python pipeline wrote. See [other-languages.md](other-languages.md).
- **Elixir: a watch item for an always-on local dashboard.** Phoenix LiveView with Oban could fit a long-lived dashboard or job runner where the server holds state and the browser needs no JavaScript app. Do not pick it until there is a local gate, a measured reason and a packaging path that has been tried; the BEAM was not measured here. Elixir tops AutoCodeBench: Opus 4 scored 80.3 in reasoning mode and 82.3 without it, o4-mini 82.3, and 97.5% of tasks were solved by at least one model. Those problems were machine-translated and never hand-checked, and "Elixir is best for LLMs" comes from Elixir blogs, not the paper. See [other-languages.md](other-languages.md).
- **Babashka: fast glue past Bash's limit.** It runs Clojure as a native binary that starts in about 17–20 ms, with JSON, files and processes built in. Use it for a data-heavy glue script that has outgrown Bash when Python's imports would start too slowly. It is only in the AUR. See [jvm-and-dotnet-languages.md](jvm-and-dotnet-languages.md).
- **Julia: numeric kernels.** It beats Python and NumPy only for loop-heavy numeric kernels or differential-equation work that NumPy cannot vectorise, as a long-running batch job called from Python. It costs a second runtime and first-call compile delays. See [other-languages.md](other-languages.md).
- **GDScript: narrow, native Godot client only.** Use it only for a native Godot client that talks to the Rust server, if one is ever needed. It only makes sense inside Godot, which is 4.7.2 in Arch [extra], and the owner has their own Rust engine.
- **Odin: watch for game tools.** It is the only newer systems language with a case here, for standalone game tools, with JangaFX as a real commercial user. Its first stable release, "Odin 2027", is said to be planned for January 2027, but only a forum comment says so (unverified). Agents know it poorly. See [other-languages.md](other-languages.md).

**Ruled out**

- **Swift.** Swift 6.4.3, from 2026-11-20, runs on Linux with a static Linux SDK, and two one-person GTK4 wrappers exist: adwaita-swift and swift-adwaita 2.0.2. Neither Swift nor these wrappers are in Arch's official repos. It offers nothing Rust does not for these jobs, and nothing in this stack needs it. Agent scores are not the reason: on Longtail-SWE Opus 5.5 scored 69.2 on Swift, a hint from 13–16 tasks. See [mobile-and-embedded.md](mobile-and-embedded.md).
- **Dart and Flutter, for now.** One codebase covers Android and desktop, the GTK3 Linux embedder runs natively on Wayland, and Canonical became lead maintainer of Flutter Desktop in May 2026. Stable is 3.50.1, from 2026-11-20. Multi-window is still behind a flag, and OCR, ML and image libraries would go through FFI. Reconsider only for one UI shared between Android phones and the desktop, once multi-window is stable. See [mobile-and-embedded.md](mobile-and-embedded.md).
- **F#.** On Longtail-SWE (Nov 2026), Opus 5.5 scored 66.7 on F#, its weakest of 13 languages, on 13–16 tasks; there is no small-task score, and its community is small; see the C# section and [jvm-and-dotnet-languages.md](jvm-and-dotnet-languages.md).
- **Scala 3.** Nothing in this stack needs it, and its library styles are split three ways. Agent scores are not the reason: AutoCodeBench's Scala problems were machine-translated, and on Longtail-SWE Opus 5.5 scored 87.0. See [jvm-and-dotnet-languages.md](jvm-and-dotnet-languages.md).
- **Clojure as a main language.** It has no compiler check and little agent evidence; Babashka above is the exception. See [jvm-and-dotnet-languages.md](jvm-and-dotnet-languages.md).
- **Erlang and Gleam.** They add nothing Elixir or Rust does not; Gleam scored at most 1.1% for every model on McEval-Hard. See [other-languages.md](other-languages.md).
- **Haskell.** Nothing in this stack needs it; Pandoc stays a tool to call, with Lua filters. Agent scores are not the reason: on small FPEval tasks GPT-5 scored 42.3% on Haskell against 61.1% on Java, but on Longtail-SWE's 14 repository tasks Opus 5.5 scored 92.9 and GPT 6.1 Sol 95.2. See [other-languages.md](other-languages.md).
- **OCaml.** OCaml 5.5.2 is current, and Arch has 5.5.0. It is good for compilers and type-heavy tools, but its GUI, OCR and ML libraries are thin, and GPT-5 scored 52.2% on it in FPEval. Use Rust for parsers and analyzers. See [other-languages.md](other-languages.md).
- **Mojo.** It reached 1.0 in August 2026 and its compiler is Apache-2.0, but it changes too fast and has too little agent support to build on in 2026. See [other-languages.md](other-languages.md).
- **Ruby and PHP.** Rails 8 is a strong one-person framework, but the owner's hard libraries are in Python, so keep FastAPI and React. Use PHP only for existing PHP sites. See [other-languages.md](other-languages.md).
- **Perl.** Use it only for one-liners and existing code. See [other-languages.md](other-languages.md).
- **Nim, Crystal and D.** Nim overlaps Rust and Python, Crystal overlaps Go, and D is shrinking with a weak LSP. All have thin training data. See [other-languages.md](other-languages.md).
- **Carbon and other C++ successors.** Carbon cannot ship 0.1 before the end of 2026 at the soonest, and Safe C++ is abandoned. The practical path stays C++ plus Rust. See [other-languages.md](other-languages.md).
- **Mono 6.12.** It is a legacy .NET runtime; use modern .NET.

## Not verified

**Rust**

- Arch's Rust packaging steps, such as `cargo fetch --locked` then `cargo build --frozen --release`; the wiki blocked automated fetches.
- Whether return-type notation for async `Send` bounds is stable as of 1.100.
- The official State of Rust 2025 percentage for slow compiles, which is in a chart image; secondary sources say 17% or 27%.
- Measured rayon speedups for OCR or image batches, and sccache or shared target directories with agent worktrees.

**Python**

- The 10–100x pure-Python versus Rust speed ratio, and absolute ruff speed figures.
- That the CPython JIT may leave main after 3.15, from a blog citing LWN.
- That the Astral acquisition has closed.
- Typing strictness of pandas versus polars under basedpyright, Textual's default key bindings against the owner's no-bare-letter rule, torch import time on this machine, and whether httpx 0.28.1, last released 2024-12-06, is still maintained.
- The FeedbackEval 37.8% repair figure, and the PyPI supply-chain incident rate.

**TypeScript**

- Whether `noUncheckedIndexedAccess` stays outside `strict` in TypeScript 7.
- Deno's permission model and its 2.9 changes.
- Start-up and binary size on Linux for a real CLI; the start-up figures are macOS-only, with tool versions unstated.
- Claude Code's use of `bun build --compile`, inferred by one analyst from the binary.
- Electron and Tauri size and memory figures, which come from blogs; the tesseract.js speed gap.
- worker_threads and event-loop behaviour, stated from common knowledge.

**Go**

- Crush's licence; the GitHub API reports NOASSERTION, and it may be FSL.
- `net/http` routing details and the Go error-handling claims, stated from memory.
- Whether Go's low benchmark scores come from the language or from the repositories chosen.
- Compile speed against Rust on a real project; only a hello world was timed here.
- Go ML libraries such as gomlx and onnxruntime_go.

**C++, C and Zig**

- CMake 4.5.0 from Wikipedia only; the latest Conan 2.x after 2.26; Meson's share of Arch packages.
- The current status of cxx-qt and the Rust `opencv` crate.
- Uber's own `zig cc` write-up, and the details of Zig's ReleaseSafe checks.
- C++ start-up cost, which is general knowledge, not measured.
- The 55.8% "exploitable" figure for LLM-written C/C++, whose original paper was not found.
- The size of the twofold runtime-violation gap for frontier agents.
- What changed for contracts and hardening at the November 2026 WG21 meeting, and the date of the next C++26 ballot.

**Shell**

- Current coverage quality of kcov and bashcov.
- Whether agents write nushell poorly, beyond the low-training-data argument.
- The "bash-defensive-patterns" skill audit, seen only in a search summary.
- Bash pass@1 for 2026 frontier models on MultiPL-E.
- Any empirical basis for Google's 100-line rule.

**C# and others**

- Gir.Core 0.8.0's release date; java-gi 1.0.0 final status; Kotlin and Compose licences.
- Whether the Swift SDK for Android is now stable in 6.4.
- Whether the SOTA2 C# board, which shows Claude Opus 4.6 at 46.7, uses the SWE-Sharp-Bench task set.
- Avalonia tray, IME and portal support on Hyprland under the Wayland backend.
- Compose Desktop cold-start time and current Flutter bundle size.
- Arch versions read from the local sync database, which may lag the mirrors by days.
- C# build times and `dotnet run app.cs` start-up on this machine, which has no .NET SDK installed; Microsoft's 2.05 M and 2.5 M JSON responses-per-second figures, treated as marketing.

**Java and Kotlin**

- That Native Image left Oracle's Java SE products in September 2025; the Oracle blog returned 403 and was read only through a search summary.
- Release years for records, sealed classes, switch patterns, virtual threads and the FFM API, given from memory; JVM service memory use.
- Native Image size and start-up for a real CLI; Maven and Gradle start-up and incremental build times.
- The JetBrains runtime's Wayland default and the Wakefield prototype status, read through search summaries.
- Kotlin JVM tool start-up of 0.5–2 s, the 120–180 MB bundle and Kotlin/Native binary sizes, which are one GitHub issue's estimates; Kotlin Benchmark 2.0 open-source-only scores, read from search snippets because the JetBrains blog returned 403.

**Other languages**

- The "Odin 2027" stable release in January 2027, which only a forum comment states; GitHub releases and the October 2026 newsletter do not mention it.
- BEAM start-up, Haskell compile times and OCaml binary sizes.

## Sources

**Rust**

- https://blog.rust-lang.org/2026/11/12/Rust-1.100.0/
- https://blog.rust-lang.org/2025/09/18/Rust-1.90.0/
- https://blog.rust-lang.org/2025/02/20/Rust-1.85.0/
- https://blog.rust-lang.org/2025/01/09/Rust-1.84.0/
- https://blog.rust-lang.org/2025/09/10/rust-compiler-performance-survey-2025-results/
- https://blog.rust-lang.org/2026/03/02/2025-State-Of-Rust-Survey-results
- https://www.infoworld.com/article/4139528/rust-developers-have-three-big-worries-survey.html
- https://survey.stackoverflow.co/2026/technology/data/da-language
- https://www.techrepublic.com/article/news-stack-overflow-2026-javascript-rust-python/
- https://survey.stackoverflow.co/2025/technology
- https://blog.google/security/rust-in-android-move-fast-fix-things/
- https://greenlab.di.uminho.pt/wp-content/uploads/2017/09/paperSLE.pdf
- https://haslab.github.io/SAFER/scp21.pdf
- https://arxiv.org/pdf/2410.05460 (critique of the energy ranking)
- https://utcc.utoronto.ca/~cks/space/blog/programming/GoVsRustStartupDelays
- https://github.com/timsneath/time
- https://github.com/rust-cross/cargo-zigbuild
- https://github.com/robertknight/ocrs
- https://areweguiyet.com/
- https://crates.io/api/v1/crates/<name> (crate versions, dates, licences, minimum Rust versions)
- https://archlinux.org/packages/extra/x86_64/rust/
- https://aur.archlinux.org/rpc/v5/search/rust?by=makedepends
- https://herecomesthemoon.net/2026/10/async-rust-where-does-the-scheduler-live/ (opinion)
- https://emschwartz.me/async-rust-can-be-a-pleasure-to-work-with-without-send-sync-static/ (opinion)
- https://belderbos.dev/blog/rust-compiler-ai-agent-guardrail/ (opinion)
- https://www.lotharschulz.info/2026/07/23/editor-loop-fast-feedback-for-ai-coding-agents-with-hooks/ (opinion)
- https://thepromptshelf.dev/blog/claude-code-rust-projects-guide-2026/ (opinion)
- https://arxiv.org/html/2608.00661 (compile errors in LLM code)
- https://arxiv.org/html/2606.31706v1 (AdaTrans)
- https://arxiv.org/pdf/2505.10708 (SafeTrans)
- https://arxiv.org/abs/2503.16922 (RustEvo²)
- https://arxiv.org/html/2606.08444v2 (crate hallucination)

**Python**

- https://www.python.org/downloads/release/python-3150/
- https://www.python.org/api/v2/downloads/release/
- https://peps.python.org/pep-0779/
- https://peps.python.org/pep-0810/
- https://blog.python.org/2026/03/jit-on-track/
- https://blog.miguelgrinberg.com/post/how-fast-is-python-3-15
- https://blog.authon.dev/python-3-15-vs-3-14-vs-3-13-i-benchmarked-it-the-jit-barely-helped
- https://medium.com/@chinmayshringi4/pythons-jit-is-being-removed-on-3-15-it-made-10-of-12-benchmarks-faster-989ba10657ac (opinion)
- https://www.danilchenko.dev/posts/python-314-free-threading/
- https://py-free-threading.github.io/tracking/
- https://reptile.haus/journal/pypi-free-threaded-wheels-audit-500-packages-2026/
- https://realpython.com/python315-lazy-imports/
- https://dev.to/werner_smit/pythons-startup-tax-when-script-startup-time-becomes-the-bottleneck-2np6
- https://www.runcell.dev/blog/pyinstaller-vs-nuitka-benchmark
- https://github.com/pyinstaller/pyinstaller/issues/5379
- https://nuitka.net/posts/nuitka-release-28.html
- https://archlinux.org/todo/python-314-rebuild/
- https://bbs.archlinux.org/viewtopic.php?id=311673
- https://docs.astral.sh/uv/concepts/python-versions/
- https://github.com/astral-sh/python-build-standalone
- https://pythonspeed.com/articles/uv-python-production/
- https://astral.sh/blog/ty
- https://astral.sh/blog/openai
- https://pydevtools.com/handbook/reference/ty/
- https://blog.jetbrains.com/pycharm/2026/03/openai-acquires-astral-what-it-means-for-pycharm-users/
- https://rebels.cs.uwaterloo.ca/papers/tse2021_khan.pdf
- https://ssojet.com/blog/2025-developer-trends-top-programming-languages-and-ai-insights
- https://aclanthology.org/2025.acl-long.20.pdf
- https://arxiv.org/pdf/2609.10548
- https://arxiv.org/html/2508.14727v1
- https://arxiv.org/html/2407.06153
- https://arxiv.org/abs/2508.00422
- https://arxiv.org/pdf/2509.16941 (SWE-Bench Pro)
- https://arxiv.org/pdf/2609.34752 (Multi-SWT-Bench)
- https://pypi.org/pypi/<name>/json (package versions, licences and dates)

**TypeScript**

- https://devblogs.microsoft.com/typescript/announcing-typescript-7-0/
- https://devblogs.microsoft.com/typescript/
- https://www.typescriptlang.org/docs/handbook/type-compatibility.html
- https://bun.com/1.4
- https://bun.com/blog/bun-v1.4.3
- https://bun.com/blog/bun-joins-anthropic
- https://github.com/oven-sh/bun/releases
- https://en.wikipedia.org/wiki/Bun_(software)
- https://www.jpkc.com/db/en/blog/bun-anthropic-claude-code/
- https://nodejs.org/download/release/latest-v24.x/docs/api/typescript.html
- https://nodejs.org/en/about/previous-releases
- https://nodejs.org/api/single-executable-applications.html
- https://flaviocopes.com/javascript-single-executable/
- https://socket.dev/blog/node-js-25-4-0-ships-with-stable-require-esm
- https://joyeecheung.github.io/blog/2025/12/30/require-esm-in-node-js-from-experiment-to-stability/
- https://orca.security/resources/blog/tanstack-npm-supply-chain-worm/
- https://snyk.io/blog/node-gyp-supply-chain-compromise-self-propagating-npm-worm-binding-gyp/
- https://www.aikido.dev/blog/keyv-and-friends-compromised-in-npm-supply-chain-attack
- https://www.stepsecurity.io/blog/chaindrop-npm-worm
- https://www.microsoft.com/en-us/security/blog/2026/08/04/chaindrop-supply-chain-compromise-anatomy-self-propagating-worm/
- https://socket.dev/blog/npm-12
- https://www.infoq.com/news/2026/08/npm-12-released/
- https://eu.36kr.com/en/p/3549523189739394 (secondary report of GitHub Octoverse 2025)
- https://x.com/arthurkatcher/status/2085460585601237168 (opinion)
- https://blog.openreplay.com/opentui-alternative-ink/
- https://www.infoq.com/news/2025/06/codex-cli-rust-native-rewrite
- https://registry.npmjs.org/@openai/codex
- https://thiagotigaz.github.io/ocr-it/bench/
- https://news.ycombinator.com/item?id=31312064 (opinion)
- https://www.pkgpulse.com/guides/electron-vs-tauri-2026
- https://devtoolpicks.com/blog/tauri-vs-electron-indie-hackers-2026
- https://arxiv.org/pdf/2504.09246 (type-constrained decoding, PLDI 2025)
- https://vercel.com/blog/agents-md-outperforms-skills-in-our-agent-evals
- https://dev.to/torudev/does-static-typing-reduce-ais-bugs-i-had-claude-code-build-the-same-git-clone-three-times-each-in-3epb (opinion)
- https://registry.npmjs.org/<package> (package versions, dates and licences)

**Go**

- https://go.dev/doc/devel/release
- https://go.dev/doc/go1.26
- https://go.dev/doc/go1.27
- https://go.dev/blog/compat
- https://go.dev/ref/mem
- https://pkg.go.dev/cmd/cgo
- https://github.com/microsoft/typescript-go/discussions/411
- https://developers.googleblog.com/why-go-is-an-ideal-language-for-ai-assisted-software-engineering/ (opinion)
- https://lucumr.pocoo.org/2025/6/12/agentic-coding/ (opinion)
- https://getbruin.com/blog/go-is-the-best-language-for-agents/ (opinion)
- https://news.ycombinator.com/item?id=47222270 (opinion)
- https://spf13.com/p/go-the-agentic-language/ (opinion)
- https://ampcode.com/how-to-build-an-agent
- https://arxiv.org/pdf/2512.17419 (SWE-Bench++)
- https://aider.chat/2024/12/21/polyglot.html
- https://justinfx.com/2026/11/10/go-gui-five-ways/
- https://github.com/njayman/proz/issues/53
- https://github.com/charmbracelet/bubbletea/releases
- GitHub REST API, api.github.com/repos/... (Go library releases, licences and dates)

**C++, C and Zig**

- https://www.open-std.org/jtc1/sc22/wg21/docs/papers/2026/p4433r0.pdf
- https://herbsutter.com/2026/03/29/c26-is-done-trip-report-march-2026-iso-c-standards-meeting-london-croydon-uk/
- https://herecomesthemoon.net/2026/11/cpp26-failed-the-national-bodies/
- https://en.wikipedia.org/wiki/C++26
- https://isocpp.org/files/papers/P3878R0.html
- https://wrocpp.github.io/toolset/memory-safety-cpp26-and-beyond/
- https://wrocpp.github.io/toolset/hardened-stdlib/
- https://www.techrepublic.com/article/cisa-fbi-memory-safety-recommendations/
- https://doc.qt.io/qt-6/qt-releases.html
- https://wiki.qt.io/Qt_6.11_Release
- https://www.qt.io/blog/qt-6.12-released
- https://github.com/opencv/opencv/wiki/2026
- https://opencv.org/opencv-5/
- https://github.com/tesseract-ocr/tesseract/releases/tag/5.5.4
- https://docs.rs/crate/ort/latest
- https://github.com/utilityai/llama-cpp-rs
- https://www.kitware.com/cmake-4-2-0-available-for-download/
- https://en.wikipedia.org/wiki/CMake
- https://github.com/microsoft/vcpkg/releases
- https://docs.conan.io/2.26/conan.pdf
- https://gcc.gnu.org/gcc-15/porting_to.html
- https://trofi.github.io/posts/326-gcc-15-switched-to-c23.html
- https://arxiv.org/abs/2607.00107 (C++ runtime violations in AI code)
- https://arxiv.org/html/2502.01853v1
- https://arxiv.org/pdf/2512.04259
- https://arxiv.org/pdf/2208.09727
- https://dev.to/kserude/llms-generate-vulnerable-cc-code-self-review-fails-to-mitigate-security-flaws-4385
- https://ziglang.org/download/
- https://ziglang.org/download/index.json
- https://ziglang.org/download/0.15.1/release-notes.html
- https://github.com/ziglang/zig/pull/24329
- https://ziglang.org/download/0.16.0/release-notes.html
- https://ziglang.org/download/0.17.0/release-notes.html
- https://ziglang.org/code-of-conduct/
- https://blog.bokvi.com/blog/zig-in-2026/
- https://blog.codercops.com/blog/zig-0-16-language-replacing-c-2026
- https://bun.com/blog/bun-in-rust
- https://www.infoq.com/news/2026/09/bun-AI-rewrite-zig-rust-4-months/
- https://www.theregister.com/devops/2026/07/14/zig-creator-calls-buns-claude-rust-rewrite-unreviewed-slop/5270743

**Bash and POSIX sh**

- https://google.github.io/styleguide/shellguide.html
- https://arxiv.org/html/2606.27733 (BashCoder-R1)
- https://mywiki.wooledge.org/BashFAQ/105
- https://arxiv.org/html/2401.14196 (DeepSeek-Coder, multilingual HumanEval)
- https://dl.acm.org/doi/10.1145/3517193 (Bash in the Wild; PDF https://yiwendong.com/assets/pdf/tosem22.pdf)
- https://docs.astral.sh/uv/guides/scripts/
- https://pubs.opengroup.org/onlinepubs/9799919799/utilities/V3_chap02.html
- https://gist.github.com/Earnestly/29deee4f18346da6630ed1df760f1590
- https://github.com/koalaman/shellcheck/releases
- https://github.com/mvdan/sh/releases
- https://github.com/bats-core/bats-core/releases
- https://github.com/shellspec/shellspec
- https://github.com/casey/just/releases
- https://github.com/nushell/nushell/releases
- https://arxiv.org/html/2208.08227v4 (MultiPL-E)
- https://arxiv.org/pdf/2502.06858
- https://arxiv.org/pdf/2605.11946
- https://github.com/anthropics/claude-code/issues/10077
- https://www.docker.com/blog/coding-agent-horror-stories-the-rm-rf-incident/
- https://github.com/anthropics/claude-code/issues/75859
- https://github.com/anthropics/claude-code/issues/88462

**C#**

- https://dotnetcli.blob.core.windows.net/dotnet/release-metadata/releases-index.json
- https://dotnetcli.blob.core.windows.net/dotnet/release-metadata/10.0/releases.json
- https://www.infoq.com/news/2025/11/dotnet-10-release/
- https://dev.to/nazecode/how-big-is-hello-world-in-c-from-76-mb-down-to-073-mb-ja
- https://github.com/dotnet/runtime/issues/80165
- https://www.nuget.org/packages/Avalonia/
- https://api.nuget.org/v3-flatcontainer/avalonia/index.json
- https://avaloniaui.net/blog/release-12-1
- https://avaloniaui.net/blog/avalonia-12
- https://github.com/AvaloniaUI/Avalonia/releases/tag/12.2.0
- https://github.com/2dust/v2rayN/issues/10209
- https://docs.avaloniaui.net/docs/deployment/native-aot
- https://docs.avaloniaui.net/docs/xaml/compilation
- https://github.com/HFunction2013/puzzler-gui/issues/2
- https://github.com/AvaloniaUI/Avalonia/discussions/11115
- https://github.com/gircore/gir.core/releases
- https://github.com/PintaProject/Pinta/releases
- https://arxiv.org/abs/2511.02352 (SWE-Sharp-Bench)
- https://github.com/microsoft/prose/tree/main/misc/SWE-Sharp-Bench
- https://www.sota2.com/research/sota/software-engineering-problem-solving-on-swe-bench-c-sharp
- https://devblogs.microsoft.com/dotnet/announcing-dotnet-11/
- https://learn.microsoft.com/en-us/dotnet/csharp/whats-new/csharp-15
- https://learn.microsoft.com/en-us/dotnet/fsharp/whats-new/fsharp-11
- https://arxiv.org/html/2611.10304 (Longtail-SWE, F# scores)
- https://learn.microsoft.com/en-us/aspnet/core/fundamentals/native-aot
- https://www.techempower.com/benchmarks/
- https://startdebugging.net/2026/09/framework-dependent-vs-self-contained-vs-native-aot-for-a-dotnet-11-container-image/
- https://blog.ndepend.com/csharp-file-based-apps/
- https://www.nuget.org/packages/System.CommandLine
- https://www.questpdf.com/pricing.html
- https://github.com/microsoft/semantic-kernel
- https://docs.godotengine.org/en/latest/tutorials/export/exporting_for_web.html
- https://jvaneyck.wordpress.com/2025/12/04/fsi-mcp-injecting-ai-coding-agents-into-my-f-repl-workflow/ (opinion)
- https://api.nuget.org/v3/registration5-gz-semver2/ (package versions and dates)

**Java**

- https://openjdk.org/projects/jdk/ and https://openjdk.org/projects/jdk/28/
- https://openjdk.org/jeps/401 ; https://openjdk.org/jeps/543 ; https://openjdk.org/jeps/544
- https://inside.java/2026/09/15/jdk-27-available/
- https://www.graalvm.org/latest/reference-manual/native-image/ ; https://www.graalvm.org/release-calendar/
- https://blogs.oracle.com/java/detaching-graalvm-from-the-java-ecosystem-train (search summary only)
- https://www.oracle.com/java/technologies/javase/jdk-faqs.html
- https://www.happycoders.eu/java/ahead-of-time-code-compilation/
- https://blog.jetbrains.com/platform/2026/02/wayland-by-default-in-2026-1-eap/ (search summary only)
- https://youtrack.jetbrains.com/issue/JBR-6969/Wayland-support-wpfractionalscalev1
- https://github.com/spring-projects/spring-boot/wiki/Spring-Boot-4.0-Release-Notes
- https://arxiv.org/html/2504.08703 (SWE-PolyBench)
- https://repo1.maven.org/maven2/ (artifact versions and POM dates, checked 2026-11-24)
- Local Temurin 25.0.4.1 start-up runs on omarchy-main, 2026-11-24

**Kotlin**

- https://kotlinlang.org/docs/releases.html
- https://kotlinlang.org/docs/whatsnew2420.html
- https://kotlinlang.org/docs/gradle-configure-project.html
- https://kotlinlang.org/benchmark/
- https://kotlinlang.org/docs/multiplatform/supported-platforms.html
- https://ktor.io/docs/releases.html
- https://spring.io/blog/2025/12/18/next-level-kotlin-support-in-spring-boot-4/
- https://blog.jetbrains.com/kotlin/2026/05/official-kotlin-support-for-visual-studio-code-is-now-available-in-alpha/
- https://github.com/heckenmann/visual-agent/issues/57

**Narrow tools and languages ruled out**

- https://wiki.hypr.land/0.55.0/configuring/start/
- https://github.com/duckdb/duckdb/releases
- https://github.com/babashka/babashka
- https://arxiv.org/html/2601.02060v1 (FPEval)
- https://arxiv.org/html/2606.16827v1 (McEval-Hard, no-resource languages)
- https://www.modular.com/blog/modcon-announcements
- https://github.com/carbon-language/carbon-lang/blob/trunk/docs/project/roadmap.md
- https://github.com/odin-lang/Odin/releases ; https://news.ycombinator.com/item?id=48813850 (Odin 2027 date, forum comment only)

**Kotlin, Java, Swift, Dart, Lua and others**

- https://github.com/JetBrains/kotlin/releases
- https://github.com/JetBrains/compose-multiplatform/releases
- https://github.com/Vyxs/compose-desktop-starter
- https://github.com/yawkat/password-java/issues/19
- https://slack-chats.kotlinlang.org/t/34112953/i-ve-been-wondering-for-a-long-time-why-does-compose-desktop
- https://medium.com/@mike_21858/using-proguard-with-jetpack-compose-desktop-size-reduction-performance-gains-and-pain-481a014c6b0a
- https://slack-chats.kotlinlang.org/t/16187082/how-can-be-reduced-the-resulte-compose-application-size-i-tr
- https://blog.jetbrains.com/kotlin/2026/07/introducing-the-kotlin-benchmark-evaluate-ai-coding-agents-on-real-world-kotlin-tasks/
- https://blog.jetbrains.com/kotlin/2026/11/kotlin-benchmark-2-0-how-ai-coding-agents-handle-harder-tasks-and-closed-source-code/
- https://openjdk.org/projects/jdk/26/
- https://wiki.openjdk.org/display/wakefield/Pure+Wayland+toolkit+prototype
- https://neatguycoding.com/posts/2026-05-18-javaone-2026-the-jdk-client-desktop-2026-and-still-swinging/
- https://github.com/jwharm/java-gi
- https://www.swift.org/install/linux/
- https://en.wikipedia.org/wiki/Swift_(programming_language)
- https://www.swift.org/blog/nightly-swift-sdk-for-android/
- https://www.swift.org/blog/adwaita-swift/
- https://github.com/makoni/swift-adwaita
- https://swiftpackageindex.com/makoni/swift-adwaita
- https://www.omgubuntu.co.uk/2026/05/flutter-desktop-canonical-maintained
- https://flutter.dev/blog/whats-new-in-flutter-3-44
- https://en.wikipedia.org/wiki/Flutter_(software)
- https://github.com/flutter/flutter/issues/92318
- https://github.com/flutter/flutter/issues/192603
- https://docs.flutter.dev/platform-integration/linux/building
- https://www.industrialflutter.com/blogs/portability-a-case-study-in-flutter-appimage-distribution/
- https://www.lua.org/download.html
- https://www.phoronix.com/news/Lua-5.5-Released
- https://github.com/mlua-rs/mlua
- Local `pacman -Si` on omarchy-main, 2026-11-24 (Arch package versions and sizes)

**Benchmarks used across languages**

- https://arxiv.org/html/2606.12344 (Claw-SWE-Bench)
- https://www.swebench.com/multilingual.html (SWE-bench Multilingual)
- https://arxiv.org/html/2504.02605v1 (Multi-SWE-bench)
- https://arxiv.org/html/2508.09101 (AutoCodeBench)
