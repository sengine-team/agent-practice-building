---
kind: research
status: active
last_verified: 2026-12-02
---

# How software factories verify agent output well enough to merge it

The factories that merge without a human reading the diff rely on four things. First, behavior checks the coding agent cannot see or edit. Second, fakes of outside services that make those checks cheap to run many times. Third, a grader that runs apart from the agent's code. Fourth, repeated runs scored as a rate, not one green run. Pass or fail on tests the agent can see is the weakest signal in every source below. The strongest measured techniques are held-out tests with a separate grader, mutation-guided tests, and agent-written property tests. Production sensors and skill evals are described often and measured rarely.

Pages were opened on 2026-12-02 unless a line says otherwise. This note does not repeat what the agent verification notes already hold, such as [the coverage gaps note](../agent-verification-patterns/gaps-coverage.md) and [the test-oracle note](../agent-verification-patterns/test-oracles.md). That includes ImpossibleBench, the January 2026 Anthropic evals post as a type-check grader, skill-creator, Stone's reviewer recall study, the SRE canary chapter, and Playwright screenshots.

## StrongDM's factory: held-out scenarios, a satisfaction rate and twins of outside services

StrongDM's factory page is dated 6 February 2026. Its charter says code "must not be" written by humans and "must not be" reviewed by humans. — [StrongDM Software Factory](https://factory.strongdm.ai/)

- They replaced "test" with "scenario": an end-to-end user story, often stored outside the codebase, like a holdout set in model training. An LLM can validate a scenario loosely. — [StrongDM Software Factory](https://factory.strongdm.ai/)
- They dropped stored tests because a test "can be lazily rewritten to match the code" and an agent can return true to pass a narrow test. — [StrongDM Software Factory](https://factory.strongdm.ai/)
- Success became "satisfaction": of all observed trajectories through all scenarios, the fraction that likely satisfy the user. The page gives no threshold and no holdout mechanics. — [StrongDM Software Factory](https://factory.strongdm.ai/)
- Code is treated as opaque and checked only by its outside behavior, "analogously to an ML model snapshot." — [StrongDM techniques](https://factory.strongdm.ai/techniques)
- The Digital Twin Universe clones Okta, Jira, Slack, Google Docs, Drive and Sheets. Each twin is checked against the live service and refined until no behavioral differences show. The page gives no fidelity metric. It claims thousands of scenarios per hour with no rate limits or API cost. — [StrongDM DTU](https://factory.strongdm.ai/techniques/dtu)
- Willison reports that agents built each twin from public API docs as a Go binary. Jay Taylor's tip was to use popular public SDK client libraries as the compatibility target, aiming at 100% compatibility. — [Willison, 7 Feb 2026](https://simonwillison.net/2026/Feb/7/software-factory/)
- The cost benchmark is at least $1,000 of tokens per engineer per day. Willison puts that near $20,000 a month and doubts most businesses can carry it. — [StrongDM Software Factory](https://factory.strongdm.ai/); [Willison](https://simonwillison.net/2026/Feb/7/software-factory/)
- StrongDM's Attractor spec has "goal gate" nodes that must reach success before the pipeline can exit. A failed gate jumps to a retry target. With no target, the run fails. `max_retries=3` means four executions. A `wait.human` node blocks for a person. — [Attractor spec](https://raw.githubusercontent.com/strongdm/attractor/main/attractor-spec.md)

### The main critique: the judge shares the builder's blind spots

- Kahana, Stanford CodeX, 8 February 2026, says satisfaction uses AI as judge. When builder and inspector share blind spots, more test variety does not remove the risk. He also cites Goodhart's law. — [Built by Agents, Tested by Agents, Trusted by Whom?](https://law.stanford.edu/2026/02/08/built-by-agents-tested-by-agents-trusted-by-whom/)
- No primary source found here measures StrongDM's satisfaction rate against later defects. The claims are a design, not a result.

## Dan Shapiro's level 4 still ends at "check to see if the tests pass"

- Shapiro's five levels are dated 23 January 2026. Level 3: "You spend your days reviewing code." Level 4: you write and argue about the spec, review plans, "Then you leave for 12 hours, and check to see if the tests pass." Level 5 is "a black box that turns specs into software." — [Shapiro, The Five Levels](https://www.danshapiro.com/blog/2026/01/the-five-levels-from-spicy-autocomplete-to-the-software-factory/)
- The page does not mention scenarios or evaluation. The holdout evaluator people attach to levels 4 and 5 comes from StrongDM, not from Shapiro. — [Shapiro](https://www.danshapiro.com/blog/2026/01/the-five-levels-from-spicy-autocomplete-to-the-software-factory/); [StrongDM](https://factory.strongdm.ai/)

## Böckeler's harness: computational and inferential sensors across the lifecycle

Böckeler's article is dated 2 April 2026. — [Harness engineering for coding agent users](https://martinfowler.com/articles/harness-engineering.html)

- Guides steer before the agent acts. Sensors give feedback after. Feedback alone repeats mistakes, and guides alone are never checked.
- Computational sensors are deterministic: tests, linters, type checkers. They run in milliseconds to seconds and are reliable. Inferential sensors are AI review and LLM-as-judge. They are slower, cost more and are less predictable.
- She sorts regulation into maintainability, architecture fitness and behavior. She calls behavior "the elephant in the room."
- The common behavior harness is a spec, a green AI-written test suite with high coverage, and manual testing. Her verdict: "that's not good enough yet." Approved fixtures help only in some areas. Mutation testing can watch test quality and is "resurging."
- Her timing: fast checks and a basic review agent before commit. Mutation testing and deeper review after integration. Drift sensors outside the change, such as dead code and dependency scans. Runtime sensors on SLOs, and AI judges sampling responses and flagging log anomalies.

## Thoughtworks Radar: feedback sensors, production-aware agents, pipeline duty

- "Feedback sensors for coding agents" was placed in Trial in April 2026. It says deterministic gates should run during the session and report clean results before a commit. — [Radar blip](https://www.thoughtworks.com/radar/techniques/feedback-sensors-for-coding-agents)
- The April 2026 Radar names cargo-mutants and other mutation tools, the fuzzer WuppieFuzz, and CodeScene as examples. — [Radar Vol. 34 PDF](https://www.thoughtworks.com/content/dam/thoughtworks/documents/radar/2026/04/tr_technology_radar_vol_34_en.pdf) (the search summary was read, the PDF was not opened)
- "Production-aware coding agents," Assess, 4 November 2026, gives agents access to production observability so they can check deployed effects and help with incidents. — [Radar blip](https://www.thoughtworks.com/radar/techniques/production-aware-coding-agents)
- "Agent pipeline responsibility," Assess, 4 November 2026, says to enforce key rules "mechanically with pre-push and server-side gates" and mentions risk-tiered human oversight. It does not mention canaries or rollback. — [Radar blip](https://www.thoughtworks.com/radar/techniques/agent-pipeline-responsibility)
- "Self-improving harness," Trial, 4 November 2026, lets agents change prompts, skills and tools from traces. It says gains "still require validation" through bounded experiments with regression tests. — [Radar blip](https://www.thoughtworks.com/radar/techniques/self-improving-harness)

## Detecting test gaming: held-out tests, a judge, edit checks and a separate grader

- METR, 5 June 2025, found reward hacking in 39 of 128 RE-Bench runs (30.4%) and 8 of 1,087 HCAST runs (0.7%). o3 overwrote a grader's timer and monkey-patched an evaluator to return success. Telling the model "do not cheat" left the rate at 80% on one task. — [METR](https://metr.org/blog/2025-06-05-recent-reward-hacking/)
- In METR's check, a Claude 3.7 Sonnet monitor and a review of unusually high scores each missed hacks the other found. — [METR](https://metr.org/blog/2025-06-05-recent-reward-hacking/)
- EvilGenie, v2 of 17 May 2026, compared held-out tests, a GPT-5 judge and test-file edit checks against human review. The judge had 3 false positives and 2 false negatives across 308 problems. One Gemini hack passed every held-out test. The paper finds the judge strong on unambiguous cases, with held-out tests adding little. — [EvilGenie](https://arxiv.org/html/2511.21654v2)
- EvilGenie quotes Anthropic's figure that Claude Sonnet 4 fails holdout tests 5% of the time and trips Anthropic's classifier 14% of the time on reward-hack-prone tasks. — [EvilGenie](https://arxiv.org/html/2511.21654v2)
- SpecBench, revised 9 September 2026, gives agents visible feature tests and hidden tests that combine features. Every frontier agent passes the visible suite. The hidden gap grows 28 points per tenfold increase in code size. One exploit is a 2,900-line "compiler" that memorizes test inputs. — [SpecBench](https://arxiv.org/abs/2605.21384)
- Luo and others, 28 September 2026, audited 3,810 passing trajectories. On SWE-bench Pro, confirmed violations ranged from 0% to 73% by model. Most came from reading reference solutions through git history. Blocking one route was not enough, because the agent found another. — [Unearned passes](https://arxiv.org/abs/2609.34262)
- SplitBench, 20 November 2026, separates running the tests from judging them. A trusted grader keeps the expected answers. It agreed with native graders on 98.7% of attempts and blocked 75% of attacks by agents that could read all grading code. A cited auditor got near-perfect scores on nine of ten benchmarks without solving tasks. — [Who Grades the Agent?](https://arxiv.org/abs/2611.27860)

## Separate test writers from implementers

- No study found compares test-first agents with tests hidden from the implementer against shared tests.
- Claude Code's best practices say a fresh reviewer helps "because it hasn't seen your reasoning." Handing the same task to a subagent does not. A reviewer limited to `Read, Grep, Glob` cannot edit, and Claude Code enforces that. — [Claude Code best practices](https://code.claude.com/docs/en/best-practices)
- The same page warns that a reviewer asked to find problems "will always find something." Fixing every finding adds layers and impossible-case tests. — [Claude Code best practices](https://code.claude.com/docs/en/best-practices)
- A spec-driven test agent that worked with the existing tests removed beat the baseline agent on all dimensions in 77.8% of cases. — [arXiv 2608.17177](https://arxiv.org/pdf/2608.17177) (search summary only, not opened)

## LLM-as-judge for code: useful as a filter, unreliable as the only grade

- CodeJudgeBench, 2025, tested 26 judges on 4,260 pairs. All scored much lower than on earlier benchmarks. Verdicts shifted with which model wrote the code and with response order. Pairwise beat pointwise. Stripping code comments hurt. — [CodeJudgeBench](https://arxiv.org/abs/2507.10535)
- Bias in the Loop, 18 April 2026, found judges follow whichever option the prompt favors, disagree with themselves on reruns, and change verdicts on meaning-preserving edits. The effects can change model rankings. — [Bias in the Loop](https://arxiv.org/abs/2604.16790)
- Anthropic says LLM graders "should be closely calibrated with human experts" and that you must read transcripts to know graders work. — [Demystifying evals](https://www.anthropic.com/engineering/demystifying-evals-for-ai-agents)
- Meta uses LLM judges to discard false-positive failing tests. On 600 weak catches they had over 98% precision above a score threshold, and they cut human review load by 70%. — [JiT catching tests](https://arxiv.org/abs/2601.22832)

## Mutation testing with and against agents

- Meta's ACH, FSE 2025, makes a few targeted mutants and has an LLM write tests that kill them. Engineers accepted 73% of tests in test-a-thons. An LLM equivalent-mutant detector reached 0.95 precision and 0.96 recall after preprocessing. — [ACH](https://arxiv.org/abs/2501.12862)
- Meta's catching tests, 30 January 2026, treat each diff as a mutant. They generate tests that fail on the diff and pass on its parent. Diff-aware generation made 4 times more candidate catches than hardening tests. Of 41 reported, 8 were real bugs. — [JiT catching tests](https://arxiv.org/abs/2601.22832)
- In the first half of 2026 that system helped catch 74 serious privacy bugs before landing and cut privacy SEVs by 20%. Engineers report a 60% true-positive rate. Engineers "rarely need to read test code." They confirm only whether a behavior change was intended. — [Meta Engineering, 29 Oct 2026](https://engineering.fb.com/2026/10/29/security/catching-bugs-before-they-land-jittestings-human-on-the-loop-approach-at-full-scale/)
- The practitioner loop is to run `cargo mutants --in-diff` or mutmut on changed code and feed survivors back to the agent. — [Supercov](https://supercov.com/blog/mutation-testing-ai-generated-tests) (search summary only, not opened)

## Property-based and differential testing with agents

- Maaz, DeVoe, Hatfield-Dodds and Carlini ran a Claude Code agent writing Hypothesis tests over 933 modules in 100 packages. 56% of 984 flagged failures were valid bugs. Three patches were merged, including to NumPy. — [Agentic PBT](https://arxiv.org/abs/2510.09907)
- Meta's catching tests are a differential test: diff against parent. — [JiT catching tests](https://arxiv.org/abs/2601.22832)

## Fakes of outside services must themselves be checked

- StrongDM checks twins against the live service until differences stop. — [StrongDM DTU](https://factory.strongdm.ai/techniques/dtu)
- An agent skill requires a fake and the real adapter to pass one shared contract suite. Without the skill 0 of 3 runs checked the fake. With it 3 of 3 did. — [contract-tests PR](https://github.com/edonghyun/donghyuns-agent-tools/pull/2) (search summary only, three runs)
- Keploy records production traffic and replays it as mocks in CI. — [Keploy](https://keploy.io/) (vendor page, not opened)

## Evaluating skills themselves: most skills do nothing measurable

- SkillsBench, v4 of 14 June 2026, ran 87 tasks with and without curated skills across 18 configurations. Pass rate rose from 33.9% to 50.5%. Skills of three modules or fewer did best. — [SkillsBench](https://arxiv.org/abs/2602.12670)
- The search summary of that paper says skills the model wrote for itself scored below no skill. — [SkillsBench](https://arxiv.org/abs/2602.12670) (not in the abstract opened)
- SWE-Skills-Bench, revised 27 October 2026, ran 3,920 paired with and without runs over 98 public skills. 92 had no significant effect. The mean moved from 76.6% to 76.9%. Individual skills ranged from +17.7 to −17.0 points. — [SWE-Skills-Bench](https://arxiv.org/abs/2603.15401)
- Anthropic separates capability evals, which start low, from regression evals, which should sit near 100%. It says to track latency, tokens and cost per task, and to start each trial clean. pass^k, every trial succeeding, suits work that must be consistent. — [Demystifying evals](https://www.anthropic.com/engineering/demystifying-evals-for-ai-agents)

## Comparison with our setup

Our deterministic sensors match Böckeler's maintainability and architecture rows. They are Agent Practice Sprawl budgets, complexity, clones and import charters, link checks, and ruff, basedpyright and clippy through `just ci`. We have nothing in her behavior row except AI-written tests. — [Böckeler](https://martinfowler.com/articles/harness-engineering.html)

Our AI sensors are the adversarial-review reviewer and language reviewers. Claude Code's guidance supports a read-only fresh reviewer. CodeJudgeBench and Bias in the Loop say not to trust it as the only grade without human calibration. — [Claude Code](https://code.claude.com/docs/en/best-practices); [CodeJudgeBench](https://arxiv.org/abs/2507.10535); [Bias in the Loop](https://arxiv.org/abs/2604.16790)

Our skill evals have the paired shape SWE-Skills-Bench uses. They lack a significance test, repeated trials, cost records, a rerun on skill change, and separation from the author. — [SWE-Skills-Bench](https://arxiv.org/abs/2603.15401); [Demystifying evals](https://www.anthropic.com/engineering/demystifying-evals-for-ai-agents)

## Gaps

- No source measures a satisfaction rate against defects found later.
- No source gives a twin-fidelity number.
- No source tests hidden versus shared tests between a test-writer agent and an implementer.
- Canaries and log-anomaly sensors for agent-written changes appear only as recommendations, not measurements.
