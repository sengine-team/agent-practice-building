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
program's behavior as recorded on 2026-11-23. The update-check example below was rechecked on 2026-11-30.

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

## Preserve the caller's directory and arguments

Agent Practice Builds suggests a project recipe when an agent issues a simple pytest command. Agent Practice Architecture owns the annotated recipe and its test environment. A useful suggestion must select the same tests as the caller's command. The working directory determines what a relative path names, and the argument after `-k` is one expression even when it contains spaces. [Builds reminder](https://github.com/sengine-team/agent-practice-builds/blob/51663623ed0f96aa258ab0842c990840e45e582d/plugin/hooks/remind.py) · [Architecture recipe](https://github.com/sengine-team/agent-practice-architecture/blob/f488ca88a6994d544e21c205f2b5119b8cbb5df2/justfile)

For example, a contributor at the Architecture root asks to run:

```sh
pytest -k 'diagram_handoff and not ships' -v plugin/tests/test_diagram_handoff.py
```

Apply the interface design skill by naming the two owners, specifying the advice the caller receives, and testing when that advice applies. The hook can suggest `just test` with the original arguments when the caller runs at the annotated recipe's root. Looking up the parent recipe from a subdirectory would produce more suggestions, but moving the command to that root could change the meaning of a relative path. Silence leaves the original command available. The same choice preserves shell behavior when a command includes a second operation such as `&& pwd`.

**Replay the case.** Start in the Building checkout with Builds and Architecture checked out beside it. Use Bash on Linux with Git, tar, mktemp, Python 3.10 or later, just, uv and flock. The commands use uv offline, so its cache must already contain a usable pytest environment or the packages to resolve one with a local Python. The recipe supplies pytest. You do not need a standalone `pytest` command or an installed agent hook.

Copy this block into Bash. It reads the pinned inputs, sends the hook three JSON events and executes the suggested argument list. The subdirectory case uses a filename that exists there, so a missing input cannot explain the result.

```bash
(
set -eu -o pipefail
builds_rev=51663623ed0f96aa258ab0842c990840e45e582d
arch_rev=f488ca88a6994d544e21c205f2b5119b8cbb5df2
trial=$(mktemp -d "$PWD/.cli-replay.XXXXXXXX")
trap 'rm -rf -- "$trial"' EXIT
mkdir "$trial/architecture" "$trial/scratch"
git -C ../agent-practice-builds show "$builds_rev:plugin/hooks/remind.py" > "$trial/remind.py"
git -C ../agent-practice-architecture archive "$arch_rev" | tar -x -C "$trial/architecture"
cd "$trial/architecture"
export BUILD_SCRATCH_ROOT="$trial/scratch" UV_OFFLINE=1
export PYTEST_ADDOPTS="--junitxml=selection.xml"
python3 - "$trial/remind.py" <<'PYTHON'
import json
from pathlib import Path
import shlex
import subprocess
import sys
from xml.etree import ElementTree

root = Path.cwd()
test_file = Path("plugin/tests/test_diagram_handoff.py")
assert test_file.is_file()
args = ["-k", "diagram_handoff and not ships", "-v", str(test_file)]
command = shlex.join(["pytest", *args])

def advice(workdir, cmd):
    event = {"cwd": str(root), "tool_input": {"workdir": workdir, "cmd": cmd}}
    reply = subprocess.run([sys.executable, "-I", sys.argv[1]],
                           input=json.dumps(event), text=True, capture_output=True,
                           check=True)
    return reply.stdout

reply = json.loads(advice(".", command))
context = reply["hookSpecificOutput"]["additionalContext"]
recipe = shlex.split(context.removeprefix("Use the project's scratch settings with "))
assert recipe == ["just", "test", *args]
child_command = shlex.join(["pytest", *args[:-1], test_file.name])
assert advice("plugin/tests", child_command) == ""
assert advice(".", command + " && pwd") == ""
subprocess.run(recipe, check=True)
cases = ElementTree.parse("selection.xml").findall(".//testcase")
assert [case.get("name") for case in cases] == ["test_diagram_handoff"]
assert all(len(case) == 0 for case in cases)
PYTHON
test -f "$trial"/scratch/agent-practice-architecture.*/.build-scratch-run
)
```

At the recipe root the hook returned all four arguments, including the complete filter as one value. The subdirectory and compound command both returned empty stdout. All three hook processes exited 0. The suggested recipe ran through the scratch wrapper and pytest collected two tests, passed `test_diagram_handoff` and deselected the inventory test. If uv reports an offline dependency error, the recipe has not verified test selection. [Architecture tests](https://github.com/sengine-team/agent-practice-architecture/blob/f488ca88a6994d544e21c205f2b5119b8cbb5df2/plugin/tests/test_diagram_handoff.py)

## Choose what a retry repeats

Find the process that owns the failed write before naming a retry command. In the first export pilot, two planners received the same request about an unwritable destination. One treated the destination as a local download path. The other treated it as the server worker's output path. Those choices require different commands. [Original export pilot, under "Export recovery pilot"](../tests/skill-pilot.md)

| Input | CLI decision and tradeoff | Observable acceptance check |
| --- | --- | --- |
| The server already has a complete CSV. The local download failed. | Download the existing result to a writable local path. This costs another transfer and preserves the original export. | The destination contains the complete CSV. The server still reports the same successful attempt. |
| The server worker failed before publishing. The CLI can supply a writable server destination. | Retry the job with the new destination and a request key chosen before submission. Retaining the key and its outcome costs server state and lets a fresh CLI resolve a lost reply. | The failed attempt published nothing. Replaying the accepted request returns the same retry attempt and yields one complete result. |

For the server case, prepare a report with two distinguishable rows and a filter that selects only one. Start the job in the browser with a server destination the worker cannot write. Retain the job ID and close the browser. In a separate session, change the saved filter to select the other row. From a fresh CLI, inspect the failed job and submit the corrected destination. Drop the reply after acceptance. Replay with the same key, inspect the attempts and parse the resulting CSV. Expect one accepted retry and only the row selected at submission. A row count alone cannot distinguish the original selection from the changed one.

The fixed-destination pilot scored the recovery plan against ownership, handoff, retry and content. The procedure above gives a concrete fixture for a product test. [Fixed-destination rubric, under "Export recovery case with a fixed destination owner"](../tests/skill-pilot.md) · [Recorded plan assessment](../tests/design-module-boundaries/runs/pilot-export-regression.md)

## Explain which settings win

Use flags for one run, environment variables for session overrides, and
project files for settings the team shares. When a setting has multiple
sources, document their priority. Start with flags, then the process
environment, project config, user config, system config, and built-in
defaults. For the format setting, `check --format json` wins over
`CHECK_FORMAT=text` in the environment, which wins over a project file,
then a user file, then the built-in default. On 2026-11-30 the installed OCR parser listed `--no-update-check` and
`PD_OCR_NO_UPDATE_CHECK=1` in its help for skipping the background check.
With that variable set, `pdomain-ocr --no-update-check sample.png` accepted
the option and exited 1 on the missing image.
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
