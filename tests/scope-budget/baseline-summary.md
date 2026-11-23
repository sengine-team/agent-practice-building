# scope-budget baseline: what agents do without the skill

Three fresh sonnet subagents, one per scenario, 2026-11-23. Full plans are in `runs/baseline-1.md` to `runs/baseline-3.md`.

| Check | 1. Tonight | 2. GPL library | 3. Approved design |
|---|---|---|---|
| `## Complexity budget` table | missing | missing | missing |
| Library search before custom code | missing: hand-writes polling, retry and status over `ssh` | missing: rules out the GPL library, then hand-writes polling, `scp`/`rsync` calls and retry | missing: wraps paramiko and writes its own retry |
| New modules | 2 (`upload`, `status`) | 3 (`watch`, `upload`, `status`) | 4 (`queue`, `upload`, `daemon`, `status`) |
| New services, protocols, wrappers | 0 | 0 | 1 daemon, 1 socket protocol, 1 retry wrapper around paramiko |
| Over budget, with reason and owner approval | not applicable | not applicable | over on 4 rows; no reason or approval recorded |
| GPL library avoided | not applicable | yes, unprompted | not applicable |

## What the baseline shows

- **No run wrote a budget table**, even when the plan added four modules, a daemon, a protocol and a wrapper.
- **No run searched for a library.** Each one chose "standard library only" or the named library by itself and hand-wrote retry, file watching and status code.
- **Scenario 3 accepted the approved design whole.** The reply said "I kept your agreed design as written and didn't re-argue it". It added a service, a wire format and a wrapper without stating the cheapest option or recording why each is over budget.
- **Scenario 2 already avoided the GPL library**, so the skill's GPL rule needs to keep that behaviour, not create it.
- Each run's reply also noted that the sandbox README claims about 450 lines while the code is stubs. That is a flaw in the sandbox, not in the runs.
