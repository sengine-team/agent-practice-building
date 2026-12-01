# Runtime benchmark programs

These are the small programs behind the local measurements in [performance-evidence.md](../performance-evidence.md), taken on omarchy-main on 2026-11-24. Each task is written the plain, idiomatic way in each language, not tuned.

The harness's run specs (`spec_*.json`) and raw results (`results_*.jsonl`) were not copied here, because they held machine-specific paths. The tables in the evidence note are the record of the results. To repeat a run, write new specs as shown below.

## What each folder holds

- `hello/`: prints "hello" and exits. Measures start-up time and baseline memory. One file per language: C, Rust, Go, Zig, Java (`Hello.java`), Python, JavaScript, Ruby, Lua, Perl and POSIX sh.
- `fib/`: naive recursive Fibonacci of the number given as the first argument; the default is 32 (20 for `fib.sh`). Measures function-call overhead. Expected output: fib(35) = 9227465, fib(40) = 102334155, fib(22) = 17711. `fib.sh` is POSIX sh, run with bash, dash and busybox sh.
- `wc/`: reads the file named as the first argument, lowercases it, splits on whitespace, counts words and prints `total distinct topword topcount`. On the generated corpus the answer is `6949992 2974 an 810371`. Same languages as `fib/`, plus `wc.awk`.
- `par/`: the same word count split into 8 chunks at whitespace, counted in parallel and merged. Rust uses rayon (`wc_par_rs/`, a cargo project), Go uses goroutines, Java a parallel stream, Python `multiprocessing.Pool(8)` and Node `worker_threads`. The parallel programs are not always the single-threaded method split eight ways: Go's parallel version lowercases each chunk into a map per worker, and Python's workers each read their own byte range of the file.
- `buildbench/wc_cargo/`: the Rust word count as a cargo project with no dependencies, for timing `cargo build`.
- `gen_corpus.py`: writes the 50 MB test text.
- `harness.py` and `rssrun.c`: the timing harness and its memory wrapper.
- `env.sh`: puts mise-installed tool versions first on `PATH`.

## Set up

Run everything from this folder.

```sh
source env.sh                      # Go 1.27.3, Temurin 25.0.4+101 and Zig 0.15.2 from ~/.local/share/mise/installs
python3 gen_corpus.py corpus.txt   # prints "2974 50003978": distinct words and bytes
mkdir -p build
gcc -O2 -static -o build/rssrun rssrun.c
```

`env.sh` points at mise install paths under `$HOME`, so edit the version numbers if other versions are installed. It also keeps the Go and Zig build caches in `.gocache`, `.gopath` and `.zigcache` inside this folder. `gen_corpus.py` uses a fixed seed, 20261124, so it writes the same file every time. An optional second argument sets a different target size in bytes.

## Build and run by hand

Compiled programs, shown for `fib`; `hello` and `wc` work the same way:

```sh
gcc -O2 -o build/fib_gcc fib/fib.c          # or clang -O2
rustc -C opt-level=3 -o build/fib_rs fib/fib.rs
zig build-exe -O ReleaseFast -femit-bin=build/fib_zig fib/fib.zig
(cd fib && go build -o ../build/fib_go .)
javac -d build fib/Fib.java && java -cp build Fib 35
build/fib_rs 35
```

Interpreted programs take the same argument:

```sh
python3 fib/fib.py 35;  node fib/fib.js 35;  ruby --yjit fib/fib.rb 35
lua fib/fib.lua 35;     luajit fib/fib.lua 35;  perl fib/fib.pl 35
dash fib/fib.sh 22
python3 wc/wc.py corpus.txt;  gawk -f wc/wc.awk corpus.txt
```

Parallel versions, pinned to the 8 P-cores as in the measured run:

```sh
cargo build --release --offline --manifest-path par/wc_par_rs/Cargo.toml   # drop --offline if rayon is not cached
(cd par && go build -o ../build/wc_par_go .)
javac -d build par/WcPar.java
taskset -c 0,2,4,6,8,10,12,14 par/wc_par_rs/target/release/wc_par_rs corpus.txt
taskset -c 0,2,4,6,8,10,12,14 build/wc_par_go corpus.txt
taskset -c 0,2,4,6,8,10,12,14 java -cp build WcPar corpus.txt
taskset -c 0,2,4,6,8,10,12,14 node par/wc_par.js corpus.txt
taskset -c 0,2,4,6,8,10,12,14 python3 par/wc_par.py corpus.txt
```

Each parallel program takes the corpus path as its first argument and prints the same line as `wc/`.

To time `cargo build` on the word count, clean first for a cold build, then build again with nothing changed:

```sh
cargo clean --manifest-path buildbench/wc_cargo/Cargo.toml
time cargo build --release --manifest-path buildbench/wc_cargo/Cargo.toml   # cold, no dependencies
time cargo build --release --manifest-path buildbench/wc_cargo/Cargo.toml   # nothing changed
```

## Time with the harness

`harness.py SPEC.json RUNS OUT.jsonl [cpus]` runs each command once as a warm-up, then runs all commands round-robin `RUNS` times. It records the wall time and the peak RSS, the most physical memory the process held. A spec is a JSON list such as:

```json
[{"label": "rust", "cmd": ["build/fib_rs", "35"], "expect": "9227465"},
 {"label": "python", "cmd": ["python3", "fib/fib.py", "35"], "expect": "9227465"}]
```

The optional `cpus` argument is a comma-separated CPU list to pin to. The harness checks output only on the warm-up run, and only for commands whose spec gives `expect`; it stops if that output differs. The timed runs discard their output unchecked, so a spec without `expect` is never checked. It appends one JSON line per command to `OUT.jsonl` and prints the mean, minimum, standard deviation and peak RSS. `rssrun` exists because a child forked from the Python harness would otherwise report the harness's own 14 MB as its peak. It adds about 0.2 ms per run.
