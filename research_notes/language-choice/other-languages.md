# Other languages: data, scripting, web, functional and newer systems languages

Researched on 2026-11-24 by parallel research agents; versions checked against package registries and official sites that day.

**None of these languages should be a default for a new component. Each one wins only a narrow job.** Lua is right wherever a host program embeds it: Hyprland config, Yazi and Neovim plugins, Pandoc filters and mlua hooks in Rust. SQL run by DuckDB, with a thin Python wrapper, is the best way to write corpus statistics. R earns a script or Quarto document for statistical models where lme4 or brms are strong and often first, such as mixed or Bayesian models, and a Python port would be a research project. Elixir with Phoenix LiveView and Oban is a watch item for an always-on local dashboard or job runner, not yet a pick: it needs a local gate, a measured reason and a tried packaging path first. Julia fits only ODE solvers and custom numeric loops that NumPy cannot express. Perl, AWK and sed stay inside one-line pipeline steps, and plain JavaScript stays in browser code with no build step. Odin is the only newer systems language worth watching, for game tools, and only after its first stable release.

Everything else is ruled out for new work: Rails and Laravel, Erlang, Gleam, Haskell, OCaml, Mojo, Fortran, Nim, Crystal, D, V, Hare, Jai, Carbon, cppfront and Safe C++, and Swift outside Apple. Rails and Laravel do not beat FastAPI plus React for agents, because no benchmark compares frameworks and both cut the app off from the owner's Python libraries. Strong static types did not measurably help models in the one study of typed functional languages: GPT-5 wrote worse Haskell and OCaml than Java.

This note widens [why-and-when-each-language.md](why-and-when-each-language.md), which ruled several of these out in one line, and leaves benchmark detail for mainstream languages to [agent-difficulty.md](agent-difficulty.md). Java, Kotlin, Scala, Clojure, C# and F# are in [jvm-and-dotnet-languages.md](jvm-and-dotnet-languages.md).

## Verdict, agent evidence and version for each language

| Language | Narrow job it wins | Verdict | Agent evidence | Version, date |
|---|---|---|---|---|
| SQL in DuckDB | Corpus statistics, aggregates, catalog checks over Parquet | Use, with a thin Python wrapper | No per-language split found; SQL is old and stable | DuckDB 2.0.1, 2026-11-20 |
| R | Mixed models, Bayesian models, statistical figures | Analysis scripts and reports only | Weaker than Python in every study; Opus 4.5 scored 70.1% overall on Posit's set of difficult R problems | R 4.6.2, 2026-10-29 |
| Julia | ODE and SDE simulation, loops NumPy cannot vectorise | Batch jobs only, called from Python | Best 93.8, GPT 6.1 Sol, on 27 Longtail-SWE tasks (unverified) | 1.13.4, 2026-11-13 |
| Mojo | GPU kernels for Modular's MAX | Ruled out in 2026 | No benchmark; vendor warns models write obsolete syntax | 1.2.0, 2026-10-22 |
| Fortran | Already used through LAPACK and BLAS | Never write new code | Not checked | LAPACK 3.12.1, 2025-01-08 |
| Lua | Any host that embeds it | Use where the host dictates; never standalone | Mid-pack on MultiPL-E; 89.7 for three configurations on 13 Longtail-SWE repository tasks | 5.5.1; Hyprland Lua config since 0.55 |
| Perl | Regex one-liners in pipelines | One-liners and existing code only | Opus 4 reasoning 44.5 on AutoCodeBench's machine-translated problems | 5.44.0, 2026-07-15 |
| AWK and sed | One-screen, line-by-line text steps | Keep for small steps | Not measured | gawk 5.4.1 |
| Plain JavaScript | Userscripts and browser code with no bundler | Only there, with `// @ts-check` | Shares TypeScript's evidence | Node 26.12.0 runs `.ts` directly |
| Ruby on Rails | An existing Rails project | Ruled out for new work | Opus 4 reasoning 61.0 on AutoCodeBench; Agents on Rails scoreboard reports 92% for the top model | Rails 8.1.4.1, 2026-11-04 |
| PHP with Laravel | `standardebooks-web` and other existing PHP sites | Ruled out for new work | 48.8% on SWE-bench Multilingual with Claude 3.7 Sonnet; 28.1 on AutoCodeBench | Laravel 13.43.0, 2026-11-17 |
| Elixir | Always-on LiveView dashboard or Oban job runner | Watch item: needs a gate, a measured reason and packaging first | Tops AutoCodeBench at about 80, on unchecked translated problems | 1.20.5, 2026-10-29 |
| Erlang | Patching an Erlang library | Ruled out | 100.0 for Opus 5.5 and GPT 6.1 Sol on 12 Longtail-SWE tasks (unverified) | OTP 29.1.2 |
| Gleam | A typed BEAM service | Ruled out for now | At most 1.1% for every model on McEval-Hard | 1.19.2, 2026-10-12 |
| Haskell | A new Pandoc reader or writer | Ruled out because nothing here needs it; write Pandoc filters in Lua | GPT-5 42.3% on FPEval small tasks; 92.9 for Opus 5.5 and 95.2 for GPT 6.1 Sol on 14 Longtail-SWE repository tasks | GHC 9.14.1 LTS, 2025-12-19 |
| OCaml | A parser or analyser needing OCaml libraries | Ruled out; Rust covers it | GPT-5 52.2% on FPEval | 5.5.2, 2026-10-23 |
| Odin | Standalone game tools and graphics experiments | Watch; recheck after its first stable release | No benchmark | dev-2026-11a, 2026-11-03 |
| Nim | A small fast tool where Python is slow and Rust heavy | Ruled out | Not in MultiPL-E | 2.4.2, 2026-11-13 |
| Crystal | Network services in Ruby syntax | Ruled out; Go covers it | No benchmark | 1.22.3, 2026-11-13 |
| D | Nothing Rust or C++ lacks | Ruled out | MultiPL-E low-resource language, open models only | DMD 2.114.0, 2026-10-31 |
| V | Nothing | Ruled out | Thin | 0.5.2, 2026-07-12 |
| Hare | Nothing | Ruled out | Very thin | 0.26.0.1 |
| Jai | Nothing; not downloadable | Ruled out | None public | 0.2.026 closed beta, 2026-02-21 |
| Carbon | Nothing yet | Ruled out | None useful | Nightly 0.0.0 builds only |
| cppfront and Safe C++ | Nothing | Ruled out | Very thin | cppfront v0.8.1; Safe C++ abandoned |
| Swift outside Apple | Nothing Rust lacks | Ruled out | Opus 5.5 69.2 on Longtail-SWE, its second-weakest language | 6.4.3, 2026-11-20 |
| C++ and Rust interop | Mixing the two in one program | Use cxx or Zngur | Not measured | Crubit has no releases |

## Data and science: SQL with DuckDB, R, Julia, Mojo, Fortran

Stay in Python for almost every numeric and data component, and reach for SQL in DuckDB before reaching for a new language. Nothing in this group is installed on omarchy-main, because `julia`, `R`, `quarto`, the `duckdb` CLI, `mojo` and `gfortran` were all missing from PATH. Arch [extra] has julia 1.13.2 and r 4.6.1, one or two patch releases behind upstream.

### SQL with DuckDB: the first choice for corpus statistics

DuckDB 2.0.0 is a long-term-support release from 2026-10-21, supported until at least October 2027. 2.0.1 followed on 2026-11-20 and is on PyPI for Python 3.11 or later and on CRAN. The CRAN package is MIT; the core's license under 2.0 was not checked (unverified).

- **Good at.** Joins, group-bys, windows and aggregates over tables or Parquet: word and sentence counts per book, per-author distributions, corpus-wide percentiles, deduplication and catalog checks. It runs inside Python with no second runtime.
- **What 2.0 adds.** Asynchronous I/O for Parquet, CSV and native files, a VARIANT type for semi-structured data, triggers, data-modifying CTEs, `NEAREST` joins, a PEG parser by default, and a server mode through the Quack protocol with `-serve` and `-connect`.
- **An agent mode.** The CLI detects coding agents, prints compact Markdown tables, flags truncated output, stops runaway queries and reports errors as JSON. On TPC-H it cut the output a model had to read by 59%.
- **Costs.** Files written by 2.0 cannot be read by older versions. MERGE and `UPDATE ... FROM` changes were reverted in 2.0.1 after a slowdown. Single-arrow lambdas such as `x -> x + 1` are off by default in favour of `lambda x: x + 1` and go away in 2.1. Agents trained before late 2026 write the old forms, so pin the version and keep the migration notes in the repo.
- **How to structure it.** SQL files hold the logic. A small Python CLI passes parameters and writes results. pytest compares query output against small fixture tables.
- **Polars SQL** is the alternative for queries over frames already in Polars. polars 2.1.0, from 2026-10-25, runs SQL through `SQLContext` and follows PostgreSQL syntax where it can, but has no UPDATE or ANALYZE.
- **dbt** manages many SQL models for a warehouse team. For one person's corpus database it adds a project format and a CLI without a matching gain. This is opinion; its version, license and owner were not checked.
- **Agents.** SQL is old and stable, so agents write it well. This is opinion: DA-Code mixes Python, SQL and Bash tasks but reports no per-language split.
- **Verdict.** Use it for any component whose work is set-based. Stay in Python when a step tokenises text, calls an OCR or ML library, or parses per sentence.

### R: statistics Python lacks

R 4.6.0 came out 2026-04-24; 4.6.2 "Diversified Portfolio" is current, from 2026-10-29. It adds `%notin%` and defaults to C++20. CRAN lists 25,832 packages.

- **Good at.** Statistical depth: lme4 2.1-0, GPL-2 or later, 2026-10-23, for mixed models, and brms 2.23.0, GPL-2, 2025-09-09, for Bayesian regression. Survival models, psychometrics and new methods often appear in R first (opinion, widely held).
- **Text statistics.** quanteda 4.5.1, GPL-3, 2026-10-21, covers document-feature matrices, keyness, readability and lexical diversity, which overlaps the owner's prose metrics.
- **Figures and apps.** ggplot2 4.0.4, MIT, 2026-11-14, is still the reference grammar of graphics. Shiny 1.15.0, MIT, 2026-11-20, builds small data apps.
- **Data.** dplyr 1.2.1, MIT; data.table 1.18.6.1, MPL-2.0; arrow 26.0.1.1, Apache-2.0; duckdb 2.0.1, MIT, 2026-11-23.
- **Costs.** Base R loops are slow (unverified figures). There is no single binary and no lockfile as strong as `uv.lock`; renv fills part of that gap (unverified for current renv). Arch builds packages from source unless a binary repo is set up (unverified). Many core statistics packages are GPL, which matters only for shipped tools.
- **Bridges.** rpy2 3.6.9, GPL-2.0 or later, 2026-10-11, calls R from Python. Its PyPI classifiers stop at Python 3.13, so test it on newer Python first.
- **Quarto does not need R.** Quarto 1.11.9, from 2026-10-30, is the latest stable; 1.12.3 is a pre-release. It runs Python or Julia cells through Jupyter. Posit says Quarto 2 is a Rust rewrite, due no earlier than late 2026.
- **Agents.** Every study found agents weaker in R than Python. arXiv 2410.07793 found lower pass@k in R across all models it tested. On Posit's `are` set of difficult R coding problems, graded by Claude 3.7 Sonnet and published 2025-12-11, the overall scores were Claude Opus 4.5 70.1%, Claude Sonnet 4.5 and GPT-5 66.7%, Gemini 3 64.4% and GPT-5.1 48.3%. Posit's vitals 0.4.0, from 2026-09-03, adds `claude_code()` and `codex()` helpers to rerun such evals.
- **Verdict.** Use R as an analysis script or Quarto document that reads Parquet or DuckDB files written by the Python pipeline, when a question needs a model only R has. Never use it for a pipeline step, tool or service.

### Julia: ODE solvers and custom numeric loops

Julia 1.13.0 came out 2026-09-10 and 1.13.4 on 2026-11-13. 1.14.0-beta1 came out 2026-11-10, and 1.10 remains the long-term-support line. The core and most packages are MIT.

- **Good at.** Hand-written loops compile for their argument types and run close to C speed (unverified as a general figure), so a kernel NumPy cannot vectorise stays in one language.
- **Key libraries.** DifferentialEquations.jl 8.1.1 is the strongest ODE, SDE and DAE suite in any language (opinion, widely held). Lux.jl 1.32.2 and Flux.jl 0.16.15 cover scientific ML. Makie.jl 0.24.17 does GPU-backed plots. CUDA.jl 6.5.1 supports CUDA 13.4 Update 2; its notes do not name Blackwell, so the RTX 5070 Ti is untested (unverified). juliacall 0.9.37, from 2026-10-19, calls Julia from Python. All are MIT.
- **Latency is better but not gone.** 1.13 cut package precompilation by about 30% against 1.12. Bare start-up fell from 69.1 ms to 56.7 ms. `Pkg.add("Plots")` with a cleared cache fell from 1.26 s to 0.75 s. The first call of a heavy package still compiles, so a CLI run once per file is a poor fit.
- **Small binaries are still experimental.** `juliac` with `--trim=safe` gave a 1.1–1.7 MB hello world on 1.12, but users reported about 91–92 MB of libraries beside it, and one reported 313 MB. LWN wrote in November 2025 that "most public packages don't work" trimmed.
- **Costs.** A second runtime and package manager next to uv. Type-unstable code runs slowly with no error. A 2024 arXiv review, 2410.10908, blames slow adoption on weak debugging, thin industry use and interop gaps. For vectorised array work NumPy, polars and PyTorch already run native code, so claims of 10–1,000x speedups compare Julia with plain Python loops.
- **Agents.** A 2025 replication, arXiv 2501.19085, found pass@1 for Julia and Lua between 19.2% and 61.4% across six models, against 7–33.1% for R and Racket. The community Julia-LLM-Leaderboard stops at mid-2024 models: Claude 3.5 Sonnet 85.8 of 100, GPT-4o 76.6. Longtail-SWE, from November 2026, has 27 Julia tasks, its largest language set; the best score was 93.8, by GPT 6.1 Sol (unverified).
- **Verdict.** Use it for a long-running batch job that needs ODE solvers or automatic differentiation NumPy, SciPy and PyTorch lack, called from Python through juliacall. For a hot loop, prefer a Rust extension, which already has a gate here.

### Mojo: not ready in 2026

Mojo 1.0.0 came out 2026-08-11 and 1.2.0 on 2026-10-22. On 2026-08-18 Modular released the compiler and all tooling under Apache-2.0 with LLVM exceptions. The announcement covers the language toolchain only. Qualcomm completed its purchase of Modular on 2026-07-29.

- **Good at.** GPU kernels for Modular's MAX platform, and calling Python from Mojo. 1.0 made `PythonObject` operators about 12x faster.
- **Costs.** Calling Mojo from Python, which this owner would need, is still "in early development" in the docs. Only a few standard-library types are marked stable. 1.0 itself renamed `InlineArray` to `Array` and merged `Pointer` into `UnsafePointer`. One analysis says the first minor release after 1.0 deleted three keywords and two syntax forms (unverified). Windows needs WSL.
- **License detail.** The PyPI license field for `mojo` is empty. The research draft saw the `modular` and `max` wheels published under a MAX platform license rather than Apache (unverified); the open-source announcement gives no basis for applying Apache-2.0 to them.
- **Agents.** Modular's own `mojo-syntax` agent skill warns "Pretrained models generate obsolete syntax" and tells agents to build every change. No agent benchmark for Mojo was found.
- **Verdict.** Ruled out in 2026. PyTorch, Triton and Rust cover its jobs here. Recheck in 2027 if calling Mojo from Python becomes stable.

### Fortran: a library source only

LAPACK 3.12.1, from 2025-01-08 under the modified BSD license, and reference BLAS are Fortran. NumPy, SciPy, Julia and R call them through OpenBLAS or a vendor library, so the owner already uses Fortran. Write Fortran only to patch an existing scientific code, and call it from Python through f2py (unverified for current f2py). No new component should be Fortran.

## Embedded scripting and text tools: Lua, Perl, AWK and sed, plain JavaScript

These languages win only inside something else: a host program, a shell pipeline or a browser page. Arch has lua 5.5.1, luajit, perl 5.44.0, gawk 5.4.1 and nodejs 26.12.0, all installed.

### Lua: wherever a host embeds it

PUC Lua 5.5.1 is current; 5.5 came out 2025-12-22. LuaJIT uses rolling releases from git on the v2.1 branch and implements Lua 5.1 with extensions (unverified), so code for 5.5 and for LuaJIT can differ.

- **Hyprland.** Since 0.55, the wiki says "hyprlang is deprecated in favor of lua". The latest Hyprland release is v0.57.2 and Arch has 0.56.2. The owner's `~/.config/hypr/` already holds `hyprland.lua`, `bindings.lua` and `autostart.lua`.
- **Yazi, Neovim and kitty.** The image-browser repo holds hundreds of Lua files, mostly Yazi plugins over a Rust core.
- **Pandoc filters.** Pandoc bundles a Lua 5.4 interpreter, so a Lua filter needs nothing installed. Converting the pandoc manual took 1.01 s plain, 1.03 s with a Lua filter, 1.36 s with a compiled Haskell filter and 1.40 s with a Python JSON filter. Pandoc also takes custom readers and writers in Lua. pandoc 3.14 is on Hackage, from 2026-11-12, GPL-2.0 or later; Arch has pandoc-cli 3.11, and it is not installed here.
- **Rust hosts.** The mlua crate embeds Lua 5.5, LuaJIT or Luau, as the main note already says.
- **LÖVE** 11.5, zlib license, is in Arch. Use it only for a throwaway 2D game prototype, since the owner has a Rust engine. Whether LÖVE 12.0 has shipped was not checked.
- **Costs.** A tiny standard library with no JSON, path handling or Unicode-aware strings. Thin LuaRocks. Weak type checking: Teal's last stable release is 0.24.8, about a year old.
- **Agents.** On MultiPL-E with 2024 base models, Lua scored 38.5 for StarCoder2-15B, 36.4 for CodeLlama-34B and 38.2 for Granite-34B. The original MultiPL-E paper ranked Lua ninth for Codex although Lua had only 0.2% of GitHub activity. Lua is not in AutoCodeBench. It is in Longtail-SWE: on its 13 Lua repository tasks, three configurations, Opus 5.5, GPT 6.1 and GPT 5.6, scored 89.7.
- **Verdict.** Use Lua when the host program dictates it. Use Python or Rust for a standalone tool.

### Perl: one-liners only

Perl 5.44.0 came out 2026-07-15 with experimental named parameters such as `sub f ($name, :$email)` and Unicode 17. It gets security fixes until 2029-07-15 and is in Arch [core].

- **Good at.** Regex one-liners: `perl -pe`, `-0777` for whole-file matches, `-CSD` for UTF-8, and lookbehind and non-greedy matches that sed lacks.
- **Costs.** No gate as strong as ruff with basedpyright, few new CPAN projects, and Python already has better EPUB, PDF and Unicode libraries.
- **Agents.** Opus 4 in reasoning mode scored 44.5 on AutoCodeBench's Perl and 43.0 without reasoning. Those problems were machine-translated from Python and not hand-checked. The original MultiPL-E paper found that removing argument names cut Perl pass@1 by 8%.
- **Verdict.** One-liners inside shell pipelines and existing Perl only.

### AWK and sed: one-screen text steps

- **AWK** fits column work on line-oriented text: sum a field, filter rows, re-split on a separator. Keep it under about one screen. gawk added a `--csv` mode in 5.3 (unverified).
- **sed** fits one substitution or a line-range delete. `sed -i` differs between GNU and BSD.
- **Move to Python** when state spans records, input is JSON or quoted CSV, text needs Unicode normalization, or the script grows a second branch. Never edit EPUB or XHTML with regex tools; use a parser.

### Plain JavaScript: browser code with no build step

The case for JavaScript without TypeScript was "no build step", and that case has narrowed.

- **Node runs `.ts` files directly.** Type stripping has been on by default since Node 22.18 and 23.6, and stable since 24.12 and 25.2. It handles only erasable syntax: no enums, namespaces, parameter properties, decorators or `.tsx`. Node does not type-check, so run `tsc --noEmit` in the gate.
- **TypeScript 7 narrowed JSDoc checking.** TS 7.0, the Go port, went stable 2026-07-08. It dropped `@enum`, `@constructor`, Closure-style `function(string): void` and postfix `!`. One site found 19 of 750 examples broke. These come from secondary sources; the authoritative CHANGES.md was not opened (unverified).
- **Verdict.** Use plain JS with `// @ts-check` and `@typedef`, `@param {T}` and `@import` tags for userscripts, bookmarklets, browser code served with no bundler, and JS config files. Use TypeScript for everything else, including small Node scripts.

## Web frameworks: Ruby on Rails and PHP with Laravel

Neither beats FastAPI plus React for this owner's agents. Agent scores for Ruby and PHP sit close to Python and JavaScript, so agent skill does not decide the choice. Libraries and gates do, and the owner's book, OCR and ML libraries are Python. A Rails or Laravel app would need a Python service beside it, which recreates a two-language stack. For simple CRUD, FastAPI with server-rendered templates or HTMX covers the same ground in a language the owner already gates.

### Agent evidence for Ruby and PHP

| Benchmark | Python | JS / TS | Ruby | PHP | Perl | Bash |
|---|---|---|---|---|---|---|
| AutoCodeBench, Opus 4 reasoning, pass@1 | 40.3 | 38.6 / 47.2 | 61.0 | 28.1 | 44.5 | 51.6 |
| MultiPL-E, StarCoder2-15B, pass@1 | not in table | 38.5 / 43.9 | 36.4 | 31.9 | 36.6 | 18.7 |
| SWE-bench Multilingual, SWE-agent + Claude 3.7 Sonnet, resolved | not included | 34.9% | 43.2% | 48.8% | not included | not included |

- **AutoCodeBench** problems for Ruby, PHP, Perl and TypeScript were machine-translated from Python. Human annotators checked only Python, C++, Java, JS, Go and Shell, so PHP's 28.1 may reflect bad problems rather than the language. Without reasoning, Opus 4 scored 54.0 on Ruby and 26.6 on PHP.
- **SWE-bench Multilingual** used a $2.50 per-task cap. PHP was 21 of 43 tasks, Ruby 19 of 44 and JS/TS 15 of 43, so the gaps are within noise. The overall rate was 42.67% across 300 tasks in 9 languages.
- **Agents on Rails** is a Rails Foundation benchmark built by Evil Martians, with a hidden verification test per task and no LLM judge. The article text of 2026-08-24 gives only a range of 92% to 70% for the top group. The per-model scores come from the scoreboard image's description: claude-opus-5 92%, kimi-k3 and claude-fable-5 90%, gpt-5.6-sol 84%, grok-4.6 83%, Qwen 3.8-27B 48 of 63 or 76%, and Sonnet 5 44 of 63 or 70%. No other framework has a matching benchmark, so these scores cannot show that Rails beats FastAPI.
- **"Convention over configuration helps agents"** is an argument, not a measurement. DHH made it at Rails World 2026, and blog claims that Ruby uses about three times fewer tokens than TypeScript come from search snippets (unverified).

### Ruby on Rails

Ruby 4.0.10 and 3.4.13 shipped 2026-11-18; Arch has 3.4.10, so use mise for Ruby 4.0. Rails 8.1.4.1, MIT, shipped 2026-11-04.

- **Good at.** The whole app for one developer. Solid Queue, Solid Cache and Solid Cable run on the database without Redis. Kamal 2 deploys to a plain server. turbo-rails 2.0.23, MIT, gives interactive pages without a React app. YJIT was about 92% faster than the interpreter on Shopify's suite in 3.4.
- **Costs.** Types are opt-in and thin: Sorbet 0.6.13724, Apache-2.0, and RBS with Steep both work, but few gems ship signatures. Rails generates methods at run time, so grep cannot find them (opinion). More than 60 malicious gems were disclosed in August 2025, and Ruby Core took over RubyGems and Bundler on 2025-10-17 after a dispute. 6.4% of 2025 Stack Overflow survey respondents used Ruby.
- **Verdict.** Ruled out for new work. Use it only to contribute to an existing Rails or Jekyll project. Of the two frameworks Rails is the better one, for Hotwire, Kamal and the only framework benchmark.

### PHP with Laravel

PHP 8.5.12 and 8.4.27 shipped 2026-10-21. Laravel 13 came out 2026-03-17 and needs PHP 8.3 or later; 13.43.0, MIT, is from 2026-11-17, with security fixes until 2028-03-17.

- **Good at.** Livewire 4.4.9 and Filament 5.12.0, both MIT and from 2026-11-21, give server-driven UI and admin panels. PHPStan 2.3.7, MIT, from 2026-11-19, has graded levels up to max, which comes closer to `tsc --strict` than anything Ruby has (opinion). Laravel Boost 2.10.4, MIT, is an MCP package that gives agents Laravel-specific context.
- **Costs.** The same Python-library gap as Ruby, plus Composer and PHP-FPM or FrankenPHP to run. php is not installed here. Facades and magic methods hide definitions from grep.
- **Verdict.** Use PHP only for `standardebooks-web`, the owner's one PHP codebase with about 555 PHP files, and add PHPStan there if upstream accepts it. Do not start new projects in PHP.

## Functional and BEAM: Elixir, Erlang, Gleam, Haskell, OCaml

Only Elixir is worth watching for a narrow place. The others add nothing this owner needs that Elixir, Rust or a Lua filter does not already give.

### Strong types do not measurably help agents

FPEval, arXiv 2601.02060 and EMNLP 2026 Findings, is the only study of models writing strongly typed functional code. It has 721 tasks and tested GPT-3.5, GPT-4o and GPT-5, but no Claude model. In its Table 1, GPT-5's pass@1 was Haskell 42.34%, OCaml 52.16%, Scala 58.36% and Java 61.14%. The paper's Section 3.1 text puts 52.16 under Scala by mistake, so cite the table.

The type checker caught errors but did not stop models making them. GPT-5's compile-error rate was 24.28% in Haskell, 13.7% in OCaml and 4.6% in Java. 88% of GPT-5's Haskell and 80% of its OCaml used imperative patterns, and only about 45% of its correct Haskell was clean, idiomatic code. Repair with compiler feedback raised pass counts in every language.

Other studies point the same way. A follow-up on FPEval, FPMoE, arXiv 2605.27849, found Haskell hardest and Scala easiest, which it puts down to Scala's larger share of training data. An OCaml course study, arXiv 2603.05646, found models strongest at fixing syntax and type errors in student OCaml. A 2026 re-run of type-constrained decoding, arXiv 2606.21619, found that generating freely and then type-checking beat constraining generation to the types.

The gap is closing for stronger models. On McEval-Hard, arXiv 2606.16827 from 15 June 2026, Table IV gives GPT-4o 77.67 on Python and 53.79 on Haskell, a 24-point gap. o3-mini scored 88.94 and 83.96, a 5-point gap. These gaps are computed from the table; the paper does not state them.

Repository tasks tell a different story from these small tasks. On Longtail-SWE Table 2, Haskell scored 92.9 for Opus 5.5 and 95.2 for GPT 6.1 Sol on 14 tasks, and Scala 87.0 for Opus 5.5. Both results can be real, since the tasks, models and test setup differ, but FPEval alone does not show models write Haskell badly. Rule these languages out because nothing here needs them, not on their scores.

No study measures a multi-turn agent across typed functional and untyped languages. For this owner, strong types pay off when they come with a well-known language, and Rust is that language.

### Elixir: a watch item for an always-on local dashboard

Elixir 1.20.5 came out 2026-10-29; Arch has 1.20.4 and erlang 29.1.1, neither installed. Since 1.20, from 2026-06-03, the compiler infers types for function definitions with no annotations, reports type violations certain to fail at run time, and narrows types from guards. User type signatures are not there yet.

- **Good at.** Phoenix LiveView renders on the server and pushes diffs over a WebSocket, so an interactive UI needs no JavaScript app or build. phoenix 1.8.17 and phoenix_live_view 1.2.15, both MIT, from 2026-11-20 and 2026-11-21. ecto 3.14.3, Apache-2.0. oban 2.24.2, Apache-2.0, runs persistent jobs on Postgres or SQLite. broadway 1.3.1, Apache-2.0, runs back-pressured pipelines.
- **ML exists but is small.** nx 1.0.0 and exla 1.0.0, from 2026-09-10, and bumblebee 0.8.0 run Hugging Face models through XLA, all Apache-2.0. nx had about 306k recent downloads against phoenix's 7.0M. Python stays the place for OCR and ML.
- **Agent tooling.** tidewave 0.9.2, Apache-2.0, from 2026-10-27, is an MCP server inside the running Phoenix app. It lets an agent evaluate code, read logs, query the database and read docs for the exact dependency versions. Add it with `claude mcp add --transport http tidewave http://localhost:4000/tidewave/mcp`; it needs LiveView 1.1 or later. Phoenix 1.8 generates an AGENTS.md.
- **Costs.** `mix release` builds a directory containing the runtime, not one file. Burrito 1.6.0 wraps a release in one binary, but its README says the repo will be archived on 2026-11-30, so do not plan on it. The runtime boots in a few hundred milliseconds (unverified), too slow for small CLIs.
- **Agents.** Elixir tops AutoCodeBench: o3-high 80.8, Sonnet 4 81.8, Kimi-K2 80.3 and Opus 4 reasoning 80.3, with an upper bound of 97.5. Its 198 problems were machine-translated from Python and not hand-checked. The paper's difficulty filter, DeepSeek-Coder-V2-Lite, is weak in low-resource languages, so it removes fewer easy problems there, and the high score may reflect easier problems. José Valim's post "Why Elixir is the best language for AI", 2026-02-05, uses AutoCodeBench as its only benchmark, says of agent workflows "we don't have the receipts", and comes from Dashbit, which builds Tidewave.
- **Verdict.** Watch Elixir for an always-on local dashboard or control panel over render queues, book-pipeline status or scheduled batch runs. Do not pick it until there is a local gate, a measured reason and a packaging path that has been tried; the BEAM was not measured here. Never for CLIs, GUI apps, OCR, ML or anything shipped as one file.

### Erlang: only to patch Erlang

OTP 29 came out in May 2026 and 29.1.2 is current. It adds experimental native records, warnings for unsafe functions and safer SSH and TLS defaults. Supervision trees, cheap processes and hot code reload matter for telecom-style systems. Elixir gives the same runtime with better tooling, so write Erlang only to patch an Erlang library. Longtail-SWE has 12 Erlang tasks, and Opus 5.5 and GPT 6.1 Sol both scored 100.0 on them (unverified).

### Gleam: ruled out for now

Gleam 1.19.2, from 2026-10-12, is current and in Arch. It is statically typed with full inference, no nulls and no exceptions, and compiles to the BEAM or to JavaScript. 1.19.0 emits Erlang abstract forms, which speeds builds and makes crash lines match the Gleam source. packages.gleam.run lists 1,771 packages; gleam_stdlib 1.2.0 is Apache-2.0 and lustre 5.7.1 is MIT.

Agents struggle with it. On McEval-Hard, Gleam and MoonBit scored at most 1.10% for each of four models; the top was o3-mini on MoonBit. That ceiling holds for McEval-Hard only: on HumanEval and MBPP the same languages reached up to 20.31%. Gleam's pre-1.0 APIs, before 2024, may still appear in agent output (unverified). Reconsider Gleam only if an Elixir service grows big enough that missing type signatures hurt.

### Haskell: Pandoc only, and Lua filters beat Haskell ones

GHC 9.14 is the first LTS release, from 2025-12-19, with 9.14.2-rc3 out on 2026-11-12. GHC 10.0 is at alpha and makes GHC2024 the default. Arch still ships ghc 9.6.7, so use GHCup.

- **Good at.** Pandoc, the standard document converter, plus megaparsec 9.8.3 for parsers and aeson 2.3.3.0 for JSON.
- **Costs.** Laziness causes space leaks that show only as memory growth at run time. Extensions vary between codebases, and cabal and stack differ. Compile times and binary sizes were not measured (unverified).
- **Agents.** Haskell was the lowest of four languages on FPEval's small tasks, at 42.34% for GPT-5 with 24.28% compile errors. On 14 Longtail-SWE repository tasks it scored 92.9 for Opus 5.5 and 95.2 for GPT 6.1 Sol.
- **Verdict.** Ruled out for new components. Call Pandoc as a tool and write its filters in Lua. Use the Haskell `pandoc` library only for a new reader or writer.

### OCaml: Rust covers its strengths

OCaml 5.5.2 is from 2026-10-23; Arch has 5.5.0. 5.5 adds modular explicits, a relocatable compiler and about 60 new stdlib functions. dune 3.25.0 is MIT, eio 1.7 gives direct-style IO on effects under ISC, and cmdliner 2.1.2 is ISC.

- **Good at.** Parsers, type checkers and static analysers, where algebraic data types and pattern matching are the core. Semgrep's engine, Rocq and MirageOS use it.
- **Costs.** Jane Street funds much of the tooling, but its fork OxCaml, at 5.4.0+ox9 in November 2026, is drifting from mainline. In August 2026 a user had to port Jane Street's libraries to OCaml 5.5 unofficially. opam is slower and more stateful than cargo (opinion).
- **Agents.** GPT-5 scored 52.16% on FPEval with 13.7% compile errors and 80% imperative style: better than Haskell, behind Java and Scala.
- **Verdict.** Ruled out. Rust's enums and `match` cover the same parser work with far more agent training data.

## Newer systems languages: Odin, Nim, Crystal, D, V, Hare, Jai, Carbon, Swift outside Apple, and C++ successors

None of these beats Rust, Go or C++ here today. Only Odin has a realistic path to winning one narrow job. The practical way to mix C++ with memory-safe code stays C++ plus Rust through cxx or Zngur.

### Odin: the one to watch

Odin is a simple, data-oriented "better C" for games and graphics, with explicit allocators, built-in vector math and vendored bindings for Raylib, SDL and Vulkan. Releases are monthly tags; the latest is dev-2026-11a, a hotfix from 2026-11-03, and Arch has dev_2026_10.

- **Stable release date is unconfirmed.** A Hacker News comment about the July 2026 tenth-anniversary announcement says 1.0 will be called "Odin 2027", with a release candidate in late December and a release in January 2027. No primary source confirms this: neither the GitHub releases page nor the October 2026 newsletter mentions it.
- **Adopters.** JangaFX builds EmberGen, GeoGen and LiquiGen in Odin, and Odin's creator, gingerBill, works there. Dihedron's Blick video editor is also Odin.
- **Costs.** No package manager, by design: gingerBill's 2025-09-08 article "Package managers are evil" argues for vendoring by hand. Its specification is still being written.
- **Agents.** No benchmark includes Odin. On the Odin forum on 2026-05-17, gingerBill said the project is "not against LLMs" but rejects untested "LLM slop" pull requests. They are personally sceptical of LLMs.
- **Verdict.** Watch it for standalone game tools. It will not replace the owner's Rust engine, which gives agents far more training data and a stricter compiler. Recheck once a stable release and specification ship.

### Nim and Crystal: stable, small, and covered by Rust and Go

- **Nim** 2.4.2 came out 2026-11-13; Arch has 2.2.12. It compiles Python-like syntax through C, with memory management by reference counting since 2.0. Status funds the core team for its Nimbus Ethereum clients. Nimony, the future Nim 3, drops case-insensitive identifiers and so will break code. Nim is not in MultiPL-E. Its creator lands Nimony pull requests with Claude Opus 5.5 co-author lines, so upstream welcomes agent work. Ruled out: it sits between Python and Rust, which the owner already has.
- **Crystal** 1.22.3 came out 2026-11-13; Arch has 1.22.0. It is Ruby syntax with static type inference and native code; multithreading arrived in July 2026. Kagi's founder said in 2022 that Crystal "powers 90% of the Kagi search backend", and 84codes builds LavinMQ in it. No benchmark includes it, and Ruby training data leads agents to Ruby-only methods (unverified). Ruled out: Go covers network services with far more agent knowledge.

### D, V, Hare and Jai: ruled out

- **D.** DMD 2.114.0 came out 2026-10-31. It is mature, but the OpenD fork split the community, and its language server, serve-d 0.8.0-beta.18, lacks compiler semantics. D is a MultiPL-E low-resource language with scores for open models only. Rust and C++ cover it.
- **V.** 0.5.2 came out 2026-07-12. The default is a tracing garbage collector and "autofree" is still experimental. Reviews from 2023 to 2025 document leaks and goals that slipped from 0.3 to 0.5.
- **Hare.** 0.26.0 came out 2026-02-13, then 0.26.0.1 for CVE-2026-43923. It runs on Linux and the BSDs only, and breaking changes continue until 1.0.
- **Jai.** A closed, invite-only beta at 0.2.026 from 2026-02-21. It was to open "soon after" its creator's game, Order of the Sinking Star, shipped on 2026-10-08. No public compiler had appeared by 2026-11-24, and agents have no public code to learn from.

### Swift outside Apple: ruled out

Swift 6.4 shipped 2026-09-15 with a more capable Embedded Swift, and 6.4.3 on 2026-11-20. Amazon Linux and Lambda gained Swift support in December 2025, and Google released Swift Cloud client libraries in October 2026, but server adoption is slow. Ladybird removed all its Swift code and moved to Rust, according to its 2026-02-28 newsletter. On Longtail-SWE, Opus 5.5 scored 69.2 on Swift, its second-weakest of 13 languages after F# at 66.7. Opus 4 in reasoning mode scored 50.0 on AutoCodeBench's translated Swift problems. Rust is better on Linux and with agents.

### Carbon, cppfront, Safe C++ and C++ and Rust interop

- **Carbon** is experimental and "not ready for use", with only nightly 0.0.0 builds. Its roadmap says "the end of 2026 is now the _soonest_ that 0.1 could realistically be ready to ship", with 0.2 in 2027–2028 and 1.0 after 2028.
- **cppfront** is Herb Sutter's "personal experimental" compiler from Cpp2 syntax to today's C++. Its latest tag is v0.8.1, dated 31 January with no year shown, probably 2025 (unverified).
- **Safe C++ is abandoned.** The Register quoted Sean Baxter on 2025-09-16: "Safe C++ is not being continued" and "Profiles won the argument". Profiles did not make C++26 either. Circle remains a one-person compiler.
- **Crubit**, Google's two-way binding generator, has no binary releases. It works with Bazel in both directions, with Cargo only for C++ calling Rust, and not yet with CMake. The Rust Foundation's interop initiative, started in 2024 with $1M from Google, published a tool matrix on 2026-09-04 comparing rustc, Crubit, cxx and Zngur.
- **Verdict.** Mix C++ and Rust through cxx or Zngur. No successor language is usable.

### Research languages

Hylo's site says it is "not ready to be used yet". Vale appears stalled, and Austral has had no significant update for about two years. All three are ruled out.

## How to judge a young language for agent-written code

1. **Count the training data.** Check public repositories and benchmark coverage. If a language is missing from MultiPL-E, McEval and AutoCodeBench, assume agents write it by analogy to a bigger language, such as Ruby for Crystal, Python for Nim or C for Odin, and invent plausible APIs.
2. **Expect near-zero scores on hard tasks for languages with almost no data.** On McEval-Hard, Gleam and MoonBit scored at most 1.10% for every model tested, although the same languages reached 20.31% on HumanEval and MBPP.
3. **List breaking changes since the model's training cutoff.** Zig shows the failure: breaking releases turn old training data into compile errors. Mojo's vendor already warns about obsolete syntax, and Nim 3 and Odin's first stable release are changes to watch.
4. **Check compiler error quality.** Agents fix code by reading errors. A strict compiler with precise messages, like Rust's, turns thin training data into a working loop. FPEval shows the limit: Haskell's type checker caught GPT-5's errors, but the model still made 24.28% compile errors.
5. **Check for docs an agent can fetch.** Look for a language spec and standard-library docs as plain HTML. Crystal and Nim have full API docs online; Odin's spec is unfinished. A tool that serves version-pinned docs, like Tidewave or Laravel Boost, helps further.
6. **Check upstream's attitude to agents.** Zig bans LLM contributions. Odin tolerates tested LLM work. Nim's creator uses Claude Code.
7. **Check packaging and the language server.** An agent needs one command to add a dependency and a language server for diagnostics. Odin has no package manager by design, and D's language server lacks compiler semantics.
8. **Check who funds it.** One company or one person behind a language is a risk for code kept for years: Odin and JangaFX, Nim and Status, Crystal and 84codes and Kagi, Jai and its creator's studio, Thekla.
9. **Distrust vendor benchmarks and translated problem sets.** AutoCodeBench's Elixir lead rests on machine-translated problems, and the Elixir claim comes from a company selling Elixir agent tooling. Ask for a hand-checked, repository-level result first.

## Claims not verified, by topic

- **Benchmarks.** Agents on Rails per-model scores come only from the scoreboard image's description. The Agents on Rails Stage 3 result from October 2026, Opus 5.5 at 65.3% on extending Mastodon, Redmine and Campfire, came from a search snippet. Multi-LCB's Ruby 54.1 and PHP 70.0 for Qwen3-235B-Thinking also came from a snippet. Longtail-SWE's Julia score of 93.8 and Erlang score of 100.0 come from agent-difficulty.md and were not checked against the paper.
- **Odin.** The January 2027 stable release date rests on one Hacker News comment.
- **Data languages.** Julia's "close to C speed" claim; SciML package churn; CUDA.jl on the RTX 5070 Ti; JuliaHub funding; R loop speed, renv and Arch R binaries; DuckDB 2.0's core license; dbt's version and owner; f2py's current state; the Mojo post-1.0 keyword deletions; the license on the `modular` and `max` wheels. A search summary said Amazon bought DuckDB Labs in August 2026; no other source confirmed it.
- **Scripting and web.** LuaJIT's Lua 5.1 base, gawk `--csv`, TypeScript 7's JSDoc changes, DHH's quote and the token claim, Laravel 13's feature list, Larastan, and the FrankenPHP, Teal, Symfony and Psalm versions. LÖVE 12's status.
- **Functional.** BEAM start-up time, Haskell compile times and binary sizes, OCaml compile speed, whether Arch links Haskell dynamically, agents' knowledge of Gleam after 1.0, Hex's package total, and whether GHC 9.14.2 final shipped this week.
- **Systems.** Carbon progress in 2026, cppfront's v0.8.1 year, Embedded Swift's need for development snapshots in 6.4, the current state of ols, nimlangserver and crystalline, Crystal compile times, and Kagi's current Crystal share.

## Sources

**Agent benchmarks and studies**
- AutoCodeBench: https://arxiv.org/html/2508.09101v1
- FPEval: https://arxiv.org/html/2601.02060v1 ; https://aclanthology.org/2026.findings-emnlp.710/
- FPMoE: https://arxiv.org/html/2605.27849
- McEval-Hard, no-resource languages: https://arxiv.org/html/2606.16827v1 ; original McEval: https://arxiv.org/abs/2406.07436
- Longtail-SWE: https://arxiv.org/html/2611.10304
- OCaml course study: https://arxiv.org/abs/2603.05646
- Type-constrained decoding: https://arxiv.org/pdf/2504.09246 ; re-run: https://arxiv.org/pdf/2606.21619
- MultiPL-E: https://arxiv.org/html/2208.08227v4 ; Granite Code, Table 4: https://arxiv.org/html/2405.04324 ; low-resource D: https://arxiv.org/pdf/2308.09895
- Low-resource languages replication: https://arxiv.org/abs/2501.19085
- SWE-bench Multilingual: https://www.swebench.com/multilingual.html
- Agents on Rails: https://rubyonrails.org/2026/8/24/agents-on-rails-lemans
- Multi-LCB: https://arxiv.org/pdf/2606.20517
- R studies: https://arxiv.org/html/2410.07793v3 ; https://posit.co/blog/r-llm-evaluation-03 ; https://opensource.posit.co/blog/2026-09-03_vitals-0-4-0/
- DA-Code: https://arxiv.org/pdf/2410.07331
- Julia: https://github.com/svilupp/Julia-LLM-Leaderboard ; https://arxiv.org/html/2410.10908v1

**Data and science**
- DuckDB: https://duckdb.org/2026/10/21/announcing-duckdb-200 ; https://duckdb.org/2026/11/20/announcing-duckdb-201
- Polars SQL: https://docs.pola.rs/user-guide/sql/intro/
- R: https://stat.ethz.ch/pipermail/r-devel/2026-April/084500.html ; https://cran.r-project.org/doc/manuals/r-release/NEWS.pdf ; https://cran.r-project.org/web/packages/ ; https://crandb.r-pkg.org/ ; https://pypi.org/project/rpy2/
- Quarto: https://quarto.org/docs/download/_download.json ; https://github.com/quarto-dev/quarto-cli/releases
- Julia: https://julialang.org/blog/2026/09/julia-1.13-highlights/ ; https://github.com/JuliaLang/julia/releases ; https://github.com/JuliaLang/Juliac.jl ; https://lwn.net/Articles/1006117/ ; https://github.com/JuliaGPU/CUDA.jl/releases ; https://github.com/JuliaRegistries/General
- Mojo: https://www.modular.com/blog/mojo-open-source (Apache-2.0 with LLVM exceptions) ; https://www.modular.com/blog/modcon-announcements ; https://mojolang.org/releases/v1.0.0/ ; https://mojolang.org/docs/manual/python/mojo-from-python/ ; https://pypi.org/pypi/mojo/json ; https://lobehub.com/skills/modular-skills-mojo-syntax
- LAPACK: https://www.netlib.org/lapack/

**Scripting and web**
- Hyprland Lua: https://wiki.hypr.land/0.55.0/configuring/start/ ; https://hypr.land/news/26_lua/
- Pandoc Lua filters: https://pandoc.org/lua-filters.html ; https://hackage.haskell.org/package/pandoc
- Lua tools: https://luajit.org/status.html ; https://luarocks.org/modules/hisham/tl ; https://love2d.org/
- Perl: https://endoflife.date/api/perl.json ; https://linuxiac.com/perl-5-44-released-with-named-parameters-and-unicode-17/
- Node and TypeScript 7: https://nodejs.org/learn/typescript/run-natively ; https://typescriptdocs.com/release-notes/TypeScript%207.0
- Ruby and Rails: https://www.ruby-lang.org/en/downloads/releases/ ; https://github.com/rails/rails/releases ; https://rubygems.org/api/v1/gems/turbo-rails.json ; https://rubygems.org/api/v1/gems/sorbet.json ; https://sublimecoding.com/blog/dhh-rails-world-2026-keynote
- PHP and Laravel: https://www.php.net/releases/index.php ; https://repo.packagist.org/p2/laravel/framework.json ; https://repo.packagist.org/p2/laravel/boost.json ; https://repo.packagist.org/p2/livewire/livewire.json ; https://repo.packagist.org/p2/filament/filament.json ; https://github.com/phpstan/phpstan/releases

**Functional and BEAM**
- Elixir: https://github.com/elixir-lang/elixir/releases ; https://elixir-lang.org/blog/2026/06/03/elixir-v1-20-0-released/ ; https://dashbit.co/blog/why-elixir-best-language-for-ai
- Hex packages, including phoenix, phoenix_live_view, ecto, oban, broadway, nx, exla, bumblebee and tidewave: https://hex.pm/api/packages/tidewave ; https://github.com/tidewave-ai ; https://github.com/burrito-elixir/burrito
- Erlang: https://www.erlang.org/downloads ; https://www.erlang.org/blog/highlights-otp-29/
- Gleam: https://github.com/gleam-lang/gleam/releases ; https://gleam.run/news/gleam-doesnt-compile-to-erlang-source-anymore/ ; https://packages.gleam.run/
- GHC: https://endoflife.date/ghc ; https://discourse.haskell.org/t/ghc-9-14-2-rc3-is-now-available/15074
- OCaml: https://github.com/ocaml/ocaml/releases ; https://ocaml.org/releases/5.5.0 ; https://opam.ocaml.org/packages/dune/ ; https://discuss.ocaml.org/t/jane-street-libraries-base-core-async-etc-with-5-5/18469 ; https://github.com/semgrep/semgrep

**Newer systems languages**
- Odin: https://github.com/odin-lang/Odin/releases ; https://news.ycombinator.com/item?id=48813850 ; https://odin-lang.org/news/newsletter-2026-10/ ; https://forum.odin-lang.org/t/official-llm-ai-policy/1824 ; https://www.gingerbill.org/article/2025/09/08/package-managers-are-evil/
- Nim: https://nim-lang.org/blog.html ; https://github.com/nim-lang/nimony/pull/3039 ; https://github.com/nim-lang/Nim/pull/26774
- Crystal: https://github.com/crystal-lang/crystal/releases ; https://news.ycombinator.com/item?id=32687071
- D: https://github.com/dlang/dmd/releases ; https://code.dlang.org/packages/serve-d
- V: https://github.com/vlang/v/releases ; https://github.com/vlang/v/discussions/17419
- Hare: https://harelang.org/blog/2026-02-13-hare-0.26.0-released/
- Jai: https://en.wikipedia.org/wiki/Jai_(programming_language) ; https://www.mrphilgames.com/blog/jai-in-2026
- Swift: https://www.swift.org/blog/swift-6.4-released/ ; https://ladybird.org/newsletter/2026-02-28/
- Carbon: https://github.com/carbon-language/carbon-lang/blob/trunk/docs/project/roadmap.md
- cppfront: https://github.com/hsutter/cppfront/releases
- Safe C++: https://www.theregister.com/2025/09/16/safe_c_proposal_ditched/
- Crubit and interop: https://github.com/google/crubit ; https://rustfoundation.org/media/rust-cpp-interop-initiative-progress-update/

**Local**
- Arch versions: `pacman -Si` on omarchy-main, 2026-11-24.
