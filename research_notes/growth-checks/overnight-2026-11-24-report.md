# Overnight build report, 2026-11-23 22:35 to 2026-11-24 02:05 EST

**Every planned item finished, five hours before the 07:00 deadline.** All five build branches, merged together, pass agent-plugins' own growth gate with no failures. The only tests that fail are the 82 that already fail on `master` on this machine. The tools were tried on throwaway copies of four pdomain repos, and they found real problems there and in themselves. All of those problems were fixed overnight. Nothing was merged into `master`, pushed, released or installed, and no real repo was written to.

## What needs you this morning

1. **Decide module charters.** A charter is the one sentence saying what a module is for. Lane A drafted one for every module in agent-plugins and in the two pilot repos, in [charter-proposals.md](charter-proposals.md). Until you settle them, the checks can't tell when a module takes on a second job. Settle the reuse module's charter first: the library search makes network calls from it, and the first check that updates the baseline will record that as accepted.
2. **Review the rollout plan.** [rollout-plan.md](../../docs/superpowers/specs/growth-and-agent-runs/rollout-plan.md) covers the order for merging the branches into `master`, the release, how each repo opts in, and which checks get enforced first. Nothing in it has been done.
3. **Look over the budget raises.** Under your rule, budgets were raised only with a reason naming the plan:
   - On `growth-checks`, the core and test budgets were raised for plan 5 (reuse and licenses).
   - Plan 7's raise (readability and performance budgets) exists only on the rehearsal branch, because that branch isn't merged into `growth-checks` yet.

   You'll see each raise as a config change at rollout.
4. **Install the missing test tools.** `master` fails 82 tests here because tools are missing, not because of bugs:
   - writing-bash needs shfmt, bats and the provisioned Bash 4.4.
   - writing-typescript's Node has no corepack, so pnpm can't run.
   - writing-docs skips 141 tests because markdown-it-py is not in the repo's environment.

   All of these are candidates for mise.
5. **Approve the trust prompts for one live test.** The test runs growth-checks' real hook files on Codex and Grok. It needs you to click each host's folder-trust prompt. The hook wiring itself was tested with recorded host events.
6. **Decide on the stale files staged on `master`.** agent-plugins' `master` checkout still has 10 staged files from the old Codex session, and each one is identical to its copy on the writing-checker branch. They can be dropped once that branch lands. Lane C listed them in its report.
7. **Read the proposals for main's config repo, when you have time.** They are in [config-proposals/](config-proposals/): a cleanup age rule for scratch, a nightly disk index, a Codex goal budget, and a weekly timer for the cross-repo scan. None of them is applied.
8. **Read the proposal on which run rules to enforce first.** It is in [agent-runs-enforcement-proposal.md](agent-runs-enforcement-proposal.md). It also covers how coordinator markers should expire and whether to enforce on Grok.

## What was built tonight

| Item | Result | Where |
|---|---|---|
| Split growth-check's own size budget into modules (core, smells, performance, cross-repo scan, reuse) | done; core 5,956 lines at the split | growth-checks branch |
| Architecture smells | built, piloted, self-checked; a slow scan was fixed, from 10–19 s down to 2 s | growth-checks; `plan-3b-pilot.md` in scratch |
| Four small fixes: the test-timeout check needs a real setting, an identical regression is blocked again, Grok's shutdown stop is ignored, hook wiring tested | done; the live part waits for item 5 above | growth-checks |
| Plan lint and decision-record lint | done | growth-checks |
| Diff size counts moved files the way git does, and is judged on what changed since the last passing check | done | perf-budgets |
| Weekly scan across repos | built; its first real run took 88 s over 103 repos | portfolio-scan; [portfolio-first-run.md](portfolio-first-run.md) |
| Reuse before building, and licenses | built, piloted, fixed after the pdomain run | portfolio-scan; [plan-5-pilot.md](plan-5-pilot.md) |
| Merge rehearsal of all five branches | growth gate 0 fail, 33 warn; tests fail only `master`'s 82 | branch `rehearsal/2026-11-24` |
| agent-runs simplified | 9 functions brought to complexity 15 or below; 532 tests and recorded hook replies unchanged | agent-runs |
| Writing checker cleanup | split the 819-line module; on the pdomain docs, findings fell from 3,876 to 2,099 and bare-code flags from 1,727 to 550 | writing-checker |
| Sprawl-audit skill | three weaknesses its own audit found are fixed | agent-runs |
| git-sizer | now runs through mise (`mise x aqua:github/git-sizer@1.5.0`), with nothing installed | portfolio-scan |
| Clean-room record for the qlty-style checks | written | [qlty-cleanroom-check.md](qlty-cleanroom-check.md) |

## What the tools found in your repos

**The sprawl audit** of copies of book-workbench and omarchy-auth-prompts is in [sprawl-audit-2026-11-24.md](sprawl-audit-2026-11-24.md):

- **book-workbench:**
  - Refactor the frontend app code. One component sits at complexity 161.
  - Split `editorial`. It holds 4 unrelated groups and an 87-line copied store.
  - Break up six backend functions above complexity 50.
- **omarchy-auth-prompts:**
  - Split `privilege`. It has 137,932 lines, 514 complex functions and about 9,700 copied lines.
  - Settle the askpass and polkit logic, which changes across `lib` and the UI modules together.

**The weekly scan across repos** confirmed three known issues:

- the same helpers are rewritten across repos;
- se-llm-skills is a stale copy of se-llm;
- knowledge-semantic is copied into two repos.

It also found that 115 of vid-invocation's 129 file links point at a folder that no longer exists. Don't schedule the weekly scan yet, because it misses some imports between repos.

**The pdomain trial** ran on throwaway copies of pdomain-ocr-cli, pdomain-ui, pdomain-book-tools and pdomain-ops. It is in [pdomain-trial.md](pdomain-trial.md).

- **Speed.** Each repo takes 1 to 10 s for a full check, and the writing checker takes 0.2 to 0.5 s per file.
- **What the checks found:**
  - pdomain-ocr-cli has no test timeout and two files over 1,200 lines.
  - pdomain-ui's ESLint smells found 64 swallowed exceptions.
  - Three repos together hand-write 29 functions the standard library already provides, mostly JSON reading and writing.
- **What the overnight fixes changed:**

  | Measure | Before | After |
  |---|---|---|
  | pdomain-ui large-file warnings | 31 | 1 |
  | pdomain-ui smell places | 282 | 110 |
  | Writing-checker findings, all four repos | 3,931 | 2,099 |
  | Valid file paths flagged | 343 | 12 |

## Problems found in our own tools, all fixed overnight

| Problem | Fix |
|---|---|
| The license checks passed silently when `node_modules` or `.venv` was missing, breaking our own rule that a missing input is never a pass | it now reports the source as unavailable |
| Differently spelled license names failed, such as "Apache 2.0 License" and "3-Clause BSD License" | names are normalised to standard ids |
| Packages a repo never ships failed the license check, such as torch's NVIDIA runtime | they warn unless the repo sets `bundles = true` |
| Vendoring was proposed for torch, huggingface_hub and modal | large frameworks are never proposed |
| A copy with no remote failed the unpushed-commits check | it skips with a note |
| Design mock-ups and generated files counted as large source files | `init` proposes generated and vendored globs, and `docs/` isn't counted as source |
| A repo's name followed whichever of its 63 se-llm clones was committed last | names are stable |
| Rules added for architecture smells slowed the shared scan by about 10 times | fixed |

## Checking our own code

After each plan, every lane ran growth-check on the code it had changed. That caught real growth before it could land: 30 failures on the first rehearsal, then 7 on the next. Each was fixed, or raised with a reason naming the plan that grew it, until the gate showed 0.

## Limits and usage

- **Time:** 22:35 to about 02:05 EST.
- **Paid calls:** none.
- **Subagents:** lane A used about 35, lane B 15 and lane C a similar number. All stayed far under the 120 cap.
- **Attempts:** no task needed more than 3 fix rounds.
- **Token use:** unknown.
- **`/tmp`:** it stayed above 400,000 free inodes, after one clean-up earlier in the evening.

**Where the record is:**

- the contract, the per-item inventory and the progress log are in `/mnt/scratch/overnight-2026-11-24/`;
- every lane report is in this folder.

## How the coordinator fell short

- **The overnight watch never raised a `/tmp` space alarm.** Its disk check was written wrong until about 01:00. Space was checked by hand and stayed fine.
- **Some work was assigned twice by mistake.** Twice, the coordinator gave work to a lane that already had it, or had already finished it. The lanes caught both cases. Each item is now assigned in the inventory before it is announced.
