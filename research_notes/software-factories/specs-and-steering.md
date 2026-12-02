---
kind: research
status: active
last_verified: 2026-12-02
---

# Specs, context and the steering loop in AI software factories

Read on 2026-12-02. This note covers the guide side of a factory: specs, rule files, skills, context and the loop that turns a failure into a lasting control. Promotion bars for review rules are already in the sibling note [research_notes/agent-verification-patterns/misses-to-rules.md](../agent-verification-patterns/misses-to-rules.md). This note does not repeat them.

## The short answer

Rule files change how agents work more than whether they succeed. Two controlled studies find no reliable gain in task success from AGENTS.md-style files ([Gloaguen et al.](https://arxiv.org/abs/2602.11988); [Khatri](https://arxiv.org/html/2607.27250v1)). Gains appear when guidance is tuned against measured runs ([Probe-and-Refine](https://arxiv.org/abs/2606.20512); [Cortex](https://arxiv.org/abs/2610.14216)) or when a weak model gets strong sensors ([Jain](https://martinfowler.com/articles/are-harnesses-worth-the-cost.html)). Most learned rules are never used ([Kleene study](https://arxiv.org/abs/2611.25918)). The one product that runs rules on probation and switches off bad ones reports a large gain ([Cursor Bugbot](https://cursor.com/blog/bugbot-learning)).

## Spec-driven tools: what each one keeps

- **GitHub Spec Kit.** A `memory/constitution.md` holds nine articles, such as test-first and anti-abstraction ([spec-driven.md](https://github.com/github/spec-kit/blob/main/spec-driven.md)). The plan template turns three of them into "Phase -1" gates. A plan must pass each gate or record an exception under "Complexity Tracking" ([same](https://github.com/github/spec-kit/blob/main/spec-driven.md)). Amendments need a rationale, maintainer approval and a compatibility check ([same](https://github.com/github/spec-kit/blob/main/spec-driven.md)). The flow is specify, plan, tasks, then implement ([same](https://github.com/github/spec-kit/blob/main/spec-driven.md)).
- **OpenSpec.** Each change gets a folder under `openspec/changes/` with a proposal, spec deltas, a design and tasks ([README](https://github.com/Fission-AI/OpenSpec)). Archiving moves the change to a dated folder and updates the living specs in `openspec/specs` ([same](https://github.com/Fission-AI/OpenSpec)). It says it is "built for brownfield not just greenfield" ([same](https://github.com/Fission-AI/OpenSpec)). It has a verify command ([Agarwal et al.](https://arxiv.org/html/2608.25202)).
- **AWS Kiro.** Steering files load in one of four modes: always, fileMatch, manual or auto ([Kiro steering](https://kiro.dev/docs/steering/)). Three default files, product, tech and structure, load in every interaction ([same](https://kiro.dev/docs/steering/)). Specs produce requirements, design and tasks files. Bug fixes use a bugfix file that records current, expected and unchanged behavior ([Kiro specs](https://kiro.dev/docs/specs/)). Kiro runs independent tasks in parallel waves from a dependency graph ([same](https://kiro.dev/docs/specs/)).
- **BMAD.** Planning agents write a brief, a PRD and an architecture. A Scrum Master agent then writes self-contained story files ([Medium overview](https://nayakpplaban.medium.com/bmad-ai-powered-agile-framework-overview-238d4af39aa4)). A shard command splits large documents at level-2 headings. One blog reports a PRD load falling from 45,000 to 8,000 tokens ([Medium, v6](https://medium.com/@hieutrantrung.it/from-token-hell-to-90-savings-how-bmad-v6-revolutionized-ai-assisted-development-09c175013085)). These are secondary sources.
- **GSD.** It fights context rot by keeping state in files, splitting work into small plans and running each plan in a fresh context ([agentnative.dev](https://www.agentnative.dev/blog/get-shit-done-meta-prompting-and-spec-driven-development-for-claude-code-and-codex); [repo](https://github.com/gsd-build/get-shit-done/tree/main?tab=readme-ov-file)). Its README recommends `--dangerously-skip-permissions` ([Augment Code](https://www.augmentcode.com/learn/gsd-58k-stars-claude-code)).
- **Superpowers.** The flow is brainstorming, worktree, writing-plans, subagent-driven or inline execution, TDD, review between tasks and finishing the branch ([obra/superpowers](https://github.com/obra/superpowers)). Skill behavior is tested with a drill eval harness from a superpowers-evals repo ([same](https://github.com/obra/superpowers)). A diagnosing-superpowers skill explains a bad session from its transcript ([same](https://github.com/obra/superpowers)). New skills are generally not accepted upstream ([same](https://github.com/obra/superpowers)).

## Backlog layers

- **Beads.** A graph issue tracker for agents, now stored in Dolt ([gastownhall/beads](https://github.com/steveyegge/beads)). `bd ready` lists unblocked work. Old closed tasks are summarized to save context. `bd remember` stores durable project facts ([same](https://github.com/steveyegge/beads)). Its skill says bd survives compaction and TodoWrite does not ([agentskills.in](https://www.agentskills.in/marketplace/@steveyegge/beads)).
- **Backlog.md.** One Markdown file per task in git, with a CLI, a kanban board and an MCP server ([MrLesk/Backlog.md](https://github.com/MrLesk/Backlog.md)). Its workflow has three review points: task spec, plan and code review. One task is one agent session and one PR ([same](https://github.com/MrLesk/Backlog.md)). After a year, the author says it helps him review the work as much as it helps agents remember ([mrlesk.com](https://mrlesk.com/blog/building-backlog/)).

## How spec-driven development is practiced

[Agarwal et al. (arXiv 2608.25202)](https://arxiv.org/html/2608.25202) interviewed 21 practitioners and studied 266 repositories from a corpus of 470,795 spec files.

- Agents drafted most specs. People gave intent and reviewed ([same](https://arxiv.org/html/2608.25202)).
- 81.5% of spec files have one recorded commit. Specs are mostly written once ([same](https://arxiv.org/html/2608.25202)).
- In OpenSpec projects, archived change records outnumber capability specs about 3 to 1 (19,067 to 6,644) ([same](https://arxiv.org/html/2608.25202)).
- 77.6% of judged specs contain implementation detail, though the tools say to leave it out ([same](https://arxiv.org/html/2608.25202)).
- People skip SDD for small tasks, bugs and hotfixes ([same](https://arxiv.org/html/2608.25202)).
- Most users read specs only partly or hand review to other agents. One said "I'm not reading it." The authors call this "verification debt" ([same](https://arxiv.org/html/2608.25202)).
- A later paper cites a median Spec Kit spec of about 1,300 words per feature ([arXiv 2612.00410](https://arxiv.org/pdf/2612.00410)).

[Diaz et al. (arXiv 2609.00252)](https://arxiv.org/html/2609.00252) is a conceptual paper, not a measured one.

- It splits the harness into a technical part that "depreciates" as models improve and a methodological part that "appreciates" ([same](https://arxiv.org/html/2609.00252)).
- It puts standing norms in an always-loaded system spec, such as AGENTS.md. Norms placed only in skills go unenforced in sessions that never load the skill ([same](https://arxiv.org/html/2609.00252)).
- A correction a reviewer repeats three times becomes a clause, added by reviewed pull request. Agents may draft clauses for approval ([same](https://arxiv.org/html/2609.00252)).
- Clauses should be deprecated when they stop holding and checked for compliance. It gives no cadence or tooling ([same](https://arxiv.org/html/2609.00252)).
- Autonomy is "a ladder rather than a switch," set per class of work and recalibrated after outcomes ([same](https://arxiv.org/html/2609.00252)).

[Abdo and Brom (arXiv 2611.05094)](https://arxiv.org/abs/2611.05094) audited a gated spec workflow on nine features. Five finished every planned task. The weak point was the orchestrator, "which runs and judges its own checks" ([same](https://arxiv.org/abs/2611.05094)).

## Harness models from industry

- **Böckeler.** Guides act before the agent; sensors check after ([martinfowler.com](https://martinfowler.com/articles/harness-engineering.html)). Each can be computational or inferential. When an issue happens multiple times, improve a guide or sensor. That is the steering loop ([same](https://martinfowler.com/articles/harness-engineering.html)). Typed languages, clear module boundaries and known frameworks make a codebase more harnessable ([same](https://martinfowler.com/articles/harness-engineering.html)). Harness templates per service topology can be shared across an organization. They risk drifting from upstream, worse than service templates, because guides are hard to test ([same](https://martinfowler.com/articles/harness-engineering.html)). Open questions she names: keeping guides and sensors from contradicting each other, and measuring harness coverage the way mutation testing measures tests ([same](https://martinfowler.com/articles/harness-engineering.html)).
- **Cisco Outshift.** The model is spec, harness, loop. Humans own the spec and the harness. Agents run the loop within them. It improves as spec templates mature and harness constraints tighten ([Outshift blog](https://outshift.cisco.com/blog/ai-ml/agentic-sdlc-new-evolution-in-software-engineering), via search summary; the page body did not load).
- **BCG Platinion.** One assembly line per delivery archetype, such as greenfield, brownfield and legacy modernization, each with its own harness ([BCG Platinion](https://www.bcgplatinion.com/insights/the-agentic-software-factory); [PDF](https://cdn.prod.website-files.com/655cded084fee2e958faaffc/69b8331d6141dc7278866f9c_Dark_Software_Factory_BCG_Platinion_AI_report_March2026.pdf)). Behavioral scenarios are kept outside the code agents can see ([same PDF](https://cdn.prod.website-files.com/655cded084fee2e958faaffc/69b8331d6141dc7278866f9c_Dark_Software_Factory_BCG_Platinion_AI_report_March2026.pdf)).

## Evidence on whether context files help

- Context files do not generally raise task success and raise inference cost by over 20% ([Gloaguen et al.](https://arxiv.org/abs/2602.11988)). Agents follow instructions well. Repository overviews do not help. The files are useful for non-standard practices ([same](https://arxiv.org/abs/2602.11988)).
- On 288 runs, no context strategy moved correctness for Claude Code or Codex. Claude: 53.3% none, 55.6% always-on, 55.6% selective. Codex: 58.8%, 56.9%, 52.9% ([Khatri](https://arxiv.org/html/2607.27250v1)). Agents failed on implementation skill, not missing repository facts ([same](https://arxiv.org/html/2607.27250v1)). Detecting a 10-point effect needs about 120 to 200 tasks ([same](https://arxiv.org/html/2607.27250v1)).
- Process did change. A warning that the test suite is slow cut blind full-suite runs from 3.67 to 1.67 per cell ([same](https://arxiv.org/html/2607.27250v1)).
- Guidance tuned against synthetic bug probes raised SWE-bench Verified resolve rates from 25.5% (none) and 28.3% (static file) to 33.0% ([Probe-and-Refine](https://arxiv.org/abs/2606.20512)). The gain came from reaching the right file, not better edits ([same](https://arxiv.org/abs/2606.20512)).
- A file survey of 2,303 context files found them hard to read and growing "through frequent, small additions." Security appears in 14.8% ([Agent READMEs](https://arxiv.org/abs/2511.12884)).
- A harness turned a cheap model's 3-in-10 acceptance into 10-in-10. For a strong model it added cost and no benefit ([Jain](https://martinfowler.com/articles/are-harnesses-worth-the-cost.html)).

## Rule growth, rule evals and retirement

- **Measured admission.** Cortex replays past fixes as tasks. It adds one rule or skill at a time and keeps it only if runs with and without it show a net gain and no task gets noticeably worse ([Cortex](https://arxiv.org/abs/2610.14216)). It also tests existing text before deleting it ([same](https://arxiv.org/abs/2610.14216)). Rules did most of the work. Under a stronger model, the learned harness added little ([same](https://arxiv.org/abs/2610.14216)).
- **Probation and auto-disable.** Bugbot turns review signals into candidate rules, tests them on new PRs, promotes them after positive signal and switches off rules that draw negative feedback ([Cursor](https://cursor.com/blog/bugbot-learning)). Resolution rose from 52% to near 80%. 110,000 repos produced over 44,000 learned rules ([same](https://cursor.com/blog/bugbot-learning)). A write-up of Cursor's practice warns review signals mix correctness, style and preference and need curation ([Arize](https://arize.com/blog/inside-cursors-agent-factory-how-it-verifies-ai-written-code/)).
- **Most rules go unused.** Of 464 rules extracted from review comments, 55.8% were ever named later, 42.0% produced a kept comment and 20.3% led to a code change ([Kleene study](https://arxiv.org/abs/2611.25918)). 16 of 56 cited clauses had no passage in the source thread ([same](https://arxiv.org/abs/2611.25918)). Ranking rules to keep the top half did no better than random ([same](https://arxiv.org/abs/2611.25918)).
- **Pruning by rubric.** An ablation tool sorts each always-on block into keep, cut, archive or merge. "Advice gets cut, environment facts get kept" ([evolsb](https://github.com/evolsb/claude-instruction-ablation)). A rule comes back only if the model fails repeatedly without it. Repeat every six months or after a model upgrade ([same](https://github.com/evolsb/claude-instruction-ablation)). One self-reported run cut 63,572 words to 18,200 ([same](https://github.com/evolsb/claude-instruction-ablation)).
- **Conflict audits.** One issue sorts problems into conflicts, repetition and bloat. It says size is not the defect ([dot-agent-deck #2114](https://github.com/vfarcic/dot-agent-deck/issues/2114)). Load tier decides how often a rule is paid for: always, path-scoped or chosen ([Cortex](https://arxiv.org/abs/2610.14216)).

## Skill evaluation practice

- The Agent Skills guide runs each case with and without the skill, or against the old version ([agentskills.io](https://agentskills.io/skill-creation/evaluating-skills)). It stores cases in `evals/evals.json`, adds assertions after the first run and records tokens and time ([same](https://agentskills.io/skill-creation/evaluating-skills)).
- It says to drop assertions that pass in both configurations, and to try removing instructions when pass rates plateau ([same](https://agentskills.io/skill-creation/evaluating-skills)).
- The formal spec does not require evals ([skillsaw docs](https://raw.githubusercontent.com/stbenjam/skillsaw/main/docs/rules/agentskill-evals.md)). `agent-skills-eval` runs the with/without comparison with an LLM judge ([repo](https://github.com/darkrishabh/agent-skills-eval)).
- Skills load in three levels: name and description, then the body, then linked files ([Anthropic](https://www.anthropic.com/engineering/equipping-agents-for-the-real-world-with-agent-skills)).

## Context engineering

- Keep identifiers and load content just in time. Compact history, starting with old tool results. Keep notes outside the context. Use subagents that return short summaries ([Anthropic](https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents)).
- Pyramid summaries describe each item at 2, 4, 8 and 16 words, so an agent can scan many and expand a few ([StrongDM](https://factory.strongdm.ai/techniques/pyramid-summaries)).

## Comparison with our setup

Ahead:

- Rule proposals must carry failure, cause, risk and re-run cases. Bugbot and Böckeler ask for less ([Cursor](https://cursor.com/blog/bugbot-learning); [Böckeler](https://martinfowler.com/articles/harness-engineering.html)).
- Facts are searched, not loaded. That matches the finding that overviews do not help and cost tokens ([Gloaguen et al.](https://arxiv.org/abs/2602.11988)).
- Doc lifecycle and retirement exist. Diaz et al. ask for clause deprecation but give no tooling ([arXiv 2609.00252](https://arxiv.org/html/2609.00252)).
- plan-lint checks plan budgets mechanically. Spec Kit's gates are prose the model checks itself ([spec-driven.md](https://github.com/github/spec-kit/blob/main/spec-driven.md)).

Behind:

- No rule is tested with and without itself before or after approval, as Cortex does ([Cortex](https://arxiv.org/abs/2610.14216)).
- No usage signal: we cannot tell which rules ever fire. Most extracted rules never do ([Kleene study](https://arxiv.org/abs/2611.25918)).
- No probation or auto-disable. Auto-approval admits every proposal at once ([Cursor](https://cursor.com/blog/bugbot-learning)).
- The nightly reviewer judges additions, not the whole set. It does not look for conflicts or stale rules ([dot-agent-deck #2114](https://github.com/vfarcic/dot-agent-deck/issues/2114)).
- Skill evals are hand-run. They do record with-skill and without-skill runs in `tests/*/runs/`, but they are judged by hand, are not repeated or tested for significance, and do not drop assertions that always pass ([agentskills.io](https://agentskills.io/skill-creation/evaluating-skills)).
- No living spec per capability and no backlog across sessions ([OpenSpec](https://github.com/Fission-AI/OpenSpec); [Beads](https://github.com/steveyegge/beads)).
- One agent writes, approves and then judges its own rules each night. That is the weak point Abdo and Brom found ([arXiv 2611.05094](https://arxiv.org/abs/2611.05094)).

## Open questions

- Which rules in `agents/AGENTS.md` and the machine files would Cortex keep?
- Does a model upgrade make older rules useless, as Cortex and Jain saw ([Cortex](https://arxiv.org/abs/2610.14216); [Jain](https://martinfowler.com/articles/are-harnesses-worth-the-cost.html))?
- How many tasks would a fair test need? Khatri says 120 or more for a 10-point effect ([Khatri](https://arxiv.org/html/2607.27250v1)).
