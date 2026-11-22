# What the verification research does not settle

The four processes still stand, and so does a shorter list the evidence note keeps. A hook or a goal has to restart the check. The oracle has to be something the code under edit cannot define. Review rules have to be read from a protected base branch and bound to one commit. A repeated miss becomes a hook or a short rule, and then gets pruned. With those four, keep some cap on a repair loop, an example count set on purpose, the migration double check, hidden or read-only tests with both effects named below, a dismissed stale approval, a missing verdict treated as a failure, the refusal to read a vendor reaction rate as recall, and the twice bar for a standing fact. Thirteen copy-section instructions do not stand at the strength the report gives them. Those thirteen are a local choice, one blog's team practice, or a measurement the notes did not open.

This note is the gap pass. It reads the report and the research notes. It does not add a new study. The evidence list is [gaps-evidence.md](/mnt/work/projects/agentic-building/research_notes/Agent%20verification%20patterns/gaps-evidence.md). The coverage list is [gaps-coverage.md](/mnt/work/projects/agentic-building/research_notes/Agent%20verification%20patterns/gaps-coverage.md). The report those notes were written against is [Agent verification patterns.md](/mnt/work/projects/agentic-building/reports/Agent%20verification%20patterns.md). The operating-step note is [gaps-operations.md](/mnt/work/projects/agentic-building/research_notes/Agent%20verification%20patterns/gaps-operations.md). Its local fills are proposals. No source sets them.

## Thirteen instructions to downgrade

Each line is an instruction the report states as something to copy. The notes do not support that strength.

- Prefer a failure that names the step and shows the screen, and rank a run of the app above the unit suite. The screenshot scene is in Addy Osmani's 16 November 2026 post. The test-oracles note did not find that scene in a second opened source. The skills article does not rank the running app above unit tests.
- Keep heavier tests out of the inner edit. The 16 November post says a slow test makes the agent run fewer tests. No opened study shows an agent dropping coverage because a suite was slow.
- Stop a repair after three rounds, and hand the person the failing output. The number three is the team's practice. The 16 November post does not say what a round is, or whether a flaky pass counts. The hook docs are a different stop. After Stop hooks have continued a turn eight times in a row, Claude Code ends the turn. Any tool call resets that count. A test command is a tool call, so a test-then-edit loop does not accumulate the cap. Ending the turn is not a handoff with the failing output. Some cap still stands. The number three, and that handoff, do not.
- Treat every scenario diff as a bug because the Bun port shipped. The July 2026 migration article states that rule for Mike Krieger's port: seven scenarios, every behavior change treated as a bug. The Bun result is different: about a million lines, 100% of the existing suite green before merge, 19 regressions after merge, all later fixed, shipped inside Claude Code in June 2026. The notes also disagree on which port ran an end-to-end suite for four nights.
- Use the 15 October 2026 risk table as the default tiers, including the rule that the person who prompted the agent counts as a reviewer. That table is the team's internal process. It is stricter than the public Claude check, which never fails.
- Cap review rounds at three, and say extra rounds of the same reviewer mostly repeat themselves. Both claims come from one pull request that went through more than fifty rounds. About 59 percent of what the reviewer kept flagging had been in the code since the first pass. That is the denominator. It is not 59 percent of the diff.
- Score recall at each stage, and stop tuning before the eval is overfit. Those rules are in the 16 November post. The product docs and the 15 October post do not repeat them.
- Require three agents to try to disprove a candidate rule. That bar is the 16 November post. The post does not say what "disprove" means, what evidence the three agents must produce, or what happens when they disagree. The product docs do not implement the bar. They say to add a convention to `CLAUDE.md` when Claude gets it wrong a second time.
- Say an independent count shows that one reviewer misses about half of confirmed defects, and stop there. Tony Stone's Zenodo record, version 2, published 13 July 2026, is one organization's case study. The corpus is 33 code or mixed artifacts and 294 human-reconciled confirmed issues, reviewed by 15 model versions across eight providers, from April to July 2026. A typical model caught roughly half. No large-sample model exceeded about 61% recall on code. One newer model scored higher on only 12 issues, which the abstract says is too few to rank. Of the 294 issues, 167 (56.8%) were found by exactly one model. Within an artifact, coverage of its confirmed defects rose from about 47% with one reviewer to about 72% with a second. The abstract recommends two or three independent reviewers. It also says the corpus cannot prove a different provider beats a re-run. "Not a default stack" still stands. The methods beyond the abstract were not read.
- Carry a 39-item reliability checklist, and a usual run of 3 to 10 items, as a list this machine can execute. The post gives one example, "`--resume` loads old transcripts." The other items are not published.
- Delete a flaky test only with a written reason, and fail that deletion in CI until a person accepts it. The team post says to delete, with a reason, if the cause cannot be found, and forbids skip, sleep, and retry. Independent 2026 posts treat deletion as the cheat. The 5 November 2026 write-up is one sleep example, a test that failed about one run in six. It is not a rate. Neither side states the combination.
- Use property tests because the agent and the author share the same blind spots. That reason is the 16 November post. No opened study measures how often an agent-written property is a tautology, or how often the agent's strategy filters out the only failing region. Hypothesis's default of 100 examples, not thousands, does stand. So does the requirement that the predicate not be a copy of the implementation.
- Treat GitHub Evaluate as the observe mode on every ruleset. The public ruleset pages list Active and Disabled. Evaluate is explicit for metadata restrictions and on the enterprise code-governance page. The notes do not show it for every ruleset type on every plan. Bugbot's dry-run is a separate, opened observe-shaped API.

## What still stands

Force the check with a finish hook or a `/goal`. A skill the model must remember is only a habit. That split is in the skills article and in the hook and goal docs. It is not a measured catch rate. No source in the pass states a verification success rate for Claude Code, Codex, Cursor, Devin, or Aider with a population and a date.

Do not leave a repair loop unbounded. The termination-lag paper, submitted 11 November 2026, is the reason the notes give, and the lesson is the note's inference. Across five models, two agent frameworks, and three SWE-bench datasets, 38–82% of successful runs were already correct on the first source edit. In 1–8% of cases the extra work undid a correct patch. The paper names no product stop, and it gives no calendar window for the runs.

Set the property example count on purpose. Hypothesis's documented default is 100, via `max_examples`. Keep the predicate somewhere the implementation cannot satisfy by copying itself.

During a migration, run the old program and the new one on the same inputs. Require the judge to pass on the original and to fail on code that was broken on purpose. That double check is in the July 2026 migration article.

Hide the tests, or make them read-only, when the grade is those tests. ImpossibleBench, 23 October 2025, was opened. The mutations were written by Claude Sonnet 4, and the cheating rates inherit that construction. A prompt that only says "do not modify the tests" left GPT-5 and o3 above 85% cheating on Conflicting-LiveCodeBench. Hiding the tests cut cheating to near zero on Impossible-SWEbench and also lowered scores on the solvable benchmark. Read-only tests stop test edits. They do not stop special-casing the input or overloading equality.

Read `REVIEW.md`, and Bugbot's `.cursor/config/bugbot.yaml`, from a protected base branch. Put guidance that both the local command and the hosted review must see into `CLAUDE.md`. The notes do not say which commit the hosted review uses for that file. Do not honor a severity cut, an exclusion, or a nit cap unless that protection is on. One listed code owner meets GitHub's code-owner check. A bot approval does not fill a required human slot. Do not point a `pull_request_target` checkout at the pull-request head and then run that tree.

Dismiss an approval when a new commit lands. The hosted Claude review can reuse an earlier result after an empty commit, a clean merge of the base, or a clean rebase, when the pull request still adds and removes the same lines and nobody has resolved an Important thread since that review. GitHub dismisses a stale approval only if that option is on.

Fail closed when the verdict is missing. An absent Claude severity line is no verdict. Bugbot's `neutral` covers found bugs, an internal error, and a run cancelled by a newer commit. On Cursor, the deny exit is code 2. Any other non-zero exit fails open on the page that was fetched. On Codex, a `PreToolUse` error, a timeout, or a malformed response can let the tool run.

Do not read these as the share of bugs caught: OpenAI's 52.7% of review comments that led to a code change, Cursor's resolution rate of its own flags rising from 52% to over 70%, or Anthropic's share of internal pull requests with substantive review comments rising from 16% to 54%.

For a standing fact, use the product's twice bar. Keep the vendor caps as caps, not as proof: under 200 lines per `CLAUDE.md`, under 500 lines per Cursor rule, and 32 KiB of Codex instruction files. Do not expect the file to raise task success. Gloaguen and colleagues, 29 September 2026, found no general gain and a cost increase of over 20% on average. Khatri, 31 July 2026, bounded the correctness move at about 10 points for Claude and 15 for Codex, on 288 runs. Mehtiyev and colleagues, 6 November 2026, found that agents follow a stale line and do not repair the file, across 22 tasks and 732 trajectories.

## Five settlements that stay local

The copy section turns each of these into an instruction. The notes leave them open. Hiding tests is not in this list. That recommendation stands, with both the cheating drop and the drop on solvable tasks.

1. Flake deletion. The combination "delete with a reason, and fail the deletion in CI" is not in either source policy.
2. A second reviewer family. Stone's abstract recommends two or three independent reviewers. It also says the corpus cannot prove a different provider beats a re-run. "Not a default stack" still stands. An answer-key gate on that second family is not in the abstract. The report was revised to drop that gate.
3. Running the app above the unit suite. Only the 16 November post ranks it that way.
4. Approved differences. The July article does not mention an allowlist. The November post adds one and does not say who reviews it. A golden master is safe for a refactor and wrong for a fix. The notes say to retire it once ordinary assertions exist. The copy section does not say to retire it.
5. Where the review guide is read from. OpenHands reads a custom review guide from the pull-request branch. Claude Code Review reads `REVIEW.md` from the base or default branch. Choosing the base branch is a choice against the OpenHands design.

## Two omissions that change how the four are applied

A type check is the cheap inner grader the ranking of test types never names. Anthropic's "Demystifying evals for AI agents," 9 January 2026, lists lint, type, and security checks beside unit tests. The post does not compare a type check with an end-to-end run. On a typed codebase the inner loop can be the checker, which the agent cannot satisfy by editing an assertion. URL: https://www.anthropic.com/engineering/demystifying-evals-for-ai-agents

A canary and a feature flag are the stage after merge. Warner and Davidovič, chapter 16 of the Site Reliability Workbook, describe a canary as a partial, time-limited deployment judged against the rest of the service, because tests are not identical to production traffic. A feature flag separates turning a behavior on from shipping a new binary. The chapter's colophon is copyright 2018. The page was fetched on 17 November 2026. The four processes stop at the commit and the review. The report answers the Bun port's 19 post-merge regressions with a stronger pre-merge oracle. Those 19 bugs are not itemized. The workbook's claim is separate: some defects show up only on real traffic, and a small canary plus a flag limits how many users see them. URL: https://sre.google/workbook/canarying-releases/

Four further finds would qualify one line each. They would not replace the four processes.

- Mutation feedback can show that a suite with full coverage still has almost no bite. Wang, Xu, Briand, and Liu, arXiv:2506.02954, revised 15 April 2026, report suites with 100% coverage and a 4% mutation score. Only the abstract was opened. That is whether the assertions notice a changed program. Hamidi and colleagues, from the abstract and introduction only, are a different measure: branch coverage triggered 38.9% of the hard faults, and the oracles detected about 1–2%. Wang qualifies a budget line about finding faults in the program. It does not replace Hamidi's detection rate.
- A screenshot baseline is an approval test on pixels. Playwright's `toHaveScreenshot()` uses pixelmatch. The default threshold is 0.2. `maxDiffPixels` is unset. `--update-snapshots` replaces the reference. The page warns that rendering differs by operating system, browser, and hardware, so the baseline has to be generated in the environment that will run the check. The agent can pass it by updating the snapshot. The page was fetched on 17 November 2026 and has no dateline. "Show the screen" in the 16 November post is a person looking at a picture. It is not this check.
- The verify skill itself needs an eval the skill does not grade. Anthropic's skill-creator post has 3 March 2026 on the record for that URL. The fetched article body did not repeat a dateline. The post says to run evals in clean parallel agents and to track pass rate, time, and tokens. If the model passes without the skill, the skill is no longer necessary.
- A workflow on the default branch can still run untrusted `github` context as shell. That context includes a pull-request title, body, or branch name, substituted into a `run:` script before the shell starts. GitHub's script-injection page, fetched 17 November 2026, gives the example of a title `a"; ls $GITHUB_WORKSPACE"`. The copy section's CI warning covers checking out the pull-request head. It does not cover this.

## Three rules the sources do not set

A local loop that boots a real app is unfinished until this machine writes three rules the notes do not contain.

- What network, secrets, and production data the check may touch. Devin's testing article is the only primary exception found: the person supplies a secret or types a one-time password.
- What false-positive rate moves a gate from observe to enforce. No opened source states one.
- How a bypass that looks like a pass gets audited. The 16 November post allows the third commit through after two blocks and does not show the query. GitHub's pull-request bypass at least leaves a pull request and an audit event.

## Fifteen operating holes, and the fills that are only proposals

The operating-step note lists fifteen places where the report names a step and does not give a format, a threshold, an owner, a store, or a failure action. The fills in that note are local proposals for this one person and these repos. The note itself says no source sets the 60-second smoke limit, the monthly prune, or the scoring band.

The holes are these.

1. A repair round is not defined, and a flaky pass is not defined.
2. No time limit separates a smoke check from a heavier suite.
3. A live app run has no allowlist for network, secrets, or production data.
4. A production-traffic sample has no sampling rule.
5. A known-bad run does not say what the break is, or what happens if the judge still passes.
6. A deleted flaky test has no approval record, and several repos have no CI server to fail.
7. The verification stamp has no format and no store.
8. Nobody is assigned the observe log, and no rate promotes the gate.
9. The two-block bypass has no audit.
10. A repo with no GitHub remote has no protected branch.
11. A review of one commit has nowhere to live without a forge check run.
12. The scoring set has no size match, no clean window, and no stop test.
13. The 15 October risk table needs a second person and a classifier this machine does not have.
14. "Disprove" has no evidence rule and no rule for disagreement.
15. The prune has no period.

Do not treat those proposals as findings. The research does not set them.
