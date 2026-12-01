# Performance evidence: what languages and runtimes are fast and slow at

Published figures checked on 2026-11-24; local figures measured on this machine that day under load.

The numbers support seven conclusions:

1. **Start-up splits runtimes most sharply.** Native binaries from C, Rust, Zig and Go start in under about 1 ms on this machine, at 0.3 to 0.9 ms minimum. That is at the harness floor of 0.5 to 0.7 ms, and Zig's 0.3 ms sits below it, so treat native start-up as a tie. Lua, Perl and the shells take about 1 ms. At best Python takes 5 to 7 ms, Java about 12 ms, Node about 18 ms and Ruby about 23 ms; on average Python takes about 7 to 9 ms, Java 12 to 17 ms and Node 18 to 26 ms. On AWS Lambda the order holds: native code about 20 ms, the JVM and .NET's JIT 180 to 241 ms.
2. **Interpreters are 20 to 105 times slower than native code on tight loops.** That is the naive Fibonacci result here, and the Benchmarks Game shows 62 to 131 times for Ruby, Python, Perl, Lua and Erlang. JITs close most of the gap: Java came within 1.6x of Rust and LuaJIT within 1.9x.
3. **On text word-counting the gap shrinks to 3 to 7 times.** Python, Perl, Lua and Ruby spend that work inside C-coded string and hash functions. Java and Node were slower than the interpreters, 7 to 10 times native, and used 630 to 910 MB against about 50 MB for C and Zig. Those programs build one string per word, and Java ran with its default heap ceiling of about 16 GB.
4. **Eight workers gave 1.4 to 2.9 times, never 8 times.** Starting workers and merging results stay serial, and in most of the programs so does reading the file. The parallel programs do not always use the same method as the single-threaded ones, so the speed-ups mix worker count with method.
5. **Build times range from 43 ms to 2.4 s.** gcc compiles one file in 43 ms and Go rebuilds after an edit in 78 ms. Rust takes 0.2 s for one file and 2.0 s for a clean build with one dependency. Zig takes 0.5 s per edit and 2.4 s cold.
6. **Algorithms and libraries decide more than the language.** C++ lost to C in a well-known energy ranking only because of a slower regex library. Prisma moved its engine away from Rust. The vendor's benchmarks showed it faster, but an independent test found slower first queries (69 ms to 236 ms). Energy use follows run time, so an energy ranking is a speed ranking.
7. **Most famous 10x rewrites were mostly redesign.** The TypeScript compiler's Go port owes about half its 10x to parallelism. uv's 80 to 115x over pip comes from caching. Polars beats pandas through a query optimizer and threads.

## Measured on this machine

### Method and caveats

The benchmark programs are in [runtime-bench/](runtime-bench/README.md), which explains how to build and run each one.

- **Machine:** omarchy-main, Intel Core i7-14700K with 8 P-cores plus 12 E-cores, 28 logical CPUs, 64 GB RAM, Arch Linux kernel 7.2.15, `powersave` governor with turbo active. Main run 2026-11-24, 07:15 to 07:30.
- **Load:** the machine was busy. Load average was 20 to 23, a `restic` backup and several agent sessions were running, and 70 GB of swap was in use. Standard deviations reached 20 to 35% on the longer runs. **Treat any difference under 1.3x as a tie.** The minimum is a better estimate than the mean.
- **Pinning:** single-thread runs were pinned to logical CPUs 0,2,4,...,14, one per P-core. Build runs were not pinned.
- **Harness:** `harness.py` runs each command once to warm up, and on that run only, when the spec gives an expected output, checks it. Timed runs do not check output. It then runs all commands round-robin and times each from spawn to exit. Peak RSS, the resident set size or physical memory a process holds at its largest, comes from a small static wrapper, `rssrun.c`, which adds about 0.2 ms.
- **Runs:** start-up 40 per command; Fibonacci, word count, parallel and build 10 each.
- **Versions:** CPython 3.14.8 (GIL on, JIT off), Node v26.12.0, Temurin OpenJDK 25.0.4.1, Go 1.27.3, rustc and cargo 1.99.1, GCC 16.2.1, clang 23.1.3, Zig 0.15.2, Ruby 3.4.10, Lua 5.5.1, LuaJIT 2.1.1792588164, Perl 5.44.0, bash 5.3.20, dash, BusyBox 1.36.1, gawk.
- **Flags:** `gcc -O2`, `clang -O2`, `rustc -C opt-level=3`, default `go build`, `zig build-exe -O ReleaseFast`, default `javac`, `cargo --release --offline`.
- **Programs are idiomatic, not tuned.** Each is the plain way to write the task. Faster versions exist in every language and would change the order. The plain ways differ: C and Zig lowercase the buffer in place, while Rust makes a lowercase copy and Java and Node build millions of strings.
- **Raw data:** the run specs and raw samples were not kept, because they held machine-specific paths, so the uncertainty in these tables cannot be rechecked. The fixed round-robin order and the load can bias the comparison.
- **Not measured:** .NET (runtime 10.0.13 is installed but no SDK), PyPy, Bun, Deno, PHP, the BEAM, Julia, Haskell, OCaml, Swift, Python's JIT and free-threaded builds, and GraalVM native-image.

Some runtimes were also timed in separate, smaller runs the same day. Those figures appear in an extra column where they differ. They use other methods: means of 20 or 30 runs, best of 3, or five runs timed with the shell's `date`.

### Start-up and memory: a program that prints "hello"

| Runtime | min ms | mean ms | peak RSS MB | Separate run the same day |
|---|---:|---:|---:|---|
| `/usr/bin/true`, the harness floor | 0.5 | 0.7 | 1.6 | |
| C, gcc -O2 / -static | 0.4 / 0.4 | 0.7 / 0.5 | 1.5 / 0.5 | |
| C, clang -O2 | 0.5 | 0.7 | 1.5 | |
| Rust | 0.5 | 0.9 | 1.9 | |
| Go | 0.9 | 1.3 | 1.4 | |
| Zig ReleaseFast / ReleaseSmall | 0.3 / 0.3 | 0.5 / 0.4 | 0.3 / 0.3 | |
| Lua 5.5 | 0.7 | 1.1 | 2.3 | 0.9 ms, mean of 30 |
| LuaJIT | 0.7 | 1.3 | 2.7 | 1.1 ms, mean of 30 |
| Perl | 1.1 | 2.0 | 5.4 | 1.7 ms, mean of 30 |
| bash / dash / busybox sh | 1.1 / 0.7 / 0.4 | 1.6 / 1.0 / 0.6 | 4.0 / 2.7 / 0.8 | |
| Python `-I -S`, no site module | 5.0 | 7.4 | 8.4 | 7.4 ms, mean of 30 |
| Python default | 6.6 | 9.2 | 9.1 | 8.7 ms, mean of 30 |
| Ruby `--disable-gems` | 4.4 | 6.9 | 10.3 | 7.0 ms, mean of 30 |
| Ruby default, loads RubyGems | 22.9 | 33.3 | 13.1 | 31 ms, mean of 30 |
| Java, default class-data archive | 11.6 | 17.4 | 41.3 | 16 ms and 40 MB, mean of 20 |
| Java `-Xshare:off` | 25.8 | 38.2 | 35.5 | 35 ms, mean of 20 |
| Java from source, `java Hello.java` | 211.9 | 285.6 | 98.2 | |
| Node | 17.6 | 25.5 | 49.2 | 21 to 27 ms over 5 runs; 45 MB |

Earlier spot checks in [why-and-when-each-language.md](why-and-when-each-language.md) gave Python 14 to 19 ms with site-packages and Java 29 ms with class-data sharing (CDS) off. Those were single loops under different load. These round-robin runs supersede them, and the gap is unexplained beyond load and caching.

So Python starts in 5 to 7 ms at best and 7 to 9 ms on average. Java starts in 11.6 ms at best and 16 to 17 ms on average. RubyGems costs Ruby about 18 to 26 ms. Java's class-data-sharing archive halves its start-up. Running Java from source pays for a compile on every run.

Java's garbage collector choice also changes start-up. In a separate run of 20, Serial GC started in 14 ms with 38 MB, and Shenandoah or Parallel in 17 ms. ZGC took 254 to 343 ms over 5 runs, probably from reserving its 16 GB default maximum heap (unverified cause). Do not use ZGC for short programs.

### Binary sizes for "hello"

| Build | Size | Linking |
|---|---:|---|
| C, gcc or clang -O2 | 16 KB | dynamic glibc |
| C, gcc -O2 -static | 857 KB | static |
| Rust | 445 KB, 338 KB stripped | dynamic glibc and libgcc_s |
| Go | 2.35 MB, 1.52 MB stripped | static |
| Zig ReleaseFast | 885 KB with debug info, 18 KB stripped | static, no libc |
| Zig ReleaseSmall | 12 KB | static |
| Java `Hello.class` | 405 B | needs a JVM |

### CPU, one thread: naive recursive Fibonacci

| Runtime | fib(35) min ms | fib(35) mean ms | fib(40) min ms | fib(40) mean ms | peak RSS MB | fib(35), separate best of 3 |
|---|---:|---:|---:|---:|---:|---:|
| C, gcc -O2 | 9.5 | 11.4 | 99.9 | 107.0 | 1.8 | 9 ms |
| Zig ReleaseFast | 18.0 | 20.5 | 174.1 | 181.6 | 0.2 | |
| Rust | 17.2 | 20.7 | 183.0 | 200.6 | 1.9 | |
| C, clang -O2 | 17.9 | 20.3 | 186.3 | 191.8 | 1.8 | |
| Java, C2 JIT | 41.0 | 50.9 | 289.5 | 315.8 | 41.8 | |
| Go | 30.6 | 33.3 | 319.2 | 335.8 | 1.4 | |
| LuaJIT | 31.3 | 39.4 | 343.7 | 379.7 | 3.0 | 38 ms |
| Node, V8 | 72.5 | 81.9 | 581.8 | 626.7 | 54.0 | |
| Ruby `--yjit` | 84.8 | 105.6 | | | 13.8 | 83 ms |
| LuaJIT `-joff`, interpreter only | | | | | | 257 ms |
| Lua 5.5 | 350.4 | 363.0 | | | 2.5 | 355 ms |
| Ruby interpreter | 466.4 | 493.8 | | | 13.2 | 475 ms |
| Python 3.14 | 540.6 | 588.8 | | | 9.3 | 533 ms |
| Perl | 1820.2 | 1905.8 | | | 6.1 | 2,163 ms |

fib measures function-call overhead and little else. Against Rust's minimum, Lua is 20x slower, Ruby 27x, Python 31x and Perl 106x. GCC's 2x lead over clang, Rust and Zig comes from one optimization: it turns one of the two recursive calls into a loop. Java's fib(35) time is mostly JIT warm-up. By fib(40) it is 1.6x Rust, and Java at 290 ms against Go at 319 ms is within the 1.3x tie band. YJIT makes Ruby 5.5x faster in the main run and 5.7x in the separate run. LuaJIT's JIT makes it 6.8x faster than its own interpreter.

Shells ran fib(22) instead, because fib(35) takes minutes. bash took 352.5 ms at minimum, busybox sh 120.6 ms and dash 54.7 ms. Python took 10.1 ms on average for the same input, start-up included.

### Shell and awk loops

Single runs, separate from the main harness:

| Test | bash | dash | busybox sh | gawk |
|---|---|---|---|---|
| 2,000 runs of `/usr/bin/true` | 0.54 ms each | 0.36 ms each | 0.47 ms each | |
| 1,000,000-step `$((s+i))` loop | 2.13 s | 0.85 s | 2.07 s | 0.03 s |
| Sum 2,000,000 lines with `while read` | 4.06 s | 0.80 s | 6.32 s | 0.18 s; busybox awk 0.75 s |

Each external command costs a shell about 0.4 to 0.5 ms. One step of the million-step loop costs 0.85 to 2.13 µs, so a command costs several hundred times one loop step, about 220 to 420 times. awk runs the same arithmetic 28 to 70 times faster than any shell loop.

### Text processing, one thread: word frequencies in 50 MB

Each program reads a 50,003,978-byte ASCII file, lowercases it, splits on whitespace, counts words in a hash map and reports the top word.

| Runtime | min ms | mean ms | peak RSS MB | Times the fastest |
|---|---:|---:|---:|---:|
| Zig, `std.StringHashMap` | 116.4 | 130.4 | 47.9 | 1.0 |
| C, clang -O2, hand-written hash table | 163.8 | 185.3 | 49.7 | 1.4 |
| Rust, `HashMap<&str,_>` with SipHash | 164.8 | 201.4 | 97.2 | 1.4 |
| C, gcc -O2 | 174.6 | 191.8 | 49.7 | 1.5 |
| Go, `strings.Fields` and a map | 266.3 | 312.0 | 251.4 | 2.3 |
| LuaJIT | 424.8 | 526.8 | 145.8 | 3.6 |
| Lua 5.5 | 573.5 | 654.4 | 97.8 | 4.9 |
| Python, `str.split` and `Counter` | 593.7 | 728.0 | 477.6 | 5.1 |
| Perl, `split ' '` and a hash | 655.6 | 840.7 | 639.9 | 5.6 |
| Java, `split("\\s+")` and `HashMap.merge` | 815.8 | 1060.2 | 909.0 | 7.0 |
| Ruby, `split` and `tally` | 855.8 | 1026.2 | 412.2 | 7.4 |
| Ruby `--yjit` | 894.4 | 1049.7 | 412.6 | 7.7 |
| Node, `split(/\s+/)` and `Map` | 1155.0 | 1385.5 | 628.9 | 9.9 |
| gawk, line by line | 1351.0 | 1593.4 | 5.9 | 11.6 |
| busybox awk | 4084.9 | 4428.0 | 0.7 | 35.1 |

Zig's lead over clang is 1.41x, just outside the 1.3x tie band, and the longer runs varied by 20 to 35%, so read the native rows as one group. Python, Perl and Ruby sit close to the JIT runtimes here, and YJIT gives Ruby nothing, because the time goes into built-in C code. Java and Node build an array of 6.9 million strings. Java's default heap ceiling, a quarter of RAM or about 16 GB, probably lets it grow to 909 MB instead of collecting; no GC log was taken, so the split between allocation and the ceiling is not measured. C and Zig hold only the file and a 2,974-word map, so they stay near 50 MB. Rust uses twice that because it makes a lowercase copy. awk streams lines, so it uses almost no memory but is slowest.

### Parallel word count: 8 workers on 8 P-cores

| Runtime and mechanism | min ms | mean ms | peak RSS MB | Speed-up over its own single thread |
|---|---:|---:|---:|---:|
| Rust, rayon 1.12 `par_iter` | 74.8 | 85.9 | 99.4 | 2.2x |
| Go, 8 goroutines | 101.0 | 142.6 | 210.6 | 2.6x |
| Python, `multiprocessing.Pool(8)` | 247.3 | 288.9 | 24.2, parent only | 2.4x |
| Node, 8 `worker_threads` over a SharedArrayBuffer | 394.3 | 441.6 | 1011.9 | 2.9x |
| Java, `parallelStream` over 8 chunks | 569.8 | 619.2 | 965.9 | 1.4x |

None come near 8x. Starting workers and merging maps stay serial, and other jobs competed for the P-cores. Most programs read the file once before splitting it, but Python's workers each read their own byte range, so its reading is not serial. The methods also change: Go's single-threaded program builds one slice of all the words, while its parallel one lowercases each chunk and keeps a map per worker. So each speed-up mixes worker count with a change of method. Python's RSS counts only the parent, because the workers are children of the forkserver, so its 24.2 MB cannot be ranked against a threaded process. Java gains least because its single-threaded file read and `substring` copies take much of the run.

### Build time for the word-count program

| Build | min ms | mean ms | Largest process RSS MB |
|---|---:|---:|---:|
| `gcc -O2 wc.c` | 43.2 | 51.4 | 45.2 |
| `clang -O2 wc.c` | 48.2 | 57.6 | 106.4 |
| `rustc -C opt-level=3 wc.rs` | 198.5 | 217.8 | 157.7 |
| `cargo build --release`, no dependencies, after `cargo clean` | 254.4 | 282.1 | 157.6 |
| `cargo build --release`, nothing changed | 10.9 | 14.4 | 29.7 |
| `cargo build --release` with rayon, after `cargo clean`, 6 crates | 2025.1 | 2138.6 | 313.7 |
| `go build`, empty cache, rebuilds the standard library | 1521.8 | 1619.1 | 307.8 |
| `go build`, warm cache, unchanged | 24.9 | 26.9 | 21.4 |
| `go build`, warm cache, after an edit | 78.0 | 88.8 | not measured |
| `zig build-exe -O ReleaseFast`, empty cache | 2375.2 | 2475.9 | 244.4 |
| `zig build-exe -O ReleaseFast`, warm cache | 506.9 | 536.0 | 114.1 |
| `zig build-exe`, after an edit | 501.4 | 530.9 | not measured |
| `javac Wc.java` | 249.3 | 300.1 | 120.2 |

Zig's cache keeps library pieces but not the program, so every build re-runs LLVM and an edit costs about 0.5 s even for 40 lines. Go has the fastest edit-and-rebuild loop of the compiled languages once its standard library is cached.

## Published comparisons

### The Benchmarks Game

The Computer Language Benchmarks Game runs small programs on one quad-core 3.0 GHz Intel i5-3330 and keeps each language's fastest program. Leaders use multiple cores, libraries such as GMP and hand-written SIMD; the C n-body leader uses AVX intrinsics. The site itself calls these "micro benchmarks" that are "far from realistic".

The summary is the geometric mean of each language's elapsed time divided by the fastest program, data dated 5 March 2025. The chart prints no numbers. These ratios were read off a log-scale plot, so each carries about ±5 to 10% error.

| Times the fastest | Implementations |
|---|---|
| 1 to 1.3 | C gcc 1.1, C++ g++ 1.3, Rust 1.3 |
| 2 to 4 | C# AOT 1.9, Chapel 2.0, Julia 2.7, Intel Fortran 2.8, Go 3.4, Swift 3.4, Haskell GHC 3.6, Java native-image 3.6, Ada 3.7 |
| 4 to 6 | F# 4.3, Free Pascal 5.0, SBCL Lisp 5.1, Dart AOT 5.6, OCaml 6.0, Node.js 6.2 |
| about 13 | Racket 13 |
| 40 to 165 | PHP 41, Ruby 62, Python 71, Perl 83, Lua 103, Erlang 131, Pharo Smalltalk 162 |

Zig, PyPy, LuaJIT and TypeScript are not listed. Java on HotSpot and C# on the JIT are listed but left out of this chart.

C# beats Java on 7 of 10 tests in the direct comparison, with java 23 against .NET SDK 9.0.100. fasta and pidigits are ties. Java wins binary-trees, 2.62 s against 6.40 s, or 2.44x. Typical memory is 32 to 34 MB for C# and 60 to 62 MB for Java. Many of the fastest C# programs are flagged for hand-written vector instructions.

### Energy studies and the 2024 critique

Pereira and others ranked 27 languages by energy using Benchmarks Game programs (SLE 2017; journal version 2021). Normalized energy: C 1.00, Rust 1.03, C++ 1.34, Java 1.98, JavaScript 4.45, TypeScript 21.50, PHP 29.30, Ruby 69.91, Python 75.88.

Van Kempen, Kwon, Nguyen and Berger re-examined it in "It's Not Easy Being Green" (arXiv 2410.05460, 2024, revised 2025 for ASE'25). Once core count is controlled, average power is nearly constant at 189.8 ± 0.5 W, so energy follows run time. Doubling active cores adds only about 30 W. Memory activity is about 2 to 8% of CPU energy. C++ trailed C only because its regex program used Boost, 8.9x slower than C's PCRE. TypeScript trailed JavaScript because its mandelbrot program was single-threaded. Their conclusion: the language "has no significant impact on energy consumption beyond execution time."

### Web servers: TechEmpower Round 23, the final round

Round 23 ran in early 2025 on 40-gigabit networking. The project was archived on 24 March 2026, so no further rounds will come. The table gives the best Fortunes result per language, computed from the raw data as requests per second at the best concurrency. Fortunes does a database query, sorting and HTML templating.

| Language | Best framework | Req/s | % of leader |
|---|---|---:|---:|
| Rust | may-minihttp | 1,327,379 | 100 |
| C | h2o | 1,226,814 | 92 |
| C++ | lithium-postgres | 1,073,846 | 81 |
| Java | vertx-postgres | 1,040,600 | 78 |
| JavaScript | just | 982,024 | 74 |
| Go | fasthttp-prefork | 959,399 | 72 |
| PHP | php-ngx-pgsql | 785,962 | 59 |
| C# | aspnetcore, platform | 741,878 | 56 |
| Lua | openresty | 304,355 | 23 |
| TypeScript | elysia-postgres on Bun | 284,991 | 21 |
| Ruby | rack-iodine | 239,863 | 18 |
| Dart | dart | 188,239 | 14 |
| Python | fastwsgi-asgi | 174,439 | 13 |
| Elixir | phoenix | 168,507 | 13 |
| Haskell | ihp | 90,448 | 7 |
| Swift | hummingbird-postgres | 57,038 | 4 |
| Julia | jewelia | 27,185 | 2 |
| Zig | httpz | 25,360 | 2 |

Popular full frameworks score far lower on the same test: Fiber 385,513; Spring 243,640; Phoenix 168,507; Gin 110,596; FastAPI 109,167; NestJS 82,444; Express 78,136; Rails 40,161; Django 32,637; Laravel 16,493. On the JSON test the leaders in eight languages land within 13% of each other at 2.8 to 3.1 million requests per second. That suggests a shared limit, probably the network, but proving it would need link-use data or a run on a faster network. Low scores for Zig, Swift, Julia and Haskell mostly reflect few, less-tuned entries.

### Cold starts on AWS Lambda

The lambda-perf project times 10 cold starts of a hello-world function per runtime each day in us-east-1. Averages at 512 MB, x86_64, zip packaging, data generated 2026-11-23:

| Runtime | Init ms | Memory MB |
|---|---:|---:|
| Rust | 20 to 21 | 14 |
| C++ 11 on Amazon Linux 2 / on al2023 | 21 / 66 | 14 |
| Go | 58 to 63 | 17 to 18 |
| Python 3.10 to 3.13 / 3.14 | 72 to 81 / 103 | 27 to 34 |
| .NET 8, 9, 10 native AOT | 76 to 93 | 20 to 22 |
| LLRT, AWS's low-latency JavaScript | 76 | 32 |
| Swift 5.8 / 6.2 | 129 to 136 | 28 to 29 |
| Node.js 20, 22, 24 | 133 to 140 | 63 to 74 |
| GraalVM native-image Java 17 to 25 | 144 to 162 | 31 to 34 |
| Java 17, 21, 25 on the JVM | 180 to 231 | 81 to 92 |
| Ruby 3.2 to 3.4 | 202 to 264 | 32 to 34 |
| .NET 8, 10 with the JIT | 233 to 241 | 65 to 68 |
| Bun, custom runtime / layer | 248 / 440 | 44 / 76 |

Other memory sizes and arm64 give quite different numbers. These are empty functions; real Spring or ASP.NET apps take much longer (unverified). In this table, ahead-of-time compilation cuts start-up about 2.6 to 3 times for .NET Native AOT and about 1.4 times for GraalVM native-image.

### WebAssembly against native code

Jangda and others (USENIX ATC 2019) compiled SPEC CPU C and C++ programs to WebAssembly. They ran 1.45x slower than native in Firefox and 1.55x in Chrome, with worst cases of 2.08x and 2.5x. A 2022 IISWC study ran C programs in standalone runtimes: Wasmtime 1.67x, Wasmer 1.59x, WAVM 3.54x, Wasm3 6.99x and WAMR 9.57x. Neither study measured Rust. Wasmtime instantiates a module in about 5 µs after compiling it, measured on one module in 2022.

## Rewrites with measured before and after

| Project | From → to | Gain | How much came from redesign |
|---|---|---|---|
| TypeScript compiler | JavaScript → Go, 2025 | VS Code type-check 77.8 s → 7.5 s, 10.4x; TypeORM 13.5x; editor load 9.6 s → 1.2 s; memory about half | About half. Hejlsberg said half came from native code and half from shared-memory parallelism; this rests on a secondary source, a 2026 DevClass interview. The port is line by line. |
| Discord Read States | Go → Rust, 2020 | Removed latency spikes every 2 minutes from Go's forced GC; better latency, CPU and memory | Mostly the runtime: no GC pauses. Also changed a HashMap to a BTreeMap and cut copies. |
| uv | pip in Python → Rust, 2024 | 8 to 10x without cache, 80 to 115x with a warm cache; `uv venv` about 80x | Mostly design: a global cache, links instead of copies, a new resolver. |
| Ruff | Flake8 and Pylint in Python → Rust | "10 to 100x"; users report 20 s → 0.2 s and 2.5 min → 0.4 s | Mixed: native code plus one shared parse and parallel files. User reports, not controlled tests. |
| Polars | pandas → Rust engine, PDS-H 2025 | SF-10: 365.71 s → 3.89 s streaming, about 94x; 9.68 s in memory, about 38x | Mostly design: a query optimizer, threads and columnar memory. Run by the Polars team on 96 vCPUs. |
| Prisma 7 | Rust engine → TypeScript and WebAssembly, 2025 | Up to 3.4x faster queries; one query 1,539 ms → 136 ms; engine 14 MB → 1.6 MB. The vendor's table also has ties and regressions. An independent test found first query 69 ms → 236 ms. | All of it, but the share from the boundary is unknown. Leaving Rust removed the cost of passing data between Rust and JavaScript, and the same change replaced the query compiler and the driver path, so the benchmark measures them together. |

## Performance tiers

Tiers summarize the evidence above. The 1.3x tie band and the tier cut-offs come from one loaded machine and one set of programs, so they are working thresholds, not general ones. CPU: **top** is within 1.5x of the fastest, **high** 1.5 to 4x, **middle** 4 to 13x, **low** 40x or more. Memory and start-up figures are from this machine ("here") or Lambda at 512 MB. Compile speed: **fast** means under 0.1 s per edit, **medium** 0.2 to 0.6 s, **slow** seconds.

| Language or runtime | CPU throughput | Memory | Start-up | Compile speed |
|---|---|---|---|---|
| C | Top: 1.1x BG; 1.4x on word count | Small: 1.5 MB hello; 50 MB word count | Instant: 0.4 ms here | Fast: gcc 43 ms |
| C++ | Top: 1.3x BG | Small: 14 MB Lambda | 21 ms Lambda on al2, 66 ms on al2023 | Slow (unverified) |
| Rust | Top: 1.3x BG; 1.4x on word count | Small: 1.9 MB hello; 97 MB word count; 14 MB Lambda | Instant: 0.5 ms here; 20 ms Lambda | Medium to slow: 0.2 s one file; 2.0 s clean with rayon; 55% of surveyed users wait over 10 s per rebuild |
| Zig | Top: fastest here on word count; 1.0x Rust on fib | Small: 0.3 MB hello; 48 MB word count | Instant: 0.3 ms | Medium to slow: 0.5 s per edit; 2.4 s cold |
| Go | High: 3.4x BG; 2.3x on word count | Medium: 1.4 MB hello; 251 MB word count; 18 MB Lambda | Instant: 0.9 ms here; 58 to 63 ms Lambda | Fast: 78 ms after edit; 1.5 s cold |
| C# on .NET | High: AOT 1.9x BG; beats Java on 7 of 10 | Medium: 32 to 34 MB BG; AOT 20 to 22 MB, JIT 65 to 68 MB Lambda | AOT 76 to 93 ms; JIT 233 to 241 ms Lambda | Not measured (unverified) |
| Java on HotSpot | High: 1.6x Rust on fib(40); 7.0x on word count | Large: 41 MB hello; 909 MB word count; 60 to 62 MB BG; 81 to 92 MB Lambda | 11.6 to 17 ms here; 180 to 231 ms Lambda | Medium: javac 249 ms |
| Java native-image | High: 3.6x BG | Medium: 31 to 34 MB Lambda | 144 to 162 ms Lambda | Slow (unverified) |
| Swift | High: 3.4x BG | Small: 28 to 29 MB Lambda | 129 to 136 ms Lambda | (unverified) |
| Haskell GHC | High: 3.6x BG | (unverified) | (unverified) | Slow (unverified) |
| Julia | High: 2.7x BG after warm-up | (unverified) | Slow first call (unverified) | Compiles at run time |
| OCaml, Dart AOT | Middle: 6.0x and 5.6x BG | (unverified) | (unverified) | (unverified) |
| JavaScript on Node | Middle: 6.2x BG; 3.2x Rust on fib(40); 9.9x on word count | Large: 49 MB hello; 629 MB word count; 63 to 74 MB Lambda | 17.6 to 27 ms here; 133 to 140 ms Lambda | None for JavaScript; TypeScript checks 10x faster with the Go port |
| Bun | Not measured | 44 MB Lambda | 248 ms Lambda custom runtime | None |
| LuaJIT | High: 1.9x Rust on fib(40); 3.6x on word count | Small: 2.7 MB hello; 146 MB word count | Instant: 0.7 ms | None |
| Lua 5.5 | Low: 103x BG; 20x Rust on fib; 4.9x on word count | Small: 2.3 MB hello; 98 MB word count | Instant: 0.7 ms | None |
| Python | Low: 71x BG; 31x Rust on fib; 5.1x on word count | Medium: 9 MB hello; 478 MB word count; 27 to 34 MB Lambda | 5 to 9 ms here; 72 to 103 ms Lambda | None |
| PyPy | (unverified) | (unverified) | (unverified) | None |
| Ruby | Low: 62x BG; 27x Rust on fib, 4.9x with YJIT; 7.4x on word count | Medium: 13 MB hello; 412 MB word count; 32 to 34 MB Lambda | 23 ms with RubyGems, 4.4 ms without; 202 to 264 ms Lambda | None |
| Perl | Low: 83x BG; 106x Rust on fib; 5.6x on word count | Medium: 5.4 MB hello; 640 MB word count | Instant: 1.1 ms | None |
| PHP | Low: 41x BG; 59% of the leader on TechEmpower | (unverified) | (unverified) | None |
| Erlang and Elixir on the BEAM | Low: 131x BG on CPU loops; Phoenix 13% on TechEmpower | (unverified) | About 0.1–0.5 s, published, not measured here | (unverified) |
| Shells | Lowest: bash fib(22) 352 ms against Python 10 ms | Tiny: 0.8 to 4.0 MB | Instant: 0.4 to 1.1 ms; 0.4 to 0.5 ms per external command | None |
| awk | 11.6x on word count, gawk | Tiny: 5.9 MB on 50 MB of text | Instant | None |

BG means the Benchmarks Game summary ratio.

## How to read benchmark numbers

1. **Check the algorithm and libraries first.** A slower regex library made C++ look worse than C. A query optimizer, not Rust, gave Polars most of its lead.
2. **Ask whether a big speed-up included a redesign.** The TypeScript port is about half parallelism. uv's 80 to 115x is a warm cache. Same-design ports between compiled and JIT languages rarely give more than 2 to 5x (unverified).
3. **Compare against typical code, not the leader.** Benchmarks Game leaders use AVX intrinsics. TechEmpower leaders skip framework layers. Plain Python counted words only 5x slower than native code here.
4. **Keep throughput, start-up and memory apart.** Java is fast on CPU and slow to start. Python on Lambda is the reverse.
5. **Read an energy ranking as a time ranking** unless it controls core count and run time.
6. **Look for a shared ceiling.** When many languages tie, as on TechEmpower JSON at about 3 million requests per second, the test probably measured a shared limit such as the network rather than the languages.
7. **Note the hardware, the load and the date.** The Benchmarks Game uses a 2012-era 4-core desktop. TechEmpower stopped in 2025. The local run here shared a machine at load 20, so gaps under 1.3x are ties.
8. **Measure your own workload.** Profile whether time goes to I/O, the database or the CPU before choosing a language for speed.

## Not verified

- Benchmarks Game ratios were read from a log-scale chart, with about ±5 to 10% error.
- The TechEmpower per-language table was computed from raw JSON. It matches the commonly quoted Spring figure of about 244,000, but the official site may filter or round differently.
- Hejlsberg's half-and-half split for the TypeScript port comes from a secondary source, a DevClass interview.
- Tier cells marked "(unverified)" come from general knowledge, not a fetched source. This includes C++, Haskell and native-image compile speed and all PyPy figures.
- Dropbox, Figma and Bun rewrite claims were not fetched and are left out.
- Polars' benchmark is run by the Polars team; Ruff's figures are user reports.
- Local figures come from one loaded machine, one run each, and idiomatic programs. The run specs and raw samples were not kept, so the tables cannot be audited exactly.
- That the network capped TechEmpower's JSON test; the clustering suggests it but no link-use data was seen.

## Sources

Fetched 2026-11-24 unless noted.

- Local measurements: omarchy-main, 2026-11-24; programs in [runtime-bench/](runtime-bench/README.md).
- Benchmarks Game, data 5 Mar 2025: [index](https://benchmarksgame-team.pages.debian.net/benchmarksgame/index.html); [summary charts](https://benchmarksgame-team.pages.debian.net/benchmarksgame/box-plot-summary-charts.html); [elapsed chart 1](https://benchmarksgame-team.pages.debian.net/benchmarksgame/download/fastest-elapsed-gm.svg) and [chart 2](https://benchmarksgame-team.pages.debian.net/benchmarksgame/download/fastest-more-elapsed-gm.svg); [Java against C#](https://benchmarksgame-team.pages.debian.net/benchmarksgame/fastest/javavm-csharpcore.html); [how measured](https://benchmarksgame-team.pages.debian.net/benchmarksgame/how-programs-are-measured.html); [n-body C #9](https://benchmarksgame-team.pages.debian.net/benchmarksgame/program/nbody-gcc-9.html).
- Energy: [Pereira et al., SLE 2017](https://greenlab.di.uminho.pt/wp-content/uploads/2017/09/paperSLE.pdf); [SCP 2021](https://haslab.github.io/SAFER/scp21.pdf); [van Kempen et al., arXiv 2410.05460, v4 3 Oct 2025](https://arxiv.org/abs/2410.05460).
- TechEmpower: [results](https://www.techempower.com/benchmarks/); [Round 23 raw data](https://www.techempower.com/benchmarks/results/round23/ph.json); [Round 23 issue, Feb 2025](https://github.com/TechEmpower/FrameworkBenchmarks/issues/9589); [archive commentary, opinion](https://dev.to/kaliumhexacyanoferrat/techempower-framework-benchmarks-are-now-archived-whats-next-3l0a).
- Cold starts: [lambda-perf](https://maxday.github.io/lambda-perf/); [data, generated 2026-11-23](https://raw.githubusercontent.com/maxday/lambda-perf/main/data/last.json).
- WebAssembly: [Jangda et al., USENIX ATC 2019](https://arxiv.org/abs/1901.09056); [IISWC 2022 WABench](https://iiswc.org/iiswc2022/IISWC2022_76.pdf); [Wasmtime 1.0 performance, 2022](https://bytecodealliance.org/articles/wasmtime-10-performance).
- Rewrites: [TypeScript native port, 11 Mar 2025](https://devblogs.microsoft.com/typescript/typescript-native-port/); [Hejlsberg interview, DevClass, 28 Jan 2026](https://www.devclass.com/ai-ml/2026/01/28/typescript-inventor-anders-hejlsberg-ai-is-a-big-regurgitator-of-stuff-someone-has-done/4079582); [Discord, 4 Feb 2020](https://discord.com/blog/why-discord-is-switching-from-go-to-rust); [uv, 15 Feb 2024](https://astral.sh/blog/uv); [Ruff README](https://github.com/astral-sh/ruff); [Polars PDS-H, 1 Jun 2025](https://pola.rs/posts/benchmarks/); [Prisma benchmarks, Nov 2025](https://www.prisma.io/blog/prisma-orm-without-rust-latest-performance-benchmarks); [Prisma 7 independent test](https://dev.to/alexgeorgiev17/prisma-orm-7s-rust-free-query-engine-speeds-up-queries-and-slows-down-cold-starts-1ac0).
- Build speed: [Rust compiler performance survey results, 10 Sep 2025](https://blog.rust-lang.org/2025/09/10/rust-compiler-performance-survey-2025-results).
