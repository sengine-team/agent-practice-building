# Baseline measurements of omarchy-auth-prompts and book-workbench

Measured on 2026-11-23 by a subagent on three trees. Each tree was a mirror of `git ls-files`, so untracked files, `.venv`, `node_modules`, build folders, lock files and images were left out. No repo was edited.

- omarchy-auth-prompts master: 987 files.
- book-workbench master: 1,147 files.
- The book-workbench refactor worktree at `ec503e4`: 1,266 files.

The compressed raw outputs and the summary scripts are in [/mnt/work/projects/agentic-building/research_notes/Growth checks/baseline-data](/mnt/work/projects/agentic-building/research_notes/Growth%20checks/baseline-data).

## Every tool fits in a Stop hook except the line counter

| Tool | auth | book-workbench |
|---|---|---|
| lizard 1.26.1, all languages | 3.1 s | 4.1 s |
| complexipy 9.0.0 | 0.35 s | 0.14 s |
| jscpd 5.4.3 | 0.47 s | 0.37 s |
| pygount 3.2.0, lines | 13.4 s | 9.1 s |

scc and tokei are not installed on omarchy-main. A non-blank line count over `git ls-files` is enough for size trends and costs almost nothing.

## Lines of code

| | auth | book-workbench | refactor |
|---|---|---|---|
| Total code lines | 267,909 | 171,142 | 172,224 |
| Python | 142,400 | 77,300 | 78,684 |
| C++ | 109,102 | – | – |
| TSX and TS | – | 82,040 | 81,645 |

- **auth by folder:** privilege 112,950, tests 110,115, lib 35,721.
- **book-workbench by folder:** frontend 87,311, src 42,544, tests 34,444.

The earlier audit said auth had 392k lines. That figure included more than tracked code. Tracked code is 268k lines.

## Function complexity

| | auth | book-workbench | refactor |
|---|---|---|---|
| Functions measured by lizard | 16,170 | 14,843 | 14,915 |
| Cyclomatic over 10 | 1,653 | 617 | 618 |
| Cyclomatic over 20 | 419 | 167 | 166 |
| Python cognitive over 15 (complexipy) | 229 | 153 | 156 |
| Python cognitive over 25 | 69 | 50 | 49 |

The worst functions:

- **auth:**
  - `privilege/crypto/approval-helper.c:418` `parse_challenge`, cyclomatic 88.
  - `privilege/native/broker.cpp:3254`, cyclomatic 87.
  - `lib/privilege_terminal_proxy.py:342` `_relay`, cognitive 115.
- **book-workbench:**
  - `frontend/src/shell/WorkbenchShell.tsx:198` `WorkbenchShellBody`, cyclomatic 161 over 1,134 lines.
  - `src/book_workbench/app.py:185` `create_app`, cognitive 199.

The refactor reduced imports between domains from 162 to 22. It did not change any of the top ten complex functions. Splitting files and moving modules leaves function complexity where it was.

## Duplication

| | auth | book-workbench | refactor |
|---|---|---|---|
| Duplicated lines | 8.19% | 4.79% | 4.73% |
| Clones | 2,533 | 998 | – |
| Worst format | C++ 14.14% | TSX 10.16% | – |

- **auth's largest clone:** 175 lines shared by `privilege/native/popup_admission_issuer.cpp:37` and `seat_observation_issuer.cpp:66`.
- **book-workbench's largest clone:** 55 lines shared by `furniture/SourcePlacementEditor.tsx:80` and `publishing/DeviceSettingsEditor.tsx:110`.

## Where the tools are wrong

- **Missing languages:** lizard finds no functions in QML or Bash, and jscpd has no QML format.
- **C++ keywords:** lizard misreads C++20 `requires` and `decltype` as function names, 15 times in auth.
- **JSX branches:** lizard counts JSX `&&` and ternaries toward the enclosing component. That is one reason `WorkbenchShellBody` scores 161.
- **Nested functions:** complexipy folds nested functions into their parent, which is why `create_app` scores 199.
- **Long test `main`s:** C++ test `main` functions that chain checks with `&&` get high scores without being hard to read.
