---
kind: feature
status: active
last_verified: 2026-12-11
actors: [human, llm]
surfaces: [cli]
---

# Look up a benchmark program

## Agent Index

- **Kind:** feature
- **Status:** active
- **Last verified:** 2026-12-11
- **Read when:** Find the program and the recorded answer behind a local timing.

## Sub-features

- `feat.lookup-benchmark` (`human`, `llm` / `cli`) — Confirm a cited program and its recorded answer are in the archive.

## How to get to it

Open [performance evidence](../../research_notes/language-choice/performance-evidence.md) from the language-choice notes.
Follow its link to [the benchmark programs](../../research_notes/language-choice/runtime-bench/README.md).

## Driving it

Confirm the note still points at the archive, and that the recorded Fibonacci and word-count answers are still next to the programs.

```bash
rg -F '[runtime-bench/](runtime-bench/README.md)' research_notes/language-choice/performance-evidence.md > "$proof/bench.txt"
rg -F 'fib(35) = 9227465' research_notes/language-choice/runtime-bench/README.md >> "$proof/bench.txt"
rg -F '6949992 2974 an 810371' research_notes/language-choice/runtime-bench/README.md >> "$proof/bench.txt"
rg -F 'print("hello")' research_notes/language-choice/runtime-bench/hello/hello.py >> "$proof/bench.txt"
test -f research_notes/language-choice/runtime-bench/fib/fib.py
test -f research_notes/language-choice/runtime-bench/wc/wc.py
cat "$proof/bench.txt"
```

## Gotchas

This check does not compile, time, or regenerate the corpus.
The harness specs and raw result files were not copied here. The tables in the evidence note are the record of the timings.
`env.sh` points at mise install paths under the home directory. Edit those version numbers when the installed versions differ.
