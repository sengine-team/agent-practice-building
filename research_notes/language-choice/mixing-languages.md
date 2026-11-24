# When to split one component across languages

Write each component in one language unless you can name the reason for a second. Three reasons
hold up: a measured hot path, a library that exists only in another language, or a UI that needs
the web. When you do split, prefer a process boundary, such as a CLI or a server speaking JSON, to
an in-process binding. Ruff and uv ship as plain Rust binaries inside Python wheels, not as PyO3
modules [S1][S2]. Figma kept Node for networking and moved only document work into a Rust child
process [S3]. Keep the boundary narrow: a few coarse calls, one schema that generates the other
side, and one gate command that rebuilds and tests every side.

Parallel research agents did the research on 2026-11-24. They checked versions against PyPI, crates.io and GitHub that day.

## When a second language pays for itself

A split pays only when you can show one of these reasons.

- **A measured hot path.** A profile shows most time in a small, stable piece of code with few
  dependencies. Figma described its multiplayer server as "a small amount of performance-critical
  code with minimal dependencies", and the move was worth it [S3]. Pydantic v2 moved validation
  into Rust for speed and strictness. Reported speedups range from 4x to 50x, depending on the
  source [S7][S8].
- **A library that exists only elsewhere.** Examples are a codec, a solver, Qt or a Rust crate.
  Wrap the smallest surface you need, not the whole library.
- **A UI that needs the web.** An example is a TypeScript and React UI over a Python or Rust API. Here the
  runtime forces the split, and HTTP or Tauri commands form the boundary. The owner's ggengine
  already works this way: a Rust server owns game state over axum WebSockets, and a three.js
  client draws it. That split keeps the parts agents write well apart from the ones that churn,
  so keep it [S30].

Fast start-up and one-file shipping are not a reason to split. When a CLI needs them, as ruff and
uv do, write the whole tool in the faster language and ship the binary, not a binding [S1][S2].

A C or C++ library is not by itself a reason to write C++ or to bind it in-process. Tesseract,
Leptonica, ONNX Runtime and llama.cpp all expose C APIs, and Python or Rust can call those through
existing bindings [S31]. C++ is needed in only two cases. One is when the useful API is C++-only,
as with Qt or OpenCV 5, which removed its C API. The other is when the code must run inside a C++
process [S31]. llama.cpp is usually run as `llama-server` and called over HTTP, not linked [S32].

Do not split for taste, for speed you have not measured, or for "we might need it later". Do not
split a piece that changes often, because every edit then pays the cost of two toolchains.

## Process boundary or in-process binding

Start with a process boundary. A CLI or local server that speaks JSON over stdio or HTTP needs no
ABI and no wheel per Python version. A crash in the child becomes a non-zero exit code and a
message on stderr, not a dead host. Ruff and uv show this scales [S1][S2].

Pick the transport by how long the process lives. Use newline-delimited JSON or JSON-RPC 2.0
over stdio for parent and child processes and agent tools. MCP's stdio transport works this way,
with logs on stderr only [S33]. Use HTTP and JSON on a Unix socket for long-running user daemons,
so curl and other local tools can reuse it. A React UI in a browser cannot reach a Unix socket;
it needs a reachable HTTP endpoint, such as a backend that proxies to the daemon's socket.

Move in-process only when per-call overhead is measured to matter, or when large buffers must be
shared without copying, as Polars and Arrow do. Then accept the costs below: rebuilds, wheels for
every platform, and crashes that take down the host.

Native code also costs some languages their main strength. Go's single static binary is easiest
without cgo. With cgo you "must specify a C cross-compiler", and the binary usually links to the
system's C libraries, so it is no longer one portable file [S34]. Static cgo linking is possible,
and Go's own tests exercise it [S37], but it needs static C libraries. Rust is the same: its own code
links statically, but its native dependencies decide whether the binary travels alone.

## Binding patterns, tools, licenses and versions

| Pattern | Tools | License | Latest version, date | Main cost |
|---|---|---|---|---|
| Rust in-process behind Python | PyO3 | MIT OR Apache-2.0 | 0.30.1, 2026-10-14 | Rebuild on every Rust edit. Stale `.so`. Wheels per platform. |
| Build and packaging for PyO3 | maturin | MIT OR Apache-2.0 | 1.16.0, 2026-10-29 | Opinionated. Traps in develop mode [S4][S9]. |
| Rust binary shipped in a wheel | maturin `bindings = "bin"` | MIT OR Apache-2.0 | as maturin | Process start per call. Simplest packaging [S2]. |
| C++ in-process behind Python | pybind11 | BSD-3-Clause | 3.1.0, 2026-08-06 | Heavy headers, slow compiles, large binaries [S10]. |
| C++ in-process behind Python | nanobind | BSD-3-Clause [S11] | 3.1.0, 2026-09-18 | Needs C++17. Covers less of C++ than pybind11 [S10]. |
| Python-like compiled extension | Cython | Apache-2.0 | 3.3.1, 2026-11-01 | A third dialect that agents and linters know less well. |
| C ABI from Python | cffi | MIT-0, as PyPI lists it | 2.1.1, 2026-08-03 | C declarations kept by hand. |
| C ABI from Python, no build | ctypes, in the standard library | PSF | ships with CPython | No type checks. A wrong signature crashes. |
| Rust calling C | bindgen | BSD-3-Clause | 0.73.2, 2026-09-08 | Needs libclang at build time. Every call is `unsafe`. |
| Rust and C++ both ways | cxx | MIT OR Apache-2.0 | 1.0.205, 2026-10-11 | Bridge declared by hand. Safe, but few types. |
| Rust and C++, generated | autocxx | MIT OR Apache-2.0 | 0.31.0, 2026-11-15 | Still 0.x. Generated code is hard to read. |
| Rust behind Node | napi-rs (`napi`) | MIT | 3.16.3, 2026-11-23 | A prebuilt `.node` file per platform, like wheels. |
| Rust to Kotlin, Swift or Python | uniffi | MPL-2.0 | 0.32.2, 2026-09-23 | File-level copyleft. Generated bindings. |
| Rust to browser JS | wasm-bindgen | MIT OR Apache-2.0 | 0.2.130, 2026-10-30 | Still 0.x after years. Async and threads are awkward. |
| WASM component host | wasmtime, wit-bindgen | Apache-2.0 WITH LLVM-exception | wasmtime 51.0.0, 2026-11-20; wit-bindgen 0.63.0, 2026-10-14 | Component Model still before 1.0 [S12]. |
| WASI | WASI 0.3, async | open standard | 0.3.0 ratified 2026-06-11; 0.3.2 current [S12][S13] | Young. Patch releases every two months. |
| TS UI over a Rust desktop app | Tauri commands, tauri-specta | Apache-2.0 OR MIT | tauri 2.12.7, 2026-11-18; tauri-specta 2.0.0-rc.27 [S14] | Type generation is still a release candidate. |
| TS UI over Python | FastAPI OpenAPI, openapi-typescript | MIT for both | openapi-typescript 7.13.0, 2026-02-11 | Types drift unless CI regenerates them [S15]. |
| Any languages, process boundary | subprocess with NDJSON or JSON-RPC 2.0 | spec | JSON-RPC 2.0, frozen since 2010 | Serialization cost. A versioned message schema to keep. |

**Rust behind Python.** PyO3 with maturin is the standard pair. Libraries built this way include
pydantic-core 2.50.5 (2026-11-19, MIT), polars 2.1.0 (2026-10-25) and tokenizers 0.23.3
(2026-10-09). If the Rust code is a whole tool rather than a library, set `[tool.maturin]
bindings = "bin"`. maturin then puts the plain binary in the wheel. Ruff 0.17.4 and uv both do
this; both `pyproject.toml` files were checked [S2].

**C and C++ for Python.** Prefer nanobind for new bindings. It reports about 4x faster compiles
and 3 to 5x smaller binaries than pybind11, by its own benchmarks [S10]. Use pybind11 when the
C++ predates C++17 or uses features nanobind leaves out. Use cffi or ctypes for a small C API.
Cython adds a third dialect, so use it only where it already exists. For Tesseract, tesserocr
2.13.0 binds the C++ API in-process through Cython, while pytesseract 0.3.13 starts the CLI on every call [S32].

**Rust over C and C++.** Use bindgen for C headers and cxx when you own both sides. Treat autocxx
as experimental while it is 0.x. Existing bindings vary: `ort` 2.0.0-rc.15 wraps ONNX Runtime 1.31
but is a release candidate, so pin it exactly. `llama-cpp-2` 0.1.161 does not follow semver
[S31].

**TypeScript UI over Python or Rust.** Over FastAPI, generate types from the OpenAPI document
with openapi-typescript, or with orval 8.49.0 for TanStack Query hooks [S35]. Over Tauri, use
tauri-specta to generate TypeScript for commands and events. ts-rs 12.0.1 generates types only,
so you write the `invoke` wrappers by hand [S14][S35].

**Subprocess with JSON.** This is the default boundary and the one agents handle best. Each
message is one line of JSON on stdout. Logs go to stderr. Test both sides against one golden JSON
file [S35].

**WASM, napi-rs and uniffi.** These are niche here. Use WASM as a sandbox or a portability
boundary, not as a speed trick; the Component Model is still before 1.0 [S12]. napi-rs needs a
build per platform, like wheels. uniffi's MPL-2.0 is the only non-permissive license in the table.

## Costs, with evidence

### Build and packaging: two toolchains, a wheel per OS and architecture, a larger CI matrix

- Pydantic v2 installs only where a binary wheel exists or Rust is installed. Samuel Colvin noted
  that some private wheelhouses could not build Rust [S7].
- Polars shipped separate packages, polars-lts-cpu and polars-u64-idx. Importing could load any of
  them and shadow the others. It replaced them with runtime packages chosen by extras:
  `polars-runtime-32`, `[rt64]` and `[rtcompat]` [S17]. Both old packages stopped at 1.33.1
  (2025-09-09). That they were dropped is inferred from this; no changelog line says so.
- Qiskit merged its move from setuptools-rust to maturin on 2026-11-19. The old setup pinned
  setuptools-rust, which is "slowly stagnating", and patched it at runtime. Qiskit still needs an
  in-tree build backend, `qiskit_local_build`, around `maturin>=1.12.1` [S18].
- pybind11's header pulls in about 2.1 MiB of STL headers and leans on link-time optimization
  [S10].
- Native npm addons carry supply-chain risk. The node-gyp worm waves of June 2026 hit 57
  packages [S36].

### Stale compiled extensions: a recurring, silent failure that is hardest on agents

- Python tests run against whichever `.so` `maturin develop` built last. After a Rust edit they
  pass or fail against old code. `uv run` re-syncs and can reinstall a cached editable build [S4].
- Running `maturin develop` from a sub-crate builds a decoy package and leaves the real extension
  stale, with no error or warning [S5].
- In one project, a stale `.so` in a git worktree cost a 36-minute test run and 67 false
  failures. Twice, the failures were misread as a bug in the change under test [S6].
- uv did not notice when a deleted in-tree extension needed rebuilding. uv PR #21488 adds `.so`
  and `.pyd` files to the default cache keys for maturin projects [S16].
- maturin 1.13.2 made a stale pip install fail loudly. maturin 1.14.0 fixed editable ELF files
  truncated by stale hardlinks [S9].
- `maturin develop` without `--release` builds at opt-level 0, so timings taken that way mislead
  [S5].

### Debugging crosses tools, and panics cross the boundary

In-process code shares one address space, so a segfault takes the whole process down. Whether a
Rust panic does depends on the build mode and the ABI: a caught panic does not, a `panic = "abort"`
build always does, and a panic reaching an ABI that does not allow unwinding aborts.

- PyO3 turns a Rust panic into `PanicException`, which derives from `BaseException`, like
  `SystemExit`. An ordinary `except Exception` does not catch it [S19].
- Since Rust 1.81, a panic that escapes an `extern "C"` function aborts the process [S20].
  Unwinding across foreign frames is undefined behaviour unless the function uses `"C-unwind"`
  [S21].
- A PyO3 bug made glibc's forced unwind abort at interpreter exit with "FATAL: exception not
  rethrown". The fix took changes in 0.24, 0.29.0 and 0.29.3 [S22].
- Mixed stacks need extra tools. gdb's `py-bt` needs CPython's gdb extensions and debug symbols
  [S23]; LLDB needs `cpython_lldb` [S24]. `py-spy --native` merges Python and native stacks for
  profiling [S25]. Red Hat says gdb is fully usable only at -O0 [S23].

### Types drift between the two sides

Each side can change its idea of a message without the other noticing. The working fix for a
TypeScript UI over FastAPI is to dump `app.openapi()` without starting a server, generate types
with openapi-typescript, and commit both. CI regenerates them and fails on `git diff
--exit-code`. Pin the generator version and keep operation IDs unique, so the output is stable
[S15].

### Agents get confused

No incident reports turned up, but published AGENTS.md files show what goes wrong.

- minimaxir's Rust AGENTS.md says: "Rebuild the Python package with maturin after finishing all
  Rust code changes". It requires the maturin inside uv, never the system one, and forbids `cargo
  build --features python`, which always fails [S26].
- AutoAgents' Make targets delete stale editable `.abi3.so` files before each rebuild [S27].
- A Hacker News discussion of a paper on AGENTS.md reported that context files cost more tokens
  without a large gain in success. So put the rebuild in the gate, not only in prose [S28].
- Generated bindings are hard for agents too. The Rust `opencv` crate 0.102.0 has generated
  bindings with awkward types that agents struggle with [S32].

## Keeping agents oriented in a mixed repo

- **One gate rebuilds every side.** `just check` runs cargo fmt, clippy and test, then `maturin
  develop --uv`, then ruff, basedpyright and pytest. Use the same recipe locally, in CI and in
  agent Stop hooks. It is the only command agents need.
- **Fail when the build is stale.** Add a gate step or a `conftest.py` check that fails when the
  built `.so` is older than any file in `src/**`, `Cargo.toml` or `Cargo.lock`. An embedded build
  hash works too [S6].
- **Separate packages per language.** Put Rust in `crates/<name>/` and Python in
  `python/<pkg>/`. One root `pyproject.toml` points `[tool.maturin] manifest-path` at the binding
  crate. Keep a TypeScript UI in its own package, as ggengine keeps `clients/web-shell` [S30].
- **Nested AGENTS.md files say how to rebuild.** Agents read the nearest file [S29]. The one in
  `crates/` says to run `just check` after any edit, never to run `maturin develop` from that
  directory [S5], and that panics must not cross the boundary: return `PyResult`. The one in
  `python/` names the generated modules that must not be edited by hand.
- **Contract tests at the boundary.** Python tests call the real built extension, not a mock.
  For a process boundary, both sides test against the same golden JSON file.
- **Mark generated files.** Give each a header such as "generated by `just gen-types`, do not
  edit", and list it as `linguist-generated` in `.gitattributes`, so agents edit the source.
- **One venv per worktree.** A venv shared across git worktrees caused the stale `.so` failures
  in [S6].
- **Report which side changed.** Agents say in their summary whether they touched Rust, Python or
  both, and that the gate rebuilt the extension.

## Not verified

- tokenizers and polars show no SPDX field on PyPI; believed
  Apache-2.0 and MIT.
- Whether Qiskit's maturin move has shipped in a release. The commit is on main as of 2026-11-19.
- Discord's Go to Rust Read States rewrite and Dropbox's Rust sync engine are often cited. They
  come from memory and were not checked (unverified).
- nanobind's speed claims come from its own benchmarks [S10].

## Sources

- [S1] maturin bindings guide: https://www.maturin.rs/bindings
- [S2] Ruff and uv `pyproject.toml`: https://raw.githubusercontent.com/astral-sh/ruff/main/pyproject.toml ; https://raw.githubusercontent.com/astral-sh/uv/main/pyproject.toml ; tree-police PR: https://github.com/imochoa/tree-police/pull/2 ; [S3] Rust in production at Figma: https://medium.com/figma-design/rust-in-production-at-figma-e10a0ec31929
- [S4] piicleaner issue #64: https://github.com/hamedbh/piicleaner/issues/64 ; [S5] discopt PR #1545: https://github.com/jkitchin/discopt/pull/1545 and proxide issue #15: https://github.com/maraxen/proxide/issues/15 ; [S6] snakes_and_ladders issue #630: https://github.com/michaelJwilson/snakes_and_ladders/issues/630
- [S7] Talk Python #376, Pydantic v2 plan: https://talkpython.fm/episodes/show/376/pydantic-v2-the-plan ; [S8] Introducing Pydantic v2: https://pydantic.dev/articles/pydantic-v2
- [S9] maturin changelog: https://www.maturin.rs/changelog ; [S10] nanobind: https://nanobind.readthedocs.io/en/latest/benchmark.html ; https://nanobind.readthedocs.io/en/latest/why.html
- [S11] nanobind repo: https://github.com/wjakob/nanobind
- [S12] Component Model FAQ: https://component-model.bytecodealliance.org/reference/faq.html ; [S13] WASI 0.3: https://bytecodealliance.org/articles/WASI-0.3 ; https://github.com/WebAssembly/WASI/releases/tag/v0.3.0 ; [S14] Tauri Specta: https://specta.dev/docs/tauri-specta
- [S15] OpenAPI drift checks: https://github.com/kostaslamas/labhq/issues/61 ; https://github.com/gusjrivas/AAI_Hydric_Stress_CICYTEX_Experimental/pull/27
- [S16] uv PR #21488: https://github.com/astral-sh/uv/pull/21488
- [S17] Polars runtimes: https://pola.rs/posts/polars-in-aggregate-dec25/ ; https://pypi.org/project/polars-runtime-32/ ; https://pypi.org/pypi/polars-lts-cpu/json ; https://pypi.org/pypi/polars-u64-idx/json
- [S18] Qiskit: https://github.com/Qiskit/qiskit/pull/17483 ; https://github.com/Qiskit/qiskit/pull/17575 ; https://github.com/Qiskit/qiskit/blob/main/pyproject.toml ; [S19] PyO3 panics: https://raw.githubusercontent.com/PyO3/pyo3/main/src/panic.rs ; https://users.rust-lang.org/t/error-panic-handling-in-rust-libraries-that-also-provide-python-bindings/112202 ; https://github.com/PyO3/pyo3/pull/797
- [S20] aimux issue #372: https://github.com/arcships/aimux/issues/372 ; [S21] Rustonomicon FFI: https://doc.rust-lang.org/nomicon/ffi.html
- [S22] dynamo issue #15800: https://github.com/ai-dynamo/dynamo/issues/15800 ; [S23] Red Hat, debugging Python C extensions with GDB: https://developers.redhat.com/articles/2021/09/08/debugging-python-c-extensions-gdb
- [S24] cpython-lldb: https://pypi.org/p/cpython-lldb ; [S25] py-spy native profiling: https://www.benfrederickson.com/profiling-native-python-extensions-with-py-spy/
- [S26] minimaxir Rust AGENTS.md: https://gist.github.com/minimaxir/86de3cc8f628079d8337e70924b3411d ; [S27] AutoAgents: https://github.com/liquidos-ai/autoagents ; setup-maturin-lib skill: https://skillsmp.com/skills/josh-gree-my-claude-skills-skills-setup-maturin-lib-skill-md
- [S28] Hacker News, evaluating AGENTS.md: https://news.ycombinator.com/item?id=47034087 ; [S29] agents.md: https://agents.md/
- [S30] ggengine layout, local read of `/mnt/work/projects/ggengine` (Cargo.toml, AGENTS.md, `clients/web-shell/package.json`) ; [S31] C APIs and bindings: https://github.com/tesseract-ocr/tesseract/releases/tag/5.5.4 ; https://github.com/opencv/opencv/wiki/2026 ; https://docs.rs/crate/ort/latest ; https://github.com/utilityai/llama-cpp-rs
- [S32] llama.cpp 1.0: https://github.com/ggml-org/llama.cpp/releases/tag/v1.0.0 ; tesserocr, pytesseract and opencv crate versions from PyPI and crates.io
- [S33] MCP transports: https://modelcontextprotocol.io/specification/2025-11-25/basic/transports ; [S34] cmd/cgo: https://pkg.go.dev/cmd/cgo ; [S37] static cgo tests: https://go.dev/src/cmd/dist/test.go ; Rust linkage: https://doc.rust-lang.org/reference/linkage.html ; Rustonomicon on FFI unwinding: https://doc.rust-lang.org/nomicon/ffi.html#ffi-and-unwinding ; tesserocr README: https://github.com/sirfz/tesserocr/blob/master/README.rst ; Fetch Standard: https://fetch.spec.whatwg.org/#fetch-api
- [S35] openapi-typescript, orval, ts-rs and specta versions from npm and crates.io, 2026-11-24 ; [S36] node-gyp worm: https://snyk.io/blog/node-gyp-supply-chain-compromise-self-propagating-npm-worm-binding-gyp/
- Versions: PyPI JSON API (https://pypi.org/pypi/<name>/json) and crates.io API (https://crates.io/api/v1/crates/<name>), queried 2026-11-24.
