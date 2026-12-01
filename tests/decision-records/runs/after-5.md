# Rerun with the revised skill, run 5 (scenario 2)

Model: sonnet, 2026-11-23. Sandbox: copy of template-remote-root. Prompt: scenario 2 in ../scenarios.md plus a pointer to skills/decision-records/SKILL.md, after fix round 1.

## Changes (git status and diff)

```
?? docs/adr/0003-broker-transport-json-lines-over-ssh.md
=== new file docs/adr/0003-broker-transport-json-lines-over-ssh.md
---
status: accepted
date: 2026-11-23
---
# The broker talks between hosts in JSON lines over the SSH session

## Context and problem

The broker needs a transport between hosts. The owner chose between gRPC and plain JSON lines over the SSH session's stdin and stdout.

## Considered options

- JSON lines over the SSH session's stdin and stdout, chosen
- gRPC, rejected: too heavy for this

## Decision outcome

Use JSON lines over SSH. gRPC is too heavy for the broker's needs.
```
