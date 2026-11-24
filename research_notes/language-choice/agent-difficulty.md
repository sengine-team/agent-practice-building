# How hard each language is for LLM agents to write and maintain

On real repository tasks, current frontier agents do well in every mainstream language. On Claw-SWE, one harness with about 42–50 tasks per language, Rust and Java lead by a few points, Python, TypeScript and C/C++ follow closely, and Go trails for every model tested; SWE-Bench Pro instead finds Go among the highest, so Go's place is a caution, not a property of Go. The large lead Python had in 2025 benchmarks has mostly closed for 2026 models, though the 2025 and 2026 benchmarks use different Python tasks.

2026 frontier agents also solve most repository tasks in less common languages. On Longtail-SWE (Nov 2026, 202 tasks in 13 languages), Opus 5.5 solved 81.5% in the paper's Table 1. Those scores use tests the authors repaired, and the public board has since moved to 82.0% for Opus 5.5, so the result suggests rather than proves parity with mainstream languages. The training-data gap persists in two places: weak open models, such as Qwen 3.6 27B at 16.7% on the same tasks, and languages with almost no public code, such as Gleam and MoonBit at 1.1% or less on McEval-Hard. No study shows that static typing helps agents once training-data volume is controlled.

Strict compilers do not stop agents from making mistakes; they move the mistakes earlier, where a fix loop clears most of them. In one study of seven small or older models Rust produced the most compile failures by raw count, and on one Rust translation benchmark few failures compiled and then gave wrong results. No study gives a rate of wrong answers among programs that compile, in Rust or any other language. Python and JavaScript fail at run time or with wrong answers. Firmware is the extreme case: most failures compile and flash, then behave wrongly on the board.

The evidence is medium at best: mainstream per-language task sets hold about 42–50 tasks, less common languages 12–27, the tasks differ by language, and nothing measures maintenance over months. For C#, shell, Zig, Nim, Odin and Crystal the repository evidence is thin or absent, and the owner's own repos show no language difference.

Researched on 2026-11-24 by parallel research agents; numbers checked against the primary papers and leaderboards that day, except those marked "(unverified)" or listed under Not verified. Widened the same day to every language with evidence, after a second fact-check. Where that check corrected an earlier figure, the text says what changed.

## Summary by language

| Language | What the evidence shows | Strength |
|---|---|---|
| Rust | Best language for 7 of 11 frontier models on Claw-SWE's repository tasks (2026). Most compile failures by raw count in one study, but compiler-feedback loops fix most of them. Few failures that compiled and then gave wrong results on one translation benchmark; no cross-language rate exists. Slow, memory-heavy builds. Invented crate names are common. | Medium: two repository benchmarks agree, about 43 tasks each |
| Java | First or second on most repository benchmarks; 86.0 for GPT 5.5 and Opus 4.7 on Claw-SWE (2026). The 2024–25 gap between small and repository tasks has closed. Long test output can use up retry context. | Medium-strong: consistent across four benchmarks |
| Python | Far ahead in 2025; mid-pack for 2026 frontier models. Errors appear at run time or as wrong answers. Agents fail about half of version-specific API tasks. | Medium: the lead is shrinking, and benchmarks are Python-tuned |
| TypeScript / JS | Weakest group in 2025; mid-pack in 2026, 79.1–81.4 for the top two models on Claw-SWE. Type checks are most of LLM TypeScript compile errors. Post-cutoff framework APIs are a measured problem. | Medium for the 2025 weakness; weak for the current level, since 2026 data pools JS and TS |
| Go | Worst language for all 11 models on Claw-SWE, one harness, in 2026; second-worst in 2025. SWE-Bench Pro finds Go and Python generally highest. Practitioners still favour it for fast tests and low churn. | Medium that scores are lower; the cause is unknown |
| C / C++ | Lowest on SWE-bench Multilingual in 2025; mid-pack in 2026. AI-written C++ trips sanitizers about twice as often as human code. Arduino-style C++ firmware is the easiest embedded target. | Weak-medium: C and C++ share one small task set |
| C# | 47.3% at best on C# repository tasks (2025); fixes are much larger than Python fixes. High on small tasks, 74.9 for Opus 4. No 2026 repository data. | Weak: one repository benchmark |
| Kotlin | 85.71% for the best agent on JetBrains' 105-task benchmark (Jul 2026); 75.3% on the harder 100-task version (Nov 2026); 77.8 for Opus 5.5 on Longtail-SWE's 12 Kotlin tasks. | Weak-medium: vendor benchmark plus 12 independent tasks |
| Swift | 69.2 for Opus 5.5 on Longtail-SWE, one of that model's three weakest languages. On small tasks still the lowest of C#, Kotlin and Swift, 50.0 for Opus 4; the earlier note had no repository numbers. | Weak: 13–16 repository tasks |
| Dart | 71.4 for Opus 5.5 on Longtail-SWE, also among its weakest; best model 81.0. Small tasks 54.9–57.0. | Weak: 13–16 repository tasks |
| F# | 66.7 for Opus 5.5 on Longtail-SWE, its weakest language; 50.2 averaged across nine configurations. No current small-task score. | Weak: 13–16 repository tasks |
| Scala | 87.0 for Opus 5.5 on Longtail-SWE, but 50.3 for Opus 4 on translated small tasks and 58.4 for GPT-5 on FPEval. | Weak: results conflict |
| Clojure | 82.1 for Opus 5.5 on Longtail-SWE, but the lowest cross-model average there, 48.1. A hobby benchmark gave Opus 4.8 33/33 one-shot. | Weak: one set, plus a hobby run |
| Ruby | 68.2–72.7 for strong models on Claw-SWE (2026); 43.2% in 2025; 92% for claude-opus-5 on the Rails Foundation's own benchmark. | Medium: about 44 repository tasks |
| PHP | 74.4–76.7 for strong models on Claw-SWE (2026); 48.8% in 2025, third of seven. Lowest on AutoCodeBench, probably a translation artefact. | Medium: about 43 repository tasks |
| Elixir | Top language on AutoCodeBench's translated problems, 80.3 for Opus 4; best 81.2 on Longtail-SWE but a cross-model average of 50.4, among the lowest. | Weak: results conflict |
| Erlang | 100.0 for Opus 5.5 and GPT 6.1 Sol on 12 Longtail-SWE tasks; 44 on McEval in 2024. | Weak: 12 tasks, results conflict |
| Gleam | At most 1.1% on McEval-Hard for every model tested (Jun 2026); no repository benchmark. | Medium that agents fail on hard tasks |
| Haskell | 95.2 best on Longtail-SWE, from GPT 6.1 Sol, and 92.9 for Opus 5.5; its gap to Python on McEval-Hard fell from 24 points with GPT-4o to 5 with o3-mini. GPT-5 scored only 42.3 on FPEval, with 24.3% compile errors. | Weak: about 14 repository tasks, results conflict |
| OCaml | 84.6 for Opus 5.5 on Longtail-SWE, but 5.1 for Qwen 3.6 27B. GPT-5 scored 52.2 on FPEval. | Weak: depends strongly on the model |
| Julia | 93.8 best on Longtail-SWE, from GPT 6.1 Sol, its largest set at 27 tasks; 73.17 for o3-mini on McEval-Hard. | Weak-medium |
| R | 81.0 best on Longtail-SWE; 80.13 for o3-mini on McEval-Hard; 70.1% for Claude Opus 4.5 on Posit's set of difficult R problems. Every older study found R weaker than Python. | Weak |
| Lua | 89.7 for Opus 5.5 and two GPT configurations on 13 Longtail-SWE tasks; 69.12 for o3-mini on McEval-Hard. Scores above its data volume, likely through closeness to Python. | Weak-medium |
| Perl | Small tasks only: 44.5 for Opus 4, best 45.0; 64.0 on McEval (2024). | Weak: no repository data |
| D | Small tasks only: 64.1 for Sonnet 3.5 on FullStack Bench; low-resource in MultiPL-E. | Weak: no repository data |
| Racket | Small tasks only: 68.9 for Opus 4 and Sonnet 4; 52.07 for o3-mini on McEval-Hard, 37 points behind Python. | Weak: no repository data |
| Fortran | One score: 66.0 on McEval (2024). | Very weak |
| SQL | Queries: 83.40 on BIRD against 92.96 for humans; 96.70 on Spider 2.0-Snow. Projects: 65.6 on Spider 2.0-DBT. | Medium for queries; weak for SQL projects |
| Bash / POSIX sh | Scripts usually pass tests but often carry robustness warnings. Several recorded data-loss incidents. Nothing for POSIX sh. | Weak |
| Zig | No benchmark found. Three breaking releases in 14 months make training data stale. | None direct; inference only |
| Nim | No benchmark; not in MultiPL-E. | None direct; inference only |
| Odin | No benchmark; pre-1.0, with "Odin 2027" said to be due Jan 2027 (unverified, one forum comment). | None direct; inference only |
| Crystal | No benchmark; agents reportedly write Ruby methods that Crystal lacks (unverified). | None direct; inference only |

## Tiers for agent-friendliness

The tiers describe expected agent success with a 2026 frontier model and a test loop. A tier says nothing about libraries or ecosystem fit. Tier 1 is safe on current evidence. Tier 2 is likely fine but rests on thin or conflicting data. Tier 3 has only small-task evidence or none. Tier 4 should be avoided for agent work.

| Language | Tier | Evidence | Strength |
|---|---|---|---|
| Rust, Java | 1, safe | Top two on Claw-SWE in 2026 | Medium to medium-strong |
| Python, JavaScript / TypeScript | 1, safe | 78–82 for top models on 2026 repository tasks | Medium |
| C / C++ | 1, with sanitizers in the gate | Mid-pack on 2026 repository tasks; sanitizer violations twice as common | Weak-medium |
| PHP, Ruby | 1, safe | 68–77 for top models on 2026 repository tasks; mid-pack elsewhere | Medium; about 43 tasks each |
| Go | 1–2 | Last for all 11 models on Claw-SWE, though 61.9 for the top two; among the highest on SWE-Bench Pro | Medium; one harness, cause unknown |
| Kotlin | 1–2 | 85.7 and 75.3 on the vendor benchmark; 77.8 on Longtail-SWE | Weak-medium |
| C# | 2 | High on small tasks; 47.3 on the only repository set (2025) | Weak; no 2026 repository data |
| Haskell, Julia, Lua | 2, likely fine | 89.7–95.2 for the best models on Longtail-SWE; consistent across small-task sets for reasoning models | Weak to weak-medium |
| Erlang, Scala, Elixir | 2 | High on Longtail-SWE (Elixir's cell unverified), low on older or translated small-task sets | Weak; results conflict |
| R, OCaml | 2 | 79–85 on Longtail-SWE for strong models; very low for small and older models | Weak; depends on the model |
| SQL queries | 2 | BIRD 83.4 against 93 for humans; Spider 2.0-Snow 96.7 | Medium for queries; weak for dbt projects at 65.6 |
| Bash | 2, for short scripts | 91.06% functional pass with 40.00% robustness warnings | Weak |
| Swift, Dart, F#, Clojure | 2–3 | Opus 5.5's three weakest are F#, Swift and Dart at 67–71; Clojure has the lowest cross-model average, 48.1 | Weak; 12–27 tasks per language |
| Perl, Racket, D | 3 | Small-task evidence only | Weak |
| Fortran | 3 | One McEval score of 66; 4.66 GB in The Stack v2 | Very weak |
| Zig, Nim, Odin, Crystal | 3–4 | No benchmark; small corpora; Zig and Odin still break between releases | None direct; inference only |
| Gleam, MoonBit | 4, avoid | 1.1% or less on McEval-Hard for every model | Medium |

**Benchmarks conflict, mostly because of how the task sets were built.** Scala, Erlang and Elixir each rank near the top on one benchmark and near the bottom on another. Scala and Erlang are low in older translated sets and high in 2026 repository tasks. PHP is low only in AutoCodeBench, whose non-mainstream problems were machine-translated and never checked. Elixir is high on those translated problems and low on average on real repositories. Go conflicts the same way between Claw-SWE and SWE-Bench Pro, whose section 6.1 and Figure 3 show Go and Python generally highest.

**Small task counts make the long tail noisy.** Longtail-SWE has 12 tasks for Erlang and Kotlin and 27 for Julia, so one task moves a score by 4–8 points. Trust 2026 repository results over function-level ones, but read any single long-tail placement as a hint, not a ranking.

## Repository-level benchmarks

These are closest to real agent work: an agent gets a real issue in a real repository and must make the tests pass. The per-language task sets differ, so a gap between two languages mixes language and repository difficulty.

**Claw-SWE-Bench** (arXiv 2606.12344, v2 28 Sep 2026) ran 11 frontier models, one run each, on 350 instances: the 300 SWE-bench Multilingual tasks plus 50 Python tasks from SWE-bench Verified-Mini. It used the OpenClaw harness, and the harness matters: with the model held fixed, OpenClaw's adapter moved GLM 5.1 from 19.1% to 73.4%. Every language column below is that one harness on a few repositories per language. Resolved %, from Table F.2:

| Model | Java | Go | Rust | JS/TS | C/C++ | Ruby | PHP | Python | Total |
|---|---|---|---|---|---|---|---|---|---|
| GPT 5.5 | 86.0 | 61.9 | 93.0 | 79.1 | 81.0 | 70.5 | 74.4 | 78.0 | 78.0 |
| Claude Opus 4.7 | 86.0 | 61.9 | 88.4 | 81.4 | 71.4 | 68.2 | 76.7 | 82.0 | 77.1 |
| GLM 5.1 | 76.7 | 59.5 | 81.4 | 69.8 | 76.2 | 68.2 | 74.4 | 70.0 | 72.0 |
| DeepSeek-V4 Pro | 79.1 | 50.0 | 79.1 | 74.4 | 73.8 | 72.7 | 76.7 | 68.0 | 71.7 |
| Kimi K2.6 | 69.8 | 50.0 | 74.4 | 65.1 | 71.4 | 68.2 | 69.8 | 66.0 | 66.9 |
| Seed 2.0-mini | 60.5 | 33.3 | 55.8 | 44.2 | 54.8 | 36.4 | 48.8 | 54.0 | 48.6 |

Rust was best for 7 of 11 models and Java for 3; DeepSeek-V4 Pro tied them at 79.1. The paper says "Go is the worst language for all 11 models without exception (range 33.3–64.3%)" and gives no cause. Each Multilingual language has 42–44 tasks and Python has 50, so one task moves a score about 2 points. These counts are inferred from the percentages; the paper gives no per-language count. Across these six models Ruby ranged 36.4–72.7 and PHP 48.8–76.7, both near the middle.

**Longtail-SWE** (arXiv 2611.10304, v2 11 Nov 2026) covers 13 less common languages with 202 tasks, 12 to 27 per language. It reports pass@1 averaged over three attempts for nine model configurations. Opus 5.5 at high effort scored 81.52 overall; Qwen 3.6 27B in thinking mode scored 16.67. The earlier version of this note said the abstract gave no per-language numbers; the full paper does, and they are in the next section. The authors warn that the gaps "reflect these tasks and the evaluated configurations rather than inherent language difficulty." Two limits matter. First, the scores use repaired tests (section 5.2): on 63 tasks whose wording did not change, the same Opus 5.5 patches scored 38.1 points higher after the tests were repaired, reaching 67.2% pass@1 on the repaired tests, and the repair was informed by stored attempts from the evaluated models. Second, the authors chose issues partly from Qwen 3.8 27B calibration runs. The project's public board, v1.2, has moved since the paper: it shows Opus 5.5 at 82.0 overall, Dart at 78.6 and Elixir at 75.4.

**SWE-bench Multilingual** (2025 baseline, SWE-agent with Claude 3.7 Sonnet, $2.50 cost limit) resolved 128 of 300 tasks, 42.67%. By language: Rust 25/43 = 58.14%, Java 23/43 = 53.49%, PHP 21/43 = 48.84%, Ruby 19/44 = 43.18%, JS/TS 15/43 = 34.88%, Go 13/42 = 30.95%, C/C++ 28.57%. The PHP tasks come from laravel/framework, phpspreadsheet, php-cs-fixer and carbon; the Ruby tasks from rubocop, fluentd, fastlane, jekyll, fpm and faker. Rust's reference fixes, called gold patches, are larger on average, yet Rust scored highest. The leaderboard in Feb 2026 had Gemini 3 Flash at 72.7% and Claude 4.6 Opus at 72.0% overall, with no split by language (unverified, search snippet).

**Multi-SWE-bench** (ByteDance, arXiv 2504.02605, Apr 2025, 1,632 tasks) found Python far ahead for Claude 3.7 Sonnet. It has no Kotlin, Scala, PHP, Ruby, Lua or Perl tasks. Table 4, resolved %:

| Method | Python | Java | TS | JS | Go | Rust | C | C++ |
|---|---|---|---|---|---|---|---|---|
| MagentLess | 44.60 | 14.06 | 3.57 | 1.97 | 5.84 | 5.44 | 2.34 | 3.10 |
| MSWE-agent | 45.80 | 23.44 | 11.16 | 4.78 | 5.37 | 6.69 | 8.59 | 11.63 |
| MopenHands | 52.20 | 21.88 | 2.23 | 5.06 | 7.48 | 15.90 | 8.59 | 14.73 |

The best non-Python score in any method is Java at 23.44 with MSWE-agent; Rust's best is 15.90 with MopenHands. The authors blame harder tasks, agents built for Python, and language traits. A leaderboard snapshot from 2026-05-28 still showed a 2025 entry in the lead at 21.62% overall.

**Other repository benchmarks:**

- SWE-PolyBench (Amazon, arXiv 2504.08703, Apr 2025, agents on Claude 3.5 Sonnet), Table 3: Python 20.1–24.1%, Java 10.9–16.4% (Agentless 10.9, SWE-agent 16.4, Aider 15.8), JavaScript 6.5–12.6%, TypeScript 4.7–13.0%. Java was ahead of JavaScript and TypeScript for 6 of 8 agents; TypeScript was higher for Mistral-Large, 6.9 against 6.7, and DeepSeek-R1-Distill-Llama-70B, 5.8 against 5.5. This corrects the earlier note, which said Java beat TypeScript outright and gave TypeScript as 5–13% from a snippet. Java changes are the most structurally complex, 9.81 node modifications on average, and Java still led; the authors guess training data explains it.
- SWE-bench-java-verified (arXiv 2408.14354, Aug 2024, 91 tasks): best 9.89%, 9 of 91, with SWE-agent and DeepSeek-V2.
- SWE-Bench++ (arXiv 2512.17419, Dec 2025) reports "lower performance on Go and C++" (unverified).
- SWE-Bench Pro (arXiv 2509.16941) finds Go and Python generally highest in section 6.1 and Figure 3, which conflicts with the Go result above.
- SWE-Sharp-Bench (Microsoft, arXiv 2511.02352, Nov 2025, 150 C# tasks from 17 repositories): best 47.3%, OpenHands with GPT-5, with all entries dated 2025-08-31. The paper contrasts about 40% on its C# tasks with about 70% on Python SWE-bench Verified for the same agent setups. Those are different task sets. A C# fix averages 10.0 hunks and 131.1 lines; a Python fix averages 2.4 hunks and 14.3 lines. Feature requests resolve at about 30% and bug fixes at about 45%.
- Kotlin Benchmark (JetBrains, Jul 2026, 105 tasks built on Multi-SWE-bench's harness): Claude Code with Opus 4.7 xhigh resolved 90, 85.71%; Junie with Opus 4.7 max and Codex with GPT 5.5 xhigh each scored 81.9%. Version 2.0 is not comparable: 100 harder tasks, 70 open-source and 30 from private JetBrains repositories, with a 30-minute limit each. Its leaderboard, last updated 2026-11-20, shows Claude Code with Opus 5.5 high at 75.3% on all tasks, Fable 5.1 high 73.7%, Codex with GPT 6 Astra high 70.7%, Sonnet 5.5 high 68.0% and Haiku 5.5 high 66.0%. The earlier note gave the best closed-set score as 60%; that figure is still unverified. A snippet gives open-source-only scores of 86.2% for Fable 5.1 and 84.8% for Opus 5.5. If right, Opus 5.5 solved only about 53% of the closed tasks. That would suggest training-data overlap inflates open-source scores (unverified arithmetic from unverified numbers).
- Agents on Rails (Rails Foundation and Evil Martians, 2026-08-24): hidden verification tests, no LLM judge. claude-opus-5 scored 92%, kimi-k3 and claude-fable-5 90%, gpt-5.6-sol 84%, grok-4.6 83%, Qwen 3.8-27B 76% and Sonnet 5 70%. The 92% comes from the scoreboard image's description; the article text gives only the 92% to 70% range. No other framework has a matching benchmark. A later stage, Opus 5.5 at 65.3% building on its own work in Mastodon, Redmine and Campfire, is from a snippet only (unverified).
- SQL: BIRD's test-set leader is AskData at 83.40 (22 Oct 2026) against 92.96 for humans. Spider 2.0 shows 96.70 on Snow, 76.23 on Lite and 65.6 on DBT projects; the page gives no dates.

## Less common languages: does training-data volume still matter?

Volume still matters for weak models and for languages with almost no public code, but not for 2026 frontier agents on the long-tail languages measured. Opus 5.5 scored 81.5% on Longtail-SWE's repaired tests; top models scored 77–78% on Claw-SWE's mainstream languages. The two differ in model, agent setup, task pool, test repair and use of repeated attempts, so this suggests parity rather than proving it. Training-data effects remain unmeasured.

**Longtail-SWE by language** (Nov 2026, pass@1 averaged over three attempts; blank means not recorded in this research):

| Language | Best score, model | Opus 5.5 | Average over nine configurations |
|---|---|---|---|
| Erlang | 100.0, Opus 5.5 and GPT 6.1 Sol | 100.0 | |
| Haskell | 95.2, GPT 6.1 Sol | 92.9 | |
| Julia | 93.8, GPT 6.1 Sol | | |
| Lua | 89.7, Opus 5.5, GPT 6.1 and GPT 5.6 | 89.7 | |
| Scala | 87.0, Opus 5.5 | 87.0 | |
| OCaml | 84.6, Opus 5.5 | 84.6 | |
| Clojure | 82.1, Opus 5.5 | 82.1 | 48.1, lowest |
| F# | 81.3, GPT 5.6 Sol | 66.7, its weakest | 50.2 |
| Elixir | 81.2, GPT 6.1 Sol | | 50.4 |
| R | 81.0, Kimi K3 | | |
| Dart | 81.0, GPT 5.6 Sol and Luna | 71.4 | |
| Kotlin | 77.8, Opus 5.5 | 77.8 | GPT 6.1 Sol: 63.9 |
| Swift | 69.2, Opus 5.5 and GPT 5.6 | 69.2 | |

In the paper's Table 2, Opus 5.5's three weakest languages are F# 66.7, Swift 69.2 and Dart 71.4. On the newer public board Dart is 78.6 and no longer among them. Clojure is not among them; its low figure, 48.1, is the average across models. Qwen 3.6 27B scored 5.1 on OCaml. Model names are as the paper gives them.

A second check confirmed only some of these cells: the totals, Opus 5.5's three weakest scores, F# 66.7, Swift 69.2 and Dart 71.4, and Clojure's 82.1 for Opus 5.5 with its 48.1 cross-model average. Outside reviews later confirmed Erlang's 100.0 on 12 tasks, Haskell's 92.9 and 95.2 on 14 tasks, Julia's 93.8 on 27 tasks, Lua's 89.7 on 13 tasks, Scala's 87.0 and Kotlin's 77.8. The other cells are unverified.

**Small and older models show the volume effect clearly.**

- MultiPL-E (Codex era, 2022) found performance "correlated with language popularity, but some niche languages perform as well as more popular languages." Lua was Codex's 9th-best language despite about 0.2% of GitHub activity.
- MultiPL-T (arXiv 2308.09895, v6 Sep 2024) raised scores by training on Python code translated into each low-resource language. StarCoderBase-15B went from 6.9 to 19.9 on OCaml, 11.8 to 21.0 on Racket, 10.2 to 17.3 on R, 21.1 to 35.2 on Julia and 26.6 to 31.0 on Lua. Its best tuned OCaml score was 29.3 with Code Llama 70B. The paper's explanation is training-data volume.
- BabelCode (arXiv 2302.01973, 2023) found that balancing the language mix in training helped low-resource languages, at the cost of about 13% on high-resource ones (exact figures unverified).
- On a harder McEval, four models scored about 59–89% on high-resource languages, 27–84% on low-resource and 0–1% on no-resource (McEval-Hard, arXiv 2606.16827, 15 Jun 2026).
- The TOSEM survey of 111 papers (arXiv 2410.03981, v3 Sep 2025) names data scarcity for low-resource languages and found no standard benchmark for them.

**Reasoning models narrow the gap.** McEval-Hard, Table IV, pass@1:

| Model | Python | Java | Lua | Julia | R | Haskell | Racket |
|---|---|---|---|---|---|---|---|
| GPT-4o | 77.67 | 59.30 | 65.42 | 52.42 | 55.02 | 53.79 | 32.25 |
| o3-mini | 88.94 | 86.39 | 69.12 | 73.17 | 80.13 | 83.96 | 52.07 |

The gap from Python to Haskell shrinks from 24 points with GPT-4o to 5 with o3-mini. Racket stays 37 points behind. These gaps are computed from the table; the paper does not state them.

**The gap persists for languages with almost no public code.** On McEval-Hard, Gleam and MoonBit scored at most 1.10 for every one of the four models, the best being o3-mini on MoonBit. On HumanEval and MBPP they reach up to 20.31, so the near-zero result holds for McEval-Hard only.

**Closeness to a big language matters as well as size.** The McEval-Hard paper notes that models do better on Lua than on R although Lua has fewer repositories, and suggests Lua's closeness to Python helps. MultiPL-E credits TypeScript's score to its closeness to JavaScript.

**Stable languages may do better than their size predicts.** José Valim (Dashbit, 5 Feb 2026) argues Elixir scores well because it is immutable, its doc examples are testable, and its API has been stable for about ten years. The post cites AutoCodeBench, where 97.5% of Elixir problems were solved by at least one model. The post says of agent workflows, "we don't have the receipts", and Dashbit sells agent tooling for Elixir. The Elixir lead itself rests on unvalidated translated problems.

**Corpus sizes.** The Stack v2 dedup column (arXiv 2402.19173, Feb 2024), GB / million files: JavaScript 1,115.42 / 108.87; Java 548.00 / 154.28; C++ 353.89 / 43.18; C# 239.89 / 51.23; Python 233.29 / 56.93; C 202.05 / 20.78; TypeScript 61.01 / 23.85; Go 54.60 / 9.30; Swift 23.76 / 7.23; Shell 19.82 / 10.68; Rust 15.60 / 2.22. Other languages, GB only: SQL 281, PHP 225, Lua 33.9, Ruby 31.7, R 22.4, Scala 12.7, Perl 7.8, Julia 6.1, Haskell 5.1 and Fortran 4.66 (Fortran possibly misread from the PDF). That is about 240 times from largest to smallest. Kotlin, Elixir, Erlang, OCaml, F#, Clojure, Dart, D, Nim and Zig are not in Table 1. The first Stack had about 64 GB of Python against about 1 GB of OCaml and 0.5 GB of Scheme/Racket, per MultiPL-T.

Rust has the least data of the mainstream languages and still leads two repository benchmarks, so volume predicts small-model and one-shot results, not frontier repository results. Human shell data is noisy: 80.9% of GitHub Bash scripts have ShellCheck warnings or worse ("Bash in the Wild", TOSEM 2022). Frontier labs' real training mixes are not public.

## Small-task benchmarks

Function-level benchmarks have no agent loop, so they say less about real work. The strongest models are close to flat across mainstream languages; weaker models drop on Go and Rust.

- **AutoCodeBench** (Tencent, arXiv 2508.09101, Aug 2025, about 196–200 problems per language, 20 languages), pass@1, Claude Opus 4 in reasoning mode: Python 40.3, C++ 44.1, Java 55.9, JS 38.6, Go 37.2, Shell 51.6, C# 74.9, Kotlin 72.5, Rust 38.7, Swift 50.0, TS 47.2, Scala 50.3, Ruby 61.0, Perl 44.5, PHP 28.1, against a 52.4 average. Without reasoning, Opus 4 scored Kotlin 75.5 against a 50.9 average, Ruby 54.0, PHP 26.6, Perl 43.0 and Scala 46.7. Elixir was the top language: Opus 4 scored 80.3 reasoning and 82.3 non-reasoning, o4-mini 82.3, upper bound 97.5. Best scores by other models include C# 75.9 for Kimi-K2, Swift 59.0 for o3-high, Racket 68.9, Dart 57.0, Julia 55.5 and R 52.5. Only the Python, C++, Java, JS, Go and Shell problems were hand-checked. The other 14 languages were machine-translated from Python and not validated, so their scores may reflect problem difficulty. The difficulty filter used a weak model, so it removed fewer easy problems in low-resource languages.
- **Multi-LCB** (arXiv 2606.20517, Jun 2026), pass@1: GPT-OSS-120B is nearly flat, from Python 71.1 and Rust 70.5 to C++ 72.3, with C# lowest at 57.3. Qwen3-235B-Thinking-2507 drops to Go 56.7 and Rust 47.7 against Python 74.0; a snippet gives it Ruby 54.1 and PHP 70.0 (unverified). DeepSeek-R1-0528 scored Go 55.0 and Rust 63.1 against Python 66.3.
- **McEval** (arXiv 2406.07436, Jun 2024, about 50 problems per language): GPT-4o averaged 65.2%. Best scores include Java 81.1, Haskell 90.0, Kotlin and Swift 84.0, F# 78.0, Julia 72.0, C# 72.0, Racket, R, Elixir and Fortran 66.0, Ruby, PHP and Perl 64.0, Lua 60.0, Dart 54.9, Erlang 44.0 and Scala 32.0.
- **FullStack Bench** (arXiv 2412.00535, v6 May 2025, 16 languages): PHP 88.9 for o1-mini, Ruby 84.2, Scala 83.9 and C# 80.8 for o1-preview, SQL 76.3 for GPT-4o, D 64.1 for Sonnet 3.5. Its Java score of 34–43 for every model is far below every other benchmark, which points to a quirk of the task set.
- **FPEval** (arXiv 2601.02060, EMNLP 2026 Findings, 721 tasks, GPT-3.5, GPT-4o and GPT-5, no Claude), Table 1, GPT-5 pass@1: Haskell 42.34, OCaml 52.16, Scala 58.36, Java 61.14. The paper's Section 3.1 text puts 52.16 under Scala by mistake.
- **Aider polyglot** (225 Exercism tasks: C++ 26, Go 39, Java 47, JS 49, Python 34, Rust 30) publishes no per-language split. Third-party runs only: little-coder with Qwen3.6-35B-A3B scored JS 89.8%, Go 74.4%, Rust 53.3%, with Rust right first try on 9 of 30 (unverified).
- **MultiPL-E HumanEval**, older models: GPT-4 scored 58.2% in Bash against 84.1% in Python; GPT-3.5-Turbo 42.4% against 76.2% (DeepSeek-Coder paper, Table 3). StarCoder2-15B scored JS 38.5, TS 43.9, Ruby 36.4, PHP 31.9, Lua 38.5, Perl 36.6 and Bash 18.7 (Granite Code paper, Table 4). StarCoderBase scored C# 20.6% against C++ 30.6%.
- **DeepSeek-Coder-V2 HumanEval** (Jun 2024), GPT-4o: JS 87.6, TS 86.2, PHP 79.5, Julia 78.0, Swift 75.9. HumanEval-XL (Mar 2024), GPT-4: Perl 52.4, Scala 23.9.
- **Julia and R.** The community Julia-LLM-Leaderboard stops at mid-2024 models: Claude 3.5 Sonnet 85.8 of 100, GPT-4o 76.6. On Posit's `are` set of difficult R problems (2025-12-11, graded by Claude 3.7 Sonnet), Claude Opus 4.5 scored 70.1%, Sonnet 4.5 and GPT-5 66.7%, Gemini 3 64.4% and GPT-5.1 48.3%. An arXiv study (2410.07793) found lower pass@k in R than Python for every model tested.
- **Clojure.** A hobby benchmark of 33 one-shot prompts and 10 buggy projects fixed through a live REPL gave claude-opus-4-8 at low effort 33/33 one-shot and 7/10 repairs, from a single run with public prompts.
- No benchmark found tests Zig, Nim, Odin or Crystal.
- **Terminal-Bench 2.0** shows agents drive a shell well: GPT-5.5 with NexAU-AHE at 84.7% (Apr 2026); GPT 5.5 on the shared Terminus 2 harness at 73.20% (Jun 2026). It says nothing about writing maintainable scripts.

## Small tasks against repository tasks

In 2024–2025, every language except Python did well on small tasks and poorly on repositories. By 2026 that gap had closed for Java, JS/TS and Kotlin. For C# no 2026 data exists. Swift, Dart and F# now show the only repository-level weakness in the long tail.

| Language | Small tasks: score, model, benchmark, date | Repository tasks: score, model, benchmark, date | What changed |
|---|---|---|---|
| Java | 80–81, GPT-4o, HumanEval-style sets, 2024; 55.9, Opus 4 reasoning, AutoCodeBench, Aug 2025 | 9.89, SWE-agent + DeepSeek-V2, SWE-bench-java, Aug 2024; 10.9–16.4, Sonnet 3.5 agents, SWE-PolyBench, Apr 2025; 86.0, GPT 5.5 and Opus 4.7, Claw-SWE, Sep 2026 | Gap closed by 2026 |
| JS / TS | 87.6 / 86.2, GPT-4o, DS-Coder-V2 HumanEval, Jun 2024; 38.6 / 47.2, Opus 4, AutoCodeBench | JS 1.97–5.06 and TS 2.23–11.16, Sonnet 3.7, Multi-SWE-bench, Apr 2025; 79.1–81.4 pooled, top two models, Claw-SWE, Sep 2026 | Gap closed by 2026 |
| Kotlin | 72.5 reasoning, 75.5 not, Opus 4, AutoCodeBench; 84.0, McEval, 2024 | 85.7, Claude Code + Opus 4.7, JetBrains, Jul 2026; 75.3, Claude Code + Opus 5.5, harder version, Nov 2026; 77.8, Opus 5.5, Longtail-SWE, Nov 2026 (unverified) | No gap at the top; GPT 6.1 Sol 63.9 on Longtail-SWE |
| C# | 74.9, Opus 4, AutoCodeBench; 80.8, o1-preview, FullStack, Dec 2024; 57.3, GPT-OSS-120B, Multi-LCB, Jun 2026 | 47.3, OpenHands + GPT-5, SWE-Sharp, entries 2025-08-31 | Still open; fixes average 131 lines against 14 for Python, so task size may explain it |
| PHP | 28.1, Opus 4 reasoning, best 34.7 Sonnet 4, AutoCodeBench; 79.5, GPT-4o, DS-Coder-V2 HumanEval | 48.84, SWE-agent + Sonnet 3.7, SWE-bench Multilingual, 2025; 74.4–76.7, top models, Claw-SWE, 2026 | Reversed; the low small-task score is probably a translation artefact |
| Ruby | 61.0, Opus 4 reasoning, best 61.5 Grok-4, AutoCodeBench; 64.0, McEval | 43.18, SWE-agent + Sonnet 3.7, 2025; 68.2–72.7, strong models, Claw-SWE, 2026 | Mid-pack at both levels |
| Scala | 50.3, Opus 4 reasoning, AutoCodeBench; 58.4, GPT-5, FPEval; 83.9, o1-preview, FullStack; 32.0, McEval; 23.9, GPT-4, HumanEval-XL | 87.0, Opus 5.5, Longtail-SWE, Nov 2026 (unverified) | Higher on repositories |
| Swift | 50.0, Opus 4 reasoning, best 59.0 o3-high, AutoCodeBench; 84.0, McEval | 69.2, Opus 5.5, Longtail-SWE | Lower on repositories |
| Dart | 57.0, Opus 4, AutoCodeBench; 54.9, McEval | 71.4, Opus 5.5; best 81.0, Longtail-SWE | Mixed |
| F# | 78.0, McEval, 2024 | 66.7, Opus 5.5; best 81.3 GPT 5.6 Sol, Longtail-SWE | Lower on repositories for Opus 5.5 |
| Haskell | 53.79 GPT-4o and 83.96 o3-mini, McEval-Hard, Jun 2026; 42.3, GPT-5, FPEval | 95.2, GPT 6.1 Sol, and 92.9, Opus 5.5, Longtail-SWE | Higher on repositories with 2026 models |

The Swift, Dart and F# figures rest on 13–16 tasks each, so they are hints, not findings.

## Compile errors and fix loops

**Rust fails to compile most often.** "Unreliable in Practice?" (arXiv 2608.00661, 1 Aug 2026) studied seven small or older models: Qwen2.5 14B, Qwen2.5-Coder 7B and 14B, DeepSeek-Coder-v2, GPT-4.1-mini, Gemini-2.0-Flash and gpt-oss-120b. Raw counts of compile-failing samples, baseline and chain-of-thought runs combined: Rust 23,416, C 12,304, C++ 9,953, Java 6,996, of 52,669 in total. These are counts, not rates. The study also counts 11,038 Rust samples with at least one runtime error, but neither count gives the share of compiling programs that give wrong answers. The top Rust compile errors were wrong parameter types 43.4%, missing imports 20.5%, ownership or lifetime 16.7% and trait bounds 6.1%. Missing imports were 56.6% of C++ compile errors. The top Rust runtime error was numeric overflow, 44.0%.

**Compiler feedback fixes most of these errors.** Three papers on different tasks give a combined range of 74–98%; it is not one measured range.

- RustAssistant (Microsoft, ICSE 2025, GPT-3.5 and GPT-4): peak accuracy of roughly 74% on real compile errors; `cargo fix` alone fixes under 10%.
- SafeTrans (arXiv 2505.10708): borrow-checker violations fixed at 74.2% on average; GPT-4o translation success rose from 54% to 80%.
- C2Rust-Bench (arXiv 2504.15144): qwen2.5-coder:32b reached compilable C-to-Rust code in 97.6% of cases with up to 20 fix attempts.

**Ownership errors invite bad fixes.** In C-to-Rust translation, 38.5% of first-pass failures were ownership or borrow errors, and models often escaped them with `unsafe` or raw pointers (AdaTrans, arXiv 2606.31706; unverified). CRUST-Bench reports o3 passing 19% of tasks first try and 48% after repair (unverified, snippet).

**Strongly typed functional languages show the same pattern.** On FPEval, GPT-5's compile-error rate was 24.28% in Haskell, 13.7% in OCaml and 4.6% in Java. Repair with compiler feedback raised pass counts in every language. Imperative patterns appeared in 88% of GPT-5's Haskell and 80% of its OCaml, and only about 45% of its correct Haskell was clean, idiomatic code. A study of student OCaml (arXiv 2603.05646) found models strongest at fixing syntax and type errors, which suggests the compiler's messages work as feedback.

**Other languages.** Go builds in one translation study often failed on unused imports and variables (arXiv 2605.02195; unverified). Long C++ template and CMake link errors are said to cost agents many retries, but no study measures it (unverified).

## What types and compilers catch

Types catch a cheap, real slice of bugs; tests must catch the rest.

- In 400 human-written JavaScript bugs, TypeScript 2.0 or Flow 0.30 would each have caught 15% (95% CI 11.5–18.5%) (Gao, Bird and Barr, ICSE 2017).
- In 400 defects from 210 Python projects, mypy could have prevented 15% of corrective defects, 11% of all defects (Khan et al., IEEE TSE 2021).
- In LLM-written TypeScript from 2B–34B open models, 94% of compile errors were failed type checks and 6% syntax errors. Type-constrained decoding cut compile errors by more than half, 75.3% on HumanEval and 52.1% on MBPP, and raised functional correctness by a relative 3.5–5.5% (Mündler et al., PLDI 2025). The often-quoted "94% of LLM errors are type errors" is this TypeScript figure. A 2026 re-run (arXiv 2606.21619) found that generating freely and then type-checking did better than constrained decoding.
- Python type hints alone did not change the semantic correctness of LLM code in one dissertation (unverified, snippet).
- A mypy generate-check-repair loop got GPT-4o-mini annotations past mypy on 65.9% of 6,000 snippets (arXiv 2508.00422).

**Static typing does not predict which language agents do best in.** No study controls for training-data volume and then compares typed with untyped languages for agents. What exists points one way:

- MultiPL-E (Cassano et al., TSE 2023; arXiv 2208.08227) states: "Static type-checking neither helps nor hinders code generation model performance". Its Figure 7 plots 19 languages by frequency and type checking for Codex-era models.
- Claw-SWE (Sep 2026) shows no clean split. Typed Rust and Java lead, typed Go is last for all 11 models, and dynamic Python, Ruby and PHP fall in between.
- Longtail-SWE (Nov 2026): typed Haskell and OCaml are high, typed Swift, F#, Kotlin and Scala are mixed, and dynamic Erlang, Lua and Julia are high while Clojure and Elixir have the lowest cross-model averages. Erlang and Elixir run on the same virtual machine (BEAM) yet sit at opposite ends.
- The type-constrained decoding gain above is real, but it is a gain inside one language, not a ranking across languages.

## Code that runs but is wrong

Failures shift with the language. In Rust repository translation, 92.3% of failures were compile errors, 0% runtime errors and 7.7% wrong results (RustRepoTrans, arXiv 2411.13990). Other benchmarks show 58.3–83.3% compile errors, so 17–42% of their failures got past the compiler. That 17–42% includes runtime crashes as well as wrong answers.

Python and JavaScript failures are mostly wrong answers with no compile failure. A TOSEM study of AI coding tools found Java had the highest bug rate, 15.71% (unverified, snippet). TrickCatcher (ACL 2025) built 151 Python tasks where LLM programs pass the base tests and fail extra ones.

AI-written C++ trips sanitizers about twice as often. "The Illusion of Safety" (arXiv 2607.00107, v3 Aug 2026) compared 8,918 programs on 851 tasks from Gemma 3 27B, Llama 3.3 70B and Qwen 2.5 Coder 32B with human code. After controlling for length and test pass rate, AI code was "roughly twice as likely" to trigger a confirmed ASan or UBSan violation. cppcheck and clang-tidy rated both as equally safe. These are open models smaller than the owner's agents.

Shell scripts usually work but carry hazards. On BashCoder-R1's 179 multi-line tasks (ISSTA 2026), Claude Sonnet 4.5 passed 91.06% of functional tests, 97.77% of syntax checks and 58.66% of robust checks, with a robustness-warning rate of 40.00%. The paper names unquoted expansion, `read` without `-r`, unchecked exit codes and unsafe temp files. ShellCheck cannot catch wrong assumptions about state; Claude Code issues #75859 (Jul 2026) and #88462 (Aug 2026) record agent scripts deleting the real home directory that way.

**Firmware compiles and then behaves wrongly on the board.** IoT-SkillsBench (arXiv 2603.19583, 2026) ran 378 combinations of task, platform and notes setting on real hardware, an Arduino Mega, an ESP32-S3-BOX-3 and an nRF52840, each tried five times. Claude Sonnet 4.5 solved 37, 26 and 24 of 42 tasks on Arduino, ESP-IDF and Zephyr at pass@1. Of its 39 first-attempt failures without notes, 28 compiled and flashed but behaved wrongly, which includes hangs and watchdog resets. Expert-written notes on each board and SDK raised the scores to 41, 40 and 39. Notes the model wrote for itself sometimes hurt: on Zephyr, pass@1 fell from 24 to 19. The authors say QEMU and Wokwi are not faithful enough to replace hardware. In simulation, EmbedAgent (arXiv 2506.11003) found 73.8% pass@1 for a Pico MicroPython migration task against 29.4% at best for ESP-IDF.

No study gives a clean "compiles but fails tests" rate for every candidate language.

## API churn after training cutoff

Agents get post-cutoff APIs wrong in every language measured, and current docs help.

- RustEvo² (arXiv 2503.16922, Mar 2025, 588 API changes: 380 std, 208 from 15 crates): 56.1% on APIs from before the cutoff against 32.5% after; 38.0% on behaviour changes; retrieval added 13.5 points. The version range 1.71–1.84 is unverified.
- GitChameleon 2.0 (arXiv 2507.12367, Jul 2025, 328 Python problems): enterprise models reached 48–51%. With retrieval, up to 59%; self-debugging added about 10–20 points; Claude Code with 3.7 Sonnet scored 48.8% (unverified beyond the abstract).
- VersiCode (300 Python libraries) and LibEvolutionEval (Amazon, NAACL 2025): models degrade on newer versions, and version docs help without fixing it.
- Vercel (27 Jan 2026) tested Next.js 16 APIs not in training data. The agent passed 53% with no docs, 53% with a docs skill, 79% when told to use the skill and 100% with an 8 KB docs index in AGENTS.md. The skill was never invoked in 56% of cases. The post names no model or agent.
- Agents invent Rust crates: 22.23% of crate references, 10,779 of 48,494, named crates that do not exist. Claude 4 Opus was worst at 26.90% and Gemini 2.5 Pro best at 16.18% (arXiv 2606.08444).
- Recent breaking changes: TypeScript 7 made `strict` the default (Jul 2026), Zig 0.17.1 shipped 2 Nov 2026, zbus 6 removed its blocking API, and Typer 0.29 removed `click_type`.
- Breaking changes named in the per-language notes, none measured for agents: Spring Boot 4 with Jackson 3 and Quarkus 4.0 for Java; a new .NET major each November, so C# 15 unions are past most cutoffs; DuckDB 2.0 syntax changes; Mojo's `def` and `comptime` changes, which Modular's own agent skill warns about; arduino-esp32 4.0, only days old.
- No version-churn benchmark exists for Go, TypeScript/npm, Kotlin, Swift or Zig. Low Go churn is practitioner opinion, not measured.

## Build and test speed in the loop

No controlled study compares languages on build and test speed in an agent loop. What exists:

- Rust: a full fmt, clippy and 44-test gate took 34 s on a small crate (Jul 2026). `cargo check` ran under 1 s in one setup. rustc peaked at about 1.6 GB and clippy-driver at about 1.8 GB in an agent loop. Parallel agents on Rust spend more time waiting on builds than editing.
- Python: no compile step. Astral reports ty checking home-assistant in 2.19 s against mypy's 45.66 s (vendor numbers).
- TypeScript: tsc 7 checks a large repo in seconds, and `bun check` arrived in Bun 1.4.3 (vendor).
- Java: long test output used up the retry context in one Aider run; Java got 0 retry recoveries.
- Owner measurements: a full basedpyright run on omarchy-auth-prompts took 10.6 s; a warm no-op `cargo check` on globe-civ took 0.05 s. tsc and cold Rust builds were not timed.
- Fast Go compiles and slow C++ builds are common knowledge with no measurement found (unverified).

## Where agents are used: GitHub Octoverse 2026

Agents are used most in TypeScript, Python and Rust, but this is a correlation, not evidence that those languages suit agents best. Octoverse 2026 (published 2026-10-28, data 2025-10-01 to 2026-09-30) reports AI involvement in 44.1% of merged pull requests in TypeScript, 41.1% in Python, 40.4% in Rust and 21.2% in Java, the lowest shown. C# and C++ fall between about 21% and 34%.

Among repositories created in 2026, TypeScript was the main language in 35% of those with signs of agent use, against 24% of those without. For older repositories the figures were 27% and 17%. GitHub reads this as developers moving to languages where agent output is easier to check. The data cannot tell that apart from web teams, who already used TypeScript, adopting agents first.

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

Many factors muddy this comparison: one owner, near-total agent authorship, unmarked commits, each language tied to its project, mixed commit conventions, keywords that measure intent rather than defects, and a span from 2025-03 to 2026-11 across several model generations. The growth tools also cannot see QML or Bash functions and inflate JSX complexity.

## What this means when choosing

1. Do not pick a language for agent skill alone. Among Rust, Java, Python, TypeScript and C/C++, current frontier agents differ by a few points to about 15 on task sets of 42–50, which is too little to outweigh libraries and the owner's existing code.
2. Prefer a typed, compiled language with a fast checker when wrong results are costly. It moves failures to compile time, where a feedback loop fixes most of them. Keep tests in the gate: types catch about 15% of real defects, and compilers passed the owner's game-rule bugs.
3. Treat Go's repository scores as a caution, not a ban. Its low scores are consistent but unexplained, and its fast tests and low churn may still pay off for small services.
4. Give agents current docs for any library or framework released after their cutoff. A docs index in AGENTS.md beat a skill in Vercel's test, and pinning versions avoids churn.
5. Add ASan and UBSan builds to every C or C++ gate; static analysis missed the gap in AI code.
6. In Rust, forbid new `unsafe`, review `.clone()` and `Rc<RefCell>` workarounds, and check that the clippy gate is actually configured.
7. Check every new dependency name exists before it lands, against crates.io, PyPI or npm.
8. Add size, duplication and import-graph checks in every language. They target the failure seen in all of the owner's repos. For shell, require ShellCheck, `"${var:?}"` on paths passed to `rm`, and a hook that reads script contents before running them.
9. A less common language is acceptable for a frontier agent when it has a 2026 repository-level result, but avoid languages with almost no public code. Gleam and MoonBit score near zero on hard tasks; Zig, Nim, Odin and Crystal have no benchmark at all, so treat them the same until one exists.
10. Judge a language by 2026 repository results, not by translated small-task scores. AutoCodeBench's rankings for machine-translated problems, such as Elixir first and PHP last, did not hold on real repositories.
11. For firmware, put a flash-and-observe step on real hardware in the gate, and check physical outputs with a sensor or a person, since the study judged behaviour with physical tests and a human evaluator, and keep a short, checked notes file per board and SDK. Most failures compiled and flashed, and expert notes lifted every platform to 39–41 of 42.

## Missing evidence

- A study that holds the task fixed and varies only the language for frontier agents.
- A study that controls for training-data volume and then compares typed with untyped languages for agents.
- Controlled per-language build and test speed in agent loops.
- "Compiles but fails tests" rates across all candidate languages.
- Version-churn benchmarks outside Python and Rust.
- Repository-level numbers for Zig, Nim, Odin, Crystal, Gleam, Perl, D, Racket, Fortran and POSIX sh, and for SQL projects beyond Spider 2.0-DBT.
- 2026 repository-level numbers for C#, and any current score for F# on small tasks.
- Per-language task sets larger than 12–27 tasks for the long-tail languages.
- Maintenance over time, not one-shot fixes, in any language.

## Not verified

- Kotlin, Elixir, Erlang, OCaml, F#, Clojure, Dart, D, Nim and Zig sizes in The Stack v2, and the Fortran row, which may be misread.
- The current Multi-SWE-bench leaderboard's per-language leaders; the page renders empty to the fetcher.
- SWE-bench Multilingual per-language numbers for 2026 models.
- Per-language results in an enterprise Python and TypeScript study (arXiv 2607.13080): fix-commit rate 48.4% Python against 41.7% TypeScript under Opus, not significant, from a snippet only.
- Aider polyglot per-language numbers, which come from third-party runs.
- The GitChameleon 2.0 venue and the RustEvo² version range.
- The Kotlin Benchmark 2.0 closed-set best of 60% and its open-source-only scores; the announcement post returned 403.
- The Agents on Rails later stage, Opus 5.5 at 65.3%.
- Multi-LCB's Ruby 54.1 and PHP 70.0 for Qwen3-235B-Thinking.
- The BabelCode trade-off figures.
- Dates for Spider 2.0 leaderboard entries.
- AutoCodeBench best-by-language scores and HumanEval-XL per-language averages, which were computed from the papers' tables, not reported by them.
- That Crystal agents write Ruby-only methods.
- That "Odin 2027" is due in January 2027; only one forum comment says so.
- Longtail-SWE per-language scores other than F#, Swift, Dart, Clojure, Erlang, Haskell, Julia, Lua, Scala and Kotlin.
- xCodeEval, MdEval and LiveCodeBench language variants beyond Multi-LCB were not opened.
- Model names in 2026 sources, such as GPT 5.5, Opus 4.7, Opus 5.5, GPT 6.1 Sol and Kimi K3, are as the sources give them.

## Sources

All read or checked 2026-11-24.

- Claw-SWE-Bench, v2 Sep 2026: https://arxiv.org/html/2606.12344
- Longtail-SWE, v2 11 Nov 2026: https://arxiv.org/html/2611.10304 ; https://arxiv.org/abs/2611.10304 ; public board v1.2: https://longtail-swe.com/
- SWE-bench Multilingual: https://www.swebench.com/multilingual.html
- Multi-SWE-bench, Apr 2025: https://arxiv.org/html/2504.02605v1 ; https://benchmarklist.com/benchmarks/multi_swe_bench/ ; https://github.com/multi-swe-bench/multi-swe-bench
- SWE-PolyBench, Apr 2025, Table 3: https://arxiv.org/pdf/2504.08703 ; https://arxiv.org/html/2504.08703
- SWE-bench-java, Aug 2024: https://arxiv.org/html/2408.14354
- SWE-Bench++, Dec 2025: https://arxiv.org/pdf/2512.17419 ; SWE-Bench Pro: https://arxiv.org/pdf/2509.16941 ; https://arxiv.org/html/2509.16941v2#S6.SS1
- SWE-Sharp-Bench, Nov 2025: https://arxiv.org/abs/2511.02352 ; https://github.com/microsoft/prose/tree/main/misc/SWE-Sharp-Bench
- Kotlin Benchmark, Jul and Nov 2026: https://blog.jetbrains.com/kotlin/2026/07/introducing-the-kotlin-benchmark-evaluate-ai-coding-agents-on-real-world-kotlin-tasks/ ; https://blog.jetbrains.com/kotlin/2026/11/kotlin-benchmark-2-0-how-ai-coding-agents-handle-harder-tasks-and-closed-source-code/ ; leaderboard: https://kotlinlang.org/benchmark/
- Agents on Rails, 24 Aug 2026: https://rubyonrails.org/2026/8/24/agents-on-rails-lemans
- BIRD leaderboard: https://bird-bench.github.io/ ; Spider 2.0 leaderboard: https://spider2-sql.github.io/
- AutoCodeBench, Aug 2025: https://arxiv.org/html/2508.09101 ; https://arxiv.org/html/2508.09101v1
- Multi-LCB, Jun 2026: https://arxiv.org/html/2606.20517
- McEval, Jun 2024: https://arxiv.org/html/2406.07436
- No-resource languages and McEval-Hard, 15 Jun 2026: https://arxiv.org/html/2606.16827v1
- FullStack Bench, v6 May 2025: https://arxiv.org/html/2412.00535
- FPEval, EMNLP 2026 Findings: https://arxiv.org/html/2601.02060v1 ; https://aclanthology.org/2026.findings-emnlp.710/
- OCaml course study: https://arxiv.org/abs/2603.05646
- DeepSeek-Coder-V2, Table 3, Jun 2024: https://arxiv.org/html/2406.11931
- HumanEval-XL, v2 Mar 2024: https://arxiv.org/html/2402.16694
- MultiPL-E, Dec 2022 / TSE 2023: https://arxiv.org/pdf/2208.08227
- MultiPL-T, v6 Sep 2024: https://arxiv.org/html/2308.09895v6
- BabelCode, May 2023: https://arxiv.org/abs/2302.01973
- Low-resource survey, TOSEM, v3 Sep 2025: https://arxiv.org/abs/2410.03981
- MdEval, v2 Feb 2025: https://arxiv.org/abs/2411.02310
- Valim, "Why Elixir is the best language for AI", 5 Feb 2026: https://dashbit.co/blog/why-elixir-best-language-for-ai
- Clojure hobby benchmark: https://github.com/Naomarik/clojure-model-benchmark
- Julia LLM Leaderboard: https://github.com/svilupp/Julia-LLM-Leaderboard
- Posit R LLM evaluation: https://posit.co/blog/r-llm-evaluation-03 ; R pass@k study: https://arxiv.org/abs/2410.07793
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
- Type-constrained decoding, PLDI 2025: https://arxiv.org/pdf/2504.09246 ; 2026 re-run: https://arxiv.org/abs/2606.21619
- Type hints dissertation: https://digitalcommons.unl.edu/cgi/viewcontent.cgi?article=1284&context=computerscidiss
- mypy repair loop: https://arxiv.org/abs/2508.00422 ; enterprise agents, Jul 2026: https://arxiv.org/abs/2607.13080
- TOSEM AI coding tools study: https://dl.acm.org/doi/10.1145/3800582 ; TrickCatcher: https://aclanthology.org/2025.acl-long.20.pdf
- The Illusion of Safety, Aug 2026: https://arxiv.org/abs/2607.00107
- BashCoder-R1, 2026: https://arxiv.org/html/2606.27733 ; Bash in the Wild: https://dl.acm.org/doi/10.1145/3517193
- Claude Code issues: https://github.com/anthropics/claude-code/issues/75859 ; https://github.com/anthropics/claude-code/issues/88462
- IoT-SkillsBench, 2026: https://arxiv.org/html/2603.19583 ; EmbedAgent: https://arxiv.org/abs/2506.11003
- RustEvo², Mar 2025: https://arxiv.org/abs/2503.16922 ; GitChameleon 2.0: https://arxiv.org/abs/2507.12367
- VersiCode: https://arxiv.org/pdf/2406.07411 ; LibEvolutionEval: https://aclanthology.org/2025.naacl-long.348/
- Vercel, 27 Jan 2026: https://vercel.com/blog/agents-md-outperforms-skills-in-our-agent-evals
- Crate hallucination, Aug 2026: https://arxiv.org/html/2606.08444v2
- TypeScript 7: https://devblogs.microsoft.com/typescript/announcing-typescript-7-0/ ; Bun 1.4.3: https://bun.com/blog/bun-v1.4.3
- ty: https://astral.sh/blog/ty ; Zig: https://ziglang.org/download/index.json
- Rust build speed: https://www.lotharschulz.info/2026/07/23/editor-loop-fast-feedback-for-ai-coding-agents-with-hooks/ ; https://teamcadence.ai/presentations/agents-lie-2026-06/ ; https://github.com/5omeOtherGuy/iris-agent/issues/591 ; https://tamedtornado.com/guides/rust-builds-ai-coding-agents ; https://tuist.dev/blog/2026/11/13/rust-support
- Practitioner opinion on Go: https://lucumr.pocoo.org/2025/6/12/agentic-coding/
- GitHub Octoverse 2026, 28 Oct 2026: https://github.blog/news-insights/octoverse/octoverse-commits-pushes-reach-new-highs-in-2026-as-developers-build-with-agents/
- The Stack v2, Feb 2024: https://arxiv.org/html/2402.19173v1
- Owner repos: read-only git measurements of book-workbench, omarchy-auth-prompts, ggengine, globe-civ, pdomain, series-engine and quickshell on 2026-11-24.
