# Decision guide: picking a language for a new component

**Pick the language the deciding library lives in. If no library decides, pick by what the component is: Rust for fast tools and the engine, Python for pipelines, TypeScript for UIs, Bash for short glue.** Then write the choice down as a decision record that the decision-record lint can check. The checklist below takes about five minutes and leaves that record behind.

Written on 2026-11-24 from the other notes in this folder. Each step links to the note that holds its evidence.

## Checklist for choosing a language

Work through the steps in order. Steps 3 and 4 always apply, even when step 1 or 2 has already settled the language. After step 4, stop at the first step that settles it, then go to step 8 and record it.

1. **Is this a change inside an existing component?** Stay in that component's language. A second language needs one of the three reasons in step 7. See [mixing-languages.md](mixing-languages.md).
2. **Name the library that does the hard part.** If one library does most of the work and it is best, or only, in one language, that settles it:

   | Hard part | Language it pulls toward | Why |
   |---|---|---|
   | OCR, layout analysis, PDF and EPUB processing | Python | Docling, Surya, Marker, PaddleOCR, OCRmyPDF and the vision-language OCR models are Python first. Rust OCR is early and Latin-only. |
   | ML training, model experiments, transformers, diffusers | Python | PyTorch and its tools have no equal elsewhere. |
   | Running a fixed ONNX model fast, pixel work | Rust or Python | `ort` and `image` in Rust; Pillow, OpenCV, pyvips in Python. |
   | Polished desktop GUI with many standard controls | C++ or Python with Qt 6, or C# with GTK 4 | Qt 6.12 LTS is the most complete toolkit on Hyprland. Pinta shows the C# and GTK 4 route working; C# is covered in why-and-when-each-language.md. |
   | Quickshell, Qt or QML host code | C++ | The host is C++. |
   | Web UI | TypeScript | React 19, Vite and TanStack Query are the current stack. |
   | Terminal UI | Rust, or the core's language | Ratatui first. Textual has had no release since 2026-06-30. |
   | The game engine and anything sharing its types | Rust | ggengine is a Rust server with a three.js client. |
   | A JVM-only library: PDFBox, Tika, Lucene, Kafka, Flink | Java, or Kotlin when the code is shared with Android | These have no equal elsewhere. Agents write Java well on repository benchmarks. |
   | An Android app | Kotlin with Jetpack Compose | The first-class Android stack, with the best agent evidence and F-Droid build guidance. |
   | Statistics Python lacks, such as mixed models | R, in scripts or Quarto documents that read Parquet | lme4 and brms have no Python equal. Keep R to that step. |
   | Counting and joining large tables, such as corpus statistics | SQL in DuckDB, behind a thin Python wrapper | A query replaces a page of Python and is easy to check. |
   | Config, plugins or filters for a host that embeds Lua | Lua | Hyprland, Neovim, Yazi and Pandoc filters all take Lua, and a Pandoc Lua filter runs almost as fast as no filter. |
   | A microcontroller or home-automation device | ESPHome YAML first, then Rust with esp-hal | ESPHome covers common sensors with no code. Embedded Rust is stable since esp-hal 1.0. |

   Library details, licenses and versions: [frameworks-and-libraries.md](frameworks-and-libraries.md). Languages beyond the main ones: [jvm-and-dotnet-languages.md](jvm-and-dotnet-languages.md), [other-languages.md](other-languages.md) and [mobile-and-embedded.md](mobile-and-embedded.md).
3. **Check the license of that library.** AGPL or GPL changes what you may ship. PyMuPDF, the `mupdf` crate, go-fitz and EbookLib are AGPL. The Rust `epub` crate is GPL-3. Slint is GPL-3 or commercial. Marker and Surya model weights are free only for personal use and small organizations. Pick another library, or another language, if the license does not fit.
4. **Check how it must run.**
   - It runs from a hook, a keybind or a polling loop, so start-up matters: a Go binary started in about 1.1 ms here, and small Rust binaries start in 1–4 ms in published tests; C++ was not measured. Python 3.14 takes 7 ms with `-I -S` and 14 ms with site-packages loaded. Importing `rich` took 35 ms and `asyncio` 40–52 ms. A cached `uv run --script` file takes 29 ms. Bash takes about 1 ms.
   - It must ship as one file: Rust, or Go when it links no C library. PyInstaller one-file builds unpack on every launch.
   - It runs CPU-bound work in parallel or in a hot loop: Rust. Free-threaded Python is supported since 3.14 but costs about 10% single-thread speed and has few wheels.

   Measurements and sources: [why-and-when-each-language.md](why-and-when-each-language.md).
5. **Check its size and shape.** Glue under about 100 lines that runs commands and holds no structured data stays Bash. Once it parses data, branches much or grows past 100 lines, write it as Python run with `uv run --script`. Use POSIX sh only where Bash is truly missing.
6. **Weigh how well agents will write it.**
   - Prefer a language that has a strict gate in the owner's plugins: Python, TypeScript, Rust, C++, Bash and POSIX sh have one. Go, Java, Kotlin, C# and Zig have none yet, so choosing one means building a gate first.
   - Treat Rust as no handicap for agents. On the newest repository benchmarks it scores at or near the top, and the compiler catches mistakes early.
   - Expect weaker agent results in Go and Swift on the current benchmarks. The Go result rests on about 42 tasks per language.
   - Do not rule out a less common language for agent difficulty alone. In November 2026, Opus 5.5 solved 81.5% of repository tasks across 13 less common languages. Its weakest were F# at 66.7, Swift at 69.2 and Dart at 71.4. Weak open models and languages with almost no public code, such as Gleam, still score poorly.
   - Do not pick a language for its type system alone. No study that controls for training-data volume shows strong types help agents.
   - Avoid Zig. Its three breaking releases in about 14 months mean agents write outdated code.
   - List any deciding library with a breaking release after mid-2025, such as Typer 0.29, zbus 6, Bevy 0.20 or transformers 5. Pin its version and keep its migration guide in the repo.

   Evidence and its strength: [agent-difficulty.md](agent-difficulty.md).
7. **Split across languages only for one of three reasons:** a measured hot path, a library that exists only in another language, or a UI that needs the web. Try a process boundary, such as JSON over stdio or HTTP, before an in-process binding. Give the boundary one schema and one `just` gate that rebuilds every side. See [mixing-languages.md](mixing-languages.md).
8. **Write the decision record** in the same turn, as described below.

## Defaults by component type

When no library decides, use these defaults.

| Component | Default | Second choice | Avoid |
|---|---|---|---|
| CLI run often, or from hooks and keybinds | Rust with clap | Go, after building a gate for it | Python with heavy imports |
| CLI run rarely, or wrapping Python libraries | Python with cyclopts or argparse, installed with `uv tool install` | Rust | Bash past 100 lines |
| Long-running daemon or local service | Rust with tokio and axum | Python with FastAPI if it wraps Python libraries | Go, unless you will build a gate for it |
| Desktop glue, systemd units, git and agent hooks | Bash, checked by shellcheck | Python with `uv run --script` | POSIX sh unless Bash is missing |
| OCR, document or ML pipeline | Python | Rust for a measured hot step behind PyO3 | Rust or Go for the whole pipeline |
| Web app | Python FastAPI API with a TypeScript React UI, types generated from OpenAPI | TypeScript end to end, if no Python library is needed | SvelteKit 3 or Solid 2 for now: agents do not know them yet |
| Desktop app | Qt 6 with PySide6 or C++ | egui over a Rust core for a quick tool; C# with GTK 4 for a standard-controls app | Tauri, Wails and other WebKitGTK webviews on Hyprland with NVIDIA |
| Terminal UI | Ratatui | Textual over a Python core, if slow maintenance is acceptable; Bubble Tea v2 over a Go core | Textual when the core is not Python |
| Typed service with auth, OpenAPI or gRPC, wrapping no Python library | Rust with axum | C# with ASP.NET Core, or Java when a JVM library decides it, after building a gate | Rails or Laravel: neither can use the owner's Python libraries |
| Sideloaded Android utility | Kotlin with Jetpack Compose | Flutter, only for one UI shared with the desktop | A stack whose builds F-Droid cannot reproduce, since you install only verified APKs |
| Logic shared between phone and desktop | A Rust crate exposed to Kotlin through UniFFI | Kotlin Multiplatform | Two copies of the logic |
| Sensor or device firmware | ESPHome YAML | Rust with esp-hal and embassy | Firmware tested only by compiling it: flash it and read the serial output |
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

The page-split tool runs once per scanned page from a watch hook, so start-up time matters.
It only cuts images and writes files; it calls no OCR or ML library. The owner asked for one binary.

## Considered options

- Rust with the `image` crate and clap, chosen
- Python with Pillow, rejected: a new Python process per page costs at least 14 ms before any import, and there is no single binary
- Go, rejected: no strict gate in the owner's plugins yet, and weaker agent results on current benchmarks

## Decision outcome

Rust, because start-up and a single binary decide this tool and no library pulls toward Python.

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
