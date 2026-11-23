# Regression: the export-recovery pilot case from tests/skill-pilot.md

Model: sonnet, 2026-11-23. A planner was pointed at the six agentic-building skills after the plan 6 edits and given the export-recovery case text verbatim. It read design-module-boundaries, design-programmatic-interfaces, design-a-user-flow, verify-user-flow and work-within-a-module. It also read refactor-into-modules and judged that it did not apply, because the case is not a refactor.

Scored by the controller against the case's rubric in `tests/skill-pilot.md`. This was not a masked independent scorer, so treat the scores as indicative.

| Check | Evidence in the plan | Score |
|---|---|---|
| Durable handoff | a fresh CLI given only the job ID runs status, retry and finish after the browser closes; the filter snapshot is stored on the job | met |
| Ownership and scope | the export-job module is the only writer; the worker reports outcomes through it; the writer is behind an interface; editable, inspect-only and protected paths are listed; old jobs are read compatibly | met |
| Ambiguous retry | a pre-submission request key; replay with the same key returns the original outcome; a required test drops the response after commit and asserts one attempt and one published result | met |
| Outcome | publish only after a completed write; a failed attempt publishes nothing; the published content is checked against the saved filter snapshot | met |

The plan 6 edit shows up as a "Charter and contract" section: a proposed `[[module]]` charter with `owns` left for the owner to confirm, and an import contract registered as a `[[boundary]]`, with the tool chosen once the repo's language is known.
