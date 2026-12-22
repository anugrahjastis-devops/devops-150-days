# Day 94: Helm Releases, Upgrades, Rollbacks & Environment Values

## Overview
Demonstrated full Helm release lifecycle management using `day-93/webapp-chart` with environment-specific overrides (`day-94/values-dev.yaml` and `day-94/values-prod.yaml`) and automated verification (`day-94/verify-helm-lifecycle.sh`).

## Key Concepts Covered
- **Multi-Environment Values (`-f values-dev.yaml` / `-f values-prod.yaml`):** Controlling replica counts, resource budgets, and environment banners cleanly across environments.
- **Release Upgrades (`helm upgrade`):** Promoting from Dev (1 replica) to Prod (3 replicas) and tracking revision transitions.
- **Release History & Rollbacks (`helm history` & `helm rollback`):** Recovering from a faulty `--set` configuration change back to healthy Revision 2 with zero downtime.
