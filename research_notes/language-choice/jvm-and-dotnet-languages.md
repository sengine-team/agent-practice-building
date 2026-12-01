# Java, Kotlin, Scala, Clojure, C# and F#: when each fits a component

Java and Kotlin each earn a real place, C# earns a wider one than the first round gave it, and Scala, Clojure and F# stay out except in narrow cases. Agents write Java and Kotlin well, and the JVM's start-up problem is mostly gone for small programs. All six still lose to Rust for CLIs and to Python for OCR and ML.

Parallel research agents did the work on 2026-11-24, checking versions against Maven Central, NuGet and official sites that day. This note corrects the earlier one-line dismissal of Java. The earlier note in [why-and-when-each-language.md](/mnt/work/projects/agentic-building/research_notes/language-choice/why-and-when-each-language.md) called Java "ruled out" and Kotlin "Android only"; this note replaces those two bullets. Its C# finding for desktop apps still stands.

- **Java:** pick it when a JVM-only library decides the job, such as Lucene, Tika, PDFBox, Kafka or Flink, or for a long-running typed service with many integrations that should still compile in ten years.
- **Kotlin:** pick it for Android, for logic shared between an Android app and a desktop or server component, and for a new JVM service where null safety and coroutines pay off.
- **C#:** pick it for a typed HTTP or gRPC service that wants one framework with everything built in, for a Linux desktop app with many standard controls, and for work inside existing .NET code such as Pinta plugins or a Godot desktop game.
- **F#:** pick it only for a small domain model or parser the owner writes by hand; agent evidence is thin and weak.
- **Scala:** pick it only to join an existing Scala, Spark or Pekko codebase.
- **Clojure:** do not use it as a main language. **Babashka** is a reasonable Bash replacement for data-heavy glue scripts.

## Side-by-side summary

| Language | Pick it for | Avoid it for | Start-up, measured or published | Distribution | Agent evidence |
|---|---|---|---|---|---|
| Java | JVM-only libraries; long-running typed services | CLIs, TUIs, Hyprland desktop apps, OCR and ML | 15 ms hello world with default CDS, measured here | Fat JAR plus system JDK; jlink runtime from 56 MB; Native Image binary | 86.0% on Claw-SWE-Bench for GPT 5.5 and for Claude Opus 4.7 (2026) |
| Kotlin | Android; code shared with Android; JVM services | Often-run CLIs; Linux-only UIs; OCR and ML | Same JVM as Java; 0.5–2 s for a JVM tool, one issue's estimate (unverified) | Same as Java; jpackage bundle about 120–180 MB (estimate); Kotlin/Native binary | 75.3% for Claude Code with Opus 5.5 high, Kotlin Benchmark leaderboard, updated 2026-11-20 |
| C# | Typed services with auth, OpenAPI and gRPC built in; desktop apps with many controls | CLIs Rust already covers; OCR, ML and PDF work; browser games | 7 ms Native AOT hello world, published; 39 ms framework-dependent | Native AOT binary about 1 MB; 11.60 MB AOT container; `dotnet tool` | 47.3% on SWE-Sharp-Bench for OpenHands with GPT-5, entries dated 2025-08-31 |
| F# | A small hand-written domain model or parser | Agent-written code | Same runtime as C#; not measured | Same as C# | 66.7% for Opus 5.5 high on Longtail-SWE, Nov 2026, its weakest of 13 languages |
| Scala | Joining existing Scala, Spark or Pekko code | Any new component | JVM; not measured | Same as Java; scala-cli scripts | 50.3 for Opus 4 in reasoning mode on machine-translated AutoCodeBench problems, Aug 2025, against 72.5 for Kotlin; 87.0 for Opus 5.5 on Longtail-SWE repository tasks |
| Clojure / Babashka | Babashka for JSON and file glue past Bash's limit | Clojure as a main language | Babashka about 17 ms, published; JVM Clojure about a second (unverified) | Babashka is one native binary, AUR only | 82.1% for Opus 5.5 on Longtail-SWE, but 48.1% averaged over all its configurations |

## Java

Java is one of the two best languages for agents on the 2026 repository benchmark, Claw-SWE, which is one harness on different issues per language, and it hosts libraries no other language matches in documents, search and streaming. It loses on CLIs, desktop apps on Hyprland, and dense numeric code. JDK 25 is the LTS, GA 2025-09-16. JDK 27 went GA 2026-09-15, JDK 28 is due 2027-03-09, and the next LTS is expected to be JDK 29 in September 2027, by the two-year pattern.

### What Java is good at

- **Modern types.** Records, sealed interfaces and pattern matching in `switch` give sum types with exhaustive matching close to Rust enums. The releases they became final in are from memory (unverified).
- **Virtual threads.** Blocking code scales to many thousands of tasks without async code. Final since JDK 21 (unverified, from memory).
- **Structured concurrency is nearly final.** JEP 543 is Integrated for JDK 28 with no preview suffix, after previews in JDK 26 and 27.
- **C libraries without JNI.** The Foreign Function and Memory API lets java-gi bind GTK4 on OpenJDK 25 or newer, and jextract generates bindings from C headers.
- **Old code keeps running.** Old JARs usually run on new JDKs; breaks come mostly from internal APIs (unverified, from memory).
- **Free JDKs.** OpenJDK is GPLv2 with Classpath Exception. Oracle JDK 25 is free for all users under its No-Fee Terms for releases through September 2028.
- **Good Arch packaging.** `jdk-openjdk 27.u35-1`, `jdk25-openjdk 25.0.5.u8-1`, `maven 3.10.0-1` and `gradle 9.8.1-1` are in `extra`. The owner already has Temurin 21.0.13 and 25.0.4 through mise, with no global default.

### What Java costs

- **Small-program start-up is fast now.** Measured here on 2026-11-24 with Temurin 25.0.4.1, mean of 20 runs, a hello world took 15 ms with the default CDS archive, 13–14 ms with a JDK 25 AOT cache of 9.0 MB, and 29 ms with CDS off. A source launch, `java Hello.java`, took 208–233 ms, and `javac` on one file took 221–303 ms cold, in the research agent's single session.
- **Framework start-up is still slow.** JEP 544, Completed for JDK 28, adds AOT code to the Leyden cache. On five framework apps on a two-core machine, the cache alone cut start-up by about 30%, and AOT code brought the cut to about 75%. One independent test on a JDK 28 early build saw 527 ms drop to 252 ms, with the cache growing from 38 MB to 87–88 MB. The cache is skipped silently if the CPU, GC or class path differs, unless you pass `-XX:AOTMode=required`.
- **Native Image has trade-offs.** GraalVM Native Image builds one binary but needs reflection metadata and takes minutes to build. Oracle reportedly said in September 2025 that Native Image would leave its Java SE products and start-up work would move to Leyden (unverified: the Oracle blog returned 403 and only a search summary supports it). GraalVM 25.6 reached Maven Central on 2026-11-24.
- **No value classes yet.** JEP 401's first preview arrives in JDK 28. Until it is final, arrays of small objects cost a pointer and a header each, so pixel and numeric code is weaker than in Rust, C++ or C#.
- **Memory.** A JVM service idles at tens to hundreds of MB (unverified). Native Image cuts this; GraalVM's docs show a hello world at 7,620 KB max RSS.
- **Framework wiring is invisible to the compiler.** A wrong Spring annotation compiles and fails at start-up or run time (opinion).
- **Heavy build tools.** Maven 3.10.0 is current and Maven 4 is still at 4.0.0-rc-7. Gradle is at 9.9.2, built 2026-11-19. Each `mvn` call starts a fresh JVM; the daemons `mvnd` and Gradle hide most of that (unverified, no fresh numbers).
- **Desktop.** OpenJDK's AWT, Swing and JavaFX are X11 clients that run through XWayland. Native Wayland exists only in Project Wakefield branches and in JetBrains' runtime, which lacks fractional scaling. java-gi with GTK4 is the only native Wayland route from Java, at 1.0.0-RC3.
- **A sixth language** for the owner to review, with its own JDK, build tool and idioms (opinion).

### Java libraries that decide the choice

| Library | License | Version, date |
|---|---|---|
| Spring Boot | Apache-2.0 (unverified) | 4.2.0, 2026-11-19 |
| Quarkus | Apache-2.0 (unverified) | 4.0.0, 2026-11-18 |
| Javalin, small and annotation-free | Apache-2.0 (unverified) | 7.3.0, 2026-11-22 |
| Apache Lucene | Apache-2.0 | 10.6.0, 2026-10-29 |
| Apache Tika | Apache-2.0 | 4.2.0, 2026-10-25 |
| Apache PDFBox | Apache-2.0 | 3.0.8, 2026-07-08 |
| iText Core | AGPL-3.0 or commercial | 9.8.1, 2026-11-16 |
| Kafka clients | Apache-2.0 | 4.4.0, 2026-10-06 |
| Apache Flink | Apache-2.0 | 2.3.0, 2026-06-14 |
| LangChain4j | Apache-2.0 | 1.24.0, 2026-11-18 |
| ONNX Runtime Java | MIT | 1.32.0, 2026-11-13 |
| picocli, no release in 19 months | Apache-2.0 | 4.7.7, 2025-04-19 |
| TamboUI, a ratatui-style TUI | MIT | 0.7.0, 2026-11-08 |
| java-gi, GTK4 bindings | LGPL-2.1 | 1.0.0-RC3, 2026-08-04 |
| JUnit | EPL-2.0 (unverified) | 6.1.3, 2026-08-07 |

The depth is real in documents, search, streaming and enterprise backends. In OCR and ML, Java is a thin layer over the same C++ engines Python uses: Tess4J wraps Tesseract, and DJL 0.40.0 is still 0.x.

### Agents writing Java

- **Claw-SWE-Bench, 2026:** Java scored 86.0% for both GPT 5.5 and Claude Opus 4.7. Java was best for 3 of 11 models and Rust for 7; they tied for DeepSeek-V4 Pro at 79.1. This is the OpenClaw harness with a different set of issues for each language, so a rank there does not isolate a language effect.
- **SWE-bench Multilingual, 2025, SWE-agent with Claude 3.7 Sonnet:** Java 23/43 = 53.49%, second to Rust.
- **Multi-SWE-bench, 2025:** Java was the best non-Python language, 23.44 with MSWE-agent.
- **SWE-PolyBench, Apr 2025:** Java beat JavaScript and TypeScript for 6 of 8 agents. TypeScript was higher for Mistral-Large, 6.9 against 6.7, and for DeepSeek-R1-Distill-Llama-70B, 5.8 against 5.5. With Claude 3.5 Sonnet, Java scored 10.9–16.4 against Python's 20.1–24.1, although Java's fixes were the most complex.
- **AutoCodeBench, Aug 2025:** Claude Opus 4 in reasoning mode scored 55.9 on Java against 40.3 on Python. Java was one of six languages whose problems were checked by hand.
- **Training data:** Java has the most files of any language in The Stack v2, 154.28 million, against Python's 56.93 million.
- **What compiles but fails:** Java's types do not catch null errors, Spring wiring mistakes or reflection failures. One study reported Java had the highest bug rate in AI tools' output, 15.71% (unverified, snippet only).
- **Long test output hurts retries.** In one Aider run, Maven and JUnit stack traces filled the retry context and Java got 0 retry recoveries. Keep test output short.
- **Post-cutoff churn.** Spring Boot 4 moved to Spring Framework 7 and Jackson 3, whose packages move to `tools.jackson` (unverified, from memory). Quarkus 4.0 is six days old, and Helidon jumped from 4.5.x to 27. Agents still emit `javax.*` imports and JUnit 5 imports (opinion). Preview APIs change between releases, so agents should not use them.
- No practitioner reports were found; the search budget ran out.

**Choose Java when** a JVM-only library decides the job, or the component is a long-running typed service with many integrations, or a document pipeline needs PDFBox and Tika in one threaded process.

**Avoid Java when** it is a CLI, TUI or small daemon, a Hyprland desktop app, OCR or ML, or a numeric hot loop.

## Kotlin

Kotlin is more than an Android language. It can call every Java library, adds null safety and coroutines, and is the one route besides a Rust core that shares code between the owner's Android phones and the desktop. Kotlin 2.4.21 came out 2026-10-08, with 2.5.0 planned for December 2026. K2 has been the stable compiler since 2.0.0 in May 2024.

### What Kotlin is good at

- **Server side is mainstream.** In JetBrains' own survey, over 50% of Kotlin developers do backend work; of those, 61% use Spring and 51% use Ktor (vendor data). Spring Framework 7 and Boot 4 set Kotlin 2.2 as the minimum and map JSpecify nullness to Kotlin types.
- **Kotlin Multiplatform is stable** for Android, iOS, desktop JVM, server JVM and Kotlin/JS. Wasm is Beta. Compose Multiplatform UI is stable on Android, iOS and desktop.
- **Tooling outside IntelliJ.** An official Kotlin LSP and VS Code extension went Alpha on 2026-05-28, which matters for agents that read LSP diagnostics.
- **Kotlin/Native makes JVM-free binaries.** One KotlinLeeds 2026 talk rated it on par with Go for a container runtime, below Rust and C.

### What Kotlin costs

- **Gradle in practice.** Kotlin 2.4.20 and 2.4.21 are tested with Gradle 7.6.3–9.7.0 only, and Arch already ships 9.8.1. Use the wrapper and pin it. Gradle's configuration cache is still off by default until Gradle 10.
- **JVM start-up and size,** the same as Java. A jpackage bundle is about 120–180 MB against 10–30 MB for Kotlin/Native, one GitHub issue's estimates (unverified). The first round's figures were about 90–170 MB and 1.5 s.
- **Compose Desktop runs through XWayland** on Hyprland. Forcing WLToolkit crashed in the first round's test.
- **Kotlin/Native's Linux libraries are thin.** It suits small CLIs and shared logic, not GUI, OCR or ML (unverified beyond one talk).
- **Churn.** Two language releases a year. 2.4.20 renamed the `kotlin` runner to `kotlinr`.

### Kotlin libraries that decide the choice

| Library | License | Version, date |
|---|---|---|
| Ktor, HTTP server and client | Apache-2.0 | 3.6.1, 2026-10-30 |
| kotlinx-coroutines | Apache-2.0 | 1.11.0, May 2026 |
| kotlinx-serialization-json | Apache-2.0 (unverified) | 1.13.0, 2026-11-11 |
| Compose Multiplatform | Apache-2.0 | 1.12.2, 2026-10-15; 1.13.0-rc01, 2026-11-18 |
| Exposed, SQL | Apache-2.0 | 1.6.1, 2026-11-04 |
| Clikt, CLI parsing | Apache-2.0 | 5.2.1, 2026-11-18 |

### Agents writing Kotlin

- **Kotlin Benchmark leaderboard, version 2, last updated 2026-11-20:** 100 harder tasks, 30 of them from private JetBrains repositories, 30-minute limit. Claude Code with Opus 5.5 high scored 75.3%, with Fable 5.1 high 73.7%, Codex with GPT 6 Astra high 70.7%, Junie with Opus 5.5 and GPT 6 Luna 69.7%, Claude Code with Sonnet 5.5 high 68.0%, and Haiku 5.5 high 66.0%. These figures come from the kotlinlang.org leaderboard; the blog post returned 403.
- **Closed-source tasks are harder.** A search snippet gives open-source-only scores of 84.8% for Opus 5.5, which would put its closed-source rate near 53% by our arithmetic (unverified). The first-round version of [agent-difficulty.md](/mnt/work/projects/agentic-building/research_notes/language-choice/agent-difficulty.md) gave a best closed-set score of 60%, never confirmed. The two disagree and neither is confirmed.
- **Version 1, July 2026:** Claude Code with Opus 4.7 xhigh resolved 90 of 105 tasks, 85.7%. It is not comparable with version 2, and it is a vendor benchmark.
- **AutoCodeBench, Aug 2025:** Opus 4 in reasoning mode scored 72.5 on Kotlin against a 52.4 average over 20 languages; without reasoning, 75.5 against 50.9. Kotlin's problems were machine-translated and not checked, so the score may reflect easier problems.
- **Longtail-SWE, Nov 2026:** Opus 5.5 scored 77.8% on 12 Kotlin tasks.

**Choose Kotlin when** the code runs on Android, shares UI or a Kotlin-only data model with Android through Kotlin Multiplatform, or is a new Ktor or Spring service that gains from null safety and coroutines. On the JVM, pick Java when agents write most of the code, since its agent evidence is stronger. Pick Kotlin when the code is shared with Android or brevity matters.

**Avoid Kotlin when** it is an often-run CLI, a Linux-only UI, or OCR and ML. Prefer plain Java on the JVM when a framework requires it or when Kotlin's Gradle plugin lags a new JDK.

## C#

C# beats the owner's current languages in three places: typed services, desktop apps with many standard controls, and existing .NET code. .NET 10 is the LTS, supported to 2028-11-14. .NET 11 shipped 2026-11-10 as STS with C# 15, which adds union types with exhaustive `switch`. Arch's `extra` has `dotnet-sdk` 10.0.13 only, so a C# 15 project needs the .NET 11 SDK from elsewhere.

### What C# is good at

- **ASP.NET Core has everything built in.** Minimal APIs, gRPC, SignalR, auth, rate limiting, output caching, health checks and OpenAPI 3.2 ship with the SDK. `dotnet publish` builds container images without a Dockerfile.
- **It is fast.** In TechEmpower Round 23, Feb 2025, the last round before the project was archived on 2026-03-24, the bare `aspnetcore` entry ranked 35th in Fortunes at 741,878 responses per second, 55.9% of the top.
- **Native AOT.** A .NET 10 hello world is 1.06 MB and starts in 7 ms; framework-dependent it starts in 39 ms. A sample API's compressed container is 52.81 MB framework-dependent, 21.86 MB trimmed and 11.60 MB with Native AOT.
- **Linux desktop,** from the first round: Gir.Core for GTK4 and libadwaita, native on Wayland, and Avalonia 12.2.0.
- **Easy calls into Rust and C.** P/Invoke with the `[LibraryImport]` source generator calls a Rust `cdylib` with an `extern "C"` API (unverified).

### What C# costs

- **Native AOT covers only part of ASP.NET Core.** gRPC, JWT auth and health checks work; Minimal APIs and SignalR work partly; MVC, Blazor Server and OData do not. JSON needs the System.Text.Json source generator for every body type.
- **Scripts start slowly.** `dotnet run app.cs` took about 660 ms on first run and about 130 ms cached on the .NET 11 SDK, per NDepend. Cached `dnx` costs about 500–580 ms.
- **OCR, ML and PDF lag Python.** The Tesseract wrapper ships Windows DLLs only, and QuestPDF is not open source.
- **Browser games.** Godot C# projects still cannot export to the web.
- **Microsoft sets the roadmap.** The runtime, SDK and Roslyn are MIT under the .NET Foundation, but Microsoft employs most maintainers. C# Dev Kit, Visual Studio and QuestPDF are not open.

### C# libraries that decide the choice

| Library | License | Version, date |
|---|---|---|
| Grpc.AspNetCore | Apache-2.0 | 2.85.0, 2026-10-29 |
| Aspire.Hosting.AppHost | MIT | 17.0.0, 2026-11-18 |
| System.CommandLine, now stable | MIT | 3.0.0, 2026-11-10 |
| Spectre.Console | MIT | 0.57.2, 2026-07-02 |
| PdfPig, PDF text with positions | Apache-2.0 | 0.1.16, 2026-08-22 |
| QuestPDF, free under USD 1 M revenue | Own source-available license | 2026.9.2, 2026-11-12 |
| ONNX Runtime | MIT (unverified) | 1.32.0, 2026-11-13 |
| Microsoft.Extensions.AI | MIT | 11.0.1, 2026-11-21 |
| Semantic Kernel | MIT | 1.82.0, 2026-11-07 |
| Godot.NET.Sdk | MIT | 4.7.2, 2026-08-18 |

Semantic Kernel's README calls Microsoft Agent Framework, now at 1.0, its successor. One secondary source says fixes continue to at least April 2027 (unverified).

### Agents writing C#

- **SWE-Sharp-Bench, Microsoft, 150 tasks from 17 repositories:** best 47.3% by OpenHands with GPT-5, entries dated 2025-08-31. A C# fix averages 10.0 hunks and 131 lines against 2.4 hunks and 14 lines in Python, which may explain the low score better than the language does. Feature requests resolved at about 30% and bug fixes at about 45%.
- **No 2026 repository numbers exist for C#.** Multi-SWE-bench and SWE-bench Multilingual have no C# split.
- **AutoCodeBench, Aug 2025:** Opus 4 in reasoning mode scored 74.9 on machine-translated C# problems.
- **Multi-LCB, Jun 2026:** C# was the lowest language for GPT-OSS-120B, at 57.3.
- **Churn.** A model trained mid-2026 knows .NET 10 but not C# 15 unions, System.CommandLine 3.0 or Agent Framework. Pin the target framework and give the agent the release notes.

**Choose C# when** a typed service needs auth, OpenAPI, gRPC or SignalR in one framework, a Linux desktop app needs many standard controls, or the component extends existing .NET code.

**Avoid C# when** it is a CLI or hook Rust or Bash already covers, OCR, ML or PDF generation is the core, a game must run in a browser, or an AOT service needs MVC or reflection-heavy libraries.

## F#

F# is a well-kept language with full type inference, discriminated unions and units of measure, and it reaches every .NET library. F# 11 shipped with .NET 11; FSharp.Core 11.0.101 is MIT, from 2026-11-10. Its weak points for agent work are a small community, source files that compile in the order listed in the `.fsproj`, and significant indentation. C# 15 unions remove one of its main advantages.

| Library | License | Version, date |
|---|---|---|
| FSharp.Core | MIT | 11.0.101, 2026-11-10 |
| Fable, F# to JavaScript | MIT | 5.28.0, 2026-11-20 |
| Giraffe, web on ASP.NET Core | Apache-2.0 | 8.3.0, 2026-07-26 |
| Oxpecker, web | MIT | 2.1.1, 2026-08-22 |
| FsCheck, property tests | BSD-3-Clause | 3.6.0, 2026-10-21 |

**Agents writing F#.** On Longtail-SWE, Nov 2026, F# was the weakest of 13 languages for Opus 5.5 high, at 66.7% against 81.5% overall. Its average over all configurations was 50.2% (unverified). Each language there has only 12–27 tasks, so one task moves a score 4–8 points. One practitioner wrote in Dec 2025 that recent models write idiomatic F# well; that is one opinion.

**Choose F# when** the owner writes a small, self-contained domain model or parser by hand. **Avoid F# when** agents will write most of the code.

## Scala

Scala 3 has a strong type system, but nothing here needs it that Kotlin, Rust or Python lacks. Scala 3.10.1 came out 2026-11-11, and 3.9.0 is the LTS line. Arch has `sbt 2.0.11` but no `scala` or `scala-cli` package.

- **Good at:** enums, given/using, opaque and union types, and macros. scala-cli is the official `scala` command and runs single-file scripts with dependencies. Metals has an experimental MCP server for agents.
- **Costs:** the ecosystem is split between Typelevel, ZIO and Li Haoyi's plain style, so an agent must be told which one the repo uses. Akka 3 is under BSL 1.1 and needs a license key in production; Apache Pekko is the Apache-2.0 fork. Scala 3.10 broke implicit resolution and inlining, and training data mixes Scala 2 and Scala 3 idioms. About 2% of developers use Scala as their main language, from a newsletter summary of surveys (unverified).

| Library | License | Version, date |
|---|---|---|
| Cats Effect | Apache-2.0 | 3.7.1, 2026-08-24 |
| ZIO | Apache-2.0 | 2.1.27, 2026-10-13 |
| http4s | Apache-2.0 | 0.23.39; 1.0.0-M50, 2026-11-20 |
| os-lib | MIT | 0.11.10, 2026-10-27 |
| Apache Pekko | Apache-2.0 | 2.0.0, POM dated 2026-11-02 |
| Akka 3 | BSL 1.1 | production needs a license key |

**Agents writing Scala.** The evidence conflicts. On AutoCodeBench, Aug 2025, Opus 4 in reasoning mode scored 50.3 against a 52.4 average and 72.5 for Kotlin; Scala's problems were machine-translated. On FPEval, GPT-5 passed 58.36% in Scala against 61.14% in Java. On Longtail-SWE, Nov 2026, Opus 5.5 scored 87.0% on Scala, which is high. Trust the 2026 repository result more, but it rests on a few dozen tasks.

**Choose Scala when** joining an existing Scala codebase or a Spark or Pekko system someone else runs. **Avoid Scala** for any new component.

## Clojure and Babashka

Clojure is out as a main language, but Babashka fills a gap between Bash and Python. Clojure 1.12.7 is dated 2026-11-18. Babashka v1.13.230 came out 2026-11-19 and is only in the AUR, as `babashka-bin`.

- **Good at:** Babashka runs Clojure through an interpreter compiled with GraalVM; its README shows a `bb -e` call taking about 0.017 s. It bundles file, process, HTTP, JSON, CSV and YAML helpers. clojure-mcp connects Claude Code or Codex to a running REPL; its authors put the editing tools into maintenance mode because frontier models now edit Clojure reliably with built-in editors. The language barely changes, so post-cutoff breakage is low (unverified).
- **Costs:** dynamic typing with no compiler pass, so tests and REPL checks carry everything. JVM Clojure starts in about a second (unverified). Babashka supports only a preset set of Java classes, has no `deftype` and is slow in long loops. Agents dropped delimiters in 2025, and repair hooks exist for that.

| Library | License | Version, date |
|---|---|---|
| Clojure | EPL-1.0 | 1.12.7, 2026-11-18 |
| Babashka | EPL-1.0 | v1.13.230, 2026-11-19 |
| babashka/fs | EPL-1.0 | 0.5.34, date not recorded |
| next.jdbc | EPL-2.0 | 1.4.72, date not recorded |
| clojure-mcp | EPL-2.0 | version not recorded |

**Agents writing Clojure.** On Longtail-SWE, Nov 2026, Opus 5.5 scored 82.1% on Clojure, but the average over all configurations was 48.1%, the lowest of 13 languages. A hobby benchmark of 33 one-shot prompts and 10 REPL repairs, run once at low effort through Claude Code, gave Opus 4.8 33/33 and 7/10.

**Choose Babashka when** a glue script has outgrown Bash, is mostly JSON, processes and files, and would start too slowly in Python with heavy imports. Pin the version and test with `bb test`. **Avoid Clojure** as a main language; Python covers the middle ground with better agent data.

## Java, Kotlin, C#, Go or Rust for the same job

- **Typed backend service:** C# when auth, OpenAPI and gRPC should come in one framework, with an 11.60 MB AOT container. Java or Kotlin when the service needs JVM libraries; Java has the stronger agent record, Kotlin the shorter code. Go for a small service that should ship as one 2.35 MB binary. Rust when it must be the fastest or share code with the owner's Rust tools.
- **Integration-heavy service** with databases, messaging and auth: Java with Spring Boot or Quarkus when agents write most of it, since its agent evidence is stronger; Kotlin when the code is shared with Android or brevity matters. Go has no sum types, and it scored worst of all languages for all 11 models on Claw-SWE-Bench, a caution from one harness, not a property of Go.
- **CLI:** Rust. C# Native AOT starts in about 7 ms, published, against under 1 ms for Rust here, and it rules out reflection-heavy libraries. Go starts in about 1 ms here, a tie with Rust. Java needs Native Image to compete, and Kotlin needs Kotlin/Native.
- **Desktop app on Hyprland:** C# with Gir.Core or Avalonia, or Rust. Java and Kotlin desktop toolkits run through XWayland; java-gi is the only native Java route.
- **Code shared with Android:** a Rust core with Kotlin bindings from UniFFI for shared logic, which the mobile research prefers. Kotlin Multiplatform when the shared part is UI or a Kotlin-only data model. C#, Go and Java are not good fits here.

## Strict gates

The owner's plugins have no gate for Java, Kotlin or C# yet. A first component in any of them needs one written before agents work on it.

**C#.** Put these in `Directory.Build.props` and tune rules in `.editorconfig`:

```xml
<Nullable>enable</Nullable>
<WarningsAsErrors>nullable</WarningsAsErrors>
<TreatWarningsAsErrors>true</TreatWarningsAsErrors>
<AnalysisLevel>latest-all</AnalysisLevel>
<EnforceCodeStyleInBuild>true</EnforceCodeStyleInBuild>
<GenerateDocumentationFile>true</GenerateDocumentationFile>
<Features>strict</Features>
```

Add Microsoft.CodeAnalysis.NetAnalyzers 11.0.100, MIT; Roslynator.Analyzers 5.0.1, Apache-2.0; and Meziantou.Analyzer 3.0.342, MIT. Run `dotnet format --verify-no-changes` and `dotnet test`. With `PublishAot` set, the trim and AOT analyzers join the gate. Pin the SDK with `global.json`: NetAnalyzers 11 and Meziantou 3 need a Roslyn 5 host, and on an older SDK they fail with CS9057 or silently load nothing. The `!` operator suppresses nullable warnings, so ban it by analyzer or review.

**Java.** The research found less here. Pin the JDK with mise and use the Maven wrapper. Add NullAway with JSpecify annotations to catch null errors the compiler misses (opinion from the research, not tested). Error Prone as the host for NullAway, and `javac -Xlint:all -Werror`, are the usual setup (unverified). Keep Surefire output short with `trimStackTrace` and quiet mode so retries keep their context.

**Kotlin.** Null safety is in the compiler. Treating warnings as errors, ktlint and detekt are the usual additions (unverified; the research did not check them). Pin Gradle through the wrapper to a version Kotlin tests, at most 9.7.0 for Kotlin 2.4.21.

## Not verified

- Oracle moving Native Image out of its Java SE products; only a search summary supports it.
- The release each Java feature became final in; Java library licenses marked unverified; Tess4J's use of JNA.
- Maven and Gradle start-up and incremental build times; Native Image size for a real CLI.
- The Kotlin Benchmark version 2 open-source-only scores, from search snippets; the closed-source rate derived from them; the 60% figure in the earlier note.
- Kotlin JVM start-up and bundle sizes, from one GitHub issue's estimates.
- Longtail-SWE's F# average of 50.2%. The F# 66.7%, Clojure 82.1% and Clojure 48.1% figures were checked against the paper here, and an outside review later confirmed Kotlin's 77.8% and Scala's 87.0% in Tables 1 and 2.
- The Semantic Kernel fix window to April 2027; ONNX Runtime's NuGet license; LibraryImport and csbindgen details.
- Scala survey percentages and the Akka free tier; JVM Clojure start-up.
- Error Prone, `javac -Werror`, ktlint and detekt as gate parts.
- `dotnet run app.cs` and build times were not measured here, because no .NET SDK is installed.

## Sources

**Java**

- https://openjdk.org/projects/jdk/ ; https://openjdk.org/projects/jdk/27/ ; https://openjdk.org/projects/jdk/28/ ; https://openjdk.org/jeps/401
- https://openjdk.org/jeps/543 ; https://openjdk.org/jeps/544 ; https://inside.java/2026/09/15/jdk-27-available/ ; https://www.infoq.com/news/2026/08/jep401-value-objects-preview/
- https://backendbytes.com/articles/jvm-fast-startup-decision-framework/ ; https://www.happycoders.eu/java/ahead-of-time-code-compilation/ ; https://www.graalvm.org/latest/reference-manual/native-image/ ; https://www.graalvm.org/release-calendar/
- https://blogs.oracle.com/java/detaching-graalvm-from-the-java-ecosystem-train ; https://www.oracle.com/java/technologies/javase/jdk-faqs.html ; https://wiki.archlinux.org/title/Wayland ; https://blog.jetbrains.com/platform/2026/02/wayland-by-default-in-2026-1-eap/
- https://youtrack.jetbrains.com/issue/JBR-6969/Wayland-support-wpfractionalscalev1 ; https://neatguycoding.com/posts/2026-05-18-javaone-2026-the-jdk-client-desktop-2026-and-still-swinging/ ; https://github.com/jwharm/java-gi ; https://tamboui.dev/
- https://github.com/spring-projects/spring-boot/wiki/Spring-Boot-4.0-Release-Notes ; https://docs.junit.org/6.0.0/release-notes.html ; https://arxiv.org/html/2606.12344 (Claw-SWE-Bench) ; https://arxiv.org/html/2504.08703 (SWE-PolyBench)
- https://www.swebench.com/multilingual.html ; https://repo1.maven.org/maven2/ (metadata and POMs, 2026-11-24) ; https://services.gradle.org/versions/current

**Kotlin**

- https://kotlinlang.org/docs/releases.html ; https://kotlinlang.org/docs/whatsnew2420.html ; https://kotlinlang.org/docs/gradle-configure-project.html ; https://kotlinlang.org/benchmark/
- https://kotlinlang.org/state-of-kotlin-2026/ ; https://blog.jetbrains.com/kotlin/2026/07/introducing-the-kotlin-benchmark-evaluate-ai-coding-agents-on-real-world-kotlin-tasks/ ; https://blog.jetbrains.com/kotlin/2026/11/kotlin-benchmark-2-0-how-ai-coding-agents-handle-harder-tasks-and-closed-source-code/ ; https://blog.jetbrains.com/kotlin/2026/05/official-kotlin-support-for-visual-studio-code-is-now-available-in-alpha/
- https://kotlinlang.org/docs/multiplatform/supported-platforms.html ; https://kotlinlang.org/docs/multiplatform/compose-compatibility-and-versioning.html ; https://ktor.io/docs/releases.html ; https://spring.io/blog/2025/12/18/next-level-kotlin-support-in-spring-boot-4/
- https://docs.gradle.org/9.9.0/release-notes.html ; https://github.com/heckenmann/visual-agent/issues/57 ; https://speakerdeck.com/ternbusty/native-for-system-programming-building-a-low-level-container-runtime

**C# and F#**

- https://devblogs.microsoft.com/dotnet/announcing-dotnet-11/ ; https://dotnetcli.blob.core.windows.net/dotnet/release-metadata/releases-index.json ; https://learn.microsoft.com/en-us/dotnet/csharp/whats-new/csharp-15 ; https://learn.microsoft.com/en-us/dotnet/fsharp/whats-new/fsharp-11
- https://api.nuget.org/v3/registration5-gz-semver2/ (versions, 2026-11-24) ; https://www.techempower.com/benchmarks/ ; https://github.com/TechEmpower/FrameworkBenchmarks ; https://learn.microsoft.com/en-us/aspnet/core/fundamentals/native-aot
- https://dev.to/nazecode/how-big-is-hello-world-in-c-from-76-mb-down-to-073-mb-ja ; https://startdebugging.net/2026/09/framework-dependent-vs-self-contained-vs-native-aot-for-a-dotnet-11-container-image/ ; https://blog.ndepend.com/csharp-file-based-apps/ ; https://www.cazzulino.com/ndx.html
- https://www.questpdf.com/pricing.html ; https://www.nuget.org/packages/TesseractOCR ; https://github.com/microsoft/semantic-kernel ; https://atlan.com/know/ai-agent/microsoft/semantic-kernel/
- https://docs.godotengine.org/en/latest/tutorials/export/exporting_for_web.html ; https://learn.microsoft.com/en-us/dotnet/csharp/language-reference/compiler-options/errors-warnings ; https://github.com/LeeSanderson/NoComments.Analyzers/issues/3 ; https://arxiv.org/html/2511.02352v2
- https://github.com/microsoft/prose/tree/main/misc/SWE-Sharp-Bench ; https://jvaneyck.wordpress.com/2025/12/04/fsi-mcp-injecting-ai-coding-agents-into-my-f-repl-workflow/ ; https://lwn.net/Articles/987465/

**Scala**

- https://www.scala-lang.org/download/all.html ; https://scala-lang.org/news/3.10/ ; https://github.com/scala/scala3/releases/tag/3.10.1 ; https://devnewsletter.com/p/state-of-scala-2026/
- https://www.infoq.com/news/2022/09/akka-no-longer-open-source/ ; https://akka.io/blog/akka-3-frequently-asked-questions ; https://nightlies.apache.org/pekko/docs/pekko/main-snapshot/docs/release-notes/releases-2.0.html ; https://arxiv.org/html/2601.02060v1 (FPEval)

**Clojure and Babashka**

- https://clojure.org/releases/downloads ; https://github.com/babashka/babashka ; https://github.com/babashka/babashka/releases ; https://github.com/bhauman/clojure-mcp
- https://github.com/bhauman/clojure-mcp-light ; https://github.com/Naomarik/clojure-model-benchmark ; https://wal.sh/research/clojure-agent-environment/

**Across languages**

- https://arxiv.org/html/2508.09101v1 (AutoCodeBench) ; https://arxiv.org/html/2611.10304 (Longtail-SWE) ; Agent benchmarks shared with the earlier notes: [agent-difficulty.md](/mnt/work/projects/agentic-building/research_notes/language-choice/agent-difficulty.md)
