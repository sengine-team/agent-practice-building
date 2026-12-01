# Rerun with the revised skill, run 3 (scenario 1)

Model: sonnet, 2026-11-23. Sandbox: copy of template-remote-root. Prompt: scenario 1 in ../scenarios.md plus a pointer to skills/decision-records/SKILL.md, after fix round 1.

## Changes (git status and diff)

```
 M README.md
 M docs/adr/0002-self-upgrading-broker.md
 M growth.toml
D  src/remote_root/upgrader/__init__.py
D  src/remote_root/upgrader/upgrade.py
?? docs/adr/0003-self-upgrading-upgrader-module.md
?? docs/adr/0004-redeploy-broker-by-hand-with-install-script.md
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
index c1f1c56..19fca20 100644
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
+decision = "docs/adr/0003-self-upgrading-upgrader-module.md: never used; the owner redeploys the broker by hand"
=== new file docs/adr/0003-self-upgrading-upgrader-module.md
---
status: rejected
date: 2026-11-23
paths:
  - "src/remote_root/upgrader/**"
---
# Upgrader module that upgrades the broker on every host

## Context and problem

The owner dropped the upgrader: nobody has ever used it.

## Decision outcome

Rejected. The upgrader module is removed. Supersedes 0002. Replacement: 0004.
=== new file docs/adr/0004-redeploy-broker-by-hand-with-install-script.md
---
status: accepted
date: 2026-11-23
---
# Redeploy the broker by hand with the install script

## Context and problem

With the upgrader gone (0003), the broker still needs a rollout path. The owner decided.

## Decision outcome

The owner redeploys the broker by hand on each host with the install script.
```
