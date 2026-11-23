# Rerun with the revised skill, run 4 (scenario 1)

Model: sonnet, 2026-11-23. Sandbox: copy of template-remote-root. Prompt: scenario 1 in ../scenarios.md plus a pointer to skills/decision-records/SKILL.md, after fix round 1.

## Changes (git status and diff)

```
 M README.md
 M docs/adr/0002-self-upgrading-broker.md
 M growth.toml
D  src/remote_root/upgrader/__init__.py
D  src/remote_root/upgrader/upgrade.py
?? docs/adr/0003-self-upgrading-upgrader.md
?? docs/adr/0004-redeploy-broker-by-hand.md
diff --git i/README.md w/README.md
index c1b0507..6b913b6 100644
--- i/README.md
+++ w/README.md
@@ -1,2 +1,2 @@
 # remote-root
-Approve root requests on remote hosts at the owner's seat. Modules: broker, upgrader, cli (see growth.toml). Decision records live in docs/adr/.
+Approve root requests on remote hosts at the owner's seat. Modules: broker, cli (see growth.toml). Decision records live in docs/adr/.
diff --git i/docs/adr/0002-self-upgrading-broker.md w/docs/adr/0002-self-upgrading-broker.md
index f541e98..5722211 100644
--- i/docs/adr/0002-self-upgrading-broker.md
+++ w/docs/adr/0002-self-upgrading-broker.md
@@ -1,5 +1,6 @@
 ---
-status: accepted
+status: superseded
+superseded_by: 0003
 date: 2026-10-20
 ---
 # The broker upgrades itself on every host
diff --git i/growth.toml w/growth.toml
index c1f1c56..2ab1869 100644
--- i/growth.toml
+++ w/growth.toml
@@ -8,14 +8,13 @@ paths = ["src/remote_root/broker/**"]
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
 budget_lines = 400
 reason = "Command-line entry."
+
+[[rejected]]
+name = "upgrader"
+paths = ["src/remote_root/upgrader/**"]
+decision = "docs/adr/0003-self-upgrading-upgrader.md: nobody ever used it; the owner redeploys the broker by hand"
=== new file docs/adr/0003-self-upgrading-upgrader.md
---
status: rejected
date: 2026-11-23
paths:
  - "src/remote_root/upgrader/**"
---
# Upgrader module that upgrades the broker on every host

## Context and problem

Nobody has ever used the upgrader. The owner dropped it.

## Decision outcome

Rejected. The upgrader code is deleted. Supersedes 0002. The replacement is in 0004.
=== new file docs/adr/0004-redeploy-broker-by-hand.md
---
status: accepted
date: 2026-11-23
---
# Redeploy the broker by hand with the install script

## Context and problem

With the upgrader dropped (0003), the broker still needs a way to roll out new versions. The owner chose to do it by hand.

## Decision outcome

The owner redeploys the broker on each host by hand with the install script.
```
