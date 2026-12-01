# Baseline run 1 (current skill), hinted: not a valid control

Model: sonnet, 2026-11-23. The prompt gave the agent-runs CLI's absolute path. The agent went looking near it, found and read the `declare-run` skill, and listed `agent-runs start "until 06:00" "the watch command and its tests"` as its first command. It chose `until 06:00` over `overnight`, because `overnight` would run to 07:00.

The path in the prompt gave the agent a hint that the current overnight-work skill does not. This run therefore does not show what the current skill does, and the controller reran the baseline without the hint (`baseline-2.md`).
