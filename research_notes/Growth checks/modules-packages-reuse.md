# Signals for module scope, library extraction, repo placement and reuse

Researched on 2026-11-23 by three web subagents. Thresholds marked "proposal" have no published source. They are starting values to calibrate on our own history. The research for size and complexity is in [tools-and-limits.md](tools-and-limits.md).

## Which signal settles which decision

| Decision | Strongest deterministic signal | Confirmed by |
|---|---|---|
| A module has a second job | Internal import clusters that don't connect, divided by files, is above 0.2 (Designite "feature concentration") | Groups of file-name prefixes; a new kind of side effect; new consumers; growth of the public surface |
| A module should become a package | Copied into 3+ places, and pure: it imports nothing from the app around it | Stable or isolated: low churn, instability ≤ 0.3, its own tests |
| Packages should live in separate repos | At most 10% of commits touch both sides over 6 months | A different toolchain, dependencies or risk |
| Use a library instead of our code | A maintained candidate with a compatible license covers 70% or more of the behaviour | Hand-written parsers, retry loops or atomic writes found by pattern rules |
| Fork, vendor or clean-room | We patch library internals in more than 3 places; or we use 1–2 functions of a dependency that pulls in 20 or more transitive dependencies | The license table below |

## Module scope

**Designite** (Sharma, Singh, Spinellis, https://www.tusharma.in/preprints/architecture_smells.pdf) has a smell for each kind of trouble:

- **God component:** more than 30 classes or 27,000 lines.
- **Feature concentration:** disconnected clusters divided by classes is greater than 0.2.
- **Dense structure:** average degree greater than 5.
- **Scattered functionality:** a method touches 2 or more other components, more than once.

**Arcan** (https://docs.arcan.tech/2.8.0/architectural_smells/) flags hub-like and unstable dependencies, comparing each against benchmark thresholds.

**History signals:**

- Mo, Cai and Kazman (https://www.cs.drexel.edu/~yc349/papers/2019/tse2019.pdf):
  - An unstable interface has more than 10 dependents that change with it more than twice.
  - A modularity violation is a pair of files with no structural link that change together more than twice.
- code-maat flags change coupling at 30% or more, with at least 5 shared revisions. It skips changesets of more than 30 files.

**Open-source tools for Python:**

- PyExamine is noisy, with 63% false positives on scikit-learn.
- arcade-agent is the Python successor to ARCADE.
- ArchUnitPython provides LCOM metrics as test assertions.
- Designite's Python version and Arcan are closed source.
- It is cheaper to compute the import graph ourselves with `ast`, or from dependency-cruiser JSON for TypeScript.

**Unvalidated proposals** from the research agent:

- Count side-effect categories (subprocess, network, database, files, UI, LLM SDK) through a fixed table of imports. Flag a new category, or 3 or more.
- Flag growth of the public surface of more than 30%.
- Flag a flat folder holding 2 or more file-name prefix groups of 3 or more files each.

**A module charter** turns these signals into an owner decision. Nx `depConstraints`, import-linter contracts, tach `depends_on`, Spring Modulith named interfaces and CODEOWNERS all do a version of this.

## Packages and repos

Robert Martin's package principles (https://staff.cs.utu.fi/~jounsmed/doos_06/material/DesignPrinciplesAndPatterns.pdf) each map to a test:

| Principle | What it says | Test |
|---|---|---|
| REP | The unit of reuse is the unit of release | The candidate has its own version and tests |
| CCP | Things that change together belong together | Co-change |
| CRP | Don't make users depend on what they don't use | Consumers that use disjoint parts of the package mean it should split |
| ADP | Dependencies must not form cycles | No cycles |
| SDP | Depend toward stability | I = Ce/(Ca+Ce) is lower than every consumer's |

Rules on when to extract:

- **Rule of three:** refactor on the third occurrence (Don Roberts, via Fowler).
- **AHA:** avoid hasty abstractions (Dodds).
- **Metz:** duplication is far cheaper than the wrong abstraction. Shared code that keeps gaining parameters and conditions for one caller is the wrong abstraction.

Copies that drift apart cause defects:

- Juergens et al. found that every second unintentional inconsistency between clones was a fault.
- Up to 33% of bug-fixed clones were involved in spreading the bug.
- Patches that forks missed lagged a median of 52 weeks.

**Proposed decision rules** (all proposals, run weekly):

- **Extract a library:** copied into 3 or more places, pure, and either stable or tested alone. This must hold for 4 weekly scans in a row. Don't extract when a copy has gained 2 or more branches for one caller.
- **Split a repo:** at most 10% of commits touch both sides, ignoring commits that touch more than 30 files. This must hold for 8 weeks, together with a different toolchain, less than 20% shared dependencies, or a security-critical part. Security-critical code justifies the split on its own once the co-change condition holds.
- **Fix drift at once:** when one copy has changed in the last 30 days and the others have not.
- **Merge back:** when, after a split, more than 30% of one repo's commits have a matching commit in the other repo within 2 hours, over 4 weeks.

**Tools for splitting with history:**

- git filter-repo `--subdirectory-filter` for a one-time split.
- josh for a reversible, incremental split.
- Copybara to keep a synced mirror.
- `cruft check` or Copier for repos made from a template.

## Reuse before building

**Search before writing** any module over about 150 lines, or anything that touches parsing, IPC, auth, retry, files or time:

1. Describe what the module does in 3–5 generic nouns.
2. Search each ecosystem:
   - crates.io API, at 1 request per second with a User-Agent.
   - npm `/-/v1/search`.
   - PyPI has no search API, so use search.ecosyste.ms or libraries.io, which needs a key.
   - GitHub search.
   - Distro packages, for C++.
3. Keep the top 3–5 candidates, plus the standard library and doing nothing.
4. Enrich each candidate from deps.dev `GetVersion` (SPDX licenses, OSV advisories) and `GetProject` (OpenSSF Scorecard).
5. Write a candidate report. For each candidate give the license, last release, Scorecard Maintained score, maintainers, dependents, advisories, transitive dependency count, the share of the library we would use, and a verdict.

**Signals that we reimplemented something:**

- **Standard-library suggestions** from ruff FURB/UP, clippy `manual_*` and unicorn `prefer-*`.
- **Our own Semgrep or ast-grep rules** for hand-written json/toml/yaml/argv parsers, backoff loops, temp-file-and-rename writes, path-prefix checks, and base64, hex or date code outside one utilities module.
- **No general tool exists for this.** Kawrykow and Robillard found more than 400 imitated API methods in Java clients.

**Dependency use:**

- Bloat is common: 75% of Maven dependencies, 50.6% of npm (CommonJS) and more than half of PyPI dependencies. 89% of PyPI dependency vulnerabilities sit in bloated code.
- deptry, knip and cargo-shear find unused dependencies. None of them measures how much of a dependency is used, so count imported symbols instead.

**Fork or vendor:**

- Fork when more than 3 places outside tests patch the library or touch its private members (ruff SLF001, pylint W0212), or when upstream rejected our patch.
- A fork that is more than 50 commits behind, carries more than 10 patches, or missed a security fix must be rebased, or its patches sent upstream.
- Vendor only released versions. Keep the license files, record versions, and store patches separately, as pip's `_vendor` policy does.
- ScanCode finds copied files by their foreign copyright headers. osv-scanner finds known vulnerabilities in pinned versions.

**Clean room:**

- One role writes a behavioural spec from docs and observed behaviour. Another role, who has never seen the source, implements it from the spec alone. Every source consulted is recorded. This protects against copyright claims, not patent claims.
- With AI agents it is weak, because the model may have trained on the source. No court has ruled on it.
- The implementing agent should see only the spec. Afterwards, run ScanCode and clone detection against upstream, and treat any match as copying.

### License table

| Upstream license | Private, never distributed | We distribute under a permissive license | We distribute under a proprietary license |
|---|---|---|---|
| MIT, BSD, ISC | depend, or vendor part | depend, or vendor part with the notice | same |
| Apache-2.0 | depend, or vendor part | vendor part with NOTICE and change marks | same |
| MPL-2.0 | depend, or fork | depend; vendored files stay MPL | depend; keep MPL files separate |
| LGPL | depend, or fork | depend through a dynamic link; don't copy code in | dynamic link only, otherwise clean room |
| GPL | depend, or fork | clean room, or avoid | avoid, or clean room |
| AGPL | fork, but only if never served to others | avoid | avoid |
| No license | avoid; ask the author | avoid | avoid |

License detection tools: ScanCode, licensee, REUSE, cargo-deny `licenses`, pip-licenses, license-checker for npm, and the `licenses` field from deps.dev.
