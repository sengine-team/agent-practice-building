# Operational gaps in the four processes

The report tells one person on this machine to copy a harness, an oracle, a protected-branch judge, and a prune step into local git repos under `/mnt/work/projects`. Some of those repos are private and have no GitHub remote. The steps below still cannot be carried out from the report. A format, a threshold, an owner, a storage location, or a failure action was never specified. Each decision is a local fill for that hole. It is not a vendor feature, and it is not a new tool.

The report is [Agent verification patterns](/mnt/work/projects/agentic-building/reports/Agent%20verification%20patterns.md). The notes beside it are the constraint on each decision.

## The harness cannot count a round or bound a live run

### A repair round is not defined

**Gap.** The report says to stop a repair after three rounds and hand the person the failing output. It never says what a round is, or whether a flaky pass counts.

**Why the report cannot be followed until it is filled.** The person cannot count to three, and cannot tell a reset from a failure, until the unit exists. The product's other stop is not a substitute. After Stop hooks have continued a turn eight times in a row, Claude Code ends the turn. That count resets when the model calls a tool. Ending the turn is not described as a handoff with a failure report. A loop that runs a test and then edits does not accumulate the cap.

**Decision.** One round is one failed check followed by one repair edit. If the check is still failing after three rounds, the agent stops. The person is shown the failing command and its output in the session. A second run of the same check, with no edit between the runs, is not a pass.

**Which source constrains it.** The number three, and stopping to bring in a person, are the Claude Code team's practice in the 16 November 2026 post. The copy section adds that the person is shown the failing output. The post does not define a round or a flaky pass, and it does not describe that handoff. The eight-block cap and its reset are in the Claude Code hooks reference, fetched 17 November 2026. No other product in the notes publishes a repair limit that matches the three-round rule. BuildProof's second-try pass, marked flaky rather than failed, is the maker's claim and is not this definition.

### The inner check has no time limit

**Gap.** The report says to put a fast smoke test in the inner loop and keep heavier tests out of each edit. It never says how many seconds separate fast from heavier.

**Why the report cannot be followed until it is filled.** Without a limit, the person cannot decide which command the finish hook runs, or which suite waits until the commit. The 16 November post says the skill is iterated until it is fast and reliable, and it gives no time budget. No fetched page gives a time or token cost for an app click-through against a unit run, other than Devin's one-fifth test-mode price and one unmeasured 20-minute claim.

**Decision.** The smoke skill's wall-clock limit is 60 seconds. The person writes that limit in the skill. A run that exceeds it fails and counts as one repair round. Any check that cannot finish in 60 seconds runs once, after repairs stop and before the commit. It does not run after each edit.

**Which source constrains it.** None sets the number. The New Stack piece of 14 November 2026 says an agent that waits 20 minutes falls back to unit tests. No team is shown hitting that number, so it does not set this limit. The skills article's signal, that a person runs a check after every change, is about when to embed a skill. It is not a duration.

### An app-running check has no allowlist

**Gap.** The report says to run the change on the real path before commit. It never says what network, secrets, production data, or commands that check may touch.

**Why the report cannot be followed until it is filled.** The person cannot start the check, or tell a hook what to refuse, until those bounds exist. The report's own conclusion names this as one of three rules no source sets.

**Decision.** The check may start the program on this machine and drive it through the local screen, a local browser, or a local API on localhost. It may read and write the worktree and one scratch directory. It may not open a route off the machine, read a production database, or store a secret in the repo, the agent transcript, or a log. If the program needs a secret, the person types it for that run. If they do not, the check stops.

**Which source constrains it.** Devin is the only primary page that states a secret rule. The person supplies the secret in the session, or types a one-time password. The 16 November post and the skills article leave the rest unspecified. If Codex is the runner, its sandbox wraps spawned commands and does not sandbox MCP tools, so this check does not use an MCP tool to reach another host. That sandbox note is a limit on Codex, not an allowlist for the check.

## The oracle cannot take a sample, break a program, or accept a deleted test

### Production traffic has no sampling rule

**Gap.** The report's differential method takes random inputs or a sample of production traffic. It never says how a production sample is taken, or how secrets and customer data stay out of the harness.

**Why the report cannot be followed until it is filled.** The person can use random inputs. They cannot use the production sample, because the report names that sample and gives no procedure. The report never says to drop the sample.

**Decision.** Differential inputs are random values from the generator, or files the person has committed. Production traffic is not copied into the harness.

**Which source constrains it.** The 16 November post names both random inputs and a production sample, and it does not say how the sample is taken. The July 2026 migration article does not describe a traffic sample. Krieger's port in that article ran seven real scenarios, and every behavior change was a bug. Mixpanel could mirror about 1 percent of traffic and wanted about 30 percent. That is one team's engineering account, not a method for these repos, and it is not adopted.

### A known-bad run has no break and no failure action

**Gap.** The report says the judge must pass on the original program and fail on code that was broken on purpose. It never says what the break is, or what happens when the judge passes anyway.

**Why the report cannot be followed until it is filled.** The person cannot run the check, and cannot decide whether the oracle is fit to use, until both are specified. The July article states the two directions and does not describe the edit.

**Decision.** Before an oracle is used on a real change, the person makes one throwaway edit that should fail, runs the judge, and deletes the edit. The edit does not land on the branch. If that run passes, the oracle is not used on the change.

**Which source constrains it.** The July 2026 migration article requires both directions and does not describe the break. Mathews and Nagappan, arXiv:2412.14137, constrain why the check exists. A generator can keep a test that passes only on the bug. An assertion can copy the buggy return. A person can approve a golden file that already contains the bug. They do not specify the throwaway edit.

### A deleted flaky test has no approval record

**Gap.** The report says not to skip, sleep, or retry a flake into a green run, and not to delete it with no trace. Delete only with a written reason, and fail that deletion unless a person accepts it. The report never says where the reason is written, or what edit counts. It never says how a deleted flake differs from a deleted regression, who records the acceptance, or what fails on a repo with no CI server. It also never says how many failures make a test flaky.

**Why the report cannot be followed until it is filled.** The person cannot build the hook, and an agent cannot know which commit will land, until those are specified. The report states this combination itself, and it says neither source does. Several repos here have no CI status to fail.

**Decision.** There is no flake rate. The hook rejects an agent commit that deletes a test file or an assertion. It also rejects a commit that adds `.skip`, `.only`, `.todo`, or `xit`, adds a sleep, or raises a timeout or a retry count. The person may commit that same diff. The reason is the commit message. An agent commit that matches the hook does not land. Acceptance is the person's own commit. It is not a separate ticket.

**Which source constrains it.** The 16 November post forbids skip, sleep, and retry-until-pass, and it requires a written reason when the cause cannot be found. It does not say how the reason is reviewed, or how a deleted flake differs from a deleted regression. The independent posts name the edit shapes this hook rejects, and they require a person. The 5 November 2026 sleep incident is one case, a test that failed about one run in six. It is not a rate. No Codex or Cursor page states a flake rule. Neither side states the report's combination, and neither names this commit as the acceptance record.

## The judge cannot record a verdict on a repo with no forge

### The verification stamp has no format and no store

**Gap.** The report says to stamp each commit with how it was verified, including the value `none`, and to make that stamp queryable. It never says the format, the field, or where the stamp is stored. The same hole covers the gate mode. Off, observe, and enforce are named, and the file that stores the mode is not. Observe is useful only when the log ties a would-be block to a commit. The report never says where that log is written.

**Why the report cannot be followed until it is filled.** The person cannot query unverified commits until the record exists. The hook also cannot know whether it is in observe or enforce. The 16 November post asserts the stamp and does not show the query.

**Decision.** Every commit message ends with one trailer, `Verified: none`, `Verified: verify`, or `Verified: code-review`. A commit with no trailer is treated as `Verified: none`. In observe mode, the same message also carries `Would-block:` and the reason. The gate mode is one line in the rules file on the base branch: `gate: off`, `gate: observe`, or `gate: enforce`. The hook reads that line from the base branch, not from the commit being created.

**Which source constrains it.** The 16 November post constrains the value `none` and the three mode names. It also constrains a commit message that can explain a missing verification, and a would-be block tied to a commit. It does not specify this trailer or this mode line. GitHub check runs and Bugbot's dry-run are forge records. They are not a format for this stamp, and they do not exist on a repo with no GitHub remote.

### Nobody is assigned the observe log, and no rate promotes the gate

**Gap.** The report says to start a blocking gate in observe mode, and to write the false-positive rate that promotes it to enforce. It never names the reviewer or the rate.

**Why the report cannot be followed until it is filled.** Observe mode does not change the agent's behavior until someone reads the log and makes the switch. No source read for the report states a rate that authorizes that switch. A percentage copied from a vendor resolution rate would be the wrong kind of number. The report says those rates are not recall.

**Decision.** The person is the only reviewer. They read every `Would-block` commit from the current observe period before the mode line changes. A block is false if they would call it wrong, intentional, or not worth a change. The mode stays `gate: observe` while any block in that period is unclassified or false. It becomes `gate: enforce` only when every block in the period is a real miss. There is no percentage.

**Which source constrains it.** No source states a false-positive rate for this promotion. The 15 October 2026 post records four responses to a comment. The person fixed it, called it wrong, called it intentional, or decided it did not matter. This decision treats the first as a real miss and the other three as false. The post itself does not assign them that way. OpenAI's deployment note constrains the direction only. A noisy check gets bypassed, so the gate is not enforced while a false block remains. That note supplies no percentage. The 16 November post says observe exists so false positives can be reviewed first, and it does not say who reviews them.

### A two-block bypass has no audit

**Gap.** The report says a commit gate blocks when the session contained neither `/code-review` nor `/verify`, and that after two blocks the next commit is allowed through. It says to audit those commits if that escape is copied. It never says the query, what the audit checks, or what happens when the audit fails. It also does not say that the explanatory commit message is checked.

**Why the report cannot be followed until it is filled.** The escape can land an unverified commit on the third try. The report says that result still looks like success. The person cannot list those commits, or stop the next session, until the query and the failure action exist. The report names this as the third rule no source sets.

**Decision.** The agent does not receive the two-block escape. A third block still blocks the commit. The person may commit anyway. That commit carries `Verified: none` and a reason line. Before the next agent session, the person reads every such commit from the previous session. If any of those commits is unread, the hook blocks every commit in the new session.

**Which source constrains it.** The 16 November post says the escape is deliberate so the agent does not get stuck, and it does not define an audit. No document in the review-gates note defines a query for commits allowed through after two blocks. GitHub's bypass trail is a pull request plus an audit event. That is a different bypass, and a repo with no remote does not have it.

### A repo with no remote has no protected branch

**Gap.** The report says to read gating rules from a protected base branch, and to ignore severity-lowering, path exclusions, and nit caps unless that protection is on. The only protection it specifies is a GitHub ruleset. It never says what "protected" means in local git, or what the judge reads when a rules edit and a code edit share one commit.

**Why the report cannot be followed until it is filled.** A repo with no GitHub remote is not under a GitHub ruleset. Hosted Claude review does not run there. Where that product cannot confirm protection, it reads no `REVIEW.md`. The person still needs a commit to read, and a failure action for a combined commit. Local `/code-review` does not read `REVIEW.md`. It reads `CLAUDE.md`.

**Decision.** On a repo with no GitHub remote, the judge reads the rules file from the tip of the base branch. The person commits a rules change on that branch by itself, before any later commit is judged. A commit that changes the rules and the code is judged under the rules from before that commit. Severity-lowering, path exclusions, and nit caps are not applied.

**Which source constrains it.** Claude Code Review reads `REVIEW.md` from the base or default branch, never from the change, and a change to that file has to land first. Protection, in those docs, can be a ruleset that restricts updates. It can instead be a ruleset that requires a pull request with at least one approval. That ruleset must also either dismiss the approval on a new push or require the approval after the last push. A non-default branch needs a ruleset, not a classic branch protection rule. If protection cannot be confirmed, hosted review reads no `REVIEW.md`. Those facts are why the relaxations stay off here. They do not name a local protection flag. GitHub's code-owner check is met by any one listed owner. This machine has one person, so that person is the only owner, and there is no second owner to satisfy.

### A review of one commit has nowhere to live

**Gap.** The report says to bind a review to one commit, and to dismiss it when a new commit lands. On GitHub, a check run is attached to a SHA, and stale approvals are dismissed only if that option is on. The report never says where a verdict is stored when the repo has no check run and no branch-protection setting.

**Why the report cannot be followed until it is filled.** Without a store, a later commit can be treated as already reviewed. The product will sometimes keep an earlier result when the added and removed lines match and nobody has resolved an Important thread. The report says not to rely on that reuse. A repo with no remote cannot turn on GitHub's dismiss-on-push option.

**Decision.** A verdict names the full commit SHA and is written in a file outside the repository under test. A different SHA is unreviewed, even when the diff matches. The outside file is the only approval record on a repo with no check run.

**Which source constrains it.** The 15 October 2026 post says an approval covers one specific commit. An unvouched new commit, such as an agent push, needs a new approval. The product's reuse rule is the behavior this decision refuses. GitHub's dismiss setting is optional, and it is not available without GitHub. No source names the outside file.

### The scoring set has no match, no window, and no stop test

**Gap.** The report says to score the reviewer on later reverts, on pre-merge rejections, and on a size-matched set of changes that stayed clean. It also says to stop tuning before the eval is overfit. It never defines the size match, the clean window, the overfit test, or where the set is stored. On a repo with no pull request, it also never says what a pre-merge rejection is.

**Why the report cannot be followed until it is filled.** The person cannot choose the controls until the match and the window exist. The person cannot tell a tuning gain from an overfit until the stop test exists. Stage-wise recall needs the same held-out set. The 16 November post describes the shape and does not define the match or the window.

**Decision.** Before the first score, the person writes two numbers beside the scoring set. One is the line-count band that counts as the same size. The other is the number of days that count as clean. A change outside the band is not a control. A change that is reverted, or fix-forwarded, inside that window is not clean. The set, the one-sentence answer key, and those two numbers live outside the repository. A tuning edit that gains only on the examples it was changed to catch is reverted. On a repo with no pull request, a pre-merge rejection is the person refusing the commit before it reaches the base branch.

**Which source constrains it.** The 16 November post requires the three outcomes and a tuning set kept off the fixed test set. It also requires recall at each stage, a one-sentence answer key, and a stop before the next gain would overfit. It defines none of the band, the window, or the stop test. The 15 October post's daily incident replay is a different practice, and it also states no false-positive rate. No source names the directory. The two numbers are a local choice. They are not a finding from the post.

### The risk table needs a second person and a classifier this machine does not have

**Gap.** The report says to use the October risk table if tiers are needed. Low risk can skip a person for a trusted author. Medium needs one person. High risk, a sensitive path, and any CI workflow need a person, and high risk needs two. The report never says how the classifier scores a change, where the trusted-author list is stored, or how a path is marked sensitive. This machine has one person.

**Why the report cannot be followed until it is filled.** The two-person tier cannot be met. The classifier cannot be run. A sensitive path cannot be recognized until the mark has a place. Public Claude review never fails a check, so the product will not apply this table for the person.

**Decision.** The two-person tier, the trusted-author list, and the classifier are not used. The agent does not commit a workflow file, a file the person has called sensitive, or a change the person calls high risk. The person commits those after the checks pass. The mark is a path list in the rules file on the base branch. An agent approval does not count as the person.

**Which source constrains it.** The 15 October 2026 post is the table, and it is separate from the product. It counts the person who prompted the agent as one reviewer, so the medium tier is the only tier one person can meet. It does not publish the classifier's rule or the sensitive-path format. The same post says an agent's approval never fills a human slot. Public Code Review does not conclude as a failure.

## The prune step has no disproof and no calendar

### Disprove has no evidence and no disagreement rule

**Gap.** The report says a review rule that will fire on other diffs waits for four things. The miss has occurred twice. The pattern can be read from a diff. Three agents have tried to disprove the rule. A person has approved it. The report never says what disprove means, what evidence the three tries must produce, or what happens when they disagree. The incident path adds "a small diff" and never says how many lines that is.

**Why the report cannot be followed until it is filled.** The person cannot accept or reject a candidate rule until those actions exist. They also cannot tell a finished disproof from an unfinished argument. The product docs do not implement this bar, and they do not define it.

**Decision.** A review rule is added only after the person has seen the same miss in two diffs and can point to the pattern in the diff. Disprove means one counterexample: a diff the rule would flag that is not the bug. If the person, or any of the three tries, can show that counterexample, the rule is not added. If the three tries disagree, the rule is not added. The person adds a surviving rule by committing it on the base branch. Diff size is not a gate.

**Which source constrains it.** The 16 November post requires the two-diff minimum, the diff-identifiable test, three disproof tries, and a human approval. It does not define disprove, the evidence, or a disagreement, and it does not give a line count for "small." The product's bar for a standing fact is the one this decision does not replace: wrong a second time, the person writes a short instruction. `/doctor prompt-audit` proposes edits and does not write them. Cursor says "repeatedly" and gives no count. Codex has no page that promotes a review comment after N repeats.

### The prune has no period

**Gap.** The report says to delete instruction text a newer model no longer needs, on a schedule the person sets, because "on a routine" has no period. It never sets the period. It also never says which lines the person may delete beyond the proposals from `/doctor prompt-audit`.

**Why the report cannot be followed until it is filled.** A routine with no date does not run. Mehtiyev and colleagues found that the agent follows a stale line and does not repair the file, so the prune does not happen inside the task. The person has to run it, and the report does not say when.

**Decision.** The person runs `/doctor prompt-audit` on the first use of a new model, and on the first day of each month. They apply only the edits they accept. A line is removed when the audit proposes its removal, or when it names a model that is no longer in use. Other lines stay.

**Which source constrains it.** No source states a period. The monthly date is a local choice. The 16 November post says the team tidies suites, verification steps, and rule files on a routine, and it gives no period. Thoughtworks, updated 4 November 2026, constrains the model-change trigger: reevaluate the remaining text against the new model and delete what that model no longer needs. On Claude Code v2.1.283 or later, `/doctor prompt-audit` constrains the proposals. It looks for instructions written for older models, references to missing files or commands, and files that contradict each other. It does not edit until the person asks. Mehtiyev, arXiv:2611.09802, constrains only the negative result. The agent that hits the stale line does not fix the file.
