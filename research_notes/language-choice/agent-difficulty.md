# How hard each language is for LLM agents to write and maintain

Researched on 2026-11-24 by parallel research agents; numbers checked against the primary papers and leaderboards that day.

On real repository tasks, current frontier agents do well in every mainstream language: Rust and Java lead by a few points, Python, TypeScript and C/C++ follow closely, and Go trails for every model tested. The large lead Python had in 2025 benchmarks has mostly closed for 2026 models.

Strict compilers do not stop agents from making mistakes; they move the mistakes earlier, where a fix loop clears most of them. Rust fails to compile most often but leaves the fewest "compiles but wrong" failures, while Python and JavaScript fail at run time or with wrong answers.

The evidence is medium at best: per-language task sets hold about 42–50 tasks, the tasks differ by language, and nothing measures maintenance over months. For C#, Kotlin, Swift, shell and Zig the evidence is thin or absent, and the owner's own repos show no language difference.

## Summary by language

| Language | What the evidence shows | Strength |
|---|---|---|
| Rust | Best language for 7 of 11 frontier models on repository tasks (2026). Most compile failures, but compiler-feedback loops fix most of them. Fewest failures that compile and then give wrong results. Slow, memory-heavy builds. Invented crate names are common. | Medium: two repository benchmarks agree, about 43 tasks each |
| Java | First or second on most repository benchmarks. Long test output can use up retry context. | Medium-strong: consistent across four benchmarks |
| Python | Far ahead in 2025; mid-pack for 2026 frontier models. Errors appear at run time or as wrong answers. Agents fail about half of version-specific API tasks. | Medium: the lead is shrinking, and benchmarks are Python-tuned |
| TypeScript / JS | Weakest group in 2025; mid-pack in 2026. Type checks are most of LLM TypeScript compile errors. Post-cutoff framework APIs are a measured problem. | Medium for the 2025 weakness; weak for the current level |
| Go | Worst language for all 11 models on the 2026 repository benchmark; second-worst in 2025. Practitioners still favour it for fast tests and low churn. | Medium that scores are lower; the cause is unknown |
| C / C++ | Lowest on SWE-bench Multilingual in 2025; mid-pack in 2026. AI-written C++ trips sanitizers about twice as often as human code. | Weak-medium: C and C++ share one small task set |
| C# | About 40% on C# repository tasks; fixes are much larger than Python fixes. High on small tasks. | Weak: one repository benchmark |
| Kotlin | 85.71% for the best agent on JetBrains' own 105-task benchmark. | Weak-medium: vendor benchmark, no cross-language control |
| Swift | Lowest of C#, Kotlin and Swift on small tasks; no repository numbers. | Weak |
| Bash / POSIX sh | Scripts usually pass tests but often carry robustness warnings. Several recorded data-loss incidents. Nothing for POSIX sh. | Weak |
| Zig | No benchmark found. Three breaking releases in 14 months make training data stale. | None direct; inference only |

## Repository-level benchmarks

These are closest to real agent work: an agent gets a real issue in a real repository and must make the tests pass. The per-language task sets differ, so a gap between two languages mixes language and repository difficulty.

**Claw-SWE-Bench** (arXiv 2606.12344, v2 28 Sep 2026) ran 11 frontier models, one run each, on 350 instances: the 300 SWE-bench Multilingual tasks plus 50 Python tasks from SWE-bench Verified-Mini. It used the OpenClaw harness. Resolved %, from Table F.2:

| Model | Java | Go | Rust | JS/TS | C/C++ | Ruby | PHP | Python | Total |
|---|---|---|---|---|---|---|---|---|---|
| GPT 5.5 | 86.0 | 61.9 | 93.0 | 79.1 | 81.0 | 70.5 | 74.4 | 78.0 | 78.0 |
| Claude Opus 4.7 | 86.0 | 61.9 | 88.4 | 81.4 | 71.4 | 68.2 | 76.7 | 82.0 | 77.1 |
| GLM 5.1 | 76.7 | 59.5 | 81.4 | 69.8 | 76.2 | 68.2 | 74.4 | 70.0 | 72.0 |
| DeepSeek-V4 Pro | 79.1 | 50.0 | 79.1 | 74.4 | 73.8 | 72.7 | 76.7 | 68.0 | 71.7 |
| Kimi K2.6 | 69.8 | 50.0 | 74.4 | 65.1 | 71.4 | 68.2 | 69.8 | 66.0 | 66.9 |
| Seed 2.0-mini | 60.5 | 33.3 | 55.8 | 44.2 | 54.8 | 36.4 | 48.8 | 54.0 | 48.6 |

Rust was best for 7 of 11 models and Java for 3; DeepSeek-V4 Pro tied them at 79.1. The paper says "Go is the worst language for all 11 models without exception (range 33.3–64.3%)" and gives no cause. Each Multilingual language has 42–44 tasks and Python has 50, so one task moves a score about 2 points. These counts are inferred from the percentages; the paper gives no per-language count.

**SWE-bench Multilingual** (2025 baseline, SWE-agent with Claude 3.7 Sonnet, $2.50 cost limit) resolved 128 of 300 tasks, 42.67%. By language: Rust 25/43 = 58.14%, Java 23/43 = 53.49%, PHP 48.84%, Ruby 43.18%, JS/TS 34.88%, Go 13/42 = 30.95%, C/C++ 28.57%. Rust's reference fixes, called gold patches, are larger on average, yet Rust scored highest. The leaderboard in Feb 2026 had Gemini 3 Flash at 72.7% and Claude 4.6 Opus at 72.0% overall, with no split by language (unverified, search snippet).

**Multi-SWE-bench** (ByteDance, arXiv 2504.02605, Apr 2025, 1,632 tasks) found Python far ahead for Claude 3.7 Sonnet. Table 4, resolved %:

| Method | Python | Java | TS | JS | Go | Rust | C | C++ |
|---|---|---|---|---|---|---|---|---|
| MagentLess | 44.60 | 14.06 | 3.57 | 1.97 | 5.84 | 5.44 | 2.34 | 3.10 |
| MSWE-agent | 45.80 | 23.44 | 11.16 | 4.78 | 5.37 | 6.69 | 8.59 | 11.63 |
| MopenHands | 52.20 | 21.88 | 2.23 | 5.06 | 7.48 | 15.90 | 8.59 | 14.73 |

The best non-Python score in any method is Java at 23.44 with MSWE-agent; Rust's best is 15.90 with MopenHands. The authors blame harder tasks, agents built for Python, and language traits. A leaderboard snapshot from 2026-05-28 still showed a 2025 entry in the lead at 21.62% overall.

**Other repository benchmarks:**

- SWE-PolyBench (Amazon, arXiv 2504.08703, Apr 2025, agents on Claude 3.5 Sonnet): Python 20–24%, Java 11–16%, JavaScript 6.5–12.6%, TypeScript 5–13% (unverified, snippet). Java beat TypeScript.
- SWE-Bench++ (arXiv 2512.17419, Dec 2025) reports "lower performance on Go and C++" (unverified).
- SWE-Bench Pro (arXiv 2509.16941) finds Go and Python generally highest, which conflicts with the Go result above (unverified).
- SWE-Sharp-Bench (Microsoft, arXiv 2511.02352, Nov 2025, 150 C# tasks from 17 repositories): best 47.3%, OpenHands with GPT-5. The paper contrasts about 40% on its C# tasks with about 70% on Python SWE-bench Verified for the same agent setups. Those are different task sets. A C# fix averages 10.0 hunks and 131.1 lines; a Python fix averages 2.4 hunks and 14.3 lines.
- Kotlin Benchmark (JetBrains, Jul 2026, 105 tasks): Claude Code with Opus 4.7 xhigh resolved 90, 85.71%; Junie with Opus 4.7 max and Codex with GPT 5.5 xhigh each scored 81.9%. Version 2.0 (Nov 2026, 100 harder tasks) is not comparable; its best closed-set score was 60% (unverified).
- Longtail-SWE (arXiv 2611.10304, Nov 2026) covers 13 less common languages, including Swift and Kotlin, but its abstract gives no per-language numbers.

## Small-task benchmarks

Function-level benchmarks have no agent loop, so they say less about real work. The strongest models are close to flat across mainstream languages; weaker models drop on Go and Rust.

- **AutoCodeBench** (Tencent, arXiv 2508.09101, Aug 2025, about 196 problems per language), pass@1: Claude Opus 4 reasoning scored Python 40.3, C++ 44.1, Java 55.9, JS 38.6, Go 37.2, Shell 51.6, C# 74.9, Kotlin 72.5, Rust 38.7, Swift 50.0, TS 47.2. Elixir was the top language: Opus 4 scored 80.3 reasoning and 82.3 non-reasoning, o4-mini 82.3, upper bound 97.5. Only the Python, C++, Java, JS, Go and Shell problems were hand-checked. The C#, Kotlin, Rust and Swift problems were machine-translated and not validated, so their scores may reflect problem difficulty.
- **Multi-LCB** (arXiv 2606.20517, Jun 2026), pass@1: GPT-OSS-120B is nearly flat, from Python 71.1 and Rust 70.5 to C++ 72.3, with C# lowest at 57.3. Qwen3-235B-Thinking-2507 drops to Go 56.7 and Rust 47.7 against Python 74.0. DeepSeek-R1-0528 scored Go 55.0 and Rust 63.1 against Python 66.3.
- **Aider polyglot** (225 Exercism tasks: C++ 26, Go 39, Java 47, JS 49, Python 34, Rust 30) publishes no per-language split. Third-party runs only: little-coder with Qwen3.6-35B-A3B scored JS 89.8%, Go 74.4%, Rust 53.3%, with Rust right first try on 9 of 30 (unverified).
- **MultiPL-E HumanEval**, older models: GPT-4 scored 58.2% in Bash against 84.1% in Python; GPT-3.5-Turbo 42.4% against 76.2% (DeepSeek-Coder paper, Table 3).
- **Low-resource languages**: on a harder McEval, four models scored about 59–89% on high-resource languages, 27–84% on low-resource and 0–1% on no-resource (arXiv 2606.16827, Jun 2026). No benchmark found tests Zig.
- **Terminal-Bench 2.0** shows agents drive a shell well: GPT-5.5 with NexAU-AHE at 84.7% (Apr 2026); GPT 5.5 on the shared Terminus 2 harness at 73.20% (Jun 2026). It says nothing about writing maintainable scripts.

## Compile errors and fix loops

**Rust fails to compile most often.** "Unreliable in Practice?" (arXiv 2608.00661, 1 Aug 2026) studied seven small or older models: Qwen2.5 14B, Qwen2.5-Coder 7B and 14B, DeepSeek-Coder-v2, GPT-4.1-mini, Gemini-2.0-Flash and gpt-oss-120b. Raw counts of compile-failing samples, baseline and chain-of-thought runs combined: Rust 23,416, C 12,304, C++ 9,953, Java 6,996, of 52,669 in total. These are counts, not rates. The top Rust compile errors were wrong parameter types 43.4%, missing imports 20.5%, ownership or lifetime 16.7% and trait bounds 6.1%. Missing imports were 56.6% of C++ compile errors. The top Rust runtime error was numeric overflow, 44.0%.

**Compiler feedback fixes most of these errors.** Three papers on different tasks give a combined range of 74–98%; it is not one measured range.

- RustAssistant (Microsoft, ICSE 2025, GPT-3.5 and GPT-4): peak accuracy of roughly 74% on real compile errors; `cargo fix` alone fixes under 10%.
- SafeTrans (arXiv 2505.10708): borrow-checker violations fixed at 74.2% on average; GPT-4o translation success rose from 54% to 80%.
- C2Rust-Bench (arXiv 2504.15144): qwen2.5-coder:32b reached compilable C-to-Rust code in 97.6% of cases with up to 20 fix attempts.

**Ownership errors invite bad fixes.** In C-to-Rust translation, 38.5% of first-pass failures were ownership or borrow errors, and models often escaped them with `unsafe` or raw pointers (AdaTrans, arXiv 2606.31706; unverified). CRUST-Bench reports o3 passing 19% of tasks first try and 48% after repair (unverified, snippet).

**Other languages.** Go builds in one translation study often failed on unused imports and variables (arXiv 2605.02195; unverified). Long C++ template and CMake link errors are said to cost agents many retries, but no study measures it (unverified).

## What types and compilers catch

Types catch a cheap, real slice of bugs; tests must catch the rest.

- In 400 human-written JavaScript bugs, TypeScript 2.0 or Flow 0.30 would each have caught 15% (95% CI 11.5–18.5%) (Gao, Bird and Barr, ICSE 2017).
- In 400 defects from 210 Python projects, mypy could have prevented 15% of corrective defects, 11% of all defects (Khan et al., IEEE TSE 2021).
- In LLM-written TypeScript from 2B–34B open models, 94% of compile errors were failed type checks and 6% syntax errors. Type-constrained decoding cut compile errors by more than half, 75.3% on HumanEval and 52.1% on MBPP, and raised functional correctness by a relative 3.5–5.5% (Mündler et al., PLDI 2025). The often-quoted "94% of LLM errors are type errors" is this TypeScript figure.
- Python type hints alone did not change the semantic correctness of LLM code in one dissertation (unverified, snippet).
- A mypy generate-check-repair loop got GPT-4o-mini annotations past mypy on 65.9% of 6,000 snippets (arXiv 2508.00422).

## Code that runs but is wrong

Failures shift with the language. In Rust repository translation, 92.3% of failures were compile errors, 0% runtime errors and 7.7% wrong results (RustRepoTrans, arXiv 2411.13990). Other benchmarks show 58.3–83.3% compile errors, so 17–42% of their failures got past the compiler. That 17–42% includes runtime crashes as well as wrong answers.

Python and JavaScript failures are mostly wrong answers with no compile failure. A TOSEM study of AI coding tools found Java had the highest bug rate, 15.71% (unverified, snippet). TrickCatcher (ACL 2025) built 151 Python tasks where LLM programs pass the base tests and fail extra ones.

AI-written C++ trips sanitizers about twice as often. "The Illusion of Safety" (arXiv 2607.00107, v3 Aug 2026) compared 8,918 programs on 851 tasks from Gemma 3 27B, Llama 3.3 70B and Qwen 2.5 Coder 32B with human code. After controlling for length and test pass rate, AI code was "roughly twice as likely" to trigger a confirmed ASan or UBSan violation. cppcheck and clang-tidy rated both as equally safe. These are open models smaller than the owner's agents.

Shell scripts usually work but carry hazards. On BashCoder-R1's 179 multi-line tasks (ISSTA 2026), Claude Sonnet 4.5 passed 91.06% of functional tests, 97.77% of syntax checks and 58.66% of robust checks, with a robustness-warning rate of 40.00%. The paper names unquoted expansion, `read` without `-r`, unchecked exit codes and unsafe temp files. ShellCheck cannot catch wrong assumptions about state; Claude Code issues #75859 (Jul 2026) and #88462 (Aug 2026) record agent scripts deleting the real home directory that way.

No study gives a clean "compiles but fails tests" rate for every candidate language.

## API churn after training cutoff

Agents get post-cutoff APIs wrong in every language measured, and current docs help.

- RustEvo² (arXiv 2503.16922, Mar 2025, 588 API changes: 380 std, 208 from 15 crates): 56.1% on APIs from before the cutoff against 32.5% after; 38.0% on behaviour changes; retrieval added 13.5 points. The version range 1.71–1.84 is unverified.
- GitChameleon 2.0 (arXiv 2507.12367, Jul 2025, 328 Python problems): enterprise models reached 48–51%. With retrieval, up to 59%; self-debugging added about 10–20 points; Claude Code with 3.7 Sonnet scored 48.8% (unverified beyond the abstract).
- VersiCode (300 Python libraries) and LibEvolutionEval (Amazon, NAACL 2025): models degrade on newer versions, and version docs help without fixing it.
- Vercel (27 Jan 2026) tested Next.js 16 APIs not in training data. The agent passed 53% with no docs, 53% with a docs skill, 79% when told to use the skill and 100% with an 8 KB docs index in AGENTS.md. The skill was never invoked in 56% of cases. The post names no model or agent.
- Agents invent Rust crates: 22.23% of crate references, 10,779 of 48,494, named crates that do not exist. Claude 4 Opus was worst at 26.90% and Gemini 2.5 Pro best at 16.18% (arXiv 2606.08444).
- Recent breaking changes: TypeScript 7 made `strict` the default (Jul 2026), Zig 0.17.1 shipped 2 Nov 2026, zbus 6 removed its blocking API, and Typer 0.29 removed `click_type`.
- No version-churn benchmark exists for Go, TypeScript/npm, Kotlin, Swift or Zig. Low Go churn is practitioner opinion, not measured.

## Build and test speed in the loop

No controlled study compares languages on build and test speed in an agent loop. What exists:

- Rust: a full fmt, clippy and 44-test gate took 34 s on a small crate (Jul 2026). `cargo check` ran under 1 s in one setup. rustc peaked at about 1.6 GB and clippy-driver at about 1.8 GB in an agent loop. Parallel agents on Rust spend more time waiting on builds than editing.
- Python: no compile step. Astral reports ty checking home-assistant in 2.19 s against mypy's 45.66 s (vendor numbers).
- TypeScript: tsc 7 checks a large repo in seconds, and `bun check` arrived in Bun 1.4.3 (vendor).
- Java: long test output used up the retry context in one Aider run; Java got 0 retry recoveries.
- Owner measurements: a full basedpyright run on omarchy-auth-prompts took 10.6 s; a warm no-op `cargo check` on globe-civ took 0.05 s. tsc and cold Rust builds were not timed.
- Fast Go compiles and slow C++ builds are common knowledge with no measurement found (unverified).

## Training-data volume

Volume predicts small-model and one-shot results, but not frontier repository results. The Stack v2 dedup column (arXiv 2402.19173, Feb 2024), GB / million files: JavaScript 1,115.42 / 108.87; Java 548.00 / 154.28; C++ 353.89 / 43.18; C# 239.89 / 51.23; Python 233.29 / 56.93; C 202.05 / 20.78; TypeScript 61.01 / 23.85; Go 54.60 / 9.30; Swift 23.76 / 7.23; Shell 19.82 / 10.68; Rust 15.60 / 2.22. Kotlin and Zig are not in Table 1. Rust has the least data and still leads two repository benchmarks. Human shell data is noisy: 80.9% of GitHub Bash scripts have ShellCheck warnings or worse ("Bash in the Wild", TOSEM 2022). Frontier labs' real training mixes are not public.

## What the owner's repos show

The owner's repos show no language that agents handled worse; this is weak evidence. Measured 2026-11-24, "fix share" is the share of non-merge commits touching a language whose subject says fix, bug, hotfix, revert, regression or broken.

| Repo | Python | TypeScript | Rust | C++ | Shell |
|---|---|---|---|---|---|
| book-workbench | 15% | 19% | | | |
| omarchy-auth-prompts | 23% | | | 24% | 9% |
| ggengine | | 26% | 25% | | |
| globe-civ | | 9% | 12% | | |
| ocr-labeler-spa (pdomain) | 37% | 34% | | | 38% |
| prep-for-pgdp (pdomain) | 32% | 25% | | | 18% |

Within each repo the languages sit within about 15 points, and which language is higher changes from repo to repo. Pooled, Python is 33% of 5,553 commits, TypeScript 27% of 1,922, C++ 24% of 480, shell 19% of 475 and Rust 14% of 250. The pooled order follows which repos each language lives in and their commit style; pdomain uses `fix:` prefixes on 20–26% of subjects.

**Size and duplication went wrong in every language.** Agents built an 11,043-line Python MCP server file in series-engine with 304 commits, a 1,134-line React component body at cyclomatic complexity 161 and a 2,976-line TypeScript HUD. They also built a 9,245-line C++ test suite, a C++ broker function at cyclomatic complexity 87, and a 4,000-plus-line Rust `world.rs` before it was split into twenty modules. Agents rewrote the same helpers per repo: about 64 atomic-write and 67 file-hash definitions across 15 to 18 repos. C++ had the highest duplication, 14.14% in omarchy-auth-prompts.

**Rust problems were gates and logic, not the borrow checker.** A review of globe-civ on 2026-09-05 found the claimed pedantic clippy gate had never been wired up; turning it on gave 531 warnings, cleared to 23. The compiler and clippy passed five game-rule bugs. No handoff records an agent stuck in a borrow-checker loop. The Rust sample is only about 50,000 lines and 250 commits over weeks.

**C++ was usable under a gate.** Agents wrote about 109,000 lines of C++ code in a month under a format, build, lint and test gate, with a fix share matching the repo's Python. The sampled fixes were protocol and state-machine errors. One of three quickshell upstream fixes is a use-after-free, a bug class Python, TypeScript and safe Rust cannot produce.

The confounds are large: one owner, near-total agent authorship, unmarked commits, each language tied to its project, mixed commit conventions, keywords that measure intent rather than defects, and a span from 2025-03 to 2026-11 across several model generations. The growth tools also cannot see QML or Bash functions and inflate JSX complexity.

## What this means when choosing

1. Do not pick a language for agent skill alone. Among Rust, Java, Python, TypeScript and C/C++, current frontier agents differ by a few points to about 15 on task sets of 42–50, which is too little to outweigh libraries and the owner's existing code.
2. Prefer a typed, compiled language with a fast checker when wrong results are costly. It moves failures to compile time, where a feedback loop fixes most of them. Keep tests in the gate: types catch about 15% of real defects, and compilers passed the owner's game-rule bugs.
3. Treat Go's repository scores as a caution, not a ban. Its low scores are consistent but unexplained, and its fast tests and low churn may still pay off for small services.
4. Give agents current docs for any library or framework released after their cutoff. A docs index in AGENTS.md beat a skill in Vercel's test, and pinning versions avoids churn.
5. Add ASan and UBSan builds to every C or C++ gate; static analysis missed the gap in AI code.
6. In Rust, forbid new `unsafe`, review `.clone()` and `Rc<RefCell>` workarounds, and check that the clippy gate is actually configured.
7. Check every new dependency name exists before it lands, against crates.io, PyPI or npm.
8. Add size, duplication and import-graph checks in every language. They target the failure seen in all of the owner's repos. For shell, require ShellCheck, `"${var:?}"` on paths passed to `rm`, and a hook that reads script contents before running them.

## Missing evidence

- A study that holds the task fixed and varies only the language for frontier agents.
- Controlled per-language build and test speed in agent loops.
- "Compiles but fails tests" rates across all candidate languages.
- Version-churn benchmarks outside Python and Rust.
- Repository-level numbers for Swift, Zig and POSIX sh.
- Maintenance over time, not one-shot fixes, in any language.

## Not verified

- Kotlin and Zig sizes in The Stack v2.
- The current Multi-SWE-bench leaderboard's per-language leaders.
- Per-language results in an enterprise Python and TypeScript study (arXiv 2607.13080): fix-commit rate 48.4% Python against 41.7% TypeScript under Opus, not significant, from a snippet only.
- Aider polyglot per-language numbers, which come from third-party runs.
- The GitChameleon 2.0 venue and the RustEvo² version range.
- Model names in 2026 sources, such as GPT 5.5 and Opus 4.7, are as the sources give them.

## Sources

All read or checked 2026-11-24.

- Claw-SWE-Bench, v2 Sep 2026: https://arxiv.org/html/2606.12344
- SWE-bench Multilingual: https://www.swebench.com/multilingual.html
- Multi-SWE-bench, Apr 2025: https://arxiv.org/html/2504.02605v1 ; https://benchmarklist.com/benchmarks/multi_swe_bench/
- SWE-PolyBench, Apr 2025: https://arxiv.org/pdf/2504.08703
- SWE-Bench++, Dec 2025: https://arxiv.org/pdf/2512.17419 ; SWE-Bench Pro: https://arxiv.org/pdf/2509.16941
- SWE-Sharp-Bench, Nov 2025: https://arxiv.org/abs/2511.02352
- Kotlin Benchmark, Jul and Nov 2026: https://blog.jetbrains.com/kotlin/2026/07/introducing-the-kotlin-benchmark-evaluate-ai-coding-agents-on-real-world-kotlin-tasks/ ; https://blog.jetbrains.com/kotlin/2026/11/kotlin-benchmark-2-0-how-ai-coding-agents-handle-harder-tasks-and-closed-source-code/
- Longtail-SWE, Nov 2026: https://arxiv.org/abs/2611.10304
- AutoCodeBench, Aug 2025: https://arxiv.org/html/2508.09101
- Multi-LCB, Jun 2026: https://arxiv.org/html/2606.20517
- Low-resource languages, Jun 2026: https://arxiv.org/html/2606.16827v1
- Aider polyglot third-party run: https://github.com/itayinbarr/little-coder/blob/main/docs/benchmark-qwen3.6-35b-a3b.md
- DeepSeek-Coder, Table 3: https://arxiv.org/html/2401.14196
- Terminal-Bench 2.0: https://www.tbench.ai/leaderboard/terminal-bench/2.0 ; https://www.vals.ai/benchmarks/terminal-bench-2
- Errors in LLM code, Aug 2026: https://arxiv.org/html/2608.00661
- RustAssistant, ICSE 2025: https://www.microsoft.com/en-us/research/publication/rustassistant-using-llms-to-fix-compilation-errors-in-rust-code/
- SafeTrans: https://arxiv.org/html/2505.10708v2 ; C2Rust-Bench: https://arxiv.org/pdf/2504.15144
- AdaTrans: https://arxiv.org/html/2606.31706v1 ; CRUST-Bench: https://www.cs.utexas.edu/~isil/crust-bench.pdf
- Translation study: https://arxiv.org/html/2605.02195v2 ; RustRepoTrans: https://arxiv.org/pdf/2411.13990
- Gao et al., ICSE 2017: https://github.com/amilajack/reading/blob/master/JavaScript/To%20Type%20or%20Not%20to%20Type%20-%20Quantifying%20Detectable%20Bugs%20in%20JavaScript.pdf
- Khan et al., TSE 2021: https://rebels.cs.uwaterloo.ca/papers/tse2021_khan.pdf
- Type-constrained decoding, PLDI 2025: https://arxiv.org/pdf/2504.09246
- Type hints dissertation: https://digitalcommons.unl.edu/cgi/viewcontent.cgi?article=1284&context=computerscidiss
- mypy repair loop: https://arxiv.org/abs/2508.00422 ; enterprise agents, Jul 2026: https://arxiv.org/abs/2607.13080
- TOSEM AI coding tools study: https://dl.acm.org/doi/10.1145/3800582 ; TrickCatcher: https://aclanthology.org/2025.acl-long.20.pdf
- The Illusion of Safety, Aug 2026: https://arxiv.org/abs/2607.00107
- BashCoder-R1, 2026: https://arxiv.org/html/2606.27733 ; Bash in the Wild: https://dl.acm.org/doi/10.1145/3517193
- Claude Code issues: https://github.com/anthropics/claude-code/issues/75859 ; https://github.com/anthropics/claude-code/issues/88462
- RustEvo², Mar 2025: https://arxiv.org/abs/2503.16922 ; GitChameleon 2.0: https://arxiv.org/abs/2507.12367
- VersiCode: https://arxiv.org/pdf/2406.07411 ; LibEvolutionEval: https://aclanthology.org/2025.naacl-long.348/
- Vercel, 27 Jan 2026: https://vercel.com/blog/agents-md-outperforms-skills-in-our-agent-evals
- Crate hallucination, Aug 2026: https://arxiv.org/html/2606.08444v2
- TypeScript 7: https://devblogs.microsoft.com/typescript/announcing-typescript-7-0/ ; Bun 1.4.3: https://bun.com/blog/bun-v1.4.3
- ty: https://astral.sh/blog/ty ; Zig: https://ziglang.org/download/index.json
- Rust build speed: https://www.lotharschulz.info/2026/07/23/editor-loop-fast-feedback-for-ai-coding-agents-with-hooks/ ; https://teamcadence.ai/presentations/agents-lie-2026-06/ ; https://github.com/5omeOtherGuy/iris-agent/issues/591 ; https://tamedtornado.com/guides/rust-builds-ai-coding-agents ; https://tuist.dev/blog/2026/11/13/rust-support
- Practitioner opinion on Go: https://lucumr.pocoo.org/2025/6/12/agentic-coding/
- The Stack v2, Feb 2024: https://arxiv.org/html/2402.19173v1
- Owner repos: read-only git measurements of book-workbench, omarchy-auth-prompts, ggengine, globe-civ, pdomain, series-engine and quickshell on 2026-11-24.
