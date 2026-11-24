# How the industry chooses and changes languages

Researched on 2026-11-24 by parallel research agents; claims checked against primary pages that day. Labels: evidence vs opinion.

**The industry is moving toward typed languages and away from memory-unsafe ones, and agents are used most in the languages leading that move.** On GitHub, TypeScript has been the most-used language since August 2025. In 2026, TypeScript, Python and Rust each had AI involved in over 40% of merged pull requests: 44.1%, 41.1% and 40.4%. GitHub ties the move to agents, but its data shows a correlation, not a cause, and it does not measure how well agents do. The rewrites that worked had a stated reason beyond code quality, a test suite that could run against both versions, and a faithful translation or a one-piece-at-a-time plan. For a solo developer with agents, the lesson is to keep a small set of mainstream typed languages, treat tests as what makes a later port cheap, and read popularity rankings only for direction.

This note builds on [README.md](README.md) and [why-and-when-each-language.md](why-and-when-each-language.md), which already cover the Bun port, Codex CLI's move to Rust and the C++26 ballot. The shared web-search budget ran out part-way through the research. Later items were checked by opening known primary pages, and items that could not be opened are marked "(unverified)".

## What usage data shows

### Six sources, and what each one counts

| Survey | Edition | Key finding | Caveat |
|---|---|---|---|
| GitHub Octoverse | 2026, published 2026-10-28; data 2025-10-01 to 2026-09-30 | TypeScript first, then Python, then JavaScript. AI involved in 44.1% of merged TypeScript PRs, 41.1% Python, 40.4% Rust, 21.2% Java | Counts monthly contributors by a repo's main language. One account can count toward several languages |
| Stack Overflow Developer Survey | 2026, published 2026-10-06 | Top ten barely moved. Rust rose to 12th | Over 30,000 self-selected respondents who lean toward Stack Overflow users |
| JetBrains State of Developer Ecosystem | 2025, published 2025-10-15 | TypeScript had the biggest five-year rise. Go and Rust lead planned adoption | 24,534 developers in 194 countries. JetBrains says "some bias is likely present" toward its users, so Java and Kotlin read high |
| RedMonk | January 2026, published 2026-04-14 | JavaScript, Python, Java on top. TypeScript 6th, Go 12th, Rust 20th | Mixes GitHub PRs with Stack Overflow questions. RedMonk says it is "not a statistically valid measure" |
| IEEE Spectrum | 2025, published 2025-09-23 | Python first. JavaScript fell from 3rd to 6th | Weighted toward IEEE members. Its author says the signals are weakening |
| TIOBE | November 2026 | Python 20.86%, C 11.48%, Java 8.89%, C++ 8.35% | Counts search hits for "X programming", not code. TypeScript is not in its top 10 |

### GitHub shows TypeScript leading, with agents in the picture

TypeScript overtook Python and JavaScript on GitHub in August 2025. Octoverse 2025, with data to 2025-08-31, counted 2,636,006 monthly TypeScript contributors, up 66.6%, about 42,000 ahead of Python. Python had about 2.6 million, up 48%, and was the main language of 582,196 new AI repositories. Luau, a gradually typed language, grew over 194%.

Octoverse 2026 kept the same order. Between September 2025 and September 2026, TypeScript added 3.62M monthly contributors, Python 3.23M and JavaScript 1.82M. Community growth was 134% for TypeScript, 118% for Python, 162% for Rust, the fastest of the top languages, and 30% for Java. C# and C++ had AI in between about 21% and 34% of merged PRs. GitHub forecasts about 13.07M TypeScript, 12.56M Python and 7.42M JavaScript contributors by September 2027.

GitHub gives a reason, and it is an inference. In 2025 it wrote that developers are "shifting toward typed languages that make agent-assisted coding more reliable in production". It also says a 2025 study found 94% of LLM compilation errors were type-check failures. The figure matches Mündler et al., "Type-Constrained Code Generation with Language Models" (PLDI 2025, https://arxiv.org/abs/2504.09246), who measured it for TypeScript: "on average 94% of compilation errors result from failing type checks". The paper also says type-constrained decoding "reduces compilation errors by more than half".

### The TypeScript-and-agents finding is a correlation

Octoverse 2026 compared repositories created in 2026 with and without signs of agent use. TypeScript was the main language in 35% of the repos with agent signs, against 24% of the repos without them. For older repos the figures were 27% and 17%. The comparison is between two groups of repos, not between TypeScript and another language.

GitHub says developers working with agents "gravitate toward languages where agent output is easier to check." The data cannot separate two stories. Agents may push people toward TypeScript, or TypeScript-heavy web teams may simply have adopted agents first.

### The other surveys see growth but give no AI reason

Stack Overflow 2025 had Python up 7 points to 57.9% of 31,771 respondents, which it credited to AI, data science and back-end work. Rust use was 14.8%.

Stack Overflow 2026 listed JavaScript 62.0%, SQL 58.4%, HTML/CSS 58.2%, Python 58.0%, Bash/Shell 51.3%, TypeScript 43.8%, Java 27.6%, C# 27.1%, PowerShell 24.6% and C++ 24.3%. Its blog guesses that a White House memo on memory safety helped Rust. Of AI users, 66% use coding agents. Claude Code was named by about 66% of them and Copilot by 59%. Only 6.6% trust AI output for important decisions.

JetBrains 2025 put primary languages at Python 35%, Java 33%, JavaScript 26%, TypeScript 22% and HTML/CSS 16%. TypeScript, Rust and Go scored highest on its "Language Promise Index". Planned adoption was Go 11%, Rust 10%, Python 7%, Kotlin 6% and TypeScript 5–6%; JetBrains' blog and press coverage disagree on the last figure. PHP, Ruby and Objective-C keep declining.

RedMonk January 2026 moved C# up to tie PHP at 4th. Dart passed Rust to reach 18th, and Zig rose from 86th to 82nd. TIOBE November 2026 dropped Rust out of its top 10, which runs Python, C, Java, C++, C# at 3.39%, JavaScript at 2.42%, R, SQL, Visual Basic and Go.

### Question-based rankings are weakening

RedMonk, IEEE Spectrum and TIOBE all lean on public question or search traffic, and LLMs are draining it. IEEE Spectrum found Stack Exchange questions per week in 2025 were 22% of the 2024 level. Expect these rankings to lag and grow noisier from 2025 on.

TIOBE shows the problem most clearly. TypeScript leads GitHub but is missing from TIOBE's top 10, so TIOBE measures web mentions, not code being written. Every source except TIOBE agrees on direction: Python and TypeScript are growing, and Rust is rising from a small base.

## Rewrites and migrations

### Eight language changes and how they turned out

| Project | From → to | Year | Reason given | Outcome |
|---|---|---|---|---|
| TypeScript compiler | TypeScript → Go, as TypeScript 7 | Announced 2025-03, shipped 2026 | A port, not a rewrite, so behaviour stays the same. "Idiomatic Go strongly resembles the existing coding patterns." Garbage collection costs little in batch runs. Go makes walking the tree up and down over polymorphic nodes easy | Microsoft reports about 8–12x faster full builds. The team admits Go's JavaScript interop is weaker |
| Prisma ORM | Rust query engine → TypeScript plus a WASM query compiler | Announced 2025-01-30; production-ready from 6.16, default in 7 | Contributors needed both Rust and TypeScript. One binary per OS and OpenSSL version. Edge and serverless runtimes struggled. Data crossed JS → Rust → JS. Prisma does not blame Rust | About 3x faster queries and about 90% smaller bundle, by Prisma's figures. The vendor's query table has large gains, ties and regressions, and the new architecture changed the query compiler and the driver path along with the cross-language hop, so the gain cannot be credited to removing the hop alone |
| Ladybird browser | C++ → Swift chosen 2024-08, dropped 2026-02-18; Rust adopted 2026-02-23 | 2024–2026 | Swift's C++ interop and non-Apple support "did not materialize". Rust had been rejected in 2024 as "not great at C++ style OOP" | Swift cost about a year. The LibJS front end became about 25,000 lines of Rust in about two weeks with Claude Code and Codex, byte-identical across 52,898 test262 and 12,461 Ladybird tests. The code is not idiomatic yet |
| Bun | Zig → Rust | Shipped as 1.4.0 on 2026-08-20 | Use-after-free and double-free bugs. "Compiler errors are a better feedback loop than a style guide." A port by hand was estimated at a year | 535,496 lines of Zig became about 780,000 lines of Rust, ported with a pre-release Claude model and merged in 11 days, from 3 to 14 May 2026. The landed diff was +1,009,272 lines, because it counted rewrites along the way. About $165,000 was the pre-merge estimate at API prices. The Rust release, Bun 1.4, shipped on 2026-08-20. A TypeScript test suite of over 1M assertions checked it. 19 behaviour regressions and 128 old bugs fixed, as the project and InfoQ report them |
| fish shell | C++ → Rust | PR 2023-01-28; fish 4.0 on 2025-02-27 | Better tooling, rustup instead of old C++ compilers on LTS systems, safe threading. "Rust is cool. It's fun," which helps an unpaid project | 57K lines of C++ became 75K of Rust in about two years against a half-year estimate. 2,604 commits by over 200 authors. Cygwin support dropped; the C++ bridge was painful |
| Dropbox sync engine | Python → Rust | Published 2020-03-09 | A data model with no stable file IDs, concurrency that could not be tested, years-long onboarding | Four years. "Poor code quality alone isn't a great reason to rewrite a system." |
| Discord Read States | Go → Rust | Ported 2019-05; post 2020-02-04 | Go's forced collection every two minutes scanned a large cache and caused latency spikes | Spikes gone; latency, CPU and memory improved. Discord does not recommend rewriting everything in Rust |
| Figma multiplayer | TypeScript → Rust, hot part only | 2018-05-02 | Node was single-threaded and garbage-collection stalls froze whole workers | Worked for a small component with few dependencies. Networking stayed in Node because async Rust was immature |

Zig's creator, Andrew Kelley, called Bun's unreviewed result "slop" and disputes that Zig caused the bugs. That is opinion, and the port's quality is still debated. Codex CLI's move from TypeScript to Rust, over a Node 22+ install users found "frustrating or a blocker", is covered in [why-and-when-each-language.md](why-and-when-each-language.md).

### Ports that kept a test suite and translated faithfully first

The successful ports translated first and cleaned up later. TypeScript picked Go because a faithful port needs a target that looks like the source. fish kept the old structure on purpose, "resisting the temptation to clean up", so old and new code could be compared side by side.

A test suite that runs against both versions is what made each port believable. Bun's TypeScript suite, Ladybird's test262 and fish's own suite all ran against old and new code. Agents made the Bun and Ladybird ports fast. The tests made them trustworthy.

Small, self-contained pieces went first. Discord, Figma and Ladybird each started with one well-tested component before committing further.

Estimates ran long. fish guessed half a year and took about two. Dropbox took four years, and Ladybird lost a year to Swift. Agents shrink translation time, not the time it takes to learn that a language does not fit.

### Two languages cost more than either one

Prisma shows the cost of a second language most plainly. Its speed-up came with deleting a JS-to-Rust hop, not from a faster language, though the same change also replaced the query compiler and driver path, so the hop's share is unknown. Its contributors also had to know both languages, which narrowed who could help.

Other cases show the same cost. fish's worst pain was the bridge between C++ and Rust during the transition. fish lost Cygwin, and Prisma's per-platform binaries did not fit edge runtimes. Prisma ended up in the language its community already used.

### Same-language migrations suit agents best

Large agent-run migrations inside one language report big savings. A Google experience report from 2025-01-12 says LLMs "can reduce the time needed for migrations significantly". Its abstract gives no numbers; the often-quoted 80% of changed code written by AI and 50% time saved were not checked (unverified). Airbnb moved about 3,500 test files from Enzyme to React Testing Library in about six weeks against a 1.5-year estimate (unverified: the post returned 403). Amazon said in August 2024 that Amazon Q upgraded tens of thousands of Java apps to Java 17, saving about 4,500 developer-years and about $260M a year (unverified).

These share one shape: a clear target, existing tests, and many small changes that can be retried. That is the work agents do best.

## Memory-safety policy

Android has the strongest measured evidence. Google reported on 2025-11-13 that memory-safety bugs fell below 20% of Android vulnerabilities for the first time, from 76% in 2019. Android has about 5 million lines of Rust. Google counts about 0.2 memory-safety bugs per million lines of Rust, one pre-release bug in about 5 million lines, against "closer to 1,000" per million in its C and C++. Google calls this "a 1000x reduction", though 1,000 divided by 0.2 is 5,000; the two Google sentences do not multiply to 1000x. Rust changes had a 4x lower rollback rate and spent 25% less time in review. Google's summary: "the safer path is now also the faster one." Chromium has replaced its PNG, JSON and web-font parsers with Rust.

Linux has made Rust a permanent part of the kernel, according to DevClass's report of the December 2025 Maintainers Summit in Tokyo. Maintainers agreed Rust "is no longer experimental", and Miguel Ojeda wrote "the experiment is done". The LWN primary report was not fetched. The kernel will build with the Rust version in the latest Debian stable. Dave Airlie said DRM was about a year from requiring Rust for new drivers. Linux 7.0 on 2026-04-12 was reportedly the first release without the experimental label (unverified, one secondary source). The 2024–2025 maintainer disputes were not rechecked.

The US government advises against new C and C++ product lines. CISA and the FBI's "Product Security Bad Practices", v2.0 of 2025-01-17, calls new critical-infrastructure product lines in C or C++ a bad practice when memory-safe options exist. For existing products it says to "publish a memory safety roadmap by the end of 2025". Products whose support ends before 2030-01-01 are exempt. The guidance calls itself "non-binding" and "voluntary".

C++ chose profiles over a safe dialect, and profiles are not in C++26. Sean Baxter told The Register on 2025-09-16 that "Safe C++ is not being continued" and "Profiles won the argument". C++26 adds a hardened standard library and contracts, but safety profiles were left out, and the safety study group now targets C++29. The C++26 draft ballot concluded on 22 Oct 2026 and failed, so a new ballot is pending. WG21 paper P4433R0, dated 23 Oct, was written before its authors knew the result; it states the two ISO rules, two-thirds of P-member votes in favour and no more than a quarter of all votes negative, and gives no percentage. Later secondary accounts give 12 of 20 P-members in favour, 60%, and 9 of 22 votes negative, about 41%, so it missed both rules. ISO does not publish the per-body breakdown, so treat the tally as medium confidence. Details are in [why-and-when-each-language.md](why-and-when-each-language.md).

## How organizations decide

### Published policies and statements

| Organization | Rule or statement | Kind |
|---|---|---|
| Google Android | New native code in memory-safe languages; Rust is also the faster path | Policy with measured data |
| Google Chromium | Supports third-party Rust libraries, announced 2023-01-12 | Policy; page body not loaded (unverified detail) |
| Linux kernel | Rust is permanent beside C and assembly; DRM moving toward Rust for new drivers | Maintainer consensus, via DevClass |
| CISA and FBI | No new critical-infrastructure product lines in C or C++; memory-safety roadmap by end of 2025 | Non-binding guidance |
| TypeScript team | When porting, pick the target that matches the existing code's shape | Project FAQ, 2025-03-05 |
| Microsoft | Mark Russinovich, 2022: start no new C/C++ projects where a non-GC language is needed; use Rust. A 2025 post by Galen Hunt on removing C and C++ by 2030, later described as a research goal | Executive statements, opinion (unverified) |

### Innovation tokens set the budget for new technology

A company can afford only a few unproven technologies. Dan McKinley's "Choose Boring Technology" of 2015-03-30, still the most cited frame, says a company gets about three "innovation tokens", and each unproven technology spends one. It is opinion, but widely adopted. Boring means "well-understood capabilities and failure modes", not bad. Before adding something new, ask how you would solve the problem without it, and write down why the current stack costs too much. If the new thing replaces an old one, commit to migrating the old one.

Team size runs through the cases even though no study measures it. Prisma and fish chose by who could contribute. Dropbox counted years-long onboarding as a cost. The TypeScript team kept two codebases in step for a long time, which only a funded team can do. A solo developer has fewer tokens than a company, and each extra language adds a toolchain, a check step and a boundary.

### What agents change: evidence

- Agent use and TypeScript go together. TypeScript leads 35% to 24% in 2026 repos with and without agent signs, and AI is involved in 44.1%, 41.1% and 40.4% of merged PRs in TypeScript, Python and Rust against 21.2% in Java. This is correlation only; it shows neither what caused adoption nor how well agents did.
- Type-constrained decoding more than halves compilation errors in generated TypeScript, per Mündler et al., 2025.
- Agent-led ports of about 25,000 lines at Ladybird and about 780,000 lines at Bun worked when held to an existing test suite. Bun's pre-merge estimate at API prices was about $165,000.
- Public question traffic is collapsing, to 22% of the 2024 level in 2025. That thins the data that ranks languages and some of the data that teaches models about new releases.

### What agents change: opinion

- "Agents make the learning curve matter less." Ladybird and Bun are cited as proof, but both had expert owners steering hundreds of prompts, and Bun's result is disputed.
- "Agents favour mainstream typed languages." GitHub claims this, and IEEE Spectrum adds that new languages may struggle for lack of training data. It fits the data but is not proven.
- "Which language a program is vibe coded in ultimately becomes a minor detail," says IEEE Spectrum's author. The cases disagree: boundaries, platforms and contributors decided the outcomes.
- "Swapping languages removes bugs." Andrew Kelley argues that engineering effort removes bugs, not the language.

## Lessons for a solo developer working with agents

1. **Stay on mainstream typed languages.** The sources point to TypeScript, Python and Rust growing, though they count different things and share no common growth series, and agents are used most in them. Rare languages get weaker agent output and thinner help.
2. **Treat the type checker as the agent's first reviewer, not its last.** Types catch a share of errors. Tests decide whether the code is right.
3. **Write tests that do not depend on the implementation language.** Tests against a command line, an HTTP API or output files let a later port be checked the way Bun's and Ladybird's were. This is the cheapest insurance against a wrong first choice.
4. **When porting, translate faithfully first and clean up later.** Pick a target that looks like the source, as TypeScript did with Go. Keep the old structure so old and new can be compared, as fish did.
5. **Count the boundary, not just the language.** Prisma got faster after deleting a cross-language hop, along with other architecture changes. A second language in one component needs a measured reason.
6. **Port one self-contained, well-tested piece first.** Discord, Figma and Ladybird each did this before going further.
7. **Do not rewrite for code quality alone.** That is Dropbox's rule. Name the failure the new language fixes, such as garbage-collection pauses, memory bugs or an install that blocks users.
8. **Multiply time estimates.** fish took four times its estimate, and Ladybird lost a year to a language that did not deliver. Agents speed up translation, not the discovery that a language does not fit.
9. **Use a memory-safe language for new native code.** Android's numbers, the kernel's decision and CISA's guidance agree. Rust's lower rollback rate at Google shows it was not slower.
10. **Spend innovation tokens on purpose.** Before adding a language, write down why the current stack cannot solve the problem, and record the choice in a decision record.
11. **Check platform and install reach before switching.** fish lost Cygwin, Prisma's binaries broke on edge runtimes, and Codex CLI left Node over its install.
12. **Read rankings only for direction.** TIOBE leaves out the language that leads GitHub, and question-based rankings fade as people ask LLMs instead. Use Octoverse for what is being written and surveys for what people like.

## Not verified

- The web-search budget ran out after the first queries, so later items rely on opening known pages, and some could not be opened.
- Anders Hejlsberg's interview quote "We tried Rust, and it just wasn't feasible", from secondary reports.
- Airbnb's migration figures; the post returned 403.
- Amazon Q's Java upgrade figures of 4,500 developer-years and about $260M a year, from memory.
- Google's migration percentages of about 80% AI-written code and about 50% time saved, from memory.
- Microsoft statements by Mark Russinovich in 2022 and Galen Hunt in 2025, from memory.
- Chromium's Rust policy details; the page body did not load.
- Linux's permanent-Rust decision, checked only through DevClass's report, not LWN. Linux 7.0 as the first release without the experimental label rests on one secondary source. The 2024–2025 kernel Rust disputes were not rechecked.
- Turso's Rust rewrite of SQLite, Codex CLI follow-up results and a 2026 JetBrains survey were not researched.
- Stack Overflow 2026 admired-language figures, including Rust's 67.4% in the existing note.
- The C++26 ballot tally of 12 of 20 P-members and 9 of 22 negative votes, which rests on secondary accounts.
- Bun's 19 behaviour regressions and 128 fixed bugs, as reported by the project and InfoQ, not recounted.

## Sources

- https://github.blog/news-insights/octoverse/octoverse-commits-pushes-reach-new-highs-in-2026-as-developers-build-with-agents/ (2026-10-28, updated 2026-11-06)
- https://github.blog/news-insights/octoverse/octoverse-a-new-developer-joins-github-every-second-as-ai-leads-typescript-to-1/ (2025-10-28, updated 2026-02-28)
- https://www.techrepublic.com/article/news-github-octoverse-2026-typescript-rust/ (2026, secondary)
- https://stackoverflow.blog/2026/10/06/the-results-of-the-2026-developer-survey-are-here/ (2026-10-06)
- https://survey.stackoverflow.co/2026/technology (2026)
- https://survey.stackoverflow.co/2025/technology (2025)
- https://blog.jetbrains.com/research/2025/10/state-of-developer-ecosystem-2025/ (2025-10-15)
- https://www.theregister.com/2025/10/21/massive_jetbrains_dev_survey/ (2025-10-21)
- https://redmonk.com/sogrady/2026/04/14/language-rankings-1-26/ (2026-04-14)
- https://spectrum.ieee.org/top-programming-languages-2025 (2025-09-23)
- https://www.tiobe.com/tiobe-index/ (November 2026)
- https://arxiv.org/abs/2504.09246 (Mündler et al., 2025-04-12, revised 2025-05-08)
- https://github.com/microsoft/typescript-go/discussions/411 (2025-03-05)
- https://devblogs.microsoft.com/typescript/announcing-typescript-7-0/ (2026-07-08)
- https://thenewstack.io/microsoft-typescript-devs-explain-why-they-chose-go-over-rust-c/ (2025-03)
- https://www.devclass.com/ai-ml/2026/01/28/typescript-inventor-anders-hejlsberg-ai-is-a-big-regurgitator-of-stuff-someone-has-done/4079582 (2026-01-28)
- https://www.prisma.io/blog/from-rust-to-typescript-a-new-chapter-for-prisma-orm (2025-01-30)
- https://www.prisma.io/blog/announcing-prisma-orm-7-0-0 (2025)
- https://www.infoq.com/news/2026/01/prisma-7-performance (2026-01)
- https://www.theregister.com/2026/02/23/ladybird_goes_rusty/ (2026-02-23)
- https://simonwillison.net/2026/Feb/19/ladybird/ (2026-02-19)
- https://ladybird.org/newsletter/2026-02-28/ (2026-02-28)
- https://bun.com/1.4 (2026-08-20)
- https://bun.com/blog/bun-in-rust (port account: 535,496 Zig lines, merged 3–14 May 2026, about 780,000 Rust lines)
- https://bun.com/blog/bun-v1.4 (2026-08-20)
- https://www.infoq.com/news/2026/09/bun-AI-rewrite-zig-rust-4-months/ (2026-09)
- https://www.theregister.com/devops/2026/07/14/zig-creator-calls-buns-claude-rust-rewrite-unreviewed-slop/5270743 (2026-07-14)
- https://www.infoq.com/news/2025/06/codex-cli-rust-native-rewrite (2025-06)
- https://fishshell.com/blog/rustport/ (2024-12-28)
- https://lwn.net/Articles/1012269/ (2025)
- https://dropbox.tech/infrastructure/rewriting-the-heart-of-our-sync-engine (2020-03-09)
- https://discord.com/blog/why-discord-is-switching-from-go-to-rust (2020-02-04)
- https://www.figma.com/blog/rust-in-production-at-figma/ (2018-05-02)
- https://blog.google/security/rust-in-android-move-fast-fix-things/ (2025-11-13)
- https://security.googleblog.com/2023/01/supporting-use-of-rust-in-chromium.html (2023-01-12, body not loaded)
- https://www.devclass.com/development/2025/12/15/rust-boosted-by-permanent-adoption-for-linux-kernel-code/1725322 (2025-12-15)
- https://www.techtimes.com/articles/325592/20260826/linux-35-rust-now-permanent-kernel-after-memory-bugs-drove-80-percent-cves.htm (2026-08-26, secondary)
- https://www.cisa.gov/resources-tools/resources/product-security-bad-practices (v2.0, 2025-01-17)
- https://www.open-std.org/jtc1/sc22/wg21/docs/papers/2026/p4433r0.pdf (2026-10-23, written before the ballot result was known)
- https://andreasfertig.com/blog/2026/11/cpp26-dis-failed-how-does-cpp-survive/ (2026-11, secondary account of the tally)
- https://dhdtech.io/blog/the-vote-failed-on-arithmetic-not-on-the-argument/ (secondary account of the tally)
- https://www.prisma.io/blog/prisma-orm-without-rust-latest-performance-benchmarks (vendor query table)
- https://arxiv.org/abs/2501.06972 (Google, 2025-01-12)
- https://mcfunley.com/choose-boring-technology (2015-03-30)
