---
kind: research
status: active
last_verified: 2026-12-07
---

# Software factories: how others run them and where the Agent Practices family fits

These notes come from web research on 2026-12-02, plus a 2026-12-07 pass on Lauren Tan's AI Engineer CODE 2026 talk and concrete techniques list. The Agent Practices family is a single-person factory on one machine. It is not meant for release, and the owner accepts its current security tradeoffs, such as unattended runs on the host without a sandbox. So the security findings in these notes are recorded but ranked low. Gaps are ranked for one operator.

- [Case studies](case-studies.md): StrongDM, OpenAI, Spotify, Stripe, Ramp, Cloudflare, Factory, Warp, Nx, Uber, DoorDash and others, plus Spotify Part 2, LaunchDarkly and madewithlove.
- [Verification](verification.md): hidden evaluators, gaming defenses, mutation and property tests, skill evals.
- [Orchestration and operations](orchestration-and-operations.md): intake, isolation, stuck detection, cost, observability, merge policy.
- [Specs and steering](specs-and-steering.md): spec tools, context files, and turning failures into rules.
- [Concrete techniques (Lauren Tan)](concrete-techniques-lauren-tan.md): critique of the "software factory" label, inverse pyramid of trust, Dune/Grok Bot guardrails, verification artifacts, and her seven-category taxonomy mapped onto the Agent Practices family.
