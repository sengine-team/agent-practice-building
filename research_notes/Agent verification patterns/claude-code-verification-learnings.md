# Learnings from the Claude Code verification post

Source: Addy Osmani, "How the Claude Code team thinks about verification", claude.dev, 2026-11-16.
URL: https://claude.dev/blog/how-the-claude-code-team-thinks-about-verification/
Read on 2026-11-17. This note records what the post claims. It does not yet compare those claims with other sources.

## Verification is what makes parallel agents possible

The Claude Code team says about 90% of its code is written and reviewed by Claude. At that scale, agents need evidence that their work is done. The post treats a verification loop as the unit that makes delegation safe.

Without a loop, a person can supervise one or two agents, because the person has to check everything. With a loop, the same person can run dozens or hundreds. The person's job moves from reading every diff to defining what "done" means and reviewing the evidence.

## A separate grader beats another prompt

The post cites internal testing on structured file generation. A separate grader that checks Claude's work against a rubric improved task success by up to 10 points over a standard prompting loop. The largest gains were on the hardest problems. The cited write-up is https://claude.com/blog/claude-managed-agents.

Two related posts are named but not summarized here:

- Verification loops as skills: https://claude.com/blog/building-verification-loops-in-claude-code-with-skills
- How Anthropic reviews code: https://claude.dev/blog/solving-code-review-at-anthropic/

## Generated checks stay cheap only if they run as software

Tests, benchmarks, specs, and end-to-end runs used to be expensive to ask for. An agent can now draft them. Once they exist as software, they can be re-run often without spending many more tokens.

The loop also writes rules. If an agent keeps failing a check, such as a test that logs must not contain user data, the team adds a hook or a clearer rule in `CLAUDE.md`. The post says this mostly stops the same issue from returning.

## Flaky and slow tests teach the wrong lesson

Any test type has two failure modes the post wants avoided.

A flaky test trains the agent to re-run the test instead of fixing the code. A slow test means the agent runs fewer tests across a batch, so a failure is harder to pin to one change. Heavier tests belong before the change is committed, not inside every inner edit.

## Three tests are worth the investment

If only one type is funded, the post picks end-to-end tests.

### End-to-end tests

An end-to-end test describes a real user flow, such as adding an item to a cart, checking out, and reaching a confirmation page. It is hard to fool: the feature works, or it does not. It has a definite done condition, and a failure can name the broken step.

A unit-test failure may be only "timeout after 30 seconds". The post's example of a useful end-to-end failure includes the step trace, a screenshot, and a sentence such as: the Place order button stayed disabled because the payment form never loaded. Unit tests can pass while the feature is broken, because neither the agent nor the unit test sees the whole task.

The practical requirement is hands and eyes on the running system. A skill can boot, drive, and inspect the app through the Chrome DevTools Protocol, a simulator, or an API harness. A feature map can be both the guide and the grading rubric: features from the user's point of view, with paths, keyboard shortcuts, selectors, and expected results.

### Property tests

Ordinary tests encode failures a person already imagined. Agents often fail on the edges people do not list. A property test states something that should be impossible to break, then a library generates thousands of inputs to try to break it. The libraries named are fast-check for JavaScript and TypeScript, Hypothesis for Python, and proptest for Rust.

Properties called out:

- Round trip: encode then decode returns the original value. The same shape covers parse and serialize.
- Invariant: something always true, such as an account balance that cannot go negative.
- Idempotency: a migration, normalization, or retry done twice matches doing it once.
- Equivalence: optimized code matches a naive but correct implementation.

The generator is useful because its inputs are not written with the same bias as the agent that wrote the code. Property tests also help a rewrite when the spec has drifted from production and can no longer be trusted as the oracle.

### Differential tests

These suit a large migration where behavior should stay the same. Run the old system and the new system on the same inputs. A difference is a bug or a breaking change. The migration article cited is https://claude.com/resources/articles/ai-code-migration.

The inputs should be random or a sample of production traffic. Normalize differences that do not matter, such as whitespace. Keep an explicit list of approved differences for cases where the new environment is supposed to diverge.

## How the Claude Code team applies this

### Running the change outranks the test suite

The post says running the app end to end matters more than tests. The analogy is an iOS change that has not been tried in a simulator. Claude is expected to exercise the whole app the way a person or a QA engineer would:

- Web: the Claude Chrome extension.
- Mobile: an iOS or Android MCP.
- Desktop: computer use.
- Backend: run the service locally.

How to start that run is a skill named `verify`, stored in `.claude/skills/` in the repo, as close to the relevant code as possible. A repo can have many of them. Claude is expected to use the verify skill before committing. The team treats the skill as a smoke-test harness and asks Claude to iterate on it and stress-test it until it is fast and reliable. The post says this is how nearly all changes at Anthropic are tested, and that a real smoke test makes Claude iterate and catch mistakes faster.

### Three failures, then a person

Claude runs the checks and tries to fix failures. If a check is still failing after three rounds, Claude stops and brings in a human. Failures are one way to decide which changes need a person, because nobody can read every change.

### Owners write the checks

The people who own the code write its checks and refine them until they flag what the owner would flag. When a check summons a reviewer, it should say why, so the reviewer does not have to reconstruct the reason from the diff.

### A reliability checklist fires from the diff

The team keeps a reliability checklist of 39 items. Each item has a trigger that can be read from a diff, a check, and the incidents or pull requests behind it. One example is "`--resume` loads old transcripts." When session storage or message types change, the check asks whether a new field loads safely, because older transcripts will not have that field.

Claude reads the diff and runs only the items whose trigger matches. That is usually 3 to 10 items. People are not expected to memorize past outages.

### Tune one reviewer across rounds

The team does not improve review by stacking a second, more expensive reviewer on the primary one. Tuning the primary reviewer is treated as the better spend. What the reviewer should watch is written in `REVIEW.md`: https://code.claude.com/docs/en/code-review-customize

Later review and verification rounds are pointed at context from earlier rounds and at past failures. The post says rechecking everything from scratch costs more and finds less.

### A change must not be able to edit the check that judges it

If a change can modify the check that judges it, the check is broken. Code Review reads `REVIEW.md` from the base or default branch, never from the pull request's own changes. Gating rules live on a branch the change cannot modify.

Reviews are reserved for commits. A review of a branch that is still receiving pushes does not stay attached to the code that was reviewed. A passing review of an out-of-date commit means nothing.

Cheap checks come first. An agent that opens a pull request before testing locally spends shared review and CI time on a bug it could have caught. On this team, Claude runs the tests, the build, and the linter before opening a pull request. Enforcement options named in the post are a hook that runs tests when Claude finishes (https://code.claude.com/docs/en/hooks) or a `/goal` of a passing test suite (https://code.claude.com/docs/en/goal).

### New gates start in observe mode

Each commit is stamped with how it was verified. The stamp includes the value "none", so unverified commits can be queried.

A commit gate can block a commit when the session did not contain `/code-review` or `/verify`. The gate has three modes: off, observe, and enforce.

Observe logs what would have been blocked, so false positives can be reviewed before anyone is stopped. Enforce blocks the commit. A commit message can explain why that commit was not verified. If commits have been blocked twice in the session, the next commit is allowed through, so Claude does not get stuck. The post says Claude Code is not perfect, and the escape hatch is intentional.

### Grade the grader on bugs that mattered

The team reviews its reviewers. The tracked outcomes are: merged changes that were later reverted, changes a maintainer rejected before merge, and a size-matched subset of changes that stayed clean.

The formal evaluation, described in the code-review post, is built from previous incidents and reverts. For each example they restore the repo to the state at review time and supply a one-sentence answer key naming the bug. Only a finding that correctly describes that bug scores. Merged, stable changes are the control against over-flagging. The tuning set is kept separate from the fixed test set.

Recall is scored separately for raw findings, findings after verification, and the final review. That split shows whether a later stage dropped a bug an earlier stage had already found. One end-to-end score would hide that loss.

Validity is not the only axis. A reviewer can be technically correct and still be unhelpful. The question is whether a bug is a must-fix, a should-fix, or a nit. Code Review tags findings Important, Nit, or Pre-existing (https://code.claude.com/docs/en/code-review-pull-requests). Pre-existing means the author is not held responsible for a bug that was already there.

Recall is tuned up only to the point where the next gain would overfit the evaluation instead of catching new bugs.

### Misses become rules, and rules get pruned

Two methods turn a miss into a rule.

First, mine human review comments and pull-request reverts for repeated issues. A candidate must show up in at least two pull requests and must be identifiable from a diff. Three agents try to disprove it. A human then reviews and approves it in a pull request.

Second, replay three bug finders against a pull request tied to a known incident. If at least two find the bug, the bug counts as detectable. If it is missed on a small diff, that gap is worth a rule in `REVIEW.md`.

Flaky tests get the same treatment. Claude is not allowed to skip them, add sleeps, or retry until they pass. If it cannot find the root cause, it deletes the test and writes down why.

Test suites, verification steps, and markdown rule files only grow if left alone. The team tidies them on a routine.

## What the post leaves unspecified

These are limits of this one source, not yet a gap analysis against other writing.

- The 10-point gain is for structured file generation judged by a rubric. The post does not give the baseline, the number of tasks, or the result on ordinary code changes.
- "About 90%" is not defined. It does not say whether that is lines, commits, or pull requests, or over what period.
- The 39 checklist items are not listed. Only the `--resume` example is given.
- "Three rounds" does not say what a round is, or whether a flaky pass counts.
- The commit stamp's format is not specified, nor is where it is stored.
- Observe mode does not say who reviews the log, or what false-positive rate moves a gate to enforce.
- The two-block escape hatch can be used to land an unverified commit on the third try. The post states that this is deliberate. It does not say how those escapes are audited.
- "Size-matched subset of changes that have stayed clean" does not define the match or the clean window.
- The post does not say how the verify skill stays fast, or what the time budget is.
- It does not say how production-traffic samples are taken for differential tests, or how approved-difference lists are reviewed.
- It does not discuss secrets, production data, or what an agent is allowed to execute while "running the change".

## Practices worth carrying into our own work

These are the transferable claims, stated as the post states them.

1. Put a fast, reliable smoke test in a skill next to the code, and run it before commit.
2. Prefer an end-to-end failure that names the step, shows the screen, and says what broke.
3. Use property tests where the agent and the author share the same blind spots.
4. Use the old system as the oracle during a migration, with random or production inputs and an approved-difference list.
5. Stop after three failed repair rounds and hand the failure to a person.
6. Let code owners write the checks, and make every summoned reviewer see why they were called.
7. Trigger past-incident checks from the diff, so only a handful run.
8. Tune one reviewer across rounds that inherit earlier context. Do not stack a second, costlier reviewer by default.
9. Read gating rules from a branch the change cannot edit. Review a commit, not a moving branch.
10. Run tests, build, and lint locally before opening a pull request.
11. Stamp every commit with how it was verified, including "none".
12. Start a new gate in observe mode. Allow an explained bypass, and a forced pass after two blocks in one session.
13. Score reviewers on reverts, pre-merge rejections, and clean controls. Score recall at each stage. Separate must-fix from nit and from pre-existing bugs. Stop before the eval is overfit.
14. Promote a miss to a rule only when it repeats in two pull requests or when two of three bug finders catch it on an incident. Have three agents try to disprove a candidate rule. A human approves it.
15. Do not let the agent silence a flaky test. Delete it, with a written reason, if the cause cannot be found.
16. Prune suites, steps, and rule files on a schedule.
