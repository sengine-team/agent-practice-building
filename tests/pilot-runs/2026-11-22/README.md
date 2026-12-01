<!-- agent-practice-docs: ignore -->
# Pilot after trimming the skills

These runs check the skills at commit `3a8baf3`, which moved routing, drawing examples, and owner conventions into references and added required report rows. They also give `refactor-into-modules` its first pilot case. Each plan and score came from a fresh Codex CLI 0.171.0 session with `gpt-6.2-sol`, low reasoning, read-only sandbox, ignored user config, and no persistence, run from a scratch directory outside the repository. The command matches the [2026-11-21 record](../2026-11-21/README.md).

## Catalogs and prompts

- [catalog-before.txt](catalog-before.txt) holds every skill and reference file at baseline commit `09f58f3`. [catalog-after.txt](catalog-after.txt) holds them at `3a8baf3`. Each has a `.sha256` file with per-source digests.
- Each case directory has its exact control prompt and each guided prompt. A guided prompt is the control prompt, a newline, the instruction below, a blank line, and the catalog verbatim.

```text
Use the relevant guidance from the supplied skill catalog and reference files below. State which files you used after the plan.
```

- Each `score-*-prompt.txt` is the exact scoring input. The "Supplied files used" trailer was removed from each plan, and A and B were assigned at random. The matching `-labels.txt` file records which plan was A and which was B. The keyboard rubric is the one in [skill-pilot.md](../../skill-pilot.md). The drawing rubric is the original drawing rubric there. The refactor rubric is new and was written before the plans were scored.

## Results

| Case | Comparison | Met, first plan | Met, second plan |
| --- | --- | --- | --- |
| Keyboard, mobile, and CLI | After vs 2026-11-21 control | 5 of 5 | 1 of 5 |
| Keyboard, mobile, and CLI | After vs 2026-11-21 second retest | 3 of 5 | 3 of 5 |
| Drawing | After vs before trimming | 2 of 5 | 2 of 5 |
| Drawing | After vs fresh control | 5 of 5 | 0 of 5 |
| Library loans refactor | After vs fresh control | 3 of 5 | 1 of 5 |

Trimming did not lose measured ground. Against the previous guided plans, the trimmed catalog tied in both the keyboard and drawing cases. Against controls it led clearly in all three cases.

The scorer is noisy. The same trimmed keyboard plan scored 5 of 5 against the control and 3 of 5 against the prior retest, and the trimmed drawing plan scored 5 and 2. Treat each row as one observation.

The refactor plan's remaining gaps were partial characterization and the treatment of known defects. It traced both entry points but did not require baseline records of copy status and reminder attempts. It noted the overdue-count drift but did not record the duplicate loan on re-scan as a known defect for a separate decision. The skill already asks for both in step 2, so a wording change needs its own control comparison before it is made.

None of these plans ran against an application, and the catalog was supplied as text rather than discovered.
