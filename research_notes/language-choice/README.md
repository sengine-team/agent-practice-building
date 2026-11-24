# Choosing a language for a component

**Let the library that does the hard part choose the language. When none does, use Rust for fast tools and the game engine, Python for OCR, document and ML pipelines, TypeScript for UIs, and Bash for short glue.** Agents no longer pay a clear price for picking Rust: on the newest repository benchmarks it scores at or near the top. Go scores lowest there, though its task sets are small. Keep one language per component unless a measured hot path, a library found only elsewhere, or a web UI forces a second. Record every choice as a decision record.

This is reference material for later work, not for the first release of sprawl or agent-runs. It was researched on 2026-11-24 by 13 parallel research agents. Two more agents then checked 32 key claims against primary sources. Four claims were corrected and none was unsupported. Versions and benchmark results date fast, so recheck them before relying on them.

## Five notes, and the question each answers

| Note | Question it answers |
|---|---|
| [decision-guide.md](decision-guide.md) | What to check, in order, before picking a language, and how to record the choice so the decision-record lint can check it |
| [why-and-when-each-language.md](why-and-when-each-language.md) | What each language is good at, what it costs, and the signals that decide it: Rust, Python, TypeScript, Go, C++, C, Zig, Bash and POSIX sh, C#, and the ones ruled out |
| [agent-difficulty.md](agent-difficulty.md) | How hard each language is for LLM agents, from benchmarks, compile-error studies, API-churn studies and the owner's own repos |
| [frameworks-and-libraries.md](frameworks-and-libraries.md) | The libraries per area, with license, last release and how agents handle them: desktop GUI, terminal UI, web, CLIs, OCR and documents, image and ML, game engines, IPC and RPC, packaging |
| [mixing-languages.md](mixing-languages.md) | When to split a component across languages, which binding to use, and how to keep agents oriented in a mixed repo |

## What each language is for

| Language | Pick it for | Avoid it for |
|---|---|---|
| Rust | CLIs run often, daemons, terminal UIs, parsers, pixel work, the game engine, one-binary tools | OCR, ML training, polished native GUIs |
| Python | OCR, PDF and EPUB work, ML, data, pipeline steps, tools that wrap Python libraries | Hot loops, start-up-sensitive tools, single-binary shipping |
| TypeScript | Web UIs, webview desktop UIs | OCR, ML, CPU-heavy work, tools left alone for years |
| Bash | Glue under about 100 lines with no structured data | Anything that parses data or branches much |
| C++ | Quickshell, Qt and QML hosts | Wrapping a C library: Tesseract, ONNX Runtime and llama.cpp have C APIs with Rust and Python bindings |
| C# | Desktop apps with many standard controls, through GTK 4 or Avalonia | CLIs that Rust or Python already cover |
| Go | Network daemons and single-binary CLIs, if a gate is built for it first | GUI, ML, OCR, PDF, the game engine |
| Zig, Swift, Java, Kotlin, Dart | Kotlin for Android only; Zig's toolchain only as a C cross-compiler | Everything else here |

## Eight findings that should change how agents work

- **A compiler moves failures earlier.** In one study of seven small or older models, Rust produced the most compile failures by raw count. Compiler-feedback loops repaired 74–98% of such failures across three studies. On one translation benchmark, few failing Rust programs ran and gave a wrong answer, but no study gives a clean rate of code that runs and is wrong. So a fast type checker or compiler catches problems early, while tests still decide correctness.
- **Types catch only part of it.** A type checker would have caught about 15% of real JavaScript bugs, and mypy about 15% of real Python bug fixes. Tests still carry most of the weight.
- **Agents trip on post-cutoff releases.** On Rust APIs that changed after their training cutoff, models scored 32.5% against 56% on older ones. Many libraries broke in 2025 and 2026, including Typer 0.29, zbus 6, Bevy 0.20, transformers 5, TypeScript 7 and the MCP spec of 2026-07-28. Pin versions and keep the migration guide in the repo.
- **Agents invent dependencies.** In one study, 22% of crate references in generated Rust named crates that do not exist. Check every new dependency name against its registry.
- **C++ from agents needs sanitizers.** One 2026 study found AI-written C++ about twice as likely as human code to trip AddressSanitizer or UndefinedBehaviorSanitizer, while static analysis rated both equally safe. The study used open models of 27B–70B parameters.
- **Shell from agents can delete homes.** At least six Claude Code issues report a deleted home directory. Two had causes shellcheck cannot see. Glue that deletes files deserves a review by eye.
- **The owner's repos show no language that agents handled clearly worse.** The failure that shows up in every language is size and duplication: an 11,043-line Python module, a 1,134-line React component, and about 64 atomic-write and 67 file-hash definitions across 15 to 18 repos.
- **A stale compiled extension is a recurring, silent failure in mixed-language repos.** Several issue reports show it. A gate that rebuilds every side, and a check that fails when the built file is older than its sources, prevent it.

## Licenses to check first

AGPL or GPL changes what you may ship. PyMuPDF, the `mupdf` crate, go-fitz and EbookLib are AGPL. The Rust `epub` crate is GPL-3, and Slint is GPL-3 or commercial. Nuitka is AGPL with an exception for created binaries. Marker and Surya code is Apache-2.0, but their model weights are free only for personal use and organizations under $5M. Details are in [frameworks-and-libraries.md](frameworks-and-libraries.md).

## How this was researched

- Seven agents covered one language group each: Rust; Python; TypeScript; Go; C++, C and Zig; Bash and POSIX sh; and C#, Kotlin, Swift and others.
- Two agents covered agent difficulty: one on published benchmarks and studies, one on the owner's repos.
- Three agents covered library areas: desktop GUI and terminal UI; web, CLIs, IPC and packaging; OCR, ML and game engines.
- One agent covered mixing languages.
- Two checker agents then re-opened the primary sources for 15 benchmark claims and 17 ecosystem claims.
- Four writer agents combined the drafts into the notes, applying every correction. The decision guide and this summary were written from the notes.

The work built on the earlier growth-checks research in [../growth-checks/](../growth-checks/), especially `existing-tools-and-skills.md`, `tools-and-limits.md` and `design-and-refactoring-tools.md`. It does not repeat their tool lists.

Each research note ends with its own "Not verified" list and its sources. The decision guide and this summary draw on those notes and carry no separate lists. Claims taken from search snippets, or stated from memory, are marked "(unverified)". No paid calls were made, and no personal identifier was sent to an outside service.
