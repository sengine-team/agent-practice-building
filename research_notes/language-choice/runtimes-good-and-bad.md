# What each runtime is good and bad at

Researched on 2026-11-24 by parallel research agents; claims checked against primary sources that day; local numbers measured on this machine.

**The runtime, not the language, decides how fast a program starts, how much memory it holds, how long it pauses and how many cores it can use.** These are the truths that matter most:

1. **Start-up is set by the runtime.** Native binaries start in under 1.5 ms here, and the gaps among C, Rust, Zig and Go are below what the harness can separate, so do not choose among them on start-up. Python takes 5–9 ms, Node 18–26 ms and the JVM 12–17 ms. The BEAM takes about 0.1–0.5 s to boot, published, not measured here, and Julia about 0.1–0.4 s before any work. Framework start-up on the JVM or .NET is seconds, not milliseconds.
2. **Ahead-of-time (AOT) compilation trades peak speed for start-up.** AOT means compiling to machine code before the program runs. A just-in-time (JIT) compiler instead compiles hot code while it runs, using what it has seen. In Microsoft's ASP.NET Core 8 lab of 2023, .NET Native AOT started 77% faster with 87% less memory but served about 11% fewer requests (762k to 681k requests/s); most of the memory cut came from the DATAS collector. No current gap was measured. GraalVM Native Image reaches 75–90% of the JIT's peak without profile data.
3. **A global lock or a single event loop caps CPU parallelism.** CPython's global interpreter lock (GIL), Ruby's equivalent lock, Node's one JavaScript thread and PHP's one request per worker all mean that CPU work needs processes, workers or a different build. Go, the JVM, .NET, Rust, C++ and the BEAM use every core from one process.
4. **The garbage collector (GC) design sets the pause profile.** A GC frees memory the program no longer reaches. ZGC on the JVM keeps pauses under 1 ms on huge heaps. GHC's default collector paused 51 ms to 1.38 s on large live heaps, in reports from 2016–2018. Reference counting, used by CPython, Swift's automatic reference counting (ARC) and Perl, has no collector pauses but costs CPU on every copy of a reference. It can still stall the calling code when freeing one object frees a long chain of others, and CPython also runs a cycle collector.
5. **Per-process heaps give the BEAM fair latency.** Each Erlang or Elixir process has its own small heap and collector, and the scheduler stops any process after a fixed budget of work. One busy process cannot starve another. The price is slow arithmetic, about 131x the fastest program on the Benchmarks Game.
6. **Shells pay a fork per command.** An external command costs 0.36–0.54 ms here, about 220–420 times one loop step. Shells are good glue and bad loops; awk ran the same arithmetic loop 28–70 times faster and read lines 4–35 times faster.
7. **WebAssembly is portable and sandboxed but slower and thread-poor.** Compiled C and C++ ran 1.45–1.67x slower than native in published studies. On servers, `wasi-threads` is legacy and unstable; Wasmtime supports shared memory in core Wasm, but plan on single-threaded guests when portability matters.
8. **Calling into C costs very different amounts.** Crossing into C through a foreign function interface (FFI) costs a plain function call in C, C++, Rust, Zig and Nim, about 10–50 ns on the JVM, and 20–170 ns through Go's cgo. LuaJIT inlines C calls into its compiled code.

This note covers engineering facts only. How well agents write each language is in [agent-difficulty.md](agent-difficulty.md); which language to pick is in [decision-guide.md](decision-guide.md). Full benchmark tables are in the sister note [performance-evidence.md](performance-evidence.md). JVM and .NET language choice is in [jvm-and-dotnet-languages.md](jvm-and-dotnet-languages.md), and mixing runtimes in one product is in [mixing-languages.md](mixing-languages.md).

**Terms.** Resident set size (RSS) is the memory a process actually holds in RAM. "Benchmarks Game ratio" means the geometric mean of a runtime's fastest program time divided by the fastest program in any language, from the Computer Language Benchmarks Game charts dated 5 March 2025. Those programs are hand-tuned and often use SIMD (vector instructions that process several values at once), so the ratios overstate everyday gaps. "Local" figures come from omarchy-main, an i7-14700K with 28 logical CPUs, under a load average of about 20; read them as rough ratios and treat gaps under 1.3x as ties.

## Summary table

Start-up is local hello world as minimum–mean of 40 runs, unless marked "Lambda" (AWS Lambda cold start, 512 MB, x86_64, zip packaging, data generated 2026-11-23) or "published". CPU tier is the Benchmarks Game ratio unless marked "local", which compares naive recursive `fib` times.

| Runtime | Execution model | Memory management | Start-up | CPU tier | Memory footprint | Parallel CPU | FFI cost | Good at | Bad at |
|---|---|---|---|---|---|---|---|---|---|
| C / C++ native | AOT to machine code; libc, plus libstdc++ and unwinder for C++ | Manual; RAII and smart pointers in C++ | 0.4–0.7 ms local; Lambda C++ 21 ms on Amazon Linux 2, 66 ms on al2023 | C 1.1x, C++ 1.3x | 1.5 MB hello; 14 MB Lambda | OS threads, no race checks | None: it is the C ABI | Top speed, smallest binaries, the interface every runtime speaks | No memory safety, undefined behaviour, no stable C++ ABI, slow template builds |
| Rust native | AOT via LLVM; std over glibc or musl | Ownership and RAII, no GC | 0.5–0.9 ms local; Lambda 20–21 ms | 1.3x | 1.9 MB hello; 14 MB Lambda | Threads, rayon; data races rejected at compile time | Direct `extern "C"`; no stable Rust ABI | Safety at C speed, static musl binaries, safe parallelism | Slow compiles, debug builds 10–100x slower, async split by runtime |
| Zig | AOT via LLVM for release builds; a self-hosted x86_64 backend is the debug default since 0.15; libc optional | Manual, explicit allocator arguments | 0.3–0.5 ms local, below the harness floor of 0.5 ms | Not in Benchmarks Game; local fib equal to Rust | 0.3 MB hello | Threads, no race checks | Imports C headers directly | Cross-compiling, explicit allocation, tiny static binaries | Pre-1.0 breaking releases, no use-after-free prevention in release builds |
| Go | AOT; runtime linked in; M:N goroutine scheduler | Concurrent, non-moving mark-sweep GC | 0.9–1.3 ms local; Lambda 58–63 ms | 3.4x; local fib(40) 1.7x Rust | 1.4 MB hello; about 2x live heap at default settings | Goroutines on all cores | cgo 20–170 ns per call (third-party) | Network services, many connections, fast builds, profiling | Hot C calls, memory limits left unset, very large pointer-heavy heaps |
| Swift | AOT via LLVM | ARC, no tracing GC | Lambda 129–136 ms | 3.4x | Lambda 28–29 MB; Linux static binaries 6–100 MB | async/await, actors; compile-time race checks in Swift 6 mode (unverified detail) | Direct C import (cost unverified) | No GC pauses, memory close to live data | ARC overhead on hot paths, cycles leak, Linux binary size |
| OCaml 5 | AOT native code | Generational GC; minor heap per domain | Not measured | 6.0x | Small (unverified) | Domains, one OS thread each; effects for concurrency | Hand-written C stubs; cheap with `noalloc` (unverified) | Allocation-heavy symbolic code, compilers | Returning memory to the OS, some 5.x regressions |
| GHC Haskell | AOT native with a linked runtime; lazy evaluation | Generational copying, stop-the-world; non-moving option | Not measured | 3.6x | Tens of MB binaries (unverified) | Green threads, STM, `-N` capabilities | `unsafe` calls cheap, `safe` dearer (unverified) | Many cheap threads, composable transactions | Space leaks, pauses that grow with live data |
| JVM HotSpot | Bytecode; interpreter, then C1 and C2 JIT tiers | Choice of GCs; G1 default, ZGC under 1 ms | 11.6–17.4 ms local; Lambda 180–231 ms; Spring PetClinic 2.6–4.5 s | HotSpot not charted; local fib(40) 290 ms against Go 319 ms, within the 1.3x tie band | 41 MB hello; 60–62 MB per Benchmarks Game program | Threads and virtual threads, all cores | FFM about equal to JNI, 10–50 ns | Long-running services, allocation-heavy code, production profiling | Default heap is 25% of a container, baseline memory, framework start-up |
| GraalVM Native Image | Closed-world AOT | Serial GC in Community; G1 in Oracle | PetClinic 200 ms against 11.97 s on 1 CPU; Lambda 144–162 ms | 3.6x | 61–82 MB service against 214 MB on the JVM; Lambda 31–34 MB | Threads, all cores | FFM (unverified) | CLIs, serverless, scale to zero | Reflection needs config, builds take minutes and 6–12 GB |
| .NET CLR, JIT | IL; tiered JIT with dynamic PGO on by default | Generational GC; workstation or server; DATAS | 39 ms hello published; Lambda 233–241 ms | C# beat Java on 7 of 10 tests | About 33 MB per Benchmarks Game program; Lambda 65–68 MB | Threads, async/await, all cores | `LibraryImport`, no glue file | Numeric and memory-tight code, value types, container-aware heap | No sub-ms GC for huge heaps, slow builds |
| .NET Native AOT | AOT, trimmed | Same GC as JIT | 7 ms hello published; Lambda 76–93 ms | 1.9x | 18–56 MB API; Lambda 20–22 MB | As JIT | As JIT, generated at build time | Small fast-starting services and tools | No `Reflection.Emit`, no dynamic PGO, about 11% fewer requests (762k to 681k requests/s) in Microsoft's ASP.NET Core 8 lab, 2023 |
| Node / V8 | Four-tier JIT; one JS thread plus libuv | Generational GC; about 4 GB heap limit by default here | 17.6–25.5 ms local; Lambda 133–140 ms | 6.2x; local fib(40) about 3x Rust | 45–49 MB hello; Lambda 63–74 MB | One JS thread; `worker_threads` with separate heaps | N-API stable; `node:ffi` experimental | I/O-heavy servers, glue, npm | CPU work blocks every request, multi-GB heaps, 150 MB single binaries |
| Bun / JavaScriptCore | JSC JIT; native runtime in Rust since 1.4 | JSC GC | 4–12 ms third-party; Lambda 248 ms custom runtime | Similar class to V8 (opinion) | Lambda 44 MB | As Node | `bun:ffi` experimental, 2–6x faster than N-API (Bun's figure) | Start-up, all-in-one tooling | Not fully Node-compatible, production FFI |
| Deno | V8 with a Rust and Tokio host | V8 GC | 15–20 ms third-party | As Node | Not measured | As Node | Deno FFI behind `--allow-ffi` | Deny-by-default permissions, TypeScript with no setup | Packages needing broad access, 105 MB binaries |
| Wasmtime | Wasm compiled by Cranelift | Linear memory per instance; Wasm GC on since 47 | About 5 µs to instantiate after compile | 1.67x slower than native for C programs | Linear memory only, copy-on-write images | Shared memory in core Wasm; `wasi-threads` legacy and unstable, so single-threaded for portability | Host imports only; data copies through linear memory | Sandboxed plugins, porting C or Rust to JS hosts | Threads, GC languages, heavy host-call traffic |
| CPython | Bytecode; specialising interpreter; JIT experimental and off | Reference counting plus cycle collector | 5.0–9.2 ms local; Lambda 72–103 ms | 71x; local fib about 60x C | 9 MB hello; 28 B per `int` | GIL build: one thread of bytecode; free-threaded build optional | Full C API: fast but CPython-only | Driving native libraries such as NumPy and PyTorch | Pure-Python loops, CPU threads, memory per object |
| PyPy | Tracing JIT | GC (details unverified) | Not measured | About 4x CPython (pypy.org) | Not measured | GIL | C extensions slow through emulation; cffi fast | Long-running pure-Python code | NumPy and PyTorch, short scripts, lags CPython versions |
| CRuby + YJIT | YARV bytecode plus YJIT | Generational, incremental, compacting mark-sweep (unverified) | 4.4–6.9 ms without RubyGems, 22.9–33.3 ms with; Lambda 202–264 ms | 62x; YJIT 5.5x its interpreter locally | 13 MB hello | Global lock per Ractor; Ractors experimental | C API exposes internals | Long-running web processes | CPU parallelism, start-up with gems, 21% more memory with YJIT |
| PHP | Opcodes cached by OPcache; Zend VM; JIT off by default | Fresh heap per request; reference counting (unverified) | Not measured | 41x | Not measured | One request per process or worker | C extensions built per PHP version | Per-request web work, no leaks across requests | Long-lived state, CPU work, threads |
| Lua 5.5 | Register bytecode interpreter | Incremental and generational GC | About 1 ms (0.7 ms minimum) local | 103x; local fib about 37x C | 2.3 MB hello; 293 KB interpreter | One state per OS thread | Small stack-based C API, cheap | Embedding in a host program | Standalone programs, thin standard library |
| LuaJIT | Assembly interpreter plus trace JIT | GC (Lua 5.1 style) | 0.7–1.3 ms local | Not listed; local fib 1.9x Rust | 2.7 MB hello | One state per OS thread | FFI inlined into traces | Fastest dynamic code measured here, C structs from Lua | Stuck on Lua 5.1 semantics, one maintainer, FFI crashes |
| Perl | Op-tree interpreter, no JIT | Reference counting | 1.1–2.0 ms local | 83x; local fib about 190–240x C | 5.4 MB hello | ithreads clone the interpreter; `fork` | XS, needs a C compiler | Regex-heavy text filters, fast start | General compute, threads |
| BEAM | Bytecode plus BeamAsm JIT | Per-process heaps, copying GC | About 0.1–0.5 s, published, not measured here: about 75 ms tuned `erl`, 95.7 ms Elixir, 0.2–0.5 s with Mix | 131x | 2,616 bytes per process | Preemptive lightweight processes on all cores | NIFs must return within 1 ms; a crash kills the VM | Millions of connections, steady tail latency, fault isolation | Arithmetic, large shared data, CLIs |
| Julia | LLVM JIT per method signature | Non-moving, generational mark-sweep | 91.9 ms bare (published) to 389 ms (one user), plus first-call compile | 2.7x after warm-up | About 168–190 MiB interactive (unverified) | Tasks on threads, no race safety | `ccall` (cost unverified) | Type-stable numeric loops, GPU kernels in the same language | Short scripts, small binaries, silent type instability |
| R | Interpreter with byte-code compiler | Copy-on-modify; reference counting; generational GC | Not measured | Fast only when vectorised | All data in RAM; copies double peak | Single-threaded core; forked workers, threaded BLAS | `.Call`, Rcpp | Vectorised statistics on data that fits in RAM | Element-wise loops, data near RAM size, services |
| bash / dash / busybox | Tree-walking interpreter; fork and exec per external command | Strings and flat arrays | 0.4–1.6 ms local | 0.85–2.1 µs per loop step | 0.8–4.0 MB | Pipeline stages, `&`, `xargs -P` | Running a program is the FFI: 0.36–0.54 ms | Starting programs and piping them together | Per-item loops, data structures, error handling |
| awk | Compiled internal form | Strings, numbers, associative arrays | About 1 ms (unmeasured) | 28–70x faster than a shell loop | 0.7–5.9 MB streaming | None | None | Line-oriented text in one process | Quoted CSV, nested or binary data |

## Native runtimes: C, C++, Rust and Zig

**All four compile ahead of time, carry a thin runtime and have no GC pauses, so design and allocator choice matter more than the language.** On the Benchmarks Game "fastest" pages, Rust 1.84.1 against clang 19: C won fannkuch-redux 2.25 s to 3.81 s and spectral-norm 0.39 s to 0.72 s, Rust won k-nucleotide 2.57 s to 6.34 s, binary-trees 1.07 s to 1.68 s and mandelbrot 0.95 s to 1.23 s, and four tests were within 10%. These are hand-tuned programs. Locally, Zig was fastest on the 50 MB word count at 116 ms, with C at 164–175 ms and Rust at 165 ms.

**They differ in which bugs the compiler stops.** Safe Rust prevents out-of-bounds access, use-after-free and data races. Zig traps bounds, overflow and null unwraps at run time in Debug and ReleaseSafe builds; it catches use-after-free only with `DebugAllocator`, which is slow. C and C++ prevent none of these by default. About 70% of Chromium's high-severity security bugs are memory-safety bugs, and half of those are use-after-free.

**C and C++ hardening is cheap but partial.** GCC 14's `-fhardened` turns on `_FORTIFY_SOURCE=3`, `_GLIBCXX_ASSERTIONS`, stack protection, control-flow protection, zeroed automatic variables, PIE and RELRO. Google measured an average 0.30% cost for hardened libc++ across its services, per the Google Security Blog, and C++26 standardises library hardening in P3471. One project measured +16% to +23% from `_GLIBCXX_ASSERTIONS`. None of it fixes use-after-free.

**Tuning knob: never ship musl's own allocator in threaded code.** musl's allocator is built to be small, not fast, and serialises threads on a few locks. In one project's measurement, lspf-analysis PR #29 on 28 threads, glibc took 19.0 s, musl 52.6 s and musl with mimalloc 19.3 s; kernel time was 836 s with musl's allocator against 30 s with mimalloc. Other single-project reports: leptosfmt took 15–17 s against 0.19 s with mimalloc, and hermetic-llvm saw threaded ThinLTO links up to 40x slower. For a static Rust binary, use the `*-musl` target plus mimalloc. glibc itself cannot link fully statically, because its name lookups load modules at run time.

**Tuning knob: release settings.** Rust release builds are "often 10–100x" faster than debug builds, because zero-cost abstractions depend on inlining; set `opt-level = 1` for dev or optimise only dependencies. Link-time optimisation (LTO) gives 10–20% or more, and profile-guided optimisation (PGO) gives 10% or more. Android's Rust toolchain gained 19.8% from PGO and LTO and 24.7% with BOLT added.

**Compile time is the main cost of Rust and template-heavy C++.** Locally, `gcc -O2` built the word-count program in 43 ms and `rustc -O` in 199 ms; a clean cargo build with rayon, six crates, took 2.0 s. A cold `zig build-exe` took 2.4 s and about 0.5 s after each edit, because Zig re-runs LLVM over the program. In one ported project, Rust and C++ full builds tied at about 1.85 s, but at 24x the code Rust took 6,750 ms against 3,343 ms.

**Failure modes in production.**
- C and C++: use-after-free, buffer overflow, signed-overflow undefined behaviour that the optimiser exploits, data races, static-initialisation order, and ABI mismatch after a library update. There is no portable C++ ABI, so binary C++ plugins must match the compiler and standard library.
- Rust: panics from `unwrap` or indexing inside dependencies, deadlocks, async tasks that block a Tokio worker, and unsound `unsafe` in a crate. Since Rust 1.81 a panic that reaches an `extern "C"` boundary aborts the process; use `extern "C-unwind"` to let it unwind.
- Zig: what C has once ReleaseFast removes the checks, plus breakage from each pre-1.0 release. Zig 0.15 removed the `async` keywords (unverified) and 0.16 moved I/O behind a `std.Io` parameter that nearly every call now takes.

**Binary size.** A C hello world is 16 KB dynamic and 857 KB static here; Rust is 445 KB, 338 KB stripped; Zig ReleaseSmall is 12 KB. Rust gets to about 30–51 KB only with nightly `build-std` and `panic=immediate-abort`.

## Compiled with a GC or ARC: Go, Swift, OCaml and GHC

### Go

**Go has the most predictable runtime in this group for long-running services.** It compiles AOT with the runtime linked in and schedules many goroutines on a few OS threads. Its collector is concurrent and non-moving, takes 25% of CPU while a marking cycle runs, not as a standing share, and makes fast-allocating goroutines help. Pauses scale with `GOMAXPROCS`, not heap size, per the GC guide, which gives no pause figures; sub-millisecond pauses are the common claim (unverified).

**Tuning knobs.**
- `GOGC`, default 100: doubling it doubles heap overhead and roughly halves GC CPU. At the default a program peaks near twice its live heap.
- `GOMEMLIMIT`, since Go 1.19: a soft limit, unset by default, so containers OOM-kill Go programs that grow. The guide says to set it with 5–10% headroom in containers but not for CLIs with unpredictable input. GC CPU is capped at about 50% near the limit, so memory can overrun it.
- `GOMAXPROCS`: since Go 1.25 it follows the container's CPU limit, rounded up, when `go.mod` says 1.25 or later. Before 1.25 a 2-CPU container on a 64-core node ran 64 Ps and was throttled.
- PGO with `default.pgo`: Google reports 2–14% gains as of 1.22.

**Green Tea GC is the default since Go 1.26.** It scans memory a page at a time. The release notes report 10–40% less GC overhead on GC-heavy programs; with GC often about 10% of run time, the whole-program gain is about 1–4%.

**cgo is the weak spot.** A cgo call costs 20–170 ns against about 2 ns for a Go call. These figures rest on third-party benchmarks: 171 ns against 1.83 ns from Cockroach Labs on an old Go, and 38.9 ns single-threaded on Go 1.21 from shane.ai. Go 1.26 cut the baseline cost by about 30%. A blocking C call holds an OS thread, and cgo loses easy cross-compiling and the single static binary.

**Failure modes in production.** Goroutine leaks from channels nobody reads; OOM kills with `GOMEMLIMIT` unset; "concurrent map writes" crashes; thread explosions from blocking cgo or syscalls; and stack copying, which Uber measured at close to 10% of CPU on one service until it raised the start stack to 32 KB. Scheduler issue golang/go #83156, filed November 2026, showed p50 at 2.0 ms for 1.0 ms of CPU under heavy oversubscription.

### Swift

**Swift frees memory as soon as the last reference goes, so it has no collector pauses and a footprint close to live data.** Freeing the head of a large structure can still stall the caller while the chain is released. Classes are counted by ARC; structs, `Array` and `String` are values with copy-on-write. The cost is CPU: forum reports measure retain and release at 20–30% of a hot path in 2025, and 75–80% when walking a linked list in 2018. Cycles leak unless broken with `weak` or `unowned`.

**The ARC optimiser has a reported bug on Linux.** Issue swiftlang/swift #92595, on Swift 6.4 on Linux, shows the ARC optimiser moving a retain past an atomic store; the workaround is `-Xllvm -disable-llvm-arc-opts`.

**Linux binaries that import Foundation are large.** They run about 100 MB unstripped for a hello world with the Static Linux SDK, and 53–63 MB stripped for real CLIs.

**Swift concurrency settings change where code runs.** Swift 6 language mode turns data-race checks into compile errors (unverified detail). Swift 6.2's `NonisolatedNonsendingByDefault` runs nonisolated async functions on the caller's actor unless marked `@concurrent`, and default main-actor isolation is a separate setting. Turn them on one flag at a time.

**Failure modes in production.**
- Memory that only grows, from closures that capture `self` and form cycles (unverified as the usual cause).
- Hot loops dominated by retain and release when class references are passed around.
- Profiling on Linux falls back to `perf`, `valgrind` and `heaptrack`, because Instruments is macOS-only.

### OCaml 5

**OCaml 5 allocates short-lived values cheaply and runs domains in parallel without a global lock.** Each domain has its own minor heap, collected by a parallel stop-the-world minor collector, beside a mostly concurrent major collector. The ICFP 2020 paper reports very low pauses with good throughput. Effect handlers give lightweight concurrency inside a domain.

**Failure modes and knobs.**
- Memory not returned to the OS: 5.0 and 5.1 had no compaction, and Infer saw much higher memory use. Compaction returned in 5.2, released 2024-05-13, but runs only on an explicit `Gc.compact` and does not move blocks of 128 words or more. Call it after start-up.
- Each domain's minor heap is reserved once and never returned. Keep domains at or below the core count (unverified advice).
- Tarides reported slowdowns on OCaml 5 for Frama-C, Pyre, EasyCrypt and Infer in July 2023; which were fixed was not found.

### GHC Haskell

**GHC is strong at concurrency and weak at pauses and space leaks.** `forkIO` threads are green threads, and software transactional memory (STM) composes in a way locks cannot: `retry` waits until a variable changes and `orElse` picks an alternative. Lazy evaluation lets unevaluated thunks pile up into space leaks, as with `foldl` over a big list; strict fields, `foldl'` and bang patterns fix them.

**The default collector copies and stops the world, so pauses grow with live data.** Reported pauses: 51 ms in a 2016 test, 1.38 s in 2018 slides, and about 800 ms at Cachix for an endpoint that normally takes 2–4 ms. After Cachix switched to `+RTS --nonmoving-gc`, worst cases were 150–200 ms; the non-moving collector can fall behind and let the heap grow.

**Tuning knobs.**
- `-N` sets capabilities. The parallel GC uses spinlocks, so `-N` at the full core count can be slower than one fewer, and Facebook found `-N` above the core count raised CPU without raising throughput.
- `-qn` caps GC threads, `-qg` turns parallel GC off, `-A` enlarges the nursery and `-I0` turns off idle GC. GHC 9.2 or later improved parallel GC much.
- `+RTS -s` prints GC statistics; heap profiles find leaks, but `-prof` builds need every dependency rebuilt.

## Managed VMs: the JVM and the .NET CLR

### JVM HotSpot

**HotSpot is fast once warm and starts small programs quickly, but frameworks and defaults cost memory and seconds.** Methods start in the interpreter, then C1 compiles hot ones with profiling, and C2 recompiles the hottest (unverified on a primary page). Locally, Java's fib(35) was 41 ms because of warm-up, but by fib(40) it ran 290 ms against Go's 319 ms, within the 1.3x tie band, and came within 1.6x of Rust. On the text task it was slow: 816 ms and 909 MB, because it built one string object per word and the default heap let it grow.

**Start-up tools.** Class-data sharing is on by default and halves hello-world start-up here, 26 ms to 12 ms minimum. Project Leyden's AOT cache cut Spring PetClinic from 4.486 s to 2.604 s in JDK 24 (JEP 483); JEP 515 in JDK 25 stores method profiles; JEP 544, completed for JDK 28, also stores compiled code, for about 75% less start-up on a two-core machine. Running a single source file with `java Hello.java` took 212–286 ms, because it compiles on every run.

**Collectors.** G1 is the default. Generational ZGC keeps pauses "typically shorter than one millisecond" regardless of heap size but loses compressed pointers; locally it added about 250 ms to start-up, likely from setting up a 16 GB maximum heap (opinion on the cause). Generational Shenandoah is a product feature since JDK 25. Do not use ZGC for short programs.

**Tuning knobs.**
- Container heap: the JVM reads cgroup limits and sizes the heap at `MaxRAMPercentage`, default 25%; a 1 GB limit gives 256 MB. Most services want 50–75% set by hand (opinion). With 1 CPU it falls back to Serial GC.
- `-Xms` low for small tools: a hello world committed 1.18 GB, nearly all the initial 1 GB heap.
- Compact object headers (JEP 519, JDK 25): 8-byte headers cut SPECjbb2015 heap by 22% and CPU by 8%. JEP 534 makes them default in JDK 27.

**Concurrency.** Virtual threads no longer pin on `synchronized` since JDK 24 (JEP 491); pinning remains when native code calls back into blocking Java. Structured concurrency had its fifth preview in JDK 25 (JEP 505), sixth in JDK 26 (JEP 525) and seventh in JDK 27 (JEP 533). It is final in JEP 543, integrated for JDK 28, due 2027-03-09.

**Observability is the JVM's strongest area.** Java Flight Recorder runs in production at "typically less than 1%" overhead with the default settings and about 2% with the profiling settings; `jcmd` attaches for heap dumps, thread dumps and recordings.

**Calling C.** The FFM API, final in JDK 22, costs about the same as JNI: 49.4 against 50.2 ns in one test, 49.7 against 56.6 ns in another. Cache the method handle, or each call costs hundreds of nanoseconds.

**GraalVM Native Image** compiles a closed world AOT. PetClinic started in 200 ms against 11.97 s on 1 CPU and used 82 MB on Community or 61 MB on Oracle against 214 MB on the JVM. Reflection, proxies and resources need configuration, and builds take minutes and 6–12 GB. Oracle's PGO and G1 build matched C2 at 11,902 against 11,066 requests/s; without PGO, reports put it at 75–90% of C2's peak.

### .NET CLR

**The CLR is the better runtime for memory-tight and numeric code.** Structs live inline and `Span<T>` slices memory without copying, so C# programs on the Benchmarks Game use 32–34 MB against Java's 60–62 MB. Java 23 against .NET 9: C# won 7 of 10 tests, two tied, and Java won binary-trees 2.62 s to 6.40 s, about 2.44x, because it allocates better. Many winning C# programs use hand-written vector code.

**Tiered JIT with dynamic PGO is on by default since .NET 8.** An interface call fell from 1.643 ns to 0.052 ns with it. ReadyToRun ships precompiled code that can still be re-JITed. Time to first request in one .NET 11 test: JIT 118 ms, ReadyToRun 84 ms, Native AOT 37 ms.

**Native AOT trades throughput for start-up and memory.** Microsoft's ASP.NET Core 8 Minimal API lab, published in 2023, went from 293 ms, 444 MB and 762k requests/s to 67 ms, 56 MB and 681k requests/s. Microsoft's text rounds this to about 12% fewer requests; (762 − 681) / 762 is 10.6%. Non-AOT with DATAS served 739k and AOT with Server GC 730k. Most of the memory cut came from the DATAS collector; AOT with plain Server GC used 403 MB. Native AOT forbids `Reflection.Emit` and assembly loading, requires trimming, and has no dynamic PGO.

**Tuning knobs.**
- Container heap: the GC caps its heap at 75% of the container limit, or 20 MB if larger, since .NET Core 3.0. Two .NET processes in one container each take 75%.
- GC mode: workstation for desktop apps and tools, server for throughput. DATAS, default with Server GC since .NET 9, starts with one heap and adds heaps under load; it cut working set by over 80% for a 2–3% throughput loss on a 48-core machine, at the cost of more young-generation collections.
- Runtime async in .NET 11, a preview behind `runtime-async=on`, cut 10 million awaits from 80 ms and 687 MB allocated to 37 ms and 94 KB, and exceptions through 30 frames from 66 µs to 11 µs.

**Failure modes in production.**
- Reflection-heavy libraries that break under Native AOT trimming.
- Latency spikes on very large heaps: no .NET collector targets ZGC-style sub-millisecond pauses (unverified).
- Diagnostics gaps under Native AOT, which supports only part of `dotnet-trace`, `dotnet-counters` and `dotnet-dump`.

## JavaScript engines: V8, JavaScriptCore and their hosts

**JavaScript runtimes are very good at holding thousands of slow I/O operations open on one thread, and bad at CPU work, which stalls every request on that thread.** V8 runs code through four tiers: Ignition interprets, Sparkplug compiles quickly, Maglev optimises moderately and TurboFan produces the fastest speculative code. TurboFan makes JetStream 4.35x faster than the lower tiers alone. The optimised code assumes stable object shapes and types; a new shape or an integer overflowing to a double throws it away. Every number is a double, so integers beyond 2^53 lose precision silently; typed arrays are the fast path for bulk numbers.

**Node failure modes.** Node's own guide shows `JSON.stringify` of a 50 MB object taking about 0.7 s and `JSON.parse` about 1.3 s, during which no other request is served. File system calls, `dns.lookup` and CPU-heavy crypto and zlib share libuv's worker pool, which defaults to 4 threads (from memory), so four slow disk reads block a fifth. GC pauses grow with live heap, so multi-GB heaps of small objects cause latency spikes (opinion, widely reported). Locally Node used 629 MB and 1.16 s on the word count, the slowest of the compiled and JIT runtimes.

**Tuning knobs.** `UV_THREADPOOL_SIZE` raises the pool. `worker_threads` gives real CPU parallelism with separate heaps; locally 8 workers sped the word count 2.9x but used 1,012 MB. Pointer compression halves memory: Platformatic's `node-caged` build cut a 1-million-object array from 40.47 MB to 20.24 MB and a Next.js app by about 50% at 2–4% higher latency, but caps each heap at 4 GB and needs native addons rebuilt. Official Node builds leave it off.

**Node's permission model is not a sandbox.** It is stable since v23.5.0 and v22.13.0, but the docs call it a "seat belt" that "does not protect against malicious code"; symlinks and open file descriptors bypass it. Type stripping runs `.ts` files directly since v23.6.0 and v22.18.0, but enums, namespaces and parameter properties fail. Single executable apps are about 150 MB.

**Bun** runs JavaScriptCore with a native runtime ported from about 535,000 lines of Zig to about 780,000 lines of Rust and released as Bun 1.4. Third-party hello-world start-up is 4–12 ms against Node's 22–32 ms, none with a careful Linux method. Bun says it "is not 100% compatible with Node.js yet": most core modules pass about 97% of Node's tests. `bun:ffi` is documented as experimental, "do not rely on it in production".

**Deno** runs V8 on a Rust and Tokio host with deny-by-default permissions for files, network, environment and subprocesses. `--allow-run` or `--allow-ffi` escapes the boundary entirely (unverified wording). Compiled binaries are about 105 MB.

**Isolates and small engines.** Cloudflare's workerd runs many V8 isolates in one process; isolates start in about 5 ms and need about 3 MB per tenant against 35 MB for a Node Lambda, with a 128 MB cap per isolate. QuickJS runs a full life cycle in under 300 µs with a 367 KiB hello world, but its interpreter is far slower than V8's JIT on CPU-heavy code.

## WebAssembly

**WebAssembly gives the strongest in-process sandbox here, at a speed cost and without usable server threads.** Guest code touches only its own linear memory and the functions the host imports, with no ambient authority. Wasmtime adds a 2 GB guard region per memory, Spectre mitigations and a Rust host; its docs list unfinished control-flow integrity and dependence on Cranelift being correct.

**Speed.** Jangda et al. (USENIX ATC 2019) ran SPEC CPU C and C++ programs in browsers: about 1.45x slower than native in Firefox and 1.55x in Chrome, with worst cases of 2.08x and 2.5x. The IISWC 2022 study of standalone runtimes on C programs measured Wasmtime at 1.67x, Wasmer 1.59x, WAVM 3.54x, Wasm3 6.99x and WAMR 9.57x. Neither study measured Rust.

**Start-up.** Wasmtime instantiated SpiderMonkey.wasm in about 5 µs, down from about 2 ms, using copy-on-write memory images. That is one module in the Wasmtime 1.0 era, 2022, and excludes compile time, which is cached or done ahead.

**Failure modes.** Host calls copy data through linear memory, and the component model adds lifting and lowering costs (size unverified), so chatty host traffic erodes the speed. Garbage-collected guests ship their runtimes: Go's scheduler and GC, or a whole CPython in Pyodide.

**Limits.** Outside the browser, `wasi-threads` is legacy, gated as unstable in Wasmtime, and its successor is unimplemented there. Wasmtime does support shared memory for core Wasm, so threads depend on the host and guest interface. Plan on single-threaded guests when portability matters. WASI 0.3 was ratified on 2026-06-11 with native async, but the component model is still pre-1.0. Rust, C, C++ and Zig compile to small modules; standard Go output starts around 2 MB because its scheduler and GC ship inside, and Pyodide is 6–8 MB and takes 2–4 s on a first browser visit.

## Dynamic interpreters: CPython, PyPy, Ruby, PHP, Lua and Perl

**Pure interpreted code runs tens of times slower than C, and only LuaJIT and Ruby's YJIT close much of that gap.** On real text work the gap shrinks: locally Python, Perl and Lua took 0.57–0.66 s on the word count against 0.12–0.27 s for native code, because the work happens in C string methods and hash tables.

### CPython

**CPython is fast for the owner's OCR and ML work because NumPy, PyTorch and polars run the loops in native code.** Python only orchestrates, a few calls per batch. Its speed matters when work is per element in Python: per-pixel loops, per-token string handling or millions of small objects. A list of 1 million floats costs about 8 MB of pointers plus 24 MB of float objects, against 8 MB in a NumPy array; an `int` is 28 B and an empty `dict` 64 B.

**Execution and JIT.** Since 3.11 a specialising interpreter rewrites hot instructions for the types it sees; 3.11 was 1.25x faster than 3.10 on average. The copy-and-patch JIT is experimental: in 3.15 it gains 7–8% geometric mean on x86-64 Linux, from about 15% slower to over 100% faster per benchmark. Arch's `python` is built without it, so `PYTHON_JIT=1` does nothing here.

**GIL and free threading.** The default build runs one thread of bytecode at a time; C code such as NumPy kernels releases the GIL. The free-threaded build `python3.14t` is officially supported but optional. Its single-thread cost is about 5–10% per the 3.14 release notes, and about 1% on macOS arm64 to 8% on x86-64 Linux per the free-threading guide. Importing a C extension not marked free-threading-safe re-enables the GIL and prints a warning. `PYTHON_GIL=0` or `-X gil=0` forces it off (unverified here). Memory rises because headers grow and freed memory returns late.

**Free-threading hazards.** Sharing one iterator between threads can skip or repeat items, and reading `frame.f_locals` of a frame running in another thread can crash the interpreter. 3.15 adds PEP 803's `abi3t` stable ABI, so one extension binary can serve free-threaded builds.

**Other parallelism.** `multiprocessing` gives true parallelism with any extension, at the cost of pickling and one interpreter per worker; locally a pool of 8 sped the word count 2.4x. Subinterpreters in 3.14 each have their own GIL but copy objects between them. 3.14.0–3.14.4 shipped an incremental cycle collector; 3.14.5 reverted it after reports of "significant memory pressure in production".

**Tuning knobs.**
- `python -I -S` skips the site module and saves about 1.7 ms of start-up; heavy imports such as torch cost far more.
- `PYTHON_JIT=1` turns the JIT on in builds that include it; this Arch build does not.
- Vectorise with NumPy or polars, or compile one hot function with Numba, Cython or mypyc, before reaching for threads.

**Failure modes in production.** Pure-Python per-element loops that grow with input; worker pools whose per-worker imports cost hundreds of MB each (unverified); and C extensions tied to one CPython minor version unless built for the limited API, `abi3`.

**Alternatives.** PyPy is "about 4 times faster than CPython 3.11" per pypy.org, but C extensions "are often much slower" because it emulates reference counting, warm-up is high, and it supports Python only up to 3.12. mypyc gives 1.5–5x for annotated code; Numba and Cython fit a hot numeric loop next to NumPy.

### CRuby, PHP, Lua and Perl

**CRuby with YJIT suits long-running web processes.** YJIT made fib(35) 5.5x faster locally and is "~92% faster than the interpreter" on Shopify's benchmarks, but added 21% memory on average in Ruby 3.3 and gave nothing on the text task. One thread per Ractor runs Ruby at a time; Ractors are still experimental. Start-up is 4.4 ms minimum without RubyGems and 22.9 ms with it, so `--disable-gems` matters for CLIs. Arch ships 3.4.10 against 4.0.10 upstream.

**Ruby knobs.** `--yjit` turns on YJIT, present in Arch's build. ZJIT shipped in Ruby 4.0 behind `--zjit`; Shopify reported it "probably as fast as or faster than YJIT" on part of its traffic on 2026-10-09, using 101 MiB of JIT memory against YJIT's 125 MiB. `RUBY_MN_THREADS=1` turns on the M:N thread scheduler on the main Ractor, off by default because it "can break C-extension compatibility".

**PHP's shared-nothing model leaks little and isolates crashes, but re-boots the framework on every request.** OPcache keeps compiled opcodes in shared memory. The JIT helped maths, 4x on Mandelbrot, but in the original JIT RFC of about 2019, with `opcache.jit=1235`, WordPress only went from 315 to 326 requests/s, about 3.5%. Since 8.4 `opcache.jit` defaults to disabled; before 8.4 the JIT buffer size defaulted to 0, so the JIT was effectively off then too. FrankenPHP's worker mode boots the app once per worker; statics and globals then persist between requests, so leaky code needs `MAX_REQUESTS` restarts.

**Lua is the runtime to embed.** It is about 32,000 lines of C, a 293 KB interpreter, starts in about 1 ms (0.7 ms minimum), and its reentrant C API lets a host run many isolated states with a custom allocator. Lua 5.5 arrays use about 60% less memory. LuaJIT keeps Lua 5.1 semantics; its FFI lays out C structs from Lua and its traces inline C calls. On luajit.org's image example, undated and "on my machine (YMMV)", the FFI version took 0.48 s against 9.57 s for plain LuaJIT and 52.9 s on PUC Lua, with 640 KB against 22 MB. The page gives no LuaJIT version, so read these as the shape of the FFI win, not a current measurement. FFI mistakes crash the process like C.

**Perl is quick for text filters and slow for everything else.** Each line spends most of its time in the C regex engine, and start-up is 1.1–2.0 ms. General code was the slowest measured: fib(35) took 1.8–2.2 s, about 190–240x C in two local runs. Its backtracking regex engine can blow up on bad patterns; possessive and atomic forms guard against that.

## Specialised runtimes: the BEAM, Julia and R

### The BEAM: Erlang, Elixir and Gleam

**The BEAM is built for many small concurrent activities with steady latency.** A new process takes 2,616 bytes and spawns in about 1.27 µs; the default limit is 1,048,576 live processes, raised with `+P`. Each process has its own generational copying heap, so collections touch only one process and there is no VM-wide pause. One scheduler per core runs each process for a budget of about 4,000 reductions, roughly function calls, then moves it to the back of the queue. Supervisors restart failed processes, and a crash frees only that process's memory.

**Costs.** Messages are copied into the receiver's heap, and copying loses sharing: one 22-word term grew to 4,094 words. Binaries over 64 bytes are shared by reference, but a long-lived process that rarely collects can keep big binaries alive. The BeamAsm JIT gives "anything from no difference to up to four times as fast"; arithmetic stays at about 131x the fastest program. Booting takes about 0.1–0.5 s, published, not measured here: about 75 ms for tuned `erl`, 95.7 ms for `elixir -e`, and 0.2–0.5 s through Mix. So the BEAM is a server runtime.

**Native code breaks the guarantees.** A native implemented function (NIF) runs inside the scheduler thread and must return "within 1 millisecond", or it blocks that scheduler. Long work goes to dirty schedulers or a NIF-owned thread. A NIF crash "takes down the entire VM", and supervision cannot help. Distribution without `-proto_dist inet_tls` sends clear text and the cookie is not cryptography.

**Failure modes and knobs.**
- A mis-flagged dirty NIF: marking CPU work as dirty I/O "might starve ordinary schedulers".
- Big binaries held alive by a long-lived process that rarely collects; forcing a collection in that process frees them.
- Large terms sent between processes, which are copied each time.
- Knobs: `+P` raises the process limit; `-proto_dist inet_tls` encrypts distribution; one VM for many jobs avoids repeated boots, which made Exercism's test runner about 4 times faster.

### Julia

**Julia compiles each method for the exact argument types it sees, so type-stable loops run near C speed and the first call pays compile time.** It sits at 2.7x on the Benchmarks Game after warm-up. If inference cannot pin a type, code boxes values and slows down with no error; `@code_warntype` and allocation counts from `@time` find it. Julia 1.9's package images cut time to first execution from Julia 1.7's figures: DataFrames 17.39 s to 0.38 s and GLMakie 64.62 s to 1.66 s; load time fell less, GLMakie 12.21 s to 9.47 s. Bare start-up was 91.9 ms in the 1.11 post, and one user saw 389 ms.

**Tuning and failure modes.** Start with `-t auto` to use all cores; Julia defaults to 1 worker thread. `--heap-size-hint` makes the GC collect harder past a limit. A loop that never allocates can block GC on other threads unless it calls `GC.safepoint()`. Data races are unchecked: "Julia is not memory safe and crashes or worse can result". Julia 1.12's experimental `--trim` shrinks hello world from about 205 MB to 1.1–1.7 MB but still needs about 91–92 MB of libraries, and "most public packages don't work" with it.

### R

**R is fast only when vectorised.** `x + y` or `sum(x)` runs one C or Fortran loop; an R `for` loop pays interpreter cost per element, with reported gaps of about 9x to 200x from blogs. One Rcpp port of a 10-million-step loop went from 460 ms to 19 ms. Changing an object with a second binding copies it; changing one data-frame row copies every column, and `tracemem()` prints each copy. All data lives in RAM and copies can double peak use. The R API "should only be called from the main thread", so parallelism comes from threaded BLAS, OpenMP in C code, or forked workers through `parallel::mclapply`.

**R knobs.** Byte-compilation runs by default at level 3 since R 3.4.0, so there is little to gain there. The real levers are moving work into vectorised calls, data.table's in-place `:=`, Rcpp for a hot loop, and arrow or duckdb for data larger than memory (opinion, widely held). ALTREP stores `1:1e6` as its endpoints in 680 bytes.

## Shells and awk

**A shell is an interpreter whose basic operation is starting another program.** Every external command costs a fork and exec, and every `$(...)` and pipeline stage costs a fork even for builtins. Measured here, single runs on bash 5.3.20, dash 0.5.13.4, busybox 1.36.1 and gawk 5.4.1:

| Test | bash | dash | busybox sh | gawk |
|---|---|---|---|---|
| 2,000 runs of `/usr/bin/true` | 0.54 ms each | 0.36 ms each | 0.47 ms each | — |
| 2,000 `x=$(echo hi)` | 0.31 ms each | 0.15 ms each | 0.13 ms each | — |
| 1,000,000-step `$((s+i))` loop | 2.13 s | 0.85 s | 2.07 s | 0.03 s |
| Sum 2,000,000 lines with `while read` | 4.06 s | 0.80 s | 6.32 s | 0.18 s; busybox awk 0.75 s |

**dash is 2.5–5 times faster than bash at interpreting, and awk is 28–70 times faster than any shell on the arithmetic loop and 4–35 times faster at reading lines.** The same 2,000-step loop with the builtin `true` took 0.005 s in bash, about 2.5 µs a step, and the million-step loop took 0.85–2.13 µs a step. So an external command costs several hundred times one loop step: about 220–250 times in bash, 230 in busybox and 420 in dash.

**Pipelines are free multi-core concurrency.** `zstd -d | grep | sort` runs each stage as a process with back-pressure from pipe buffers. Everything else is weak: `set -e` is ignored in `if` tests, `&&` and `||` lists except the last command, and every pipeline stage but the last unless `pipefail` is set. Traps run between commands, not during them, and variables set in a pipeline stage vanish, the classic `cmd | while read` bug.

**Shell knobs.** `set -o pipefail` makes a pipeline fail when any stage fails, but then a `SIGPIPE` exit from a stage cut off by `head` also counts as failure (unverified for every tool). `shopt -s lastpipe` runs the last pipeline stage in the current shell so its variables survive. Use dash for `/bin/sh` scripts that loop, and move any per-line loop into awk.

**awk is the fast text runtime already on every system.** It runs in one process with associative arrays and floating-point maths, and it streams: gawk did the 50 MB word count in 1.35 s with 5.9 MB, slower than Python's 0.59 s but with about 1% of the memory. It breaks on quoted CSV and nested data.

## Matching workloads to runtimes

| Workload | Runtimes that fit | Runtimes to avoid | Why |
|---|---|---|---|
| Short-lived CLI | C, Rust, Zig, Go; .NET Native AOT, GraalVM Native Image | JVM with frameworks, BEAM, Julia, Ruby with RubyGems | Native starts in under 1.5 ms; the BEAM takes about 0.1–0.5 s, published, not measured here, Julia about 0.1–0.4 s, Ruby 23 ms with gems |
| Hook run on every keystroke | Rust, Go, Zig, C; Lua or LuaJIT inside a host; dash | Node, Python with heavy imports, JVM, BEAM | Budget is a few ms; Node takes 18–26 ms and Python 5–9 ms before any import |
| Long-running service | JVM, .NET, Go, Rust; CRuby with YJIT; BEAM | Shells, PHP for long-lived state, R | JITs warm up once and pay off; mature GCs and profilers; PHP re-boots per request by design |
| Many concurrent connections | BEAM, Go, Node, Rust with Tokio, JVM virtual threads | Thread-per-connection CPython or Ruby, R | Cheap processes, goroutines or one event loop hold thousands of waits |
| CPU-bound batch on many cores | Rust with rayon, C++, Go, JVM, .NET; Python driving native kernels | Pure Python, Ruby, Perl, single-threaded Node | Global locks and single loops cap parallelism; interpreters run 40–130x slower on loops |
| Low-latency soft real-time, such as a game loop | Rust, C++, Zig; JVM with ZGC; BEAM for messaging | GHC with large heaps, D's default GC, Julia's GC, Node with big heaps | No GC or sub-ms pauses; GHC paused up to 1.38 s in 2016–2018 reports, and Go's collector takes 25% of CPU while a marking cycle runs, which can cost frame time in those cycles |
| Numeric arrays | Julia, C++, Rust, .NET with SIMD; Python with NumPy, PyTorch or Numba | Pure-Python loops, R loops, Node beyond typed arrays, BEAM | Native loops over packed data; boxed floats cost about 4x the memory and many times the time |
| Text processing | awk and Perl for line filters; Rust, Zig, C, Go for volume; Python for mixed work | Shell `while read` loops; Node and Java with one object per word | Locally native code took 0.12–0.27 s, Java and Node 0.82–1.16 s with 629–909 MB, `while read` 4x gawk in dash and 23x in bash |
| Embedding a scripting layer | Lua, LuaJIT, QuickJS, Luau | CPython, Node, JVM | Lua is a 293 KB interpreter with a reentrant C API and about 1 ms start (0.7 ms minimum); CPython and V8 are heavy and harder to isolate |
| Sandboxed plugins | Wasmtime, workerd isolates, Deno with tight permissions | Node's permission model, native plugins, LuaJIT FFI | Wasm guests have no ambient authority; Node's model "does not protect against malicious code" |

## Not verified

- HotSpot's interpreter, C1 and C2 tier details; the cause of ZGC's 250 ms local start-up; Native Image hello-world start-up and FFM support.
- .NET's `LibraryImport` per-call cost and the absence of a sub-ms .NET collector; .NET runtime-async numbers came through secondary articles.
- Go's sub-millisecond pause claims; Swift's C call cost; OCaml compile speed, binary size and `noalloc` cost; GHC binary size and FFI costs.
- libuv's default of 4 pool threads; Bun and Deno start-up figures, which are third-party with weak methods; Deno's escape through `--allow-run` and `--allow-ffi`.
- `PYTHON_GIL=0` behaviour on this machine, where no free-threaded build is installed; PyPy's GC; CRuby's and PHP's GC details.
- Julia's interactive RSS baseline and `ccall` cost; R loop multipliers, which come from blogs.
- awk start-up was not timed; shell timings are single runs.
- None of .NET, PyPy, Bun, Deno, PHP, the BEAM, Julia, R, GHC, OCaml or Swift was run on this machine.
- Benchmarks Game ratios were read from unlabelled log-scale charts, with about 5–10% error.

## Sources

**Local.** Measurements on omarchy-main, 2026-11-24: start-up, fib, 50 MB word count, parallel word count and build time with a round-robin harness; JVM flag runs on Temurin 25.0.4.1; shell loops on bash, dash, busybox and gawk. Details are in [performance-evidence.md](performance-evidence.md).

**Cross-runtime.**
- Benchmarks Game: https://benchmarksgame-team.pages.debian.net/benchmarksgame/download/fastest-elapsed-gm.svg , https://benchmarksgame-team.pages.debian.net/benchmarksgame/download/fastest-more-elapsed-gm.svg , https://benchmarksgame-team.pages.debian.net/benchmarksgame/fastest/rust.html , https://benchmarksgame-team.pages.debian.net/benchmarksgame/fastest/javavm-csharpcore.html
- lambda-perf cold starts: https://raw.githubusercontent.com/maxday/lambda-perf/main/data/last.json

**Native.**
- Rust Performance Book: https://nnethercote.github.io/perf-book/build-configuration.html
- musl allocator: https://github.com/meymchen/lspf-analysis/pull/29 , https://github.com/bram209/leptosfmt/pull/191 , https://github.com/hermeticbuild/hermetic-llvm/issues/787
- glibc static linking: https://utcc.utoronto.ca/~cks/space/blog/linux/LinuxStaticLinkingVsGlibc
- Memory safety and hardening: https://www.chromium.org/Home/chromium-security/memory-safety/ , https://security.googleblog.com/2024/11/retrofitting-spatial-safety-to-hundreds.html , https://isocpp.org/files/papers/P3471R3.html , https://best.openssf.org/Compiler-Hardening-Guides/Compiler-Options-Hardening-Guide-for-C-and-C++.html , https://github.com/Coldensjo/Patella-Modern/issues/133
- PGO and BOLT: https://android-developers.googleblog.com/2023/12/faster-rust-toolchains-for-android.html
- Build times: https://quick-lint-js.com/blog/cpp-vs-rust-build-times/
- Zig: https://ziglang.org/download/0.15.1/release-notes.html , https://zig.guide/standard-library/allocators/
- Rust FFI: https://blog.rust-lang.org/2024/09/05/Rust-1.81.0/ , https://github.com/johnthagen/min-sized-rust

**Compiled with a GC or ARC.**
- Go: https://go.dev/doc/gc-guide , https://go.dev/doc/go1.26 , https://go.dev/blog/greenteagc , https://go.dev/blog/container-aware-gomaxprocs , https://www.uber.com/ca/en/blog/zero-growth-stack/ , https://github.com/golang/go/issues/83156 , https://docs.datadoghq.com/profiler/guide/save-cpu-in-production-with-go-pgo/
- cgo: https://www.cockroachlabs.com/blog/the-cost-and-complexity-of-cgo/ , https://shane.ai/posts/cgo-performance-in-go1.21/
- Swift: https://forums.swift.org/t/improving-linked-list-performance-swift-release-and-swift-retain-overhead/17205 , https://github.com/swiftlang/swift/issues/92595 , https://forums.swift.org/t/using-the-static-linux-sdk-produces-very-large-binaries/75583
- OCaml: https://arxiv.org/pdf/2004.11663 , https://tarides.com/blog/2023-07-07-making-ocaml-5-succeed-for-developers-and-organisations/ , https://ocaml.org/releases/5.2.0
- GHC: https://well-typed.com/blog/2021/03/using-ghc-low-latency-gc-in-production/ , https://jameshfisher.com/2016/05/12/latency-working-set-ghc-gc-pick-two/ , https://simonmar.github.io/posts/2016-12-08-Haskell-in-the-datacentre.html

**Managed VMs.**
- OpenJDK JEPs at https://openjdk.org/jeps/NNN : 439, 454, 483, 491, 505, 515, 519, 521, 525, 533, 534, 543, 544; release schedules https://openjdk.org/projects/jdk/27/ and https://openjdk.org/projects/jdk/28/
- Native Image and PetClinic: https://www.infoq.com/articles/spring-boot-3-2-spring-6-1/ , https://blogs.oracle.com/graal/oracle-graalvm-for-jdk-21
- FFM and JNI: https://developer.okta.com/blog/2022/04/08/state-of-ffi-java , https://github.com/Glavo/java-ffi-benchmark
- JFR: https://docs.oracle.com/en/java/javase/21/jfapi/flight-recorder-configurations.html
- .NET: https://devblogs.microsoft.com/dotnet/performance-improvements-in-net-8/ , https://devblogs.microsoft.com/dotnet/performance-improvements-in-aspnet-core-8/ , https://learn.microsoft.com/en-us/dotnet/standard/garbage-collection/datas , https://learn.microsoft.com/en-us/dotnet/core/runtime-config/garbage-collector , https://learn.microsoft.com/en-us/dotnet/core/deploying/native-aot/ , https://startdebugging.net/2026/05/native-aot-vs-readytorun-vs-jit-in-dotnet-11/ , https://learn.microsoft.com/en-us/dotnet/core/whats-new/dotnet-11/runtime

**JavaScript engines.**
- V8: https://v8.dev/blog/maglev , https://v8.dev/blog/pointer-compression , https://v8.dev/blog/trash-talk
- Node: https://nodejs.org/en/learn/asynchronous-work/dont-block-the-event-loop , https://nodejs.org/api/permissions.html , https://nodejs.org/api/ffi.html , https://nodejs.org/api/typescript.html , https://nodejs.org/api/single-executable-applications.html , https://raw.githubusercontent.com/nodejs/node/main/configure.py , https://blog.platformatic.dev/we-cut-nodejs-memory-in-half
- Bun: https://bun.com/blog/bun-v1.4 , https://bun.com/docs/runtime/ffi , https://simonwillison.net/2026/Jul/8/rewriting-bun-in-rust/ , https://codingdunia.com/blog/bun-vs-node-vs-deno-2026/
- Deno: https://deno.com/blog/v2.6 , https://deno.com/blog/v2.7
- Isolates and QuickJS: https://blog.cloudflare.com/cloud-computing-without-containers/ , https://developers.cloudflare.com/workers/platform/limits/ , https://bellard.org/quickjs/

**WebAssembly.**
- Speed: https://arxiv.org/abs/1901.09056 , https://iiswc.org/iiswc2022/IISWC2022_76.pdf
- Wasmtime: https://bytecodealliance.org/articles/wasmtime-10-performance , https://docs.wasmtime.dev/security.html , https://docs.wasmtime.dev/api/wasmtime/struct.Config.html , https://docs.wasmtime.dev/stability-tiers.html
- WASI and threads: https://bytecodealliance.org/articles/WASI-0.3 , https://wasi.dev/releases/wasi-p3 , https://github.com/WebAssembly/wasi-threads , https://go.dev/wiki/WebAssembly

**Dynamic interpreters.**
- CPython: https://docs.python.org/3/whatsnew/3.11.html , https://docs.python.org/3/whatsnew/3.14.html , https://docs.python.org/3.15/whatsnew/3.15.html , https://docs.python.org/3/howto/free-threading-python.html , https://docs.python.org/3.14/c-api/refcounting.html , https://gitlab.archlinux.org/archlinux/packaging/packages/python/-/raw/main/PKGBUILD
- Python alternatives: https://pypy.org/ , https://doc.pypy.org/en/latest/faq.html , https://mypyc.readthedocs.io/en/latest/introduction.html
- Ruby: https://railsatscale.com/2025-01-10-yjit-3-4-even-faster-and-more-memory-efficient/ , https://www.ruby-lang.org/en/news/2023/12/25/ruby-3-3-0-released/
- PHP: https://wiki.php.net/rfc/jit , https://www.php.net/manual/en/opcache.configuration.php , https://frankenphp.dev/docs/worker/
- Lua and LuaJIT: https://www.lua.org/about.html , https://www.lua.org/manual/5.5/readme.html , https://luajit.org/ext_ffi.html
- Perl: https://perldoc.perl.org/perlre

**Specialised runtimes.**
- BEAM: https://www.erlang.org/doc/system/eff_guide_processes.html , https://www.erlang.org/doc/system/binaryhandling.html , https://www.erlang.org/doc/apps/erts/garbagecollection.html , https://www.erlang.org/doc/apps/erts/erl_nif.html , https://www.erlang.org/doc/apps/erts/beamasm.html , https://www.erlang.org/doc/system/distributed.html , https://blog.stenmans.org/theBeamBook/ , https://arxiv.org/pdf/2607.10443 , https://forum.elixirforum.com/t/with-flame-out-what-can-we-do-to-speed-up-elixir-startup-times/60233
- Julia: https://docs.julialang.org/en/v1/manual/performance-tips/ , https://docs.julialang.org/en/v1/manual/multi-threading/ , https://docs.julialang.org/en/v1/devdocs/gc/ , https://julialang.org/blog/2023/04/julia-1.9-highlights/ , https://julialang.org/blog/2024/10/julia-1.11-highlights/ , https://lwn.net/Articles/1006117/
- R: https://cran.r-project.org/doc/manuals/r-release/R-ints.html , https://cran.r-project.org/doc/manuals/r-release/R-exts.html#OpenMP-support , https://adv-r.hadley.nz/names-values.html , https://gallery.rcpp.org/articles/run_sum-benchmark/

**Shells.**
- https://www.gnu.org/software/bash/manual/html_node/The-Set-Builtin.html , https://www.gnu.org/software/bash/manual/html_node/Pipelines.html
