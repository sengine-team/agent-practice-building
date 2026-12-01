# Review of the language-choice decisions

## Verdict

Trust these notes for the big placement: Python where the OCR and ML libraries live, Rust where a single fast binary is the point, TypeScript for a web UI, Bash only for short glue, and C++ only inside a C++ host. Do not trust the decision guide's agent rankings, its start-up numbers, or its Slint license line without looking again. Those are the parts that overread a benchmark, or that the same folder already contradicts. The biggest problem is the guide. It turns one harness and one repaired long-tail benchmark into rules, while the longer notes are more careful and the later start-up runs retire the figures the guide still uses. Keep the guide's order of checks. Put build time and the language gate back into every choice, including a choice a library already settled.

Checked on 2026-11-24 against the Claw-SWE HTML, the Longtail-SWE HTML and its public board, the Slint license pages, the PyMuPDF and Surya license statements, the `epub` and `uniffi` crate pages, the Rust 1.100 changelog, the TypeScript 7.0 write-ups, and the start-up table in `performance-evidence.md`. Library versions in the long tables were not rechecked one by one.

## Wrong or doubtful claims

- `decision-guide.md:34` and the example at `decision-guide.md:107` say Python 3.14 takes 14 ms with site-packages, and that a new Python process costs at least 14 ms before any import. The same day's round-robin runs, which `why-and-when-each-language.md:40` says supersede those spot checks, measure a Python hello at 6.6 ms minimum and 9.2 ms mean, and Python with `-I -S` at 5.0 ms minimum and 7.4 ms mean. Rust on that run is 0.5 ms minimum, not the guide's published 1–4 ms. The guide still points at the retired figures. Source: `performance-evidence.md` in this folder, the hello table and the paragraph under it. High confidence.

- `decision-guide.md:32` and `README.md:75` say Slint is GPL-3 or commercial. Slint's own pages list three licenses: GPLv3, a royalty-free license for proprietary desktop, mobile, and web apps with attribution, and a paid license. The royalty-free license does not cover embedded systems. `frameworks-and-libraries.md:297` already states all three. The two pages a person would follow drop the one that makes a proprietary desktop app free. Source: https://slint.dev/faqs and https://slint.dev/blog/making-slint-desktop-ready. High confidence.

- `README.md:3`, `decision-guide.md:44`, and `agent-difficulty.md:5` treat Opus 5.5 at 81.5% on Longtail-SWE as evidence that a 2026 frontier agent handles less common languages about as well as mainstream ones. The 81.52% figure matches Table 1 of the paper. What the notes leave out is section 5.2: on 63 tasks whose wording did not change, the same Opus 5.5 patches score 38.1 points higher after the tests were repaired, 67.2% Pass@1 on the repaired tests. The repair was informed by stored attempts from those models. A score on repaired tests is not parity with Claw-SWE. `agent-difficulty.md:123` does say the two sets only suggest parity. The guide and the README drop that caution. Source: https://arxiv.org/html/2611.10304 (Table 1, Table 2, section 5.2). High confidence.

- `decision-guide.md:44` says Opus 5.5's weakest Longtail languages were F# at 66.7, Swift at 69.2, and Dart at 71.4. Table 2 of the paper matches those three cells, with 14 Dart tasks. The project's own v1.2 board, read the same day, shows Opus 5.5 at 82.0 overall and Dart at 78.6. On that board Dart is not in the bottom three. Elixir at 75.4 is lower. A rule that names Dart is already behind the board the paper's authors publish. Source: https://arxiv.org/html/2611.10304 Table 2 and https://longtail-swe.com/. High confidence that the two pages disagree.

- `decision-guide.md:43` and `agent-difficulty.md:93` say to expect weaker agent results in Go because Go was the worst language for all 11 models on Claw-SWE, at 33.3–64.3%. The table cells the notes print match Table F.2, including GPT 5.5 at 61.9 on Go and 93.0 on Rust, and the dataset card confirms the set sizes (Go 42, Rust 43, Python 50). The paper is also a harness study: with one model held fixed, OpenClaw's adapter moved GLM 5.1 from 19.1% to 73.4%. Every language column is that one harness on a few repositories. The gap is too large to be a couple of tasks, and the cause is still unknown, which `agent-difficulty.md:316` says. The guide states it as a fact about Go. Source: https://arxiv.org/html/2606.12344 Table F.2 and https://huggingface.co/datasets/TokenRhythm/Claw-SWE-Bench. High confidence on the numbers, high confidence that the language conclusion does not follow.

- `decision-guide.md:19` says Qt 6.12 LTS is the most complete toolkit on Hyprland. `frameworks-and-libraries.md:41` says tray icons and accessibility on Hyprland were not verified. The guide promotes an unverified point to a reason to settle the language. Source: the library note in this folder. High confidence that the guide overclaims the note. The Wayland quality of Qt itself was not rechecked on the web.

- `frameworks-and-libraries.md:278` says to use `cargo install --locked`. The Rust 1.100.0 changelog, dated 2026-11-12 and cited elsewhere in these notes, says `cargo install` now uses the lockfile inside the crate tarball by default and that `--locked` is a no-op. Source: https://releases.rs/docs/1.100.0/. High confidence.

- `why-and-when-each-language.md:452` rules Haskell out because GPT-5 scored 42.3% on Haskell and 61.1% on Java in FPEval. `why-and-when-each-language.md:449` rules Scala out from an AutoCodeBench gap the notes elsewhere call a translation artifact. `agent-difficulty.md:322` says to judge a language by 2026 repository results, not by those small-task scores. On Longtail-SWE Table 2, Haskell is 92.9 for Opus 5.5 and 95.2 for GPT 6.1 Sol, and Scala is 87.0 for Opus 5.5. The jobs here may still not need either language. The scores used to rule them out are the ones the notes say not to trust. Source: https://arxiv.org/html/2611.10304 Table 2. High confidence on the contradiction.

## Decisions you would change

- The daemon row in `decision-guide.md:61` says to avoid Go unless a gate is built. Keep the gate. Drop the ban. For a long-running network service with no C library, Go is the better fit: small static binary, cheap tasks, fast rebuilds. The Claw-SWE column is a caution, which is what `agent-difficulty.md:316` already says, and it is not a reason to prefer Rust for every daemon.

- The typed-service row in `decision-guide.md:67` defaults to Rust with axum for a service that needs auth, OpenAPI, or gRPC. That row breaks the guide's own first rule. The hard part is a framework that already has those pieces. ASP.NET Core and a JVM framework have them. Axum does not. After a gate exists, pick the framework that contains the hard part. Use Rust when the hard part is the protocol or the hot path, not when the hard part is auth and an API document.

- `decision-guide.md:42` says to treat Rust as no handicap for agents. The Claw-SWE resolve rates support a narrower claim: frontier agents finish Rust tasks at least as often as Python in that harness. They do not support "no price". The price is elsewhere. Rebuilds are slow, agents invent crate names, and the 0.x libraries the guide recommends keep breaking. For a small tool that agents will rebuild all day, a fast Go or Python loop can be the better choice even when Rust wins the benchmark.

- Steps 3 and 4 always run, and step 6 does not. If a library settles Java, Kotlin, C#, or Go, the guide never reaches "build a gate first". Make the gate check run every time, the way the license check does. A library can force the language. It should not skip the gate.

- Step 4 should quote the round-robin hello numbers and say the old 14 ms figure is retired. Python's interpreter starts in the same band as a few milliseconds. Importing a heavy library is the cost that still rules Python out of a per-page hook or a keybind. The example record should use that split, and it should not reject Go for "weaker agent results". Reject Go there for the missing gate, if the gate is still missing.

- The license step should copy the library note on Slint: GPL-3, royalty-free with attribution for desktop, mobile, and web, or commercial. A proprietary desktop tool can use the royalty-free license. Embedded use cannot.

- Rule Haskell, Scala, and Swift out because nothing in this stack needs them and the libraries are elsewhere. Do not rule them out with FPEval or with machine-translated AutoCodeBench items. Keep the Longtail hint that F# and Swift were weak for Opus 5.5 on 13 to 16 tasks, and call it a hint.

- The Bash cutoff of about 100 lines is Google's style-guide line, and these notes say no measured basis for it was found. Keep the real tests already in the guide: structured data, heavy branching, and anything that deletes files. Call 100 lines a prompt to rewrite, not a measured cliff.

## Missing

The checklist never asks how long agents will wait to compile and test. That cost decides Rust against Go or Python for small tools, and the performance note already has the shape of it. Resident memory is missing too. The local word-count runs put a JVM near 900 MB and Node near 630 MB, which matters when many tools stay up.

The guide does not say what to do when two rows in step 2 both match, such as a Python layout model and PDFBox or Tika in one pipeline. It also omits Electron as the web-tech desktop path. The library note says Electron avoids the WebKitGTK bugs that rule out Tauri and Wails on this machine. The defaults table only says to avoid those webviews.

npm's 2026 supply-chain record is a real cost of choosing TypeScript, and only the TypeScript section says so. UniFFI is MPL-2.0, confirmed at https://crates.io/crates/uniffi, and the phone-and-desktop default never flags it. The crate named `epub` is GPL-3.0-or-later, confirmed at https://crates.io/crates/epub, but other Rust EPUB crates are permissive, so that license need not force a move to Python.

Before the guide accepts a less common language on the 81.5% figure, it should say the tests were repaired and the public board has already moved. It should also say what `agent-difficulty.md` already admits: there is no measurement of maintenance over months, and one-shot resolve rates do not choose a language that has to live for years.

Step 6 says not to pick a language for its type system. The agent note also says to prefer a compiler when a wrong answer is expensive, because types catch a real slice and tests catch the rest. The guide kept only the first sentence.

## What is good and should stay

The order of the checklist is right. Name the library that does the hard part, read its license, then ask how the program has to start, ship, and use CPU. Stay in the component's language unless there is a measured hot path, a library that exists only in another language, or a UI that has to be the web. Prefer a process that speaks JSON to an in-process binding, and fail the gate when a built extension is older than its sources. That is the failure these notes document best.

Python for OCR, documents, and ML should stay. The deciding libraries are Python-first, and the license warnings that matter checked out: PyMuPDF is AGPL or a paid Artifex license (https://pymupdf.io/licensing), and current Surya weights are free for research, personal use, and organizations under $5M (https://github.com/datalab-to/surya). C++ only for a C++ host or a C++-only API should stay, and so should sanitizers on agent-written C++. Zig as application code should stay out, with `zig cc` kept as a cross-compiler. Bevy should stay off the engine. The Rust server and the web client are the stack that already exists.

Pinning a post-cutoff library and keeping its migration notes in the repo should stay. So should the Android row (Kotlin, and builds that can be reproduced), the firmware row (flash the board and read the serial line), and DuckDB for corpus counts. The decision record should stay too: two options, a reason for each rejection, and a new record when the language changes. Bringing Java back for JVM-only libraries, after an earlier draft dropped it on desktop grounds, was the right correction.

The long notes are better than the guide. They print the benchmark tables, they mark conflicts, and they say when a figure is unverified. The Claw-SWE cells that were checked match the paper. The Longtail cells that were checked match the paper's Table 2, as distinct from the newer board. Rust 1.100.0 on 2026-11-12 and TypeScript 7 with `strict` on by default from 2026-07-08 match the release write-ups (https://blog.rust-lang.org/2026/11/12/Rust-1.100.0/ and https://devblogs.microsoft.com/typescript/announcing-typescript-7-0/). Use those notes as the evidence. Make the guide quote them, including the places they already disagree with themselves.
