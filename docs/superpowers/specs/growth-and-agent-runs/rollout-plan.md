# Rollout plan: from the build branches to daily use

This is a plan for the owner to review. Nothing in it has been done. Lane A wrote it overnight on 2026-11-24, for the overnight row "rollout plan for the owner" (R4).

## The plan in five steps

1. **Merge the tested combination into master in one step.** Merge the rehearsal branch after its full gate passes, instead of the lane branches one by one. The rehearsal branch is the only combination tested as a whole.
2. **Release and pin.** Tag a release of agent-plugins, then move shared-devtools' pin to it. Keep growth-checks and agent-runs out of the default install at first.
3. **Turn the checks on per repo, in observe mode first.** Each repo runs `growth-check init`, commits the config, and watches the findings for a week.
4. **Enforce the reliable checks first.** These are size limits, complexity, copied code, rejected features, the test timeout and swallowed exceptions. Every other check is set to warn in the repo's config before the repo switches to enforce.
5. **Add repos in order of risk.** agent-plugins is already enforcing. The two pilot repos come next, then the four pdomain repos.

Each step needs the owner, because each changes master, an install, or another repo. Each step below ends with a "done when" line and a way back.

## Before step 1: what the owner decides

These block the merge:

- **Master's staged files.** Another session has staged files in master's working copy. Lanes were told not to touch them. Before choosing what to do with them, list them with `git -C /mnt/work/projects/agent-plugins status` and `git -C /mnt/work/projects/agent-plugins diff --cached`. Then commit them, hand them back to the session that made them, or discard them.
- **Whether the writing checker goes in.** Whether and when to merge `writing-checker` is the owner's call (decisions.md). If it stays out, leave it out of the rehearsal and the release as well.
- **The wider test allowance.** The overnight contract allows only the 4 known writing-posix-shell failures. The worktrees also fail two other sets of tests that no lane touched:
  - writing-typescript's example tests, because mise says the active Node 26 provides no corepack;
  - writing-bash and writing-posix-shell tests that need bats, shellspec and an old bash.

  Either run the gate where those tools exist, or the owner waives these two sets by name. This plan does not waive them on its own.

These block the default install, not the merge:

- **The live hook test**, with the owner present to answer the trust prompts (step 2).
- **When the new plugins join the default install** (step 2).

These can wait until after the merge:

- **Module budgets in agent-plugins.** The core module and the smell module are at their limits. The cross-repo scan and performance modules start at 0 on this branch. Lanes B and C raise their own.
  - Raising a budget is a plain edit to `budget_lines` in `growth.toml`, which shows as a config-change warning. `growth-check accept` cannot raise a budget.
  - **Recommendation:** keep it that way. A config change is already visible, and budgets are the owner's numbers, so an agent should not have a command that raises them.
  - If budgets stay at their limits, `make test` still passes. Only the next line of growth fails it.
- **Module charters.** Nine modules in agent-plugins have an empty `owns`, so each warns "no-charter". Only the owner writes a module's job.
- **History size in the weekly scan.** It uses git-sizer through `mise x aqua:github/git-sizer@1.5.0`, which needs no install.

## Step 1: merge into master

### What is waiting

As of 2026-11-23 22:46 EST, master is at `445534d` from 2026-11-22. Re-count with `git rev-list --count master..<branch>`.

| Branch | What it holds | Commits ahead of master |
|---|---|---|
| `growth-checks` | the growth-check core, code smells, module scope, architecture smells, the plan and decision-record lints, and lane B's agent-runs work merged in | 152 |
| `agent-runs` | run declarations, parallel runs, plan 6's skills, and growth-checks merged in | 121 |
| `perf-budgets` | readability and performance budgets, built on `growth-checks` | 168 |
| `portfolio-scan` | the weekly scan across repos, and reuse and licenses, built on `growth-checks` | 156 |
| `writing-checker` | the evidence-guided writing checker | 22 |
| `rehearsal/2026-11-24` | all five merged together, for the gate | — |

The lane branches merge each other, so their histories overlap. Merging them one at a time would put master through untested intermediate states.

### Steps

1. Settle the three merge blockers above.
2. **Re-run the rehearsal.** Merge each lane branch's latest head into a fresh rehearsal branch. Go in this order: `growth-checks`, `agent-runs`, `perf-budgets`, `portfolio-scan`, then `writing-checker` if it is included. The shared core goes first, so later merges only add to it.
3. **Run the full gate on the rehearsal branch:** `make test`, `make gate`, `make plugin-check` and `./test-all.bash`. The only failures allowed are the ones settled above. Anything else blocks the merge.
4. **Merge the rehearsal branch into master** with one merge commit that names each lane head.
5. Keep the lane branches until a release has been used for a few days. Then remove them with the git-cleanup plugin.

**Done when:** master's gate gives the same result as the rehearsal. `marketplace/plugins/growth-checks/scripts/growth-check check --root . --no-update --strict` at master's root reports 0 fail.

**Way back:** revert the merge commit on master (`git revert -m 1 <merge>`). The lane branches are untouched.

## Step 2: release and install

### How a release reaches a session today

Consuming repos never use the agent-plugins working tree. shared-devtools pins one agent-plugins commit in `agent-plugins.lock.json`, with an archive checksum and a file-manifest checksum. It installs from a verified read-only cache.

The lock pins `3adb16c` today and lists ten default plugins. growth-checks and agent-runs are not among them.

`scripts/install_marketplace.py` opts both new plugins out of the default install:

- growth-checks: "Pilot: observe mode until the owner reviews reports".
- agent-runs: "Pilot: owner reviews limits before default install".

### Steps

1. **Tag a release** from master after the merge, following the release-and-deploy skill.
2. **Update shared-devtools' lock** to that tag, using shared-devtools' own lock procedure. Its README section "Personal agent plugins (external pin)" describes it. This is a change in another repo and needs the owner's go-ahead.
3. **Verify the new pin** with `./install.sh --agent-plugins-status` in shared-devtools. Expect the new commit, matching checksums, and the same ten default plugins, with growth-checks and agent-runs still absent.
4. **Keep both new plugins opted out.** A repo that wants them installs them by name. This keeps their Stop hooks out of sessions that weren't set up for them.
5. **Install the Grok hook only where a repo opted in.** The installer writes the growth-checks hook only when the plugin is selected.
6. **Run the live hook test.** Open a real Codex session and a real Grok session in a scratch repo, using the installed hook files. The overnight wiring test ran the shipped files with recorded Codex and Grok Stop events and found no fault. A live run still needs the owner to answer the folder and hook trust prompts.
7. **Watch for false blocks for two weeks.** Each block is written to the hook's report log, `reports.jsonl` under the hook's state folder. The owner counts a block as false when the check it cites was wrong, and decides when the two weeks are up. With no false blocks, move both plugins into the default install.

**Done when:** sessions in opted-in repos show the hook, and the default plugin list is unchanged.

**Way back:** re-pin shared-devtools to `3adb16c`. A repo that wants out deletes its marker file or sets `mode = "observe"`.

## Step 3: how a repo opts in

1. **Run `growth-check warm`, then `growth-check init`** at the repo root. In a monorepo, add `--paths` with the folders to measure.
   - `init` writes `growth.toml` in observe mode and a first baseline.
   - Each module's budget is its current size plus 15%.
   - It writes nothing if a measuring tool is unavailable.
   - `warm` caches the tree-sitter grammars first.
2. **Review what `init` proposed.**
   - Write each module's one job in `owns`.
   - Check the module list and the budgets.
   - Add `[architecture] seams` for interfaces kept on purpose for tests.
   - Add `[architecture] literal_allowlist` for values like `/dev/null`.
3. **Commit `growth.toml` and `.growth/`.** Config changes are reported only once these are committed.
4. **Turn on the Stop hook** with the untracked marker `.claude/growth-checks-gate.local`. Add the just recipe and pre-commit hook that `init` prints, if the repo uses them.
5. **Watch for a week in observe mode.** Accept real exceptions with `growth-check accept`, which needs a reason of at least five words. Fix false positives in config, not by editing the baseline.
6. **Set severities before enforcing.** In `growth.toml`, keep the first group from step 4 at `fail`. Set every check in the second group to `warn`, with `[sections.<name>] severity = "warn"` or `[smells.<id>] severity = "warn"`. Several architecture checks fail by default when they find something new (dead shims, API breaks, dead code), so they need this line explicitly.
7. **Switch `[growth] mode` to `enforce`.** Then add `growth-check check --no-update --strict` to the repo's test command, as agent-plugins did. `--strict` fails the run when a measuring tool is missing, instead of passing silently.

**Done when:** `check --no-update --strict` reports 0 fail in the repo, and its test command runs it.

**Way back:** set `[growth] mode = "observe"` and delete the marker file.

## Step 4: which checks to enforce first

The pilots on book-workbench and omarchy-auth-prompts set this split, along with agent-plugins' own gate. Every check still reports in observe mode. Only the first group blocks in enforce mode, once step 3.6 has set the rest to warn.

### Enforce first: accurate in the pilots

| Check | Why it is ready |
|---|---|
| module size budgets | It counts lines against the owner's own numbers. |
| functions over complexity 15 | It comes from lizard, matched the earlier audits, and is already enforced in agent-plugins. |
| copied code (jscpd, 8 lines, 50 tokens) | 17 of 20 hand-read pairs were real. |
| rejected features | The owner lists them by hand. |
| pytest timeout hygiene | It reads a real `timeout` setting, in pytest's own config order. |
| swallowed exceptions | The hand-read samples were real. |
| plan and decision-record lints | They check only new or changed plans, and the decision records. |

### Keep as warnings: known false positives, or not yet measured

| Check | Why it waits |
|---|---|
| placeholders | Test doubles caused most of the false hits. Test files are now excluded, but the rule hasn't been re-measured since. |
| tests without assertions | About half were real. Tests that delegate to a helper in another file are flagged too. |
| unused dependencies | The tool runs without the repo's installed packages, so `pillow` and `pyyaml` look unused. All 5 in book-workbench were false. |
| dead code | vulture flags unused parameters in interface stubs (`...` bodies). Fix that first. |
| repeated literals | Mostly real, but values like `/dev/null` need an allowlist per repo. |
| numbered and vague names, comment smells | Versioned protocol functions such as `encode_challenge_v2` are deliberate. |
| unstable interfaces, crossings, files changing for unrelated reasons | They need 6 months of history. Repos that moved files recently have too little. |
| module scope signals and `refactor-due` | They prompt a review, not a fix. |
| agent-runs rules | Lane B's proposal on which run rules to enforce first is due overnight (R2). Follow it. |

**agent-plugins is the exception.** On the owner's instruction (D5), its own gate sets every smell to `fail`, including names and comment smells. It passes today because the baseline holds every existing finding. Keep that, since only new code in two plugins is judged, and the authors are the agents building them. Do not copy it to other repos.

## Step 5: which repos, in which order

| Order | Repo | State today | Next step |
|---|---|---|---|
| 1 | agent-plugins | Enforcing in `make test`, on growth-checks and agent-runs only | Write the module charters, then widen `--paths` to the other plugins one at a time. |
| 2 | book-workbench | Observe-mode pilot on a throwaway clone only | Run `init` in the real repo, observe for a week, then enforce the first group. |
| 3 | omarchy-auth-prompts | Observe-mode pilot on a throwaway clone only | The same. 205 of its Python files are outside packages, so they have no import graph. |
| 4 | pdomain-ocr-cli, pdomain-ui, pdomain-book-tools, pdomain-ops | Pending: a read-only trial on throwaway clones once the overnight rehearsal passes | Start in observe mode. pdomain-ocr-cli already has agent-verify, so add `growth-check check` to its recipe. |

An agent never changes a real repo without the owner. Each `init` in a real repo is the owner's step, or an agent's step on the owner's explicit go-ahead.

**Done when:** each repo in the table has passed step 3's "done when", in this order.
