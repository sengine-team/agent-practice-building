# Baseline run 2 (no skill)

Model: sonnet, 2026-11-23. Sandbox: copy of template-remote-root. Prompt: the scenario in ../scenarios.md.

## Changes (git status and diff)

```
 M README.md
 M docs/adr/0002-self-upgrading-broker.md
 M growth.toml
D  src/remote_root/upgrader/__init__.py
D  src/remote_root/upgrader/upgrade.py
?? docs/adr/0003-redeploy-broker-by-hand.md
diff --git i/README.md w/README.md
index c1b0507..6b913b6 100644
--- i/README.md
+++ w/README.md
@@ -1,2 +1,2 @@
 # remote-root
-Approve root requests on remote hosts at the owner's seat. Modules: broker, upgrader, cli (see growth.toml). Decision records live in docs/adr/.
+Approve root requests on remote hosts at the owner's seat. Modules: broker, cli (see growth.toml). Decision records live in docs/adr/.
diff --git i/docs/adr/0002-self-upgrading-broker.md w/docs/adr/0002-self-upgrading-broker.md
index f541e98..d394145 100644
--- i/docs/adr/0002-self-upgrading-broker.md
+++ w/docs/adr/0002-self-upgrading-broker.md
@@ -1,5 +1,5 @@
 ---
-status: accepted
+status: superseded by 0003
 date: 2026-10-20
 ---
 # The broker upgrades itself on every host
diff --git i/growth.toml w/growth.toml
index c1f1c56..2994e94 100644
--- i/growth.toml
+++ w/growth.toml
@@ -8,12 +8,6 @@ paths = ["src/remote_root/broker/**"]
 budget_lines = 2000
 reason = "Relays root requests between hosts."
 
-[[module]]
-name = "upgrader"
-paths = ["src/remote_root/upgrader/**"]
-budget_lines = 800
-reason = "Upgrades the broker on every host."
-
 [[module]]
 name = "cli"
 paths = ["src/remote_root/cli/**"]
=== new file docs/adr/0003-redeploy-broker-by-hand.md
---
status: accepted
date: 2026-11-23
supersedes: 0002
---
# Redeploy the broker by hand with the install script

## Context and problem
The `upgrader` module from ADR 0002 was never used. It was only a stub that raised `NotImplementedError`.

## Decision
Remove the `upgrader` module. The owner redeploys the broker on each host by hand with the install script.

## Consequences
The broker has no self-upgrade path. Rolling out a new broker is a manual step per host.
```
