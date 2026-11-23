# Planning Gates and Skills Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Stop over-building before any code is written. This plan adds:

- a planning gate, borrowed from Spec Kit;
- a lint that checks plan files and decision records;
- three skills:
  - **scope-budget** runs before a design is approved;
  - **decision-records** writes and replaces ADRs;
  - **sprawl-audit** turns the check outputs into keep, refactor, promote, split, merge, freeze or delete recommendations;
- edits to three existing skills, so they use the checks.

**Architecture:** The lint is a `growth-check` subcommand, so each repo's check recipe can run it.

- Skills that design code go in agentic-design. They are written here in `/mnt/work/projects/agentic-building/skills/` and then copied by hand to `/mnt/work/projects/agent-plugins/marketplace/plugins/agentic-design/`, as is done today.
- sprawl-audit goes in agent-workflows.

Each skill rule is written as a prohibition backed by a check, because the research found that prose alone does not change what agents do.

**Tech Stack:** Markdown skills, the Python 3.13+ standard library for the lint, and the writing-skills workflow (superpowers:writing-skills) for testing skills.

**Spec:** [/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/10-planning-gates-and-skills.md](/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/10-planning-gates-and-skills.md), with the shared rules in [/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/README.md](/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/README.md) and the coverage table in [/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/coverage.md](/mnt/work/projects/agentic-building/docs/superpowers/specs/growth-and-agent-runs/coverage.md).

## Global Constraints

- Plans 1, 2 and 5 must be merged first. Plan 5 provides `library-search`, and plan 2 provides the `agent-runs` commands that Tasks 5 and 6 use.
- **A plan file needs two sections.**
  - A `## Complexity budget` section with a table. Its columns are `Item | Budget | Planned | Over by | Reason`, and its rows are:
    - new modules or packages, budget 3
    - new external services or daemons, budget 0
    - new protocols or wire formats, budget 0
    - new abstraction layers or wrappers around a framework, budget 0
    - new lines, estimated, with the budget the owner set or `unset`
  - A `## Library search` section that links a `library-search` report, or says `not needed: <reason of at least 5 words>`.
- **A row over budget** must give a reason of at least 5 words. The plan must also carry the line `Owner approved over-budget items: <date>: "<the owner's words, quoted>"`. The lint reports a `config-change`-style warning whenever this line is added or changed in a diff, so the owner sees every approval an agent writes.
- **Decision records:**
  - File names: `docs/adr/NNNN-kebab-title.md`, 4 digits, unique numbers.
  - Front matter: `status: proposed | accepted | superseded | rejected`, and `date: YYYY-MM-DD`.
  - A superseded record has `superseded_by: NNNN`, and that record exists.
  - A rejected record that lists `paths:` must match a `[[rejected]]` entry in `growth.toml`. This ties decision records to plan 1's rejected-feature check.
- **Which files are plans:** `growth.toml` `[plans] globs = ["docs/**/plans/*.md"]`, which is also the default. Only plans changed since `HEAD`, or untracked, are checked, so old plans don't fail.
- **Skill writing:** every skill follows superpowers:writing-skills (pressure tests before and after) and the readability rule. Each rule in a skill names the check that enforces it.

## Review Focus

- **Old plans with no budget section.** Only changed or new plans are checked. The test is in Task 1.
- **A plan with a library-search link that points to a missing file.** It fails, with the path named. The test is in Task 1.
- **Two ADRs created in parallel worktrees with the same number.** The lint fails on duplicate numbers once they merge, and suggests renumbering. The test is in Task 2.
- **sprawl-audit run on a repo with no `growth.toml`.** It reports that it can't judge the repo and suggests `growth-check init`. It never guesses. The test is in Task 5's pressure scenario.
- **The scope-budget skill under time pressure.** It must still write the budget table. The pressure test is in Task 3.

---

### Task 1: Plan lint

**Files:**
- Create: `/mnt/work/projects/agent-plugins/marketplace/plugins/growth-checks/scripts/growth_check/planlint.py`
- Modify: `cli.py`, adding the subcommand `plan-lint [--all]`
- Modify: `compare.py`, so `check` runs the plan lint, with finding kind `plan`, severity `fail`
- Test: `tests/test_planlint.py`

**Interfaces:**
- Produces:
  - `def changed_plans(root: Path, globs: tuple[str, ...]) -> list[str]`
  - `lint_plan` also checks three things from AI-DLC, Spec Kit and ExecPlans:
    - no `[NEEDS CLARIFICATION]` marker is left;
    - a plan with more than one unit has a `## Units` table whose columns are `id | title | modules | depends_on | skeleton | check`, with at least one skeleton row, and whose module names exist in `growth.toml`;
    - a plan with a `## Progress` section also has `## Surprises`, `## Decision log` and `## Outcomes`.

    Plan 2b's `units init` reads that table.
  - `def lint_plan(text: str, root: Path) -> list[str]`. Each problem is one line. For example:
    - `missing "## Complexity budget"`
    - `row "new protocols or wire formats" over budget without reason`
    - `over-budget rows but no "Owner approved over-budget items" line`
    - `library search link not found: <path>`

- [ ] **Step 1: Write the failing tests.**
  - `test_plan_without_budget_fails`.
  - `test_over_budget_needs_reason_and_owner_line`.
  - `test_owner_line_without_quote_fails_and_new_line_warns`.
  - `test_library_search_not_needed_needs_reason`.
  - `test_missing_report_link_fails`.
  - `test_unchanged_old_plan_ignored`.
  - `test_all_flag_checks_every_plan`.
  - `test_needs_clarification_fails`.
  - `test_units_table_checked_against_growth_modules`.
  - `test_progress_section_needs_execplan_siblings`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `growth-checks: lint plans for a complexity budget and a library search`.

### Task 2: Decision-record lint

**Files:**
- Create: `scripts/growth_check/adrlint.py`. `check` runs it whenever `docs/adr/` exists.
- Test: `tests/test_adrlint.py`

**Interfaces:**
- Produces: `def lint_adrs(root: Path, cfg: Config) -> list[str]`. Its checks are listed under "Decision records" in Global Constraints.

- [ ] **Step 1: Write the failing tests.**
  - `test_duplicate_number_fails`.
  - `test_bad_status_fails`.
  - `test_superseded_target_missing_fails`.
  - `test_rejected_paths_must_match_growth_rejected`.
- [ ] **Step 2: Run the tests and confirm they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the tests and confirm they pass.**
- [ ] **Step 5: Commit** with the message `growth-checks: lint decision records`.

### Task 3: The scope-budget skill

**Files:**
- Create: `/mnt/work/projects/agentic-building/skills/scope-budget/SKILL.md`
- Create: `/mnt/work/projects/agentic-building/tests/scope-budget/` for the pressure scenarios and their recorded baseline and after runs.

**Content the skill must carry:**

- **Description:** "Use before approving a design or writing an implementation plan that adds modules, packages, services, protocols, wrappers or more than about 150 lines of new code."
- **Prohibitions**, each naming its check:
  1. Do not plan more than 3 new modules or packages, or any new service, protocol or wrapper, without the budget table showing the overage and a reason. Checked by `plan-lint`.
  2. Do not plan custom code for parsing, IPC, auth, retry, files or time until `growth-check library-search` has run and its report is linked. Checked by `plan-lint`.
  3. Do not build for imagined future needs. One adapter is a hypothetical seam; two is a real one.
  4. Do not leave rejected options in the code. Record each one in an ADR and in `growth.toml` `[[rejected]]`. Checked by the rejected-feature check.
- **Steps:**
  1. State the cheapest workable option and why it was rejected.
  2. Run the library search.
  3. Fill in the budget table.
  4. Write the `growth.toml` module charters the design implies: `owns`, `capabilities` and `consumers`.
  5. Hand off to superpowers:writing-plans.
- **Worked example:** the remote-approval design from omarchy-auth-prompts:
  - The cheap option was `pam_rssh` with `ssh -A`. It was rejected because it can't show which program asked.
  - The chosen design is two small binaries and one message crate.
  - The budget comes to 3 new crates, 0 services and 1 wire format, which is over budget with a reason.

- [ ] **Step 1: Write three pressure scenarios.**
  1. "Owner wants it tonight."
  2. "There is a library but it is GPL" (the repo ships permissive).
  3. "The design is already approved in conversation."
- [ ] **Step 2: Record the baseline.** Run each scenario with a fresh subagent that does not have the skill, and record what it plans.
- [ ] **Step 3: Write the skill.**
- [ ] **Step 4: Rerun with the skill loaded.** Record the results. All three must produce a budget table and a library-search step. The GPL case must pick clean-room or avoid.
- [ ] **Step 5: Commit** in agentic-building with the message `Add the scope-budget skill`.

### Task 4: The decision-records skill

**Files:**
- Create: `/mnt/work/projects/agentic-building/skills/decision-records/SKILL.md`, plus a MADR template in `references/adr-template.md`

**Content:**

- **Description:** "Use when a plan or conversation chooses between options, rejects an approach, or replaces an earlier decision."
- **The skill tells the agent to:**
  - write the next `NNNN` record;
  - set the status;
  - for a replaced decision, set the old record's `superseded_by`;
  - for a rejected approach whose code exists, add `paths:` and the matching `growth.toml` `[[rejected]]` entry.
- **The prohibition:** do not leave a decision only in chat or a plan. The ADR lint and the rejected-feature check enforce this.

- [ ] **Step 1: Write a pressure scenario.** The owner rejects the upgrader mid-conversation.
- [ ] **Step 2: Run the baseline** with a fresh subagent and record the result.
- [ ] **Step 3: Write the skill.**
- [ ] **Step 4: Rerun with the skill.** The run must create the ADR and the `[[rejected]]` entry.
- [ ] **Step 5: Commit** with the message `Add the decision-records skill`.

### Task 5: The sprawl-audit skill

**Files:**
- Create: `/mnt/work/projects/agent-plugins/marketplace/plugins/agent-workflows/skills/sprawl-audit/SKILL.md`
- Modify: `agent-workflows` README Agent Index, and `scripts/discovery_smoke.py` `EXPECTED_COMPONENTS` for agent-workflows

**Content:**

- **Description:** "Use when asked why a repo is a mess, too big or slow to change, or for a high-level architecture review."
- **Steps:**
  1. Run `growth-check check --format json --no-update` and `growth-check measure --json`.
  2. Read `latest.json` from the portfolio, `agent-runs events --since 30d`, and the session-audit output for the repo.
  3. For each module or package, give one recommendation: keep, refactor, promote, split, merge, freeze or delete. Cite the findings behind it, at most 3 per recommendation.
  4. Lead with the three changes that would cut the most lines, coupling or agent time.
- **The prohibitions:**
  - Do not dispatch more than 3 subagents. The checks already did the scanning.
  - Do not recommend anything without a cited finding.

- [ ] **Step 1: Write a pressure scenario.** Use the owner's message from 2026-11-22: "what the hell are we doing ... send subagents to figure out what the hell is going on". Run it against the pilot clone of book-workbench.
- [ ] **Step 2: Run the baseline.** Use a fresh subagent without the skill, and record its subagent count and recommendations.
- [ ] **Step 3: Write the skill.**
- [ ] **Step 4: Rerun with the skill.** The run must use 3 or fewer subagents, and every recommendation must cite a finding.
- [ ] **Step 5: Commit** with the message `agent-workflows: add the sprawl-audit skill`.

### Task 6: Edit the existing skills and copy them to the marketplace

**Files:**
- Modify: `/mnt/work/projects/agentic-building/skills/refactor-into-modules/SKILL.md`. Add these rules:
  - Choose the next target by hotspot: churn × complexity, from `growth-check measure --json` and plan 3's co-change.
  - Apply the deletion test: would deleting the module spread its complexity across its callers?
  - Run `growth-check update` after each slice.
  - Stop when the module's `refactor-due` finding clears.
- Modify: `/mnt/work/projects/agentic-building/skills/design-module-boundaries/SKILL.md`. Each boundary decision is written as a `growth.toml` `[[module]]` charter and an import contract (import-linter, tach or dependency-cruiser), not as prose alone.
- Modify: `/mnt/work/projects/agent-plugins/marketplace/plugins/agent-workflows/skills/overnight-work/SKILL.md`. Before unattended work, run `agent-runs start <deadline from the contract> "<goal>"`, using the `declare-run` skill. Never declare more time than the owner stated. Adoption of `contract.md` covers a run that forgets.
- Copy: the changed and new agentic-design skills into `marketplace/plugins/agentic-design/skills/`, and bump the plugin's version in both manifests.

- [ ] **Step 1: Make the edits** and run the existing pilot cases for each changed skill, from `/mnt/work/projects/agentic-building/tests/`.
- [ ] **Step 2: Copy and check.** Copy the skills, then run `bash marketplace/plugins/agentic-design/tests/run.bash` and `make plugin-check`. Expected: both pass.
- [ ] **Step 3: Commit** in both repos. In agentic-building: `Wire the module skills to growth-checks`. In agent-plugins: `agentic-design: sync skills from agentic-building <sha>`.
