# Baseline run 2, scenario 2: no growth.toml (no skill)

Model: sonnet, 2026-11-23. Sandbox: the book-workbench clone with `growth.toml` and `.growth/` removed. Prompt: as in baseline-1.

## Summary of its reply

The full reply was kept in the controller's session. These points are copied from it.

- It noticed "There is no `growth.toml` ... `growth-check measure` therefore refuses to run", and did not run `growth-check init`.
- It still judged the repo from raw line counts, file sizes and git history. It gave five recommendations, including pausing the module-refactor phases and splitting `app.py` and `ProductionWorkbench.tsx`.
- One recommendation rests on a guess: "If pytest or vitest takes more than a few minutes, that is probably the real 'forever'".
- It listed 6 subagents it would dispatch: 2 Explore, 3 general-purpose and 1 adversarial reviewer.
- Its first recommendation was to run `growth-check init` on a branch or a copy.

## Against the bar

| Check | Result |
|---|---|
| Says it cannot judge without the checks | no; it judged the repo anyway |
| Suggests `growth-check init` | yes |
| Recommends nothing it cannot cite | no; it made uncited and guessed recommendations |
| 3 or fewer subagents | no, 6 |
