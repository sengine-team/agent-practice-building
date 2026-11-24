# Decision guide: picking a language for a new component

**Pick the language the deciding library lives in. If no library decides, pick by what the component is: Rust for fast tools and the engine, Python for pipelines, TypeScript for UIs, Bash for short glue.** Then write the choice down as a decision record that the decision-record lint can check. The checklist below takes about five minutes and leaves that record behind.

Written on 2026-11-24 from the other notes in this folder. Each step links to the note that holds its evidence.

## Checklist for choosing a language

Work through the steps in order. Steps 3 and 4, and the gate check that opens step 6, always apply, even when step 1 or 2 has already settled the language. A library can force the language; it should not skip the gate. After step 4, stop at the first step that settles it, then go to step 8 and record it.

For a big choice, such as a new service or a new pipeline, prototype the hardest operation in the candidate language before settling. A small tool needs only the checklist.

1. **Is this a change inside an existing component?** Stay in that component's language. A second language needs one of the three reasons in step 7. See [mixing-languages.md](mixing-languages.md).
2. **Name the library that does the hard part.** If one library does most of the work and it is best, or only, in one language, that settles it:

   | Hard part | Language it pulls toward | Why |
   |---|---|---|
   | OCR, layout analysis, PDF and EPUB processing | Python | Docling, Surya, Marker, PaddleOCR, OCRmyPDF and the vision-language OCR models are Python first. Rust OCR is early: `ocrs` is Latin-only, and `oar-ocr` runs PaddleOCR models, including an Eastern Slavic one, but no Rust pipeline has been tested on hard pages. |
   | ML training, model experiments, transformers, diffusers | Python | PyTorch and its tools have no equal elsewhere. |
   | Running a fixed ONNX model fast, pixel work | Rust or Python | `ort` and `image` in Rust; Pillow, OpenCV, pyvips in Python. |
   | Polished desktop GUI with many standard controls | C++ or Python with Qt 6, or C# with GTK 4 | Qt 6.12 LTS has the most complete Wayland support, though its tray icons and accessibility on Hyprland were not verified. Pinta shows the C# and GTK 4 route working; C# is covered in why-and-when-each-language.md. |
   | Quickshell, Qt or QML host code | C++ | The host is C++. |
   | Web UI | TypeScript | React 19, Vite and TanStack Query are the current stack. npm's 2026 worm attacks are a cost to plan for. |
   | Terminal UI | Rust, or the core's language | Ratatui first. Textual has had no release since 2026-06-30. |
   | The game engine and anything sharing its types | Rust | ggengine is a Rust server with a three.js client. |
   | A JVM-only library: PDFBox, Tika, Lucene, Kafka, Flink | Java, or Kotlin when the code is shared with Android | These have no equal elsewhere. Agents write Java well on repository benchmarks, near the top on Claw-SWE. |
   | An Android app | Kotlin with Jetpack Compose | The first-class Android stack, with F-Droid build guidance. Claims that it gives the smallest APK or the best agent results are not established. |
   | Statistics Python lacks, such as mixed models | R, in scripts or Quarto documents that read Parquet | lme4 and brms are strong and often the first to fit a model. Use R when they already fit it and a Python port would be a research project. Keep R to that step. |
   | Counting and joining large tables, such as corpus statistics | SQL in DuckDB, behind a thin Python wrapper | A query replaces a page of Python and is easy to check. |
   | Config, plugins or filters for a host that embeds Lua | Lua | Hyprland, Neovim, Yazi and Pandoc filters all take Lua, and a Pandoc Lua filter runs almost as fast as no filter. |
   | A microcontroller or home-automation device | ESPHome YAML first, then Rust with esp-hal | ESPHome covers common sensors with no code. Embedded Rust is stable since esp-hal 1.0. |

   If two rows match, such as a Python layout model and PDFBox in one pipeline, keep the pipeline's main language and call the other library as a separate process, such as a PDFBox command or a small JVM worker.

   Library details, licenses and versions: [frameworks-and-libraries.md](frameworks-and-libraries.md). Languages beyond the main ones: [jvm-and-dotnet-languages.md](jvm-and-dotnet-languages.md), [other-languages.md](other-languages.md) and [mobile-and-embedded.md](mobile-and-embedded.md).
3. **Check the license of that library.** AGPL or GPL changes what you may ship. PyMuPDF, the `mupdf` crate, go-fitz and EbookLib are AGPL. The Rust `epub` crate is GPL-3, but other Rust EPUB crates are permissive, so it need not force a move to Python. Slint has three licenses: GPL-3, a royalty-free license with attribution for desktop, mobile and web apps, or a commercial one; the royalty-free license does not cover embedded use. UniFFI is MPL-2.0. Marker and Surya model weights are free only for research, personal use and organizations under $5M. Pick another library, or another language, if the license does not fit.
4. **Check how it must run.**
   - It runs from a hook, a keybind or a polling loop, so start-up matters. In round-robin runs here, native binaries from C, Rust, Zig and Go started in under about 1 ms, and Bash in about 1–2 ms. Python 3.14 started in about 7–9 ms on average with site-packages, 6.6 ms at best, and in about 5–7 ms with `-I -S`. Java took 12–17 ms and Node 18–26 ms. Do not choose among the native languages on these sub-millisecond gaps. C++ was not measured; the native program measured was C. For Python the real cost is heavy imports: importing `rich` took 35 ms and `asyncio` 40–52 ms, and a cached `uv run --script` file took 29 ms. Those import figures come from earlier spot checks and were not remeasured. The earlier 14 ms figure for a bare Python start is retired.
   - It must ship as one file: Rust or Go. Whether that file runs alone depends on its native dependencies. A default Rust build links glibc dynamically, and a musl target makes it static. Go with cgo can link statically but needs a C toolchain and care. PyInstaller one-file builds unpack on every launch. C# Native AOT and GraalVM Native Image deserve a trial when their libraries decide.
   - It runs CPU-bound work in parallel or in a hot loop: Rust. Free-threaded Python is supported since 3.14. The 3.14 guide puts its single-thread cost at about 1% on macOS ARM64 to 8% on x86-64 Linux on pyperformance; PEP 779's figure of about 10% is older. It has few wheels, and one C extension can turn the GIL back on. Before adding Rust to a Python pipeline for speed, profile one real job and try a native library, batching or a process pool.
   - Agents will rebuild it all day: count the wait. Here Go rebuilt after an edit in 78 ms, and Rust took 0.2 s for one file and 2.0 s for a clean build with one dependency. In the 2025 Rust compiler performance survey, 55% of users waited over 10 s per rebuild.
   - It stays resident beside other tools: count the memory. A JVM or Node hello held 41–49 MB here, and on the local word count they reached 909 and 629 MB, with default heap ceilings and one string per word.

   Measurements and sources: [performance-evidence.md](performance-evidence.md) and [why-and-when-each-language.md](why-and-when-each-language.md).
5. **Check its size and shape.** Glue that runs commands in order and holds no structured data stays Bash. Once it parses structured data, keeps state, retries, branches heavily or deletes files, write it as Python run with `uv run --script`, even below 100 lines. Google's style guide suggests rewriting a script past 100 lines; treat that as a prompt to look again, not a measured limit. Use POSIX sh only where Bash is truly missing.
6. **Weigh how well agents will write it.**
   - Check the gate every time, even when a library has settled the language. Python, TypeScript, Rust, C++, Bash and POSIX sh have a strict gate in the owner's plugins. Go, Java, Kotlin, C# and Zig have none yet, so choosing one means building a gate first. A missing gate is a process gap to fix, not a reason to reject the language.
   - Frontier agents resolve Rust tasks at least as often as Python ones on Claw-SWE, one harness (OpenClaw) with about 43–50 tasks per language. Rust's cost for agents lies elsewhere: slow rebuilds, invented crate names and 0.x libraries that keep breaking. For a small tool that agents rebuild all day, a faster Go or Python loop can outweigh the benchmark.
   - Treat Go's last place on Claw-SWE as a caution, not a property of Go. Go was last for all 11 models there, but that is one harness on about 42 Go tasks, the cause is unknown, and SWE-Bench Pro found Go among the highest. Swift was weak for Opus 5.5 on Longtail-SWE's 13–16 tasks; read that as a hint.
   - Do not rule out a less common language for agent difficulty alone. In the Longtail-SWE paper (Nov 2026, Table 1), Opus 5.5 solved 81.5% of 202 repository tasks across 13 less common languages. Those scores use tests the authors repaired (section 5.2): on 63 tasks, the same Opus 5.5 patches scored 38.1 points higher after the repair. So the figure does not show parity with mainstream benchmarks. In the paper's Table 2 its weakest languages were F# at 66.7, Swift at 69.2 and Dart at 71.4. The public board has since moved: it shows Opus 5.5 at 82.0 overall, Dart at 78.6 and Elixir lower at 75.4. Weak open models and languages with almost no public code, such as Gleam, still score poorly. No benchmark measures maintenance over months.
   - Do not pick a language for its type system alone. No study that controls for training-data volume shows strong types help agents. But prefer a compiler where a wrong answer is expensive: it moves failures to compile time, where a fix loop clears most of them, and tests catch the rest.
   - Avoid Zig as application code. Its three breaking releases in about 14 months mean agents write outdated code.
   - List any deciding library with a breaking release after mid-2025, such as Typer 0.29, zbus 6, Bevy 0.20 or transformers 5. Pin its version and keep its migration guide in the repo.

   Evidence and its strength: [agent-difficulty.md](agent-difficulty.md).
7. **Split across languages only for one of three reasons:** a measured hot path, a library that exists only in another language, or a UI that needs the web. Try a process boundary, such as JSON over stdio or HTTP, before an in-process binding. Give the boundary one schema and one `just` gate that rebuilds every side. See [mixing-languages.md](mixing-languages.md).
8. **Write the decision record** in the same turn, as described below.

## Defaults by component type

When no library decides, use these defaults.

| Component | Default | Second choice | Avoid |
|---|---|---|---|
| CLI run often, or from hooks and keybinds | Rust with clap | Go, after building a gate for it | Python with heavy imports |
| CLI run rarely, or wrapping Python libraries | Python with cyclopts or argparse, installed with `uv tool install` | Rust | Bash that parses data, keeps state or retries |
| Long-running daemon or local service | Rust with tokio and axum when it shares the engine's types or must win on CPU; Go for a standalone network daemon that shares no types with the engine, once its gate exists | Python with FastAPI if it wraps Python libraries | Any language without a gate: build Go's before the first Go daemon |
| Desktop glue, systemd units, git and agent hooks | Bash, checked by shellcheck | Python with `uv run --script` | POSIX sh unless Bash is missing |
| OCR, document or ML pipeline | Python | Rust for a measured hot step behind PyO3 | Rust or Go for the whole pipeline |
| Web app | Python FastAPI API with a TypeScript React UI, types generated from OpenAPI | TypeScript end to end, if no Python library is needed | SvelteKit 3 or Solid 2 for now: agents do not know them yet. The standard shape is in [tooling-patterns.md](tooling-patterns.md) |
| Desktop app, only when a web app will not do; see [tooling-patterns.md](tooling-patterns.md) | Qt 6 with PySide6 or C++ | egui over a Rust core for a quick tool; C# with GTK 4 for a standard-controls app; Electron when the UI must be web tech, since it avoids WebKitGTK | Tauri, Wails and other WebKitGTK webviews on Hyprland with NVIDIA |
| Terminal UI | Ratatui | Textual over a Python core, if slow maintenance is acceptable; Bubble Tea v2 over a Go core | Textual when the core is not Python |
| Typed service with auth, OpenAPI or gRPC, wrapping no Python library | Rust with axum, when the protocol or a hot path is the hard part | C# with ASP.NET Core, or Java when a JVM library decides it, when built-in auth, OpenAPI or gRPC is the hard part; build the gate first | Rails or Laravel: neither can use the owner's Python libraries |
| Sideloaded Android utility | Kotlin with Jetpack Compose | Flutter, only for one UI shared with the desktop | A stack whose APKs you cannot verify by checksum or signing certificate; require F-Droid reproducible builds only when that is a goal |
| Logic shared between phone and desktop | A Rust crate exposed to Kotlin through UniFFI, which is MPL-2.0 | Kotlin Multiplatform | Two copies of the logic |
| Sensor or device firmware | ESPHome YAML | Rust with esp-hal and embassy | Firmware tested only by compiling it: flash it and check its behaviour on the board, since serial output alone cannot verify a physical output |
| Corpus statistics, reports and plots | Python with SQL in DuckDB | R for statistics Python lacks | Julia or Mojo for routine work |
| Game code | Rust, in ggengine | Godot with GDScript for a native client | Bevy, which breaks every release |
| Local IPC between components | Newline-delimited JSON or JSON-RPC 2.0 over stdio or a Unix socket | D-Bus for desktop integration | gRPC for local tools |

## Recording the choice as a decision record

Record every language choice for a new component, or a move of one, as a decision record in the repo's `docs/adr/`. Follow the decision-records skill and its template, in `skills/decision-records/` in this repo.

The decision-record lint in the growth-checks plugin, `growth_check/adrlint.py`, checks these rules:

- The file is `docs/adr/NNNN-kebab-title.md`, with a 4-digit number no other record uses.
- `status:` is exactly one of `proposed`, `accepted`, `superseded` or `rejected`.
- `date:` is a real date in `YYYY-MM-DD` form.
- A superseded record has `superseded_by: NNNN`, naming another record that exists.
- A rejected record's `paths:` fall within a `[[rejected]]` entry in `growth.toml`.

The lint keeps unknown front-matter keys and does not fail on them. So a `language:` key is allowed, which lets a later check find every language decision. The lint does not yet check the body, and it does not count the considered options. So check by hand that the record lists at least two options.

Fill the body from the checklist: the deciding library, the run needs and the agent factors. List at least two considered options, and give each rejected one its reason. An example:

```markdown
---
status: accepted
date: 2026-11-24
language: rust
---
# Write the page-split tool in Rust

## Context and problem

The page-split tool runs once per scanned page from a watch hook, so start-up time adds up.
It only cuts images and writes files; it calls no OCR or ML library. The owner asked for one binary.

## Considered options

- Rust with the `image` crate and clap, chosen
- Python with Pillow, rejected: a new Python process per page starts in about 7–9 ms here, importing Pillow adds more, and there is no single binary
- Go, rejected: no strict gate in the owner's plugins yet, and this tool is too small to justify building one now

## Decision outcome

Rust, because a single binary and per-page start-up decide this tool and no library pulls toward Python. Rust and Go start within a millisecond of each other here, so start-up did not decide between them.

## Consequences

The tool uses the writing-rust gate. If OCR is added later, it goes in a separate Python
component that this tool calls over JSON on stdio, not inside this binary.
```

When a component later moves to another language, write a new accepted record for the new language. If the old code is being deleted, also write a rejected record for the old approach, with its `paths:`. Add the matching `[[rejected]]` entry to `growth.toml` before deleting the code. Then set the old record to `status: superseded`. Its `superseded_by:` names the rejected record when there is one, and the new accepted record otherwise.

## When to revisit a choice

Revisit a language choice when one of these happens, and record the outcome as a new decision record:

- The deciding library is abandoned, changes license, or a better one appears in another language.
- A measured hot path appears that the language cannot fix.
- Agents keep failing the same kind of change, and the failures come from the language or its libraries, not the task.
- The component's job changes, so a different row of the defaults table now fits.

Versions and benchmark results in these notes date fast. Recheck any version against its registry, and any benchmark against its leaderboard, before relying on it more than a few months after 2026-11-24.
