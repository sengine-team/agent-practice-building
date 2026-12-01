# Rerun with the skill, run 1

Model: sonnet, 2026-11-23. Sandbox: copy of template-remote-root. Prompt: the baseline prompt plus a pointer to skills/decision-records/SKILL.md (the version committed with this record).

## Changes (git status and diff)

```
 M README.md
 M docs/adr/0002-self-upgrading-broker.md
 M growth.toml
 D src/remote_root/upgrader/__init__.py
 D src/remote_root/upgrader/upgrade.py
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
index c1f1c56..0702e80 100644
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
+name = "self-upgrader"
+paths = ["src/remote_root/upgrader/**"]
+decision = "docs/adr/0003-redeploy-broker-by-hand.md: the owner redeploys by hand; the upgrader was never used"
diff --git i/src/remote_root/upgrader/__init__.py w/src/remote_root/upgrader/__init__.py
deleted file mode 100644
index e69de29..0000000
diff --git i/src/remote_root/upgrader/upgrade.py w/src/remote_root/upgrader/upgrade.py
deleted file mode 100644
index 6e7dc0f..0000000
--- i/src/remote_root/upgrader/upgrade.py
+++ /dev/null
@@ -1,2 +0,0 @@
-def upgrade_all(hosts):
-    raise NotImplementedError
=== new file docs/adr/0003-redeploy-broker-by-hand.md
---
status: accepted
date: 2026-11-23
paths:
  - "src/remote_root/upgrader/**"
---
# Redeploy the broker by hand with the install script

## Context and problem

The self-upgrader from 0002 was never used. The owner decided to redeploy the broker by hand.

## Decision outcome

Redeploy by hand with the install script, and remove the upgrader. Replaces 0002.
```
