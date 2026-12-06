# Choosing a language for a component

**Let the library that does the hard part choose the language. When none does, use Rust for fast tools and the game engine, Python for OCR, document and ML pipelines, TypeScript for UIs, and Bash for short glue.** Frontier agents resolve Rust tasks at least as often as Python ones on the newest repository benchmark, Claw-SWE, which is one harness with about 42–50 tasks per language. Rust's cost lies elsewhere: slow rebuilds, invented crate names and breaking 0.x libraries. Go scored lowest in that harness; treat that as a caution, not a property of Go. Java and Kotlin also score well. Frontier agents solve most tasks in less common languages too, though those scores come from repaired tests, so agent difficulty rarely rules a language out on its own. Keep one language per component unless a measured hot path, a library found only elsewhere, or a web UI forces a second. Record every choice as a decision record.

This is reference material for later work, not for the first release of sprawl or agent-runs. It was researched on 2026-11-24 in two rounds. The first round's 13 agents covered the owner's own languages and areas, and two checkers corrected 4 of 32 claims. The owner found that round too narrow: it had ruled Java out in one line, on desktop grounds alone. A second round of 10 agents covered the JVM and .NET languages, functional, data and web languages, newer systems languages, mobile and embedded work, wider agent evidence and industry practice. Two more checkers corrected 5 of 28 claims and found 1 unsupported. The owner then asked what languages and runtimes are good and bad at in themselves, apart from agents. A third round of 10 agents covered runtime families, concurrency and safety, language design and published benchmarks. One of them measured every installed runtime on this machine. One checker corrected 2 of 18 claims.

Versions and benchmark results date fast, so recheck them before relying on them.

## Thirteen notes, and the question each answers

| Note | Question it answers |
|---|---|
| [decision-guide.md](decision-guide.md) | What to check, in order, before picking a language, and how to record the choice so the decision-record lint can check it |
| [why-and-when-each-language.md](why-and-when-each-language.md) | What each language is good at, what it costs, and the signals that decide it: Rust, Python, TypeScript, Go, C++, C, Zig, Bash and POSIX sh, C#, and the ones ruled out |
| [agent-difficulty.md](agent-difficulty.md) | How hard each language is for LLM agents, from benchmarks, compile-error studies, API-churn studies and the owner's own repos |
| [frameworks-and-libraries.md](frameworks-and-libraries.md) | The libraries per area, with license, last release and how agents handle them: desktop GUI, terminal UI, web, CLIs, OCR and documents, image and ML, game engines, IPC and RPC, packaging |
| [jvm-and-dotnet-languages.md](jvm-and-dotnet-languages.md) | When Java, Kotlin, C#, F#, Scala or Clojure is the right pick, and how they compare with Go and Rust for the same job |
| [other-languages.md](other-languages.md) | The narrow jobs where Elixir, Haskell, OCaml, Julia, R, SQL with DuckDB, Ruby, PHP, Lua, Perl, Odin, Nim and other languages win, and why the rest are ruled out |
| [mobile-and-embedded.md](mobile-and-embedded.md) | What to use for a sideloaded Android app, a core shared between phone and desktop, and microcontroller or home-automation firmware |
| [industry-evidence.md](industry-evidence.md) | What usage surveys, rewrites and memory-safety policy show about how the industry chooses languages now that agents write much of the code |
| [runtimes-good-and-bad.md](runtimes-good-and-bad.md) | What each runtime is technically good and bad at: start-up, memory, garbage collection, CPU speed, parallelism and the cost of calling C, from native code through the JVM, .NET, JavaScript engines, WebAssembly, CPython, the BEAM and shells |
| [concurrency-safety-and-design.md](concurrency-safety-and-design.md) | Which concurrency model fits which work, which bug classes each language rules out, and what each language's design makes easy or hard, such as text and Unicode, numbers, sum types and packaging |
| [performance-evidence.md](performance-evidence.md) | What published benchmarks and measurements on this machine show about speed, memory, start-up and build time, and how far to trust them. The programs are in [runtime-bench/](runtime-bench/README.md). |
| [mixing-languages.md](mixing-languages.md) | When to split a component across languages, which binding to use, and how to keep agents oriented in a mixed repo |
| [tooling-patterns.md](tooling-patterns.md) | How to build the owner's tools: why they stay web apps rather than desktop apps, the standard shape of a tool, and what to do now so it can be hosted later |

## What each language is for

| Language | Pick it for | Avoid it for |
|---|---|---|
| Rust | CLIs run often, daemons, terminal UIs, parsers, pixel work, the game engine, one-binary tools | OCR, ML training, polished native GUIs |
| Python | OCR, PDF and EPUB work, ML, data, pipeline steps, tools that wrap Python libraries | Hot loops, start-up-sensitive tools, single-binary shipping |
| TypeScript | Web UIs, webview desktop UIs | OCR, ML, CPU-heavy work, tools left alone for years |
| Bash | Short glue that runs commands and holds no structured data | Anything that parses data, keeps state, retries, branches much or deletes files |
| C++ | Quickshell, Qt and QML hosts | Wrapping a C library: Tesseract, ONNX Runtime and llama.cpp have C APIs with Rust and Python bindings |
| C# | Desktop apps with many standard controls, through GTK 4 or Avalonia; typed HTTP or gRPC services | CLIs and hooks, OCR, ML, PDF work |
| Go | Standalone network daemons and single-binary CLIs, once its gate is built | GUI, ML, OCR, PDF, the game engine |
| Java | A JVM-only library such as PDFBox, Tika, Lucene or Kafka, or a long-lived typed service | CLIs, terminal UIs, OCR, ML, Hyprland desktop apps |
| Kotlin | Android apps, code shared with Android, JVM services | CLIs, OCR and ML, Linux-only UIs |
| Narrow tools | Lua where a host embeds it; SQL in DuckDB for corpus statistics; R for statistics Python lacks; ESPHome for sensors | Everything else; see other-languages.md |
| Ruled out | Zig, Swift outside Apple, Dart unless one UI must span phone and desktop, F#, Scala, Gleam, OCaml, Nim, Crystal | Everything here |

## What each runtime is good and bad at

The runtime, not the language, decides how fast a program starts, how much memory it holds, how long it pauses and how many cores it can use. Local figures were measured on this machine on 2026-11-24 under heavy load, so treat gaps under 1.3x as ties. Benchmarks Game ratios were read off a log-scale chart, about ±5–10%, and come from hand-tuned programs, so they overstate everyday gaps. Details and sources are in [runtimes-good-and-bad.md](runtimes-good-and-bad.md) and [performance-evidence.md](performance-evidence.md).

| Runtime | Good at | Bad at |
|---|---|---|
| Native code: C, C++, Rust, Zig | Starting in under 1.5 ms, top CPU speed, no garbage-collection pauses, calling C for free | Slow builds in C++ and Rust; memory bugs in C and C++; musl's allocator made one 28-thread program 2.8x slower in one project's report |
| Go | Small static binaries, cheap goroutines for many connections, fast builds, a predictable garbage collector | Calls into C cost 20–170 ns and break easy cross-compiling; about 3.4x the fastest program on the Benchmarks Game |
| JVM | Long-running services, huge heaps with pauses under 1 ms on ZGC, the best profiling, every core from one process | Framework start-up in seconds; 909 MB for the local word count, with the default heap ceiling and one string per word; small default heaps in containers |
| .NET | Numeric and memory-tight code, value types, Native AOT for fast-starting binaries | Native AOT served about 11% fewer requests in Microsoft's ASP.NET Core 8 lab of 2023 (762k to 681k requests/s) and drops runtime code generation |
| Node and other JavaScript engines | Thousands of waiting connections on one event loop, web UIs, fast JIT for a dynamic language | One JavaScript thread for CPU work; 18–26 ms start-up; 629 MB for the local word count, building one string per word |
| WebAssembly | Sandboxed plugins, portable code; instances start in microseconds after compiling, in one 2022 measurement | 1.45–1.67x slower than native for C and C++; `wasi-threads` is legacy and unstable, so plan on single-threaded guests for portability, though Wasmtime supports shared memory in core Wasm |
| CPython | Gluing native libraries such as NumPy, PyTorch and polars; quick start for a dynamic language | Pure-Python loops about 70x the fastest program on the Benchmarks Game; the GIL limits CPU parallelism unless you use processes or the free-threaded build |
| Lua and LuaJIT | Embedding inside a host, start in about 1 ms (0.7 ms minimum), LuaJIT's fast FFI | Few libraries for standalone tools; LuaJIT stays on Lua 5.1 rules |
| BEAM: Erlang and Elixir | Fair latency under load, per-process heaps, supervision and restarts | Arithmetic about 131x the fastest program on the Benchmarks Game; boot in about 0.1–0.5 s, published, not measured here |
| Bash, dash and busybox | Starting other programs, pipelines, glue | Loops: each external command costs about 0.5 ms, and awk ran the same loop 28–70x faster |

## Eleven findings that should change how agents work

- **A compiler moves failures earlier.** In one study of seven small or older models, Rust produced the most compile failures by raw count. Compiler-feedback loops repaired 74–98% of such failures across three studies. On one translation benchmark, few failing Rust programs ran and gave a wrong answer, but no study gives a clean rate of code that runs and is wrong. So a fast type checker or compiler catches problems early, while tests still decide correctness.
- **Less common languages are no longer a large handicap for frontier agents.** In the Longtail-SWE paper (November 2026), Opus 5.5 solved 81.5% of 202 repository tasks across 13 less common languages, while the open Qwen 3.6 27B solved 16.7%. Those scores use tests the authors repaired, and the public board has since moved to 82.0% for Opus 5.5, so read this as a hint of parity, not proof. Languages with almost no public code, such as Gleam and MoonBit, still score at most 1.1% on one hard benchmark.
- **Strong types do not measurably help agents on their own.** No study controls for training-data volume. Small-task and repository results disagree: GPT-5 scored 42.3% in Haskell against 61.1% in Java on one functional-programming benchmark, while on Longtail-SWE frontier models scored 92.9–95.2% in Haskell. Still prefer a compiler where a wrong answer is expensive, because it moves failures earlier.
- **Types catch only part of it.** A type checker would have caught about 15% of real JavaScript bugs, and mypy about 15% of real Python bug fixes. Tests still carry most of the weight.
- **Agents trip on post-cutoff releases.** On Rust APIs that changed after their training cutoff, models scored 32.5% against 56% on older ones. Many libraries broke in 2025 and 2026, including Typer 0.29, zbus 6, Bevy 0.20, transformers 5, TypeScript 7 and the MCP spec of 2026-07-28. Pin versions and keep the migration guide in the repo.
- **Agents invent dependencies.** In one study, 22% of crate references in generated Rust named crates that do not exist. Check every new dependency name against its registry.
- **C++ from agents needs sanitizers.** One 2026 study found AI-written C++ about twice as likely as human code to trip AddressSanitizer or UndefinedBehaviorSanitizer, while static analysis rated both equally safe. The study used open models of 27B–70B parameters.
- **Agent-written firmware compiles and then misbehaves.** On real boards, 28 of 39 first-attempt failures without expert notes compiled fine. Test firmware by flashing it and checking its behaviour; a line on the serial port cannot verify a physical output.
- **Shell from agents can delete homes.** At least six Claude Code issues report a deleted home directory. Two had causes shellcheck cannot see. Glue that deletes files deserves a review by eye.
- **The owner's repos show no language that agents handled clearly worse.** The failure that shows up in every language is size and duplication: an 11,043-line Python module, a 1,134-line React component, and about 64 atomic-write and 67 file-hash definitions across 15 to 18 repos.
- **A stale compiled extension is a recurring, silent failure in mixed-language repos.** Several issue reports show it. A gate that rebuilds every side, and a check that fails when the built file is older than its sources, prevent it.

## Licenses to check first

AGPL or GPL changes what you may ship. PyMuPDF, the `mupdf` crate, go-fitz and EbookLib are AGPL. The Rust `epub` crate is GPL-3, though other Rust EPUB crates are permissive. Slint is GPL-3, royalty-free with attribution for desktop, mobile and web apps, or commercial; the royalty-free license does not cover embedded use. UniFFI is MPL-2.0. Nuitka is AGPL with an exception for created binaries. Marker and Surya code is Apache-2.0, but their model weights are free only for research, personal use and organizations under $5M. Details are in [frameworks-and-libraries.md](frameworks-and-libraries.md).

## How this was researched

- Seven agents covered one language group each: Rust; Python; TypeScript; Go; C++, C and Zig; Bash and POSIX sh; and C#, Kotlin, Swift and others.
- Two agents covered agent difficulty: one on published benchmarks and studies, one on the owner's repos.
- Three agents covered library areas: desktop GUI and terminal UI; web, CLIs, IPC and packaging; OCR, ML and game engines.
- One agent covered mixing languages.
- Two checker agents then re-opened the primary sources for 15 benchmark claims and 17 ecosystem claims.
- Four writer agents combined the drafts into the notes, applying every correction. The decision guide and this summary were written from the notes.
- In the second round, 10 agents covered Java and the JVM; Kotlin, Scala and Clojure; C# and F#; Elixir, Erlang, Gleam, Haskell and OCaml; Julia, R, Mojo and SQL; Ruby, PHP, Lua and Perl; newer systems languages; mobile and embedded; agent evidence for all of these; and industry evidence.
- Two checkers re-opened primary sources for 16 benchmark and 12 ecosystem claims. The shared web-search budget ran out partway through this round, so these notes carry more "(unverified)" marks.
- Six writers built four new notes and widened the per-language and agent-difficulty notes.
- In the third round, 10 agents worked. Six covered runtime families: native code; compiled with garbage collection or automatic reference counting (ARC); the JVM and .NET; JavaScript and WebAssembly; dynamic interpreters; and the BEAM, Julia, R and shells. Three covered concurrency and safety, language design and published benchmarks. One measured every installed runtime on this machine.
- One checker re-opened primary sources for 18 runtime claims and corrected 2.
- Four outside reviews, two on the decisions and two on the runtime notes, then checked the notes against their sources: Codex on [the decisions](reviews/codex-decisions.md) and [the runtimes](reviews/codex-runtimes.md), and Grok on [the decisions](reviews/grok-decisions.md) and [the runtimes](reviews/grok-runtimes.md). Their corrections were applied the same day: the decision guide now uses the round-robin start-up figures and carries the benchmark caveats from the long notes.
- Three writers built the three new notes on runtimes, concurrency and design, and performance.

The work built on the earlier growth-checks research in [../growth-checks/](../growth-checks/), especially `existing-tools-and-skills.md`, `tools-and-limits.md` and `design-and-refactoring-tools.md`. It does not repeat their tool lists.

Each research note ends with its own "Not verified" list and its sources. The decision guide and this summary draw on those notes and carry no separate lists. Claims taken from search snippets, or stated from memory, are marked "(unverified)". No paid calls were made, and no personal identifier was sent to an outside service.
