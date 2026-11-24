# Concurrency, safety and language design compared

Researched on 2026-11-24 by parallel research agents; claims checked against primary sources that day.

Three facts decide most choices. Only Rust in safe code, Swift in Swift 6 language mode (unverified detail) and the BEAM languages (Erlang, Elixir, Gleam) rule out data races by construction. Every garbage-collected language on the NSA/CISA memory-safe list rules out buffer overflows and use-after-free, but null safety, error checking and integer overflow still vary widely. For book text, the string model and the regex engine matter more than raw speed. Rust and Go ship regex engines that run in linear time on any input. Python, Java, JavaScript and Swift default to backtracking engines that one bad OCR line can stall (unverified for V8, Java and Swift).

Pick the concurrency model by workload. For many connections and I/O fan-out, use green threads (Go, Java virtual threads, BEAM) or async/await (Rust tokio, C#, JavaScript, Python asyncio). For CPU-bound work, use real threads with a data-parallel library such as rayon, OpenMP or Java parallel streams, or separate processes in Python.

For data modelling and refactoring, sum types with exhaustive matching pay off most. A sum type is a value that is exactly one of several named cases, and exhaustive matching makes the compiler list every place that must handle a new case. Rust, Swift, Kotlin, Java 21+, OCaml/Haskell and, since November 2026, C# 15 give this. TypeScript gives it through a `never` check, Python only when a type checker runs in CI, and Go and C not at all.

This note covers language properties. The sister note [runtimes-good-and-bad.md](/mnt/work/projects/agentic-building/research_notes/language-choice/runtimes-good-and-bad.md) covers runtimes, and [performance-evidence.md](/mnt/work/projects/agentic-building/research_notes/language-choice/performance-evidence.md) covers measurements. A claim marked "(unverified)" was not checked against a primary source. Opinions are marked "(opinion)".

## Concurrency models

### Threads and locks fit CPU work but give the weakest guarantees

Each task is a kernel thread with its own stack, usually 1–8 MB of reserved virtual memory (unverified). C, C++, Java platform threads, C# and Rust `std::thread` all work this way. Threads give true CPU parallelism and the lowest switching cost when the thread count stays near the core count.

- **Fits:** CPU-bound parallel work, low-latency pipelines with a few pinned threads, and blocking libraries.
- **Goes wrong:** deadlocks from taking locks in different orders, data races, priority inversion, and false sharing, where two cores fight over one cache line. Tens of thousands of threads cost memory and scheduler time.
- **Cancellation:** weak. POSIX `pthread_cancel` is unsafe in practice. Java uses cooperative `Thread.interrupt()`. C++20 `std::jthread` adds a cooperative `stop_token` (unverified).
- **Race checks:** C and C++ have none at compile time. A data race there is undefined behaviour, and ThreadSanitizer catches some at run time. Rust threads are race-free in safe code because the `Send` and `Sync` traits control what may cross or be shared between threads.

### Async on an event loop fits I/O fan-out but splits every library in two

A task is a state machine that gives up the thread at each `await`. Thousands to millions of tasks cost little memory. JavaScript, Python asyncio, Rust tokio, C# and Kotlin coroutines use this model.

Its main cost is "function colouring", a name Bob Nystrom gave it in 2015. An async function can only be awaited from another async function, so async spreads up the call stack and libraries split into sync and async versions.

- **Fits:** I/O-bound fan-out and many connections. JavaScript and Python asyncio run one loop on one thread, so they give concurrency without CPU parallelism. Tokio and .NET run tasks on a multi-threaded pool by default.
- **Goes wrong:** one blocking call, such as file I/O, a CPU loop or `time.sleep`, stalls every task on that thread. Unbounded queues and fire-and-forget tasks leak or lose their errors. Holding a lock across `await` deadlocks or stalls.
- **Rust's special trap:** cancellation happens by dropping a future. A future dropped mid-`await` simply stops, so code that is not "cancellation-safe" can lose data, for example inside `tokio::select!`. Tokio's docs list which methods are cancel-safe (unverified detail).
- **Cancellation:** C# passes a cooperative `CancellationToken`. Python raises `CancelledError` at the task's next `await`, and `asyncio.timeout()` arrived in 3.11. JavaScript has `AbortController`, which works only where an API accepts a signal. Kotlin cancellation is cooperative and propagates through the job tree.

### Structured concurrency ties child tasks to a scope

Structured concurrency means a task's children cannot outlive the block that started them, and errors are not lost. By default, when one child fails, the others are cancelled. Not always: Kotlin's `supervisorScope` keeps the common lifetime but lets siblings keep running after one fails. Python 3.11 added `asyncio.TaskGroup`, following Trio's "nursery" design. Kotlin's `coroutineScope` makes it the default style. Swift has `withTaskGroup` and `async let`.

Rust and JavaScript have nothing built in. Rust uses tokio's `JoinSet` or `tokio-util`'s `CancellationToken`. JavaScript uses `Promise.all` or `allSettled`, which cannot cancel the tasks still running. Go uses `golang.org/x/sync/errgroup`.

Java's structured concurrency API is still in preview. JDK 26 carried the sixth preview, JEP 525, which added an `onTimeout()` hook to Joiners. JDK 27, released 15 September 2026, carried the seventh preview, JEP 533. The final API, JEP 543, is integrated for JDK 28, due 2027-03-09. The JDK 28 API still cancels by interruption, so that does not change when the API becomes final.

### Green threads let you write plain blocking code

A green thread is a cheap thread managed by the language runtime. The runtime maps many of them onto a few OS threads and parks one when it blocks on I/O. You write ordinary blocking code, so there is no colouring. Go, Java virtual threads, GHC Haskell, Ruby 3.3+ and the BEAM work this way.

- **Go:** goroutines start with small growable stacks. The scheduler has preempted them asynchronously since Go 1.14 (unverified version). Cancellation and timeouts come from passing `context.Context` by hand. The most common failure is a goroutine leak: a goroutine blocked forever on a channel nobody reads (opinion, widely reported).
- **Java virtual threads:** final in JDK 21 (JEP 444). In JDK 21–23, blocking inside `synchronized` pinned the carrier thread and could stall or deadlock the pool. JEP 491 in JDK 24 removed nearly all of that pinning, and JDK 25 is the first long-term-support release with the fix. Native methods, class loading and class initialisers still pin.
- **GHC Haskell:** `forkIO` threads are very cheap. Software transactional memory (STM) gives composable transactions without lock-order deadlocks. Asynchronous exceptions provide cancellation, and the `async` library provides structured helpers (unverified details).
- **Ruby 3.3:** added an M:N scheduler behind `RUBY_MN_THREADS=1`. It is off by default on the main Ractor because it can break C extensions. A single-Ractor app still runs one Ruby thread at a time.

### Actors isolate state behind messages

Each actor owns its state and talks to others only through messages.

- **BEAM:** each process has its own heap and its own garbage collector, so processes share no mutable memory and cannot race. Scheduling is preemptive and counts "reductions", so one busy process cannot starve the rest. This is the strongest soft real-time latency story here. Links, monitors and supervisors make "let it crash" restarts routine. `Process.exit/2` kills a process from outside, cleanly.
- **BEAM failure modes:** mailboxes are unbounded and grow when a process falls behind. Selective receive on a long mailbox is slow. A NIF, which is native code loaded into the VM, can block a scheduler or crash the whole VM unless it is marked dirty. Raw CPU throughput is lower than native code (unverified for current JIT releases).
- **Akka/Pekko:** actors on the JVM. Nothing stops you from putting mutable objects in messages, so race freedom depends on discipline.
- **Swift actors:** the compiler isolates actor state. In Swift 6 language mode, or with `-strict-concurrency=complete`, data races become compile errors (unverified detail). `@unchecked Sendable` is the escape hatch. Actors are re-entrant, so state can change across an `await` inside the actor.

### Channels pass data instead of sharing it

In the CSP style, tasks share data by sending it over channels. Go, Rust crossbeam and tokio `mpsc`, Kotlin `Channel` and Clojure core.async offer it. In Go it is the idiom, but Go does not enforce it: sharing memory is still legal and still racy.

Channels fail through deadlock when every task waits, leaked senders, and unbounded buffers. The Go runtime detects only the case where all goroutines are asleep. Bounded channels give backpressure, which slows producers to the consumer's pace.

### Data parallelism splits one CPU job across cores

| Tool | What it does | Main trap |
|---|---|---|
| Rust rayon | `par_iter()` with work stealing; race-free through the borrow checker | Blocking I/O inside it starves the pool |
| C/C++ OpenMP | `#pragma omp parallel for` | Races on shared variables; no compile-time check |
| Java parallel streams | Run on the common ForkJoinPool | Blocking tasks starve the shared pool; overhead on small inputs |
| C# PLINQ, `Parallel.For` | Run on the thread pool | Same as Java |
| Python `multiprocessing`, `ProcessPoolExecutor` | Real parallelism through separate processes | Pickling cost, start-up time, memory copied per process |
| NumPy and other C extensions | Release the GIL inside native loops, so threads scale | Pure-Python loops still hold the GIL on the default build |
| Python 3.14 free-threaded build | Officially supported under PEP 779, still optional, binary `python3.14t` | Slower single-thread code; no JIT; extensions need free-threaded wheels |

The cost of free-threaded Python has two official figures. The 3.14 release notes say single-thread code runs roughly 5–10% slower, depending on platform and C compiler. The free-threading guide gives an average pyperformance overhead from about 1% on macOS aarch64 to 8% on x86-64 Linux. Importing a C extension not marked as free-threading-safe turns the GIL back on, and Python prints a warning when it does.

### GPU offload suits wide arithmetic, not branching

CUDA, ROCm/HIP, Metal and Vulkan compute run kernels on the GPU. CuPy, JAX and PyTorch reach them from Python, and Rust has `wgpu`. GPUs suit wide data-parallel arithmetic with little branching. Copying data between host and device often dominates small jobs. Kernels are written in memory-unsafe C++ dialects, so the safety guarantees below stop at the kernel boundary (opinion).

### Concurrency by language

| Language | Default model | Parallel CPU in one process | Race-free by construction | Cancellation |
|---|---|---|---|---|
| C | pthreads | Yes | No; a race is undefined behaviour | None safe; hand-rolled flags |
| C++ | `std::thread`, OpenMP, TBB; low-level C++20 coroutines | Yes | No; a race is undefined behaviour | Cooperative `std::stop_token` (unverified) |
| Rust | Threads plus tokio async | Yes | Yes in safe code, through `Send`/`Sync` | Drop the future; `CancellationToken`; no built-in async scope |
| Zig | OS threads; async removed from the language (unverified) | Yes | No | Hand-rolled (unverified) |
| Go | Goroutines plus channels | Yes | No; multiword races can corrupt memory | `context.Context` passed by hand; `errgroup` |
| Java | Platform threads; virtual threads since 21 | Yes | No | Interrupts; structured concurrency final only in JDK 28 |
| Kotlin (JVM) | Coroutines | Yes | No | Structured by default; cooperative |
| C# | async/await on the thread pool | Yes | No | Cooperative `CancellationToken` |
| TypeScript/JS | One event loop; workers for parallelism | Only through workers with separate heaps | No shared memory except `SharedArrayBuffer` | `AbortSignal` where APIs accept it |
| Python | GIL threads, asyncio, processes | Processes, GIL-releasing C code, or the 3.14t build | No | Task cancel at `await`; `TaskGroup` and `timeout` since 3.11 |
| Elixir/Erlang | BEAM processes | Yes, one scheduler per core | Yes between processes | `Process.exit`; supervisors |
| Swift | async/await plus actors | Yes | Yes in Swift 6 mode (unverified detail); escape is `@unchecked Sendable` | Cooperative `Task.cancel`; task groups |
| Haskell (GHC) | Green threads plus STM | Yes, with `-threaded` | Mostly: pure code has no mutation and STM covers shared state (unverified as a general claim) | Asynchronous exceptions |
| Lua | Coroutines, one thread per state | No, without separate states (unverified) | Not applicable within one state | Hand-rolled |
| Bash | Background jobs, `wait`, `xargs -P` | Through processes | Not applicable | Signals; `timeout(1)` |

Rules of thumb (opinion):

- Many sockets, mostly waiting: Go, Java 21+ virtual threads, Elixir, or async Rust or C#.
- Pure CPU work on one machine: Rust with rayon, C++ with OpenMP or TBB, or Java and C# parallel APIs. In Python, use processes or vectorised NumPy.
- Strict latency under load with many independent sessions: the BEAM, because preemption and per-process garbage collection keep the slowest responses short.
- Wanting the compiler to rule out races: Rust, or Swift in Swift 6 mode (unverified detail).

## Safety guarantees

### Memory safety removes most serious vulnerabilities

The NSA and CISA guidance of June 2025 lists Ada, C#, Delphi/Object Pascal, Go, Java, Python, Ruby, Rust and Swift as memory-safe languages. C and C++ are its main targets, and it lists hardening steps for code that cannot be rewritten.

The measured effect is large:

- **Microsoft, 2019:** about 70% of the vulnerabilities it assigns a CVE each year are memory-safety issues. The leading causes are heap out-of-bounds access, use-after-free, type confusion and reads of uninitialised memory.
- **Google Android:** memory-safety bugs fell from 76% of vulnerabilities in 2019 to below 20% in 2025, as new code moved to Rust and other memory-safe languages. Google reports a memory-safety vulnerability density for Rust about 1000× lower than for its C and C++ code, though its own figures, about 0.2 against about 1,000 per million lines, divide to about 5,000×, and Rust changes rolled back about 4× less often. The one memory-safety bug in unsafe Rust, CVE-2025-48530 in CrabbyAVIF, was made unexploitable by the hardened Scudo allocator.

Go is on the list with a caveat. The Go memory model says races on interfaces, maps, slices and strings "can lead to arbitrary memory corruption", because those values are multiword pairs. `go build -race` finds races only at run time.

### Bug classes each language rules out

| Language | Memory-safe | Data-race-free | Null-safe | Checked errors | Main escape hatch |
|---|---|---|---|---|---|
| C | No | No | No | No; `errno` | Everything is unchecked |
| C++ | No | No | No; `std::optional` is optional | No; exceptions or `std::expected` | Everything; sanitizers help at run time |
| Rust | Yes, in safe code | Yes, in safe code | Yes; `Option` | Yes; `Result`, `#[must_use]` | `unsafe`, FFI |
| Zig | Checked in safe build modes, not in `ReleaseFast` (unverified) | No | Yes; optionals `?T` | Yes; error unions must be handled | `ReleaseFast`, pointer casts |
| Go | Yes, except under races | No | No; `nil` | Partly; error values can be ignored | `unsafe`, cgo |
| Java | Yes | No; races stay memory-safe | No | Partly; checked exceptions | JNI, FFM API, `sun.misc.Unsafe` |
| Kotlin | Yes | No | Yes, except Java platform types | No | Java interop, `!!` |
| C# | Yes | No | Warnings only | No | `unsafe`, P/Invoke |
| TypeScript | Yes; JS runtime | Mostly; single-threaded | With `strictNullChecks` | No | `any`, `as`, native addons |
| Python | Yes | GIL build: mostly. Free-threaded: no | No; advisory types | No | ctypes, cffi, C extensions |
| Elixir | Yes | Yes; no shared heap | No; `nil` exists | Convention: `{:ok, _}` / `{:error, _}` | NIFs, ports |
| Swift | Yes | Yes in Swift 6 mode (unverified detail) | Yes; optionals | Yes; `throws`, typed since 6.0 | `Unsafe*Pointer`, `@unchecked Sendable` |
| Haskell/OCaml | Yes | Haskell mostly, through purity and STM (unverified) | Yes; `Maybe`/`option` | Partly; `Either`/`result`, but exceptions exist | `unsafePerformIO`, `Obj.magic`, FFI |
| Lua | Yes, in the VM | Not applicable within one state | No; `nil` | No; `pcall` | The C API |
| Bash | Yes in effect; no pointers | Not applicable | No; unset variables unless `set -u` | No; `set -e` has many gaps | Whatever it calls |

Two more classes split the field. Signed integer overflow is undefined behaviour in C and C++. It wraps silently in Go, Java and C#, traps in Swift, and panics in debug Rust.

Reading uninitialised memory is undefined behaviour in C and C++, while Rust and Swift reject it at compile time, Go gives a zero value, and Java and C# give a default or a definite-assignment error. C++26 makes uninitialised reads "erroneous behaviour" instead (unverified).

### Type checkers in TypeScript, Python and C# advise rather than guarantee

- **TypeScript:** unsound by design. `any`, type assertions (`as`) and non-null assertions (`!`) turn checking off. Method parameters are bivariant. Array indexing returns `T`, not `T | undefined`, unless `noUncheckedIndexedAccess` is on. Types are erased at run time, so JSON input needs runtime validation such as Zod.
- **Python:** the interpreter ignores annotations, and mypy, Pyright and the newer checkers disagree at the edges. `Any` and untyped libraries spread silently.
- **Java:** every reference can be null, and erased generics make heap pollution possible.
- **Kotlin:** null safety is real inside Kotlin. Java values arrive as "platform types" (`T!`) with no check, so a null pointer exception can surface far from its cause. `!!` and `lateinit` are explicit holes.
- **C#:** nullable reference types are warnings unless promoted to errors, and `!` silences them. Default-initialised arrays and structs can still hold null (unverified detail).
- **Go:** an interface holding a nil pointer is not itself nil, so `err != nil` can be true for a "nil" error. `any` with type assertions moves checks to run time.
- **Rust:** sound in safe code. The exceptions are `unsafe` blocks, FFI and a few known compiler soundness bugs, which rarely matter in practice (opinion).

### Resource safety depends on scope-bound cleanup

- **RAII in C++ and Rust:** a destructor or `Drop` runs at end of scope, deterministically, for locks, files and sockets. Rust's moves stop use after drop. Leaking memory is still safe Rust, through `mem::forget` or `Rc` cycles. Async Rust has no async drop yet (unverified as of 2026-11).
- **Go `defer`:** runs when the function returns, not at block end. A `defer` inside a loop piles up until the function exits. Errors from `Close` are often ignored.
- **Java try-with-resources, C# `using` and `await using`, Python `with` and `async with`:** correct when used, but nothing forces you to use them, and finalisers are unreliable. Java deprecated finalization for removal in JEP 421 (unverified number).
- **BEAM:** when a process dies, the runtime frees its heap, closes the ports and sockets it owns, and tells linked processes.
- **Swift:** ARC frees objects deterministically, but reference cycles leak unless broken with `weak` or `unowned`.

### Error models and how they fail

| Model | Languages | How it fails |
|---|---|---|
| Unchecked exceptions | Python, JS, C#, Kotlin, C++, Ruby | Any call may throw and the signature does not say so. Broad `catch` or `except` swallows errors. JS promise rejections can go unhandled. |
| Checked exceptions | Java | Tedious, so teams wrap them in `RuntimeException`. They compose badly with lambdas and streams. |
| `Result`/`Option` values | Rust, Swift typed `throws`, Kotlin `Result`, Haskell `Either`, Zig error unions | Compiler-checked. `.unwrap()` and `.expect()` turn errors into panics, and `?` loses context unless errors are wrapped with `anyhow` or `thiserror`. |
| Error values | Go, C `errno` | Easy to ignore: `_ = f()` compiles. `go vet` and `errcheck` partly fix this. `%w` wrapping keeps the chain. |
| Panics and crashes | Rust `panic!`, Go `panic`, BEAM `exit` | Rust and Go treat a panic as a bug, though both can catch one at a boundary. On the BEAM a crash is normal control flow handled by supervisors. |

What this means for the owner's stack (opinion):

- Rust, and Swift in Swift 6 language mode (unverified detail), are the only languages here checked for all four: memory, data races, nulls and errors. Keep `unsafe` in small, reviewed modules.
- C++ needs ASan, UBSan and TSan in CI, plus hardened standard-library modes, to come close.
- In TypeScript and Python, run the checker in strict mode and validate data at every I/O boundary, because the runtime trusts nothing the checker says.
- Among the candidates, Go is memory-safe with simple concurrency but leaves races and nil to you. Java, Kotlin and C# are memory-safe, with null safety ranging from none in Java to warnings in C# to real in Kotlin. Elixir trades static types for isolation and supervision.

## Language design by capability

### Type systems and sum types

| Language | Checking | Generics | Sum types and exhaustive match | Inference |
|---|---|---|---|---|
| Rust | static, nominal | traits; monomorphized, copied per type | `enum` + `match`, exhaustive | local, strong |
| C++ | static, nominal | templates; constrained by C++20 concepts | `std::variant` + `std::visit`, clunky | `auto`, local |
| C | static, weak | none; `_Generic`, macros | tagged unions by hand, unchecked | almost none |
| Zig | static | `comptime` type parameters | `union(enum)`, exhaustive `switch` | local |
| Go | static, structural interfaces | since 1.18; generic methods since 1.27 | none; type switches not exhaustive | local `:=` |
| Python | dynamic; optional hints | hints only, erased | `match`; exhaustive only with a checker and `assert_never` | none at run time |
| TypeScript | static, structural, unsound | erased; conditional and mapped types | discriminated unions; exhaustive via `never` | strong, flow-sensitive |
| Java | static, nominal | erased | `sealed` + pattern `switch`, Java 21+ | local `var` |
| Kotlin | static, nominal, null-safe | erased; `reified` in inline functions | `sealed` + `when` | strong local |
| C# | static, nominal, nullable annotations | reified, kept at run time | `union` types in C# 15, exhaustive switch | local, good |
| Swift | static, nominal plus protocols | specialized or boxed | `enum` with payloads, exhaustive `switch` | strong local |
| Elixir | dynamic; gradual checking in 1.20 | none written by users yet | tagged tuples by convention | inferred by the compiler |
| Haskell/OCaml | static | parametric; type classes or modules | algebraic data types, exhaustiveness warnings | whole-program Hindley-Milner |
| Lua | dynamic; Luau and Teal add optional types | none | none | none |
| Bash | untyped strings and arrays | none | none | none |

Exhaustive matching is the feature that pays most for parsers and pipelines. Add a new token kind or OCR result state, and the compiler lists every place that must handle it.

C# 15 shipped with .NET 11 on 10 November 2026. Its `union` types combine existing types, as in `union Pet(Cat, Dog, Bird)`, and the compiler checks that switches cover every case. A union is stored as a struct holding one object, so value-type cases are boxed by default. The base library has no general `Option` or `Result` yet.

Go 1.27, released August 2026, lets methods declare their own type parameters. Interface methods still cannot be generic, and a generic method never satisfies an interface. Kotlin's planned "rich errors", which are error union types, did not ship in 2.4; KEEP-0462 is still in public discussion.

Elixir 1.20, released 3 June 2026, type-checks every program gradually with no annotations. It infers types and reports provable violations, which is weaker than full static typing.

Generics differ in cost. Rust and C++ copy code per type: fast code, larger binaries, slower builds. Java and Kotlin erase type arguments, so a `List<T>` cannot report its `T` at run time. C# keeps them, so `List<int>` holds unboxed ints.

Python's checkers disagree with each other. Pyrefly reached 1.0.0 on 2026-05-12 and is now at 1.5.0. Astral's ty is still beta at 0.0.108, released 22 November 2026, which matches the "0.0.x" in [why-and-when-each-language.md](/mnt/work/projects/agentic-building/research_notes/language-choice/why-and-when-each-language.md). Reported conformance scores vary widely between sources. Gate merges on one established checker, mypy or Pyright, and treat ty as a second opinion (opinion).

### Data modelling

| Language | Record type | Immutable by default | Values or references |
|---|---|---|---|
| Rust | `struct` + `#[derive]` | yes; `mut` opt-in | values; borrows explicit |
| C++ | `struct`, aggregates | no; `const` opt-in | values; accidental copies easy |
| C | `struct` | no | values; pointers explicit |
| Zig | `struct` | `const` bindings common | values |
| Go | `struct` | no | values; slices, maps and pointers share |
| Python | `@dataclass(frozen=True)`, `NamedTuple`, attrs, Pydantic | no | references |
| TypeScript | object types, `readonly` | no; `readonly` is compile-time only | references |
| Java | `record`, Java 16+ | record fields final | references; value classes in preview in JDK 28 |
| Kotlin | `data class` | `val` encouraged | references; `@JvmInline value class` for one field |
| C# | `record`, `record struct` | records with `init` | `struct` values, `class` references |
| Swift | `struct` | `let` | values with copy-on-write collections |
| Elixir | maps, structs | always | immutable values |
| Haskell/OCaml | records, algebraic types | yes; OCaml has `mutable` fields | immutable values |
| Lua | tables | no | references |
| Bash | none | no | strings copied |

Value semantics matter for game and image code. A struct of three floats sits inline in an array in C#, Swift, Rust or Go. In Java today it is a pointer to a heap object. JEP 401 value objects, Java's fix, is integrated into JDK 28, due March 2027, as a preview behind `--enable-preview`.

Immutability by default, as in Rust, Swift `let`, Elixir and Haskell, removes a class of "who changed this?" bugs. Python and TypeScript leave that discipline to you.

### Text and Unicode

| Language | String storage | Indexing unit | Graphemes | Default regex engine |
|---|---|---|---|---|
| Rust | UTF-8, validated | bytes; slices must hit char boundaries | `unicode-segmentation` crate | `regex`: linear time, no look-around or backreferences |
| C++ | bytes; encoding up to you | bytes | ICU | `std::regex`: backtracking, widely called slow |
| C | bytes, NUL-terminated | bytes | ICU, utf8proc | POSIX `regcomp`; PCRE2 |
| Zig | `[]const u8`, UTF-8 by convention | bytes | third-party | none in std |
| Go | UTF-8 bytes, not validated (unverified) | bytes; `range` yields runes | `x/text`, third-party | `regexp`, RE2 design: linear time |
| Python | code points, 1, 2 or 4 bytes each (PEP 393) | code points | `regex` module `\X`, `grapheme` | `re`: backtracking |
| TypeScript/JS | UTF-16 | UTF-16 code units | `Intl.Segmenter` | V8 Irregexp: backtracking |
| Java | UTF-16; Latin-1 compact strings inside | UTF-16 code units | `BreakIterator`, ICU4J | `java.util.regex`: backtracking |
| Kotlin | as Java on the JVM | UTF-16 code units | as Java | as Java |
| C# | UTF-16 | UTF-16 code units | `StringInfo` | backtracking; opt-in `NonBacktracking` is linear |
| Swift | UTF-8; `Character` is a grapheme cluster | graphemes; no integer subscript | built in | `Regex`: backtracking |
| Elixir | UTF-8 binaries | graphemes through `String` | `String.graphemes` | PCRE through `:re`: backtracking |
| Haskell/OCaml | Haskell `Text`, UTF-8 since text-2.0; OCaml bytes | varies | libraries | libraries |
| Lua | byte strings | bytes | none | Lua patterns, not regex |
| Bash | bytes, locale-dependent | characters per locale | none | POSIX ERE through `[[ =~ ]]` |

For untrusted OCR text, use a linear-time regex engine. A backtracking engine can take exponential time on one bad line when a pattern has nested quantifiers. Rust's `regex` crate promises O(m × n) worst-case time, where m is pattern size and n is input length. Go's `regexp` follows the same RE2 design. .NET's `RegexOptions.NonBacktracking`, available since .NET 7, guarantees linear time in input length. Python `re`, Java, JavaScript, PCRE and Swift give no such promise (unverified).

Linear time costs features. Rust `regex` lacks look-around and backreferences, implements almost all of Unicode "Level 1" support and almost none of "Level 2". `fancy-regex` adds look-around but drops the linear-time promise. The .NET linear engine drops backreferences, look-arounds and some options, and keeps only the last capture in a loop.

"Length" means different things across languages: bytes in Rust and Go, UTF-16 units in JavaScript, Java and C#, code points in Python, graphemes in Swift and Elixir. Offsets passed between tools in different languages disagree on anything beyond ASCII, such as combining accents.

Unicode normalization to NFC or NFD is built into Python `unicodedata`, Java `Normalizer`, C# `string.Normalize` and JavaScript `String.prototype.normalize`. Rust needs a crate, and Go needs `x/text`.

### Numbers

| Language | Integer overflow | Big integers | Decimal | SIMD | Numeric arrays |
|---|---|---|---|---|---|
| Rust | panics in debug; release set by `overflow-checks` | `num-bigint` | `rust_decimal` | `std::arch`; `std::simd` nightly | `ndarray`, `nalgebra` |
| C++ | signed: undefined; unsigned wraps | GMP, Boost | libraries | intrinsics, `std::experimental::simd` | Eigen, xtensor |
| C | signed: undefined | GMP | `_Decimal64` in C23, compiler-dependent | intrinsics | none standard |
| Zig | illegal behaviour detected in safe modes; `+%` wraps | `std.math.big` | none in std | `@Vector` built in | none standard |
| Go | wraps silently | `math/big` | third-party | assembly only | gonum |
| Python | never overflows | built in | `decimal` | through NumPy | NumPy, the reference ecosystem |
| TypeScript/JS | every number is float64 | `BigInt` | none | none | typed arrays only |
| Java | wraps; `Math.addExact` throws | `BigInteger` | `BigDecimal` | Vector API, still incubating | none standard |
| Kotlin | as Java | as Java | as Java | as Java | Multik, small |
| C# | wraps; `checked` throws | `BigInteger` | `decimal` built in | `Vector<T>`, `Vector128` | `System.Numerics.Tensors` |
| Swift | traps; `&+` wraps | packages | Foundation `Decimal` | `SIMD` types built in | Accelerate, Apple only |
| Elixir | arbitrary size | built in | `decimal` package | none | Nx |
| Haskell/OCaml | `Int` wraps; `Integer` unbounded | built in; Zarith | libraries | limited | hmatrix, Owl |
| Lua | 5.3+: 64-bit ints wrap | none | none | none | none |
| Bash | 64-bit, wraps | none | none | none | none |

Python wins numeric arrays by ecosystem: NumPy, PyTorch and OpenCV are its real numeric language. Rust and C++ win when you write the inner loop yourself. Java's Vector API has incubated since JDK 16 and waits on Valhalla.

Silent wrap in Go, Java, C# and, it seems, release-mode Rust can corrupt pixel or offset arithmetic without a crash, so use checked or saturating operations where it matters. The Rust reference documents only the debug panic; the release default is unverified.

### Metaprogramming

| Language | Macros | Reflection | Annotations | Compile-time code |
|---|---|---|---|---|
| Rust | `macro_rules!`; procedural macros | none at run time | derive and attribute macros | `const fn`, limited |
| C++ | text preprocessor | static reflection voted into C++26 (unverified) | attributes | `constexpr`, `consteval`, templates |
| C | preprocessor only | none | none | none |
| Zig | none, by design | `@typeInfo` at compile time | none | `comptime`: ordinary code run in the compiler |
| Go | none | `reflect`; generic methods invisible to it | struct tags | none; `go generate` runs tools |
| Python | none | full, dynamic | decorators, metaclasses | none |
| TypeScript | none | no types at run time | decorators, TC39 stage 3 | type-level computation only |
| Java | none | full; annotation processors at build | annotations | limited |
| Kotlin | none | kotlin-reflect | annotations; KSP, compiler plugins | `const val` |
| C# | none | full | attributes; Roslyn source generators | `const` |
| Swift | macros since 5.9, run as compiler plugins | `Mirror`, limited | property wrappers, result builders | limited |
| Elixir | hygienic AST macros; much of the language | runtime introspection | module attributes | macros at compile time |
| Haskell/OCaml | Template Haskell; OCaml PPX | Haskell `Generic`, `Typeable` | none | type-level programming |
| Lua | none | full, through metatables | none | none |
| Bash | `eval` | none | none | none |

Metaprogramming removes boilerplate, as Rust `serde` derive, C# source generators and Python decorators show, but it hides what code runs. Procedural macros and C++ templates also slow builds. Zig's `comptime` is the most readable form because it is plain Zig, but it changes between releases: 0.16 removed some reification forms and changed comptime field rules. Elixir and Lisp-style macros are the most powerful and easiest to abuse, and Go's lack of macros is why Go code reads easily cold (opinion).

### Packages and supply chain

| Language | Tool | Lockfile | Reproducibility and supply chain |
|---|---|---|---|
| Rust | cargo, crates.io | `Cargo.lock` | trusted publishing; no signatures or provenance yet (secondary source) |
| C/C++ | none standard: CMake with vcpkg, Conan or system packages | vcpkg manifests, Conan lockfiles | weakest; ABI and flags matter |
| Zig | `build.zig.zon` | hashes in the manifest | young; fetched by URL plus hash |
| Go | modules, proxy.golang.org | `go.sum` plus checksum database | minimal version selection; `govulncheck` |
| Python | uv, pip, Poetry; PyPI | `uv.lock`, `pylock.toml` (PEP 751) | trusted publishing since 2023; PEP 740 attestations since November 2024 |
| TypeScript | npm, pnpm, Bun | `package-lock.json`, `pnpm-lock.yaml` | provenance statements and registry signatures; huge trees |
| Java/Kotlin | Maven, Gradle; Maven Central | Gradle lockfiles, optional | Central requires signed artifacts (unverified) |
| C# | dotnet, NuGet | `packages.lock.json`, opt-in | trusted publishing supported |
| Swift | SwiftPM | `Package.resolved` | Git-based; Apple platforms favoured |
| Elixir | mix, Hex | `mix.lock` | `mix hex.audit` flags retired packages |
| Haskell/OCaml | cabal, stack; opam | freeze files, Stackage snapshots | slower solves; curated sets |
| Lua | LuaRocks | none standard | usually vendored into the host |
| Bash | none | none | copy scripts |

Trusted publishing lets a CI job publish with short-lived credentials instead of a stored token. npm, PyPI, NuGet, RubyGems and crates.io all accept it. crates.io added it for GitHub Actions in July 2025 and for GitLab in January 2026. npm and PyPI also attach provenance, a signed record of which build produced the package.

crates.io still records only SHA-256 hashes in an unsigned index. Its Sigstore RFC was closed and a TUF RFC is still open. This crates.io status rests on a secondary survey, because crates.io's own docs page could not be read.

The bigger risk in practice is tree size. A TypeScript app easily pulls hundreds of packages, a Go program a few dozen (opinion).

### Tooling

| Language | Formatter | Linter | Language server | Tests | Profiler |
|---|---|---|---|---|---|
| Rust | rustfmt | clippy | rust-analyzer | `cargo test` | perf, samply |
| C++/C | clang-format | clang-tidy | clangd | GoogleTest, Catch2 | external |
| Zig | `zig fmt` | compiler errors on unused names | ZLS, third-party | `zig test` | external |
| Go | gofmt | `go vet`, staticcheck | gopls | `go test` | pprof, built in |
| Python | ruff format, black | ruff | Pyright, Pyrefly, ty | pytest, unittest | cProfile, py-spy |
| TypeScript | Prettier, Biome | ESLint, Biome | tsserver | Vitest, Jest, `node --test` | Chrome DevTools |
| Java | google-java-format | Error Prone, Checkstyle | jdtls, IntelliJ | JUnit | JFR, built in |
| Kotlin | ktlint, ktfmt | detekt | IntelliJ; official LSP young | JUnit, Kotest | JFR |
| C# | `dotnet format` | Roslyn analyzers | Roslyn LSP, C# Dev Kit | `dotnet test` | `dotnet-trace`, `dotnet-counters` |
| Swift | swift-format | SwiftLint | SourceKit-LSP | Swift Testing, XCTest | Instruments, macOS |
| Elixir | `mix format` | Credo; compiler type warnings | Expert, ElixirLS | ExUnit | `:eprof`, `:fprof` |
| Haskell/OCaml | ormolu; ocamlformat | hlint | HLS; ocaml-lsp | hspec; dune test | GHC profiling |
| Lua | StyLua | luacheck, Selene | lua-language-server | busted | external |
| Bash | shfmt | ShellCheck | bash-language-server | Bats | none |

Go and Rust ship one blessed tool per job, so every project looks the same.

TypeScript 7.0, released 8 July 2026, moved the compiler to Go and runs roughly 8 to 12 times faster, but has no stable programmatic API until 7.1.

Python's tools are now mostly Astral's Rust-built uv, ruff and ty. Astral announced on 2026-03-19 an agreement to join OpenAI and says the tools stay MIT-licensed; no source confirms the deal has closed.

### Error messages

| Language | Quality (opinion) | Why |
|---|---|---|
| Rust | excellent | spans, suggested fixes, error-code index; borrow errors take learning |
| Swift | good, uneven | type-checker "too complex" timeouts on big expressions (unverified) |
| Kotlin, C# | good | IDE-first compilers with quick fixes |
| Go | good, terse | few features, few confusing errors; very fast compiles |
| TypeScript | good, long | structural types give deep "not assignable" chains |
| Java | fair | clear basics; poor generics and erasure messages |
| Zig | fair | clear, but the language changes between versions |
| Haskell/OCaml | fair to poor | inference errors point far from the cause |
| C | fair | short errors; much undefined behaviour gets no error |
| C++ | poor | template errors run to pages; concepts help |
| Python, Lua, Bash | run time | only what linters and checkers catch |
| Elixir | run time, improving | 1.20 reports provable type errors at compile time |

Fast, precise feedback shortens the edit-compile-fix loop for people and agents alike. Rust has the best messages of the systems languages but among the slowest compiles. Go is the opposite: fast and plain.

## Strengths and weaknesses by language

- **Rust.** Strong: race-free and memory-safe safe code, `enum` with exhaustive `match`, `Result` errors, linear-time regex, cargo and clippy, the best compiler errors. Weak: slow builds, a steep borrow-checker curve, no built-in structured async or async drop, cancellation-by-drop traps in tokio, procedural macros that hide code, possible silent overflow in release builds, no provenance on crates.io yet.
- **C++.** Strong: zero-cost templates, `constexpr`, every library, OpenMP and TBB for CPU parallelism. Weak: undefined behaviour for races, overflow and uninitialised reads; no package manager; pages-long template errors; weak `std::regex` and `std::variant`; needs sanitizers and hardened modes in CI.
- **C.** Strong: simple, universal ABI, every platform. Weak: no generics, sum types or safe strings; preprocessor only; signed overflow undefined; no safe cancellation; `errno` errors.
- **Zig.** Strong: `comptime` as plain code, error unions and optionals, explicit allocators, easy C interop, built-in SIMD vectors. Weak: pre-1.0 with breaking releases, 0.16 and now 0.17.1, the current stable release on Zig's download index; no race checking; safety checks off in `ReleaseFast` (unverified); small ecosystem; no regex in std.
- **Go.** Strong: goroutines with plain blocking code, a tiny language, gofmt and one toolchain, RE2 regex, fast builds, checksummed modules. Weak: races that can corrupt memory, nil, ignorable errors, no sum types, limited generics with no generic interface methods, silent overflow, goroutine leaks, `context` passed by hand.
- **Python.** Strong: `str` of code points, unlimited ints, the NumPy ecosystem, decorators, uv, `TaskGroup` since 3.11. Weak: optional types that checkers disagree on, backtracking `re`, slow pure-Python loops, the GIL or a 1–10% slower free-threaded build that re-enables the GIL for unmarked extensions, `match` not exhaustive alone.
- **TypeScript.** Strong: expressive structural types, discriminated unions, a fast native compiler, a simple single-threaded model. Weak: unsound, erased types; UTF-16 strings; one float type; huge npm trees; backtracking regex; `Promise.all` cannot cancel.
- **Java.** Strong: virtual threads with nearly no pinning since JDK 24, sealed types with exhaustive `switch`, `BigDecimal`, JFR, stable tooling. Weak: null everywhere, erased generics, no value types until Valhalla leaves preview, UTF-16, backtracking regex, structured concurrency final only in JDK 28.
- **Kotlin.** Strong: real null safety, structured coroutines by default, `sealed` with `when`, data classes. Weak: Java platform types reopen null holes; JVM erasure and UTF-16; rich errors not shipped; tooling centred on IntelliJ.
- **C#.** Strong: reified generics, real value types, C# 15 unions, `decimal`, source generators, the linear `NonBacktracking` regex, mature async with `CancellationToken`. Weak: nullable warnings only, value cases in unions boxed by default, no standard `Option` or `Result`, UTF-16, a large framework.
- **Swift.** Strong: compile-time race freedom in Swift 6 mode (unverified detail), grapheme-correct `String`, enums with payloads, value types, overflow traps, typed `throws`. Weak: tooling and libraries strongest on Apple platforms, re-entrant actors, ARC cycles, slow type checking on complex expressions (unverified), awkward string indexing.
- **Elixir.** Strong: no shared heap so no races, supervisors, preemptive low-latency scheduling, immutable data, grapheme-aware strings, gradual type checking with no annotations from 1.20. Weak: no user-written type signatures yet, `nil`, unbounded mailboxes, NIFs that can crash the VM, PCRE regex, a thin numeric story outside Nx.
- **Haskell and OCaml.** Strong: algebraic types, full inference, Haskell's purity and STM, OCaml's fast native code. Weak: small ecosystems, inference errors far from the cause, few people who know them.
- **Lua.** Strong: a tiny embeddable runtime, tables and metatables, coroutines, good for game scripting. Weak: no types, `nil`, byte strings, patterns instead of regex, no standard lockfile.
- **Bash.** Strong: glue for processes and files, easy process parallelism with `xargs -P`. Weak: no types, word-splitting and quoting traps, locale-dependent text, integer-only math, `set -e` gaps.

## Not verified

- Default thread stack sizes; C++20 `std::stop_token` details; Go 1.14 as the version that added asynchronous preemption.
- Tokio's cancel-safety listings; Rust async drop still missing as of 2026-11.
- GHC `async` and STM details; Haskell race freedom as a general claim.
- Zig's concurrency model after async was removed, and its safety checks per build mode; Lua parallelism across states.
- C++26 "erroneous behaviour" for uninitialised reads (P2795) and C++26 static reflection; JEP 421 for deprecating finalization.
- C# null in default-initialised arrays and structs; TypeScript flag behaviour beyond the handbook.
- BEAM CPU throughput against native code under the current JIT.
- Rust release builds wrapping on overflow by default; `std::simd` status in Rust and C++.
- Swift type-checker timeouts and current macro details; Swift 6 language mode turning data races into compile errors.
- Python `re`, PCRE, V8, Java and Swift regex engines having no linear-time default.
- Java compact strings and PEP 393 details; Go `string` not validated as UTF-8; Haskell `text` 2.0 being UTF-8.
- Lockfile and audit details for Maven Central signing, Gradle, NuGet, SwiftPM, Hex, LuaRocks and opam.
- crates.io's signing status rests on a secondary survey.
- All error-message quality ratings are opinion.

## Sources

Memory safety:
- NSA/CISA, "Memory Safe Languages" (June 2025; read through the Wayback Machine): https://media.defense.gov/2025/Jun/23/2003742198/-1/-1/0/CSI_MEMORY_SAFE_LANGUAGES_REDUCING_VULNERABILITIES_IN_MODERN_SOFTWARE_DEVELOPMENT.PDF
- CISA, "The Urgent Need for Memory Safety in Software Products": https://www.cisa.gov/news-events/news/urgent-need-memory-safety-software-products
- Microsoft MSRC, 2019: https://www.microsoft.com/en-us/msrc/blog/2019/07/a-proactive-approach-to-more-secure-code ; https://www.microsoft.com/en-us/msrc/blog/2019/07/we-need-a-safer-systems-programming-language
- Google, "Rust in Android: move fast and fix things" (Nov 2025): https://blog.google/security/rust-in-android-move-fast-fix-things/ ; summary: https://thehackernews.com/2025/11/rust-adoption-drives-android-memory.html
- Google Security Blog (Sept 2024): https://security.googleblog.com/2024/09/eliminating-memory-safety-vulnerabilities-Android.html
- The Go Memory Model: https://go.dev/ref/mem

Concurrency:
- JEP 444: https://openjdk.org/jeps/444 ; JEP 491: https://openjdk.org/jeps/491 ; InfoQ: https://www.infoq.com/articles/virtual-threads-after-jdk24/
- Structured concurrency: https://openjdk.org/jeps/525 ; https://inside.java/2025/11/24/jep525-target-jdk26/ ; https://openjdk.org/projects/jdk/27/ ; https://openjdk.org/projects/jdk/28/ ; https://openjdk.org/jeps/543 ; JDK 28 StructuredTaskScope draft: https://cr.openjdk.org/~alanb/sc-jdk28/api/java.base/java/util/concurrent/StructuredTaskScope.html ; Kotlin supervisorScope: https://kotlinlang.org/api/kotlinx.coroutines/kotlinx-coroutines-core/kotlinx.coroutines/supervisor-scope.html
- Python 3.14 What's New: https://docs.python.org/3/whatsnew/3.14.html ; free-threading HOWTO: https://docs.python.org/3/howto/free-threading-python.html ; guide: https://py-free-threading.github.io/
- asyncio tasks: https://docs.python.org/3/library/asyncio-task.html ; Trio: https://trio.readthedocs.io/
- Swift data race safety: https://www.swift.org/migration/documentation/swift-6-concurrency-migration-guide/dataracesafety/ ; https://developer.apple.com/documentation/swift/adoptingswift6
- Ruby 3.3 NEWS: https://docs.ruby-lang.org/en/3.3/NEWS_md.html
- Nystrom, "What Color is Your Function?" (2015): https://journal.stuffwithstuff.com/2015/02/01/what-color-is-your-function/
- Kotlin cancellation: https://kotlinlang.org/docs/cancellation-and-timeouts.html ; Kotlin Java interop: https://kotlinlang.org/docs/java-interop.html
- Tokio `select!`: https://docs.rs/tokio/latest/tokio/macro.select.html

Type systems and design:
- TypeScript type compatibility: https://www.typescriptlang.org/docs/handbook/type-compatibility.html
- C# nullable references: https://learn.microsoft.com/en-us/dotnet/csharp/nullable-references
- C# 15 and .NET 11: https://devblogs.microsoft.com/dotnet/announcing-dotnet-11/ ; https://learn.microsoft.com/en-us/dotnet/csharp/whats-new/csharp-15 ; https://devblogs.microsoft.com/dotnet/csharp-15-union-types/ ; https://visualstudiomagazine.com/articles/2026/11/10/net-11-ships-with-csharp-15-unions-faster-tools-and-coreclr-for-maui.aspx
- Go 1.27: https://go.dev/doc/go1.27
- Elixir: https://elixir-lang.org/blog/ ; https://elixir-lang.org/blog/2026/01/09/type-inference-of-all-and-next-15/
- JEP 401: https://openjdk.org/jeps/401 ; https://www.infoq.com/news/2026/08/jep401-value-objects-preview/
- Kotlin rich errors: https://universitasscholarium.substack.com/p/the-question-mark-stays-where-it ; https://carrion.dev/en/posts/kotlin-24-rich-errors/
- Python checkers: https://pypi.org/pypi/pyrefly/json ; https://pydevtools.com/handbook/reference/ty/ ; https://www.danilchenko.dev/posts/pyrefly-vs-mypy-vs-ty/
- Rust integer overflow: https://doc.rust-lang.org/reference/expressions/operator-expr.html
- Zig 0.16 release notes: https://ziglang.org/download/0.16.0/release-notes.html ; Zig download index: https://ziglang.org/download/
- TypeScript 7: https://morello.dev/blog/typescript-7-is-here ; https://gibbok.github.io/typescript-book/typescript-news/2026/typescript-7-released/

Text and supply chain:
- Rust `regex`: https://docs.rs/regex/latest/regex/
- .NET regex options: https://learn.microsoft.com/en-us/dotnet/standard/base-types/regular-expression-options
- Registry signing survey (secondary): https://nesbitt.io/2026/10/30/signing-and-attestations-across-package-registries.html ; https://hidekazu-konishi.com/entry/trusted_publishing_beyond_npm_and_pypi.html
- npm provenance: https://docs.npmjs.com/generating-provenance-statements ; PyPI attestations: https://docs.pypi.org/attestations/
