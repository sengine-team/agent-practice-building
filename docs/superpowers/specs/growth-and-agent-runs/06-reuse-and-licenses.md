# Component 6: reuse and licenses

**Job:** look for an existing library before building, and catch code that reimplements one. Each dependency's license decides whether we depend on it, fork it, vendor part of it, rewrite it clean-room, or avoid it.

**Plan:** [plan 5](../../plans/2026-11-23-reuse-and-licenses.md). **Plugin:** `growth-checks`. **Needs:** components 1, 3, 2, 4 and 5.

## Library search before building

`growth-check library-search --terms "<1–5 generic words>"` writes a candidate report. It runs before any module over about 150 lines is built, and before anything touching parsing, IPC, auth, retry, files or time.

- **Sources:** crates.io, npm and search.ecosyste.ms for PyPI. GitHub is opt-in and used without a token.
- **Details per candidate:** license, advisories and Scorecard, all from deps.dev.
- **Report:** the top 5 candidates, plus "standard library" and "do nothing" as fixed rows, and a verdict section for the agent to fill in.
- **Privacy:**
  - Only the terms are sent, with a generic User-Agent.
  - Terms are 1–5 words of letters, digits and spaces.
  - A term that matches a repo name is refused.
  - The `--need` text never leaves the machine.
- **Before it goes live:** it makes live calls only after the owner says yes.

## Checks

| Check | Rule | Runs in |
|---|---|---|
| Reimplementation | ast-grep purpose rules flag hand-written JSON, TOML, YAML or argv parsing, backoff loops, temp-file-plus-rename writes, path-containment checks, hand-rolled base64, hex or date code, and file hashing. Matches inside the `[reuse] utilities` module, vendored files and tests are skipped. | fast |
| Reliance on internals | More than 3 places outside tests that monkeypatch a dependency or use its `_private` names propose a fork or an upstream fix. | fast |
| Low use of a dependency | A dependency with 2 or fewer imported names and 20 or more transitive dependencies proposes vendoring part of it or a clean-room rewrite. The license decides which. | full |
| License | Every dependency is checked against the table below, using how the repo ships (`[licenses] ship`). Unknown or incompatible licenses fail. An override needs a reason of 5 or more words. | full |
| Copied library files | ScanCode looks for third-party license headers outside the `vendor` globs. | weekly |
| Known vulnerabilities | osv-scanner. | weekly |

## License table

| Upstream license | Private | We ship permissive | We ship proprietary |
|---|---|---|---|
| MIT, BSD, ISC | depend; vendor part | vendor with notice | vendor with notice |
| Apache-2.0 | depend; vendor part | vendor with NOTICE and change marks | same as permissive |
| MPL-2.0 | depend; fork | vendored files stay MPL | keep MPL files separate |
| LGPL | depend; fork | dynamic linking only | dynamic linking only, or clean-room |
| GPL | depend; fork | clean-room or avoid | avoid or clean-room |
| AGPL | fork only if never served to others | avoid | avoid |
| BUSL and other source-available | read the terms | clean-room from docs | clean-room from docs |
| No license | avoid | avoid | avoid |

## Clean-room procedure

This is the `clean-room` skill.

1. A spec-writer agent reads only documentation and observed behaviour, and records every URL it used.
2. A separate implementer works from that spec alone.
3. jscpd and ScanCode compare the result against upstream. Any match counts as copying.

The models may have seen the upstream code in training, so step 3 is required.

For qlty, component 2's code mostly configures other tools, so a source comparison would show nothing. qlty gets a written attestation plus a ScanCode run instead.

## Later

Fork drift: a fork more than 50 commits behind, or carrying more than 10 patches.

## Research

[research_notes/growth-checks/modules-packages-reuse.md](../../../../research_notes/growth-checks/modules-packages-reuse.md) and [research_notes/growth-checks/crossrepo-scan.md](../../../../research_notes/growth-checks/crossrepo-scan.md). The cross-repo scan shows helper sprawl is reimplementation, not copying.
