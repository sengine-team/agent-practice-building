---
title: CLI design
kind: process
status: active
owner: CT
created: 2026-11-23
last_verified: 2026-11-23
---

# CLI design

Make commands easy to discover at a terminal and predictable in scripts.
Use these conventions when designing or reviewing any command-line interface.
The recommendations draw on the [Command Line Interface Guidelines](https://clig.dev/).

Examples that use `check` or `tool` show the shape of a command. They are
not programs in this repository. Examples that use `pdomain-ocr` are that
program's behavior, recorded with this guide on 2026-11-23.

## Agent Index

- **Kind:** process
- **Status:** active
- **Read when:** designing or reviewing a command-line interface.
- **Search terms:** CLI design, positional arguments, flags, subcommands,
  mutual exclusion, help, stderr, exit status, configuration precedence,
  stdin, JSON output.

## Give inputs and operations clear names

Use positional arguments when every value plays the same role. A checker
reads files that way: `check src/app.py src/util.py`. Name an input whose
role is different. A destination is a flag, as in `check src/ --output
report.txt`. OCR takes images or directories as positionals and names the
destination with `--output-dir`.
[Arguments and flags](https://clig.dev/#arguments-and-flags)

Use a flag to change how one job runs. Use a subcommand when the job, its
inputs, or its help are different. `check --dry-run src/` still checks.
Installing or updating the program is a different job, so that job is its
own subcommand, shaped as `tool update`. In OCR, `--save-json` adds a JSON
file alongside the text, while `update` manages the installation. Keep
shared flag names consistent across subcommands.
[Arguments and flags](https://clig.dev/#arguments-and-flags) · [Subcommands](https://clig.dev/#subcommands)

Give every flag a long name that says what it does. Add a single letter only
for a frequent flag whose letter is already familiar. `--recursive` walks
into directories, and `-r` is its short form. `--output` names a
destination, and `-o` is its short form. Show the long name in scripts and
in examples. OCR offers `-o` for `--output-dir` and `-r` for `--recursive`.
[Arguments and flags](https://clig.dev/#arguments-and-flags)

Use one flag with named values when the choice is a single setting.
`--format text` and `--format json` are one setting. OCR uses
`--layout-backend` for that kind of setting. Two flags that cannot
both be true are a conflict, not a setting. Reject that combination before
doing work, and name both flags in the error. `--check` only reports, and
`--fix` would change files, so `tool --check --fix src/` must stop and say
so. `pdomain-ocr update --check --yes` reports the conflicting flags on
stderr and exits with status 2. OCR also rejects combining
`--local-layout-dir` and `--hf-layout-repo`. Each flag names a different
layout source, and the command accepts only one.
[Arguments and flags](https://clig.dev/#arguments-and-flags) · [Errors](https://clig.dev/#errors)

## Make help and errors actionable

Give `-h` and `--help` at the top level and on subcommands. Put common
examples near the top, and show defaults and constraints with the options.
If a command requires arguments, show concise help when they are missing.
Include what the command does, one or two examples, the common flags, and
how to ask for the full listing. `check` with no file should say that it
reads one or more files, show `check src/app.py src/util.py`, describe
`--output` and `--format`, and point to `--help` for the rest. `pdomain-ocr --help` groups options by task,
and `pdomain-ocr update --help` shows the update modes. For bad input, name
the problem and give the next step.
[Help](https://clig.dev/#help) · [Errors](https://clig.dev/#errors)

## Keep pipelines and scripts reliable

Put results on stdout and diagnostics on stderr when writing to standard
streams. `check src/app.py` prints findings on stdout. A note that a file
was skipped goes to stderr, so `check src/app.py > report.txt` keeps the
note off the report. Return zero for success and nonzero for failure.
Document which failures have distinct statuses and what partial success
means. Do not assume every parser uses status 2 for a usage error. Write
down the code the program returns. The C++ command-line notes record that the CLI11 argument parser, version
2.7.2, exits 105 on the validation error `./demo -n 0`, measured with g++
16.2.1 on 2026-10-19.
[The Basics](https://clig.dev/#the-basics)

**Proposal.** If OCR adds single-image streaming, consider accepting `-`
as the input path to read image data from stdin. A tool with one output
file can use the same convention to send its contents to stdout. The same
shape for text is `check -`, which reads the text to check from stdin, and
`check - --output report.txt`, which writes one file.
[Arguments and flags](https://clig.dev/#arguments-and-flags)

Give automation a path that never prompts. If `check` would ask before
replacing a report, it should stop when stdin is not a terminal and print
the flag that confirms the replacement, such as `--yes`. Fail with
instructions when required input is missing and stdin is redirected. If
scripts parse output, offer stable plain text or a documented format such
as JSON: `check --format json src/app.py`. Keep terminal effects out of
redirected output, and give scripts time to migrate when a documented
interface changes.
[Output](https://clig.dev/#output) · [Interactivity](https://clig.dev/#interactivity) · [Future-proofing](https://clig.dev/#future-proofing)

## Explain which settings win

Use flags for one run, environment variables for session overrides, and
project files for settings the team shares. When a setting has multiple
sources, document their priority. Start with flags, then the process
environment, project config, user config, system config, and built-in
defaults. For the format setting, `check --format json` wins over
`CHECK_FORMAT=text` in the environment, which wins over a project file,
then a user file, then the built-in default. In OCR,
`--no-auto-update-check` and `PD_OCR_NO_UPDATE_CHECK=1` each disable
automatic checks even when the user preference enables them.
[Configuration](https://clig.dev/#configuration) · [Environment variables](https://clig.dev/#environment-variables)

## Open this page for the interface

Open this page when the task designs or reviews argument shape, help
content, prompts, or which setting wins. Also follow its rule for streams
and exit status. Put results and diagnostics on different streams, return
zero only for success, and write down the codes the program returns.

Then open the language note. Do not treat this page as a replacement for
it. `python-cli.md` owns the Python parser and states the stream and
exit-code rules. `rust-cli.md` and `cpp-cli.md` own the parser and the
measured stream and exit-code behavior for those languages. The C++ note
writes the exit-code contract before it chooses a parser. Bash and POSIX
shell have no separate interface note, so a shell command opens this page
and then the shell skill.

Three skills should open this page. `design-a-user-flow` opens it when the
person's path is a command. `design-programmatic-interfaces` opens it when
a script or agent needs a structured command for the same work.
`verify-user-flow` opens it when the check runs a command and compares its
output and exit status.
