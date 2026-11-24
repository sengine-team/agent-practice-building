# Handoff: research on choosing a language for a component

**Goal:** a reference the owner and agents can use later, when they pick the language for a new component or decide to move one. It is for later work, not for the first release of growth-checks (being renamed `sprawl`) or agent-runs. Nothing here changes current code. The owner asked for it on 2026-11-24, and wants the research done with many research subagents.

## The questions

1. **Why and when each language.** Rust, TypeScript, Python, C++, Go and Bash or POSIX sh, plus any others the evidence points to, such as Zig, C#, Kotlin or Swift for desktop apps. For each: what it is good at, what it costs, and the signals that should decide it.
   - Libraries are often the deciding reason: OCR, image work, ML, parsing, desktop UI, terminal UI, web.
   - Also performance, start-up time, distribution as a single binary or packages, safety, concurrency, and long-term maintenance.
2. **How hard each language is for LLM agents to write and maintain well.** Use evidence, not opinion:
   - benchmark results by language, such as multi-language SWE-bench variants, Aider's polyglot benchmark and MultiPL-E;
   - compile-error and fix-loop behavior;
   - how much the type system and compiler catch;
   - how often agents produce code that compiles but is wrong;
   - build and test speed in an agent's loop;
   - what the owner's own repos show. Book-workbench is Python and TypeScript, omarchy-auth-prompts is mostly Python and shell, ggengine and globe-civ are Rust, and pdomain is Python and TypeScript.
3. **Frameworks and libraries per area, with benefits and drawbacks.** Cover desktop GUI, terminal UI, web apps, CLIs, OCR and document processing, image and ML pipelines, game engines, IPC and RPC, and packaging. For each library give its license, maintenance (last release date), and how well agents handle it, for example API churn after a model's training cutoff.
4. **Mixing languages.** When to split one component across languages, such as Rust behind Python with PyO3, a TypeScript UI over a Python API, or a C++ library wrapped. The costs: build complexity, debugging across the boundary, and agent confusion.
5. **A decision guide.** A short checklist an agent can follow before picking a language. Also a way to record the choice as a decision record that the decision-record lint can check.

## How to work

- **Research with many subagents in parallel,** one per language and one per library area, plus one each for agent-difficulty evidence and mixing languages. Then check each finding, combine them and remove duplicates.
- **Check versions and dates against package registries** and GitHub. Cite sources with URLs. Mark anything from memory as unverified.
- **Read our existing research first,** so you don't repeat it: `research_notes/growth-checks/` in agentic-building, especially `existing-tools-and-skills.md`, `tools-and-limits.md` and `design-and-refactoring-tools.md`.
- **Read-only** outside your own output files. No paid calls. Send no personal identifiers to outside services.

## Output

- Write `research_notes/language-choice/README.md`, the summary and decision guide, plus one note per question, in `/mnt/work/projects/agentic-building`.
- Use plain words, lead each note with its answer, use kebab-case file names, and use no tracking codes.
- Commit on branch `growth-checks-design` with the attribution lines the session gives you. Commit only your own files.
- End with a short plain summary and the paths. The coordinator, a Claude session in herdr workspace `agentic-building`, reads it.
